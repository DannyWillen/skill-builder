[CmdletBinding()]
param(
    [string]$KnowledgeBasePath
)

$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

. (Join-Path $PSScriptRoot 'Resolve-Config.ps1')

function New-PosixZipFromDirectory {
    param(
        [Parameter(Mandatory = $true)]
        [string]$SourceDir,
        [Parameter(Mandatory = $true)]
        [string]$ZipPath
    )
    if (Test-Path -LiteralPath $ZipPath) {
        Remove-Item -LiteralPath $ZipPath -Force
    }
    $resolvedSource = [System.IO.Path]::GetFullPath($SourceDir).TrimEnd('\', '/')
    $archive = [System.IO.Compression.ZipFile]::Open($ZipPath, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        $files = @(Get-ChildItem -LiteralPath $resolvedSource -File -Recurse | Sort-Object FullName)
        foreach ($file in $files) {
            $full = [System.IO.Path]::GetFullPath($file.FullName)
            $rel = $full.Substring($resolvedSource.Length + 1).Replace('\', '/')
            [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $archive,
                $full,
                $rel,
                [System.IO.Compression.CompressionLevel]::Optimal
            )
        }
    } finally {
        $archive.Dispose()
    }
}

function Resolve-SourceFiles {
    param(
        [Parameter(Mandatory = $true)]
        [string]$BaseDir,
        [Parameter(Mandatory = $true)]
        [string[]]$Patterns
    )
    $resolved = New-Object System.Collections.Generic.List[object]
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)

    foreach ($rawPattern in $Patterns) {
        if ([string]::IsNullOrWhiteSpace($rawPattern)) { continue }
        $normalizedPattern = $rawPattern -replace '/', [string][System.IO.Path]::DirectorySeparatorChar
        $fullPattern = Join-Path $BaseDir $normalizedPattern
        $hasWildcard = [System.Management.Automation.WildcardPattern]::ContainsWildcardCharacters($rawPattern)

        if ($hasWildcard) {
            $matchedFiles = @(Get-ChildItem -Path $fullPattern -File -ErrorAction SilentlyContinue | Sort-Object FullName)
            if ($matchedFiles.Count -eq 0) {
                throw "No files matched pattern '$rawPattern' under '$BaseDir'"
            }
            foreach ($m in $matchedFiles) {
                if ($seen.Add($m.FullName)) {
                    $rel = $m.FullName.Substring($BaseDir.TrimEnd('\', '/').Length).TrimStart('\', '/') -replace '\\', '/'
                    $resolved.Add([pscustomobject]@{ FullPath = $m.FullName; RelativePath = $rel })
                }
            }
        } else {
            if (-not (Test-Path -LiteralPath $fullPattern -PathType Leaf)) {
                throw "Required source file not found: $fullPattern (pattern: '$rawPattern')"
            }
            $item = Get-Item -LiteralPath $fullPattern
            if ($seen.Add($item.FullName)) {
                $rel = $item.FullName.Substring($BaseDir.TrimEnd('\', '/').Length).TrimStart('\', '/') -replace '\\', '/'
                $resolved.Add([pscustomobject]@{ FullPath = $item.FullName; RelativePath = $rel })
            }
        }
    }
    return $resolved.ToArray()
}

function Build-CombinedMarkdown {
    param(
        [string]$Title,
        [string]$Subtitle,
        [string]$SourceLabel,
        [object[]]$Files,
        [string]$GeneratedAt
    )
    $relList = @($Files | ForEach-Object { $_.RelativePath })
    $sb = [System.Text.StringBuilder]::new()
    [void]$sb.AppendLine("# $Title")
    [void]$sb.AppendLine("")
    if (-not [string]::IsNullOrWhiteSpace($Subtitle)) {
        [void]$sb.AppendLine("> $Subtitle")
    }
    [void]$sb.AppendLine("> **Generated:** ``$GeneratedAt`` from ``$SourceLabel``")
    [void]$sb.AppendLine("> **Includes:** $($relList -join ', ')")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("---")
    [void]$sb.AppendLine("")

    foreach ($f in $Files) {
        $content = (Read-Utf8 -Path $f.FullPath).Trim()
        [void]$sb.AppendLine("<!-- SOURCE: $($f.RelativePath) -->")
        [void]$sb.AppendLine("## [Source: ``$($f.RelativePath)``]")
        [void]$sb.AppendLine("")
        [void]$sb.AppendLine($content)
        [void]$sb.AppendLine("")
        [void]$sb.AppendLine("---")
        [void]$sb.AppendLine("")
    }
    return $sb.ToString()
}

function Parse-SkillFrontmatter {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Text,
        [Parameter(Mandatory = $true)]
        [string]$FallbackName
    )
    $name = $FallbackName
    $description = ''

    if ($Text -match '(?s)^---\r?\n(.*?)\r?\n---\r?\n(.*)$') {
        $fmLines = $Matches[1] -split '\r?\n'
        $body = $Matches[2].Trim()
        $i = 0
        while ($i -lt $fmLines.Count) {
            $line = $fmLines[$i]
            if ($line -match '^name:\s*(.+?)\s*$') {
                $name = $Matches[1].Trim('"', "'")
            } elseif ($line -match '^description:\s*(.*)$') {
                $val = $Matches[1].Trim()
                if ($val -in @('>', '>-', '|', '|-', '')) {
                    $descParts = New-Object System.Collections.Generic.List[string]
                    $i++
                    while ($i -lt $fmLines.Count -and $fmLines[$i] -match '^\s+(.+?)\s*$') {
                        $descParts.Add($Matches[1])
                        $i++
                    }
                    $description = ($descParts -join ' ').Trim()
                    continue
                } else {
                    $description = $val.Trim('"', "'")
                }
            }
            $i++
        }
    } else {
        $body = $Text.Trim()
    }

    return [pscustomobject]@{
        Name        = $name
        Description = $description
        Body        = $body
    }
}

function Rewrite-PathsForChat {
    param(
        [string]$Text,
        [string]$KbPath,
        [object[]]$Rules,
        [string]$FallbackLabel
    )
    $result = $Text
    if ($null -ne $Rules) {
        foreach ($rule in $Rules) {
            if (-not [string]::IsNullOrWhiteSpace("$($rule.pattern)")) {
                $result = [regex]::Replace($result, "$($rule.pattern)", "$($rule.replacement)")
            }
        }
    }

    $prefixes = New-Object System.Collections.Generic.List[string]
    $prefixes.Add('\{\{KB_PATH\}\}')
    if (-not [string]::IsNullOrWhiteSpace($KbPath)) {
        $prefixes.Add([regex]::Escape($KbPath))
    }

    foreach ($prefix in $prefixes) {
        $result = [regex]::Replace($result, "$prefix[/\\]?", $FallbackLabel)
    }
    return $result
}

# --- Start ---
$repoRoot = Split-Path -Parent $PSScriptRoot
$cfg = Resolve-SkillSuiteConfig -RepoRoot $repoRoot -KnowledgeBasePathOverride $KnowledgeBasePath
$kbPath = $cfg.KnowledgeBasePath
$chatCfg = $cfg.ChatBundles

if ($cfg.HasKnowledgeBase -and -not (Test-Path -LiteralPath $kbPath)) {
    throw "Configured knowledgeBasePath does not exist: $kbPath (source: $($cfg.KnowledgeBaseSource), value: '$($cfg.RawKnowledgeBasePath)')"
}

$distRoot = Join-Path $repoRoot 'dist'
$packDir = Join-Path $distRoot 'knowledge-pack'
$gemDir = Join-Path $distRoot 'gemini-gem'
$gemPerSkillDir = Join-Path $gemDir 'per-skill'
$geminiSkillsDir = Join-Path $distRoot 'gemini-skills'
$claudeDir = Join-Path $distRoot 'claude-project'

if (Test-Path -LiteralPath $distRoot) {
    Remove-Item -LiteralPath $distRoot -Recurse -Force
}
New-Item -ItemType Directory -Path $packDir, $gemPerSkillDir, $geminiSkillsDir, $claudeDir -Force | Out-Null

$generatedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')

# 1. Build Knowledge Packs declaratively from config.json
$generatedPacks = New-Object System.Collections.Generic.List[object]
if ($null -ne $chatCfg -and $chatCfg.PSObject.Properties['knowledgePacks'] -and $null -ne $chatCfg.knowledgePacks) {
    foreach ($pack in $chatCfg.knowledgePacks) {
        $outputFile = "$($pack.outputFile)".Trim()
        if ([string]::IsNullOrWhiteSpace($outputFile)) {
            throw "Each entry in chatBundles.knowledgePacks must define outputFile."
        }
        $sourceBase = if ($pack.PSObject.Properties['sourceBase'] -and -not [string]::IsNullOrWhiteSpace("$($pack.sourceBase)")) {
            "$($pack.sourceBase)".Trim().ToLowerInvariant()
        } else {
            'kb'
        }

        if ($sourceBase -eq 'repo') {
            $baseDir = $repoRoot
            $sourceLabel = $repoRoot
        } elseif ($sourceBase -eq 'kb') {
            if (-not $cfg.HasKnowledgeBase) {
                throw "Knowledge pack '$outputFile' uses sourceBase='kb', but knowledgeBasePath is not configured."
            }
            $baseDir = $kbPath
            $sourceLabel = $kbPath
        } else {
            throw "Invalid sourceBase '$sourceBase' for knowledge pack '$outputFile'. Use 'kb' or 'repo'."
        }

        [string[]]$patterns = @($pack.sources | ForEach-Object { "$_" })
        $files = @(Resolve-SourceFiles -BaseDir $baseDir -Patterns $patterns)
        $title = if ($pack.PSObject.Properties['title'] -and -not [string]::IsNullOrWhiteSpace("$($pack.title)")) { "$($pack.title)" } else { $outputFile }
        $subtitle = if ($pack.PSObject.Properties['subtitle']) { "$($pack.subtitle)" } else { '' }

        $packContent = Build-CombinedMarkdown -Title $title -Subtitle $subtitle -SourceLabel $sourceLabel -Files $files -GeneratedAt $generatedAt
        $outPath = Join-Path $packDir $outputFile
        Write-Utf8 -Path $outPath -Content $packContent

        $generatedPacks.Add([pscustomobject]@{
            FileName = $outputFile
            Title    = $title
            Subtitle = $subtitle
            Path     = $outPath
        })
    }
}

# 2. Scan skills under plugin/skills/*/SKILL.md
$skillsSourceDir = Join-Path $repoRoot 'plugin\skills'
$skillFiles = if (Test-Path -LiteralPath $skillsSourceDir) {
    @(Get-ChildItem -Path $skillsSourceDir -Filter 'SKILL.md' -Recurse | Sort-Object FullName)
} else {
    @()
}

$skillsMeta = New-Object System.Collections.Generic.List[object]
$rewriteRules = if ($null -ne $chatCfg -and $chatCfg.PSObject.Properties['pathRewriteRules']) { @($chatCfg.pathRewriteRules) } else { @() }
$fallbackLabel = if ($generatedPacks.Count -gt 0) { 'the uploaded Knowledge Pack files (' + (($generatedPacks | ForEach-Object { $_.FileName }) -join ', ') + ')/' } else { 'the reference files/' }

foreach ($sf in $skillFiles) {
    $skillFolder = Split-Path -Leaf $sf.DirectoryName
    $rawSkill = Read-Utf8 -Path $sf.FullName
    $parsed = Parse-SkillFrontmatter -Text $rawSkill -FallbackName $skillFolder
    $skillsMeta.Add([pscustomobject]@{
        Folder      = $skillFolder
        Name        = $parsed.Name
        Description = $parsed.Description
        Body        = $parsed.Body
    })

    if ($cfg.RenderKbPlaceholders) {
        $adapted = Rewrite-PathsForChat -Text $parsed.Body -KbPath $kbPath -Rules $rewriteRules -FallbackLabel $fallbackLabel
        if ($adapted.Contains('{{KB_PATH}}')) {
            throw "Unrendered {{KB_PATH}} placeholder in generated chat instruction for skill '$skillFolder'"
        }
    } else {
        $adapted = $parsed.Body
    }

    $headerLines = New-Object System.Collections.Generic.List[string]
    $headerLines.Add("<!-- Auto-generated for Gemini Gem / web chat from plugin/skills/$skillFolder/SKILL.md -->")
    if ($generatedPacks.Count -gt 0) {
        $headerLines.Add("> **Required attachments (upload from ``dist/knowledge-pack/``):**")
        $idx = 1
        foreach ($gp in $generatedPacks) {
            $headerLines.Add("> $idx. ``$($gp.FileName)``")
            $idx++
        }
        $headerLines.Add("")
        $headerLines.Add("---")
        $headerLines.Add("")
    }
    $outSkillPath = Join-Path $gemPerSkillDir "$skillFolder.md"
    Write-Utf8 -Path $outSkillPath -Content (($headerLines -join "`r`n") + $adapted + "`r`n")
}

# 3. Gemini Skills — Upload-ready .zip packages (SKILL.md incl. YAML frontmatter + local & KB references/)
$geminiSkillSummary = New-Object System.Collections.Generic.List[object]
foreach ($sf in $skillFiles) {
    $skillFolder = Split-Path -Leaf $sf.DirectoryName
    $skillSrcDir = $sf.DirectoryName
    $rawSkill = Read-Utf8 -Path $sf.FullName

    $skillOutDir = Join-Path $geminiSkillsDir $skillFolder
    New-Item -ItemType Directory -Path $skillOutDir -Force | Out-Null

    # Copy any existing skill-local files and subdirectories (references/, scripts/, assets/, etc.)
    $localItems = @(Get-ChildItem -LiteralPath $skillSrcDir -Force | Where-Object { $_.Name -ne 'SKILL.md' })
    foreach ($item in $localItems) {
        Copy-Item -LiteralPath $item.FullName -Destination (Join-Path $skillOutDir $item.Name) -Recurse -Force
    }

    $skillContent = $rawSkill
    if ($cfg.RenderKbPlaceholders) {
        $kbMatches = [regex]::Matches($rawSkill, '\{\{KB_PATH\}\}/([^\s\)\`"]+)')
        $uniqueRelPaths = New-Object System.Collections.Generic.List[string]
        $seenRefs = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
        foreach ($km in $kbMatches) {
            $rel = $km.Groups[1].Value.Trim()
            if ([string]::IsNullOrWhiteSpace($rel) -or $rel.EndsWith('/')) {
                continue
            }
            if ($seenRefs.Add($rel)) {
                $uniqueRelPaths.Add($rel)
            }
        }

        if ($uniqueRelPaths.Count -gt 0 -and -not $cfg.HasKnowledgeBase) {
            throw "Skill '$skillFolder' references {{KB_PATH}} files for Gemini Skills export, but no knowledgeBasePath is configured."
        }

        if ($uniqueRelPaths.Count -gt 0) {
            $skillRefsDir = Join-Path $skillOutDir 'references'
            if (-not (Test-Path -LiteralPath $skillRefsDir)) {
                New-Item -ItemType Directory -Path $skillRefsDir -Force | Out-Null
            }
            foreach ($rel in $uniqueRelPaths) {
                $nativeRel = $rel -replace '/', [string][System.IO.Path]::DirectorySeparatorChar
                $srcFile = Join-Path $kbPath $nativeRel
                if (-not (Test-Path -LiteralPath $srcFile -PathType Leaf)) {
                    throw "Knowledge Base file for Gemini Skill '$skillFolder' not found: $srcFile (reference: '{{KB_PATH}}/$rel')"
                }
                $dstFile = Join-Path $skillRefsDir $nativeRel
                $dstParent = Split-Path -Parent $dstFile
                if (-not (Test-Path -LiteralPath $dstParent)) {
                    New-Item -ItemType Directory -Path $dstParent -Force | Out-Null
                }
                Copy-Item -LiteralPath $srcFile -Destination $dstFile -Force
            }
        }

        $skillContent = $rawSkill.Replace('{{KB_PATH}}/', 'references/').Replace('{{KB_PATH}}', 'references')
        if ($skillContent.Contains('{{KB_PATH}}')) {
            throw "Unrendered {{KB_PATH}} placeholder in Gemini Skill '$skillFolder'"
        }
    }

    $rootSkillOut = Join-Path $skillOutDir 'SKILL.md'
    Write-Utf8 -Path $rootSkillOut -Content $skillContent

    $zipPath = Join-Path $geminiSkillsDir "$skillFolder.zip"
    New-PosixZipFromDirectory -SourceDir $skillOutDir -ZipPath $zipPath
    $zipItem = Get-Item -LiteralPath $zipPath

    $rootSkillFull = [System.IO.Path]::GetFullPath($rootSkillOut)
    $bundledRefCount = @(Get-ChildItem -LiteralPath $skillOutDir -File -Recurse | Where-Object {
        [System.IO.Path]::GetFullPath($_.FullName) -ne $rootSkillFull
    }).Count

    $geminiSkillSummary.Add([pscustomobject]@{
        SkillName = $skillFolder
        ZipName   = $zipItem.Name
        ZipKB     = [math]::Round($zipItem.Length / 1KB, 1)
        RefCount  = $bundledRefCount
    })
}

# 4. Gemini Gem — All-in-One instructions (legacy / compatible)
$assistantTitle = if ($null -ne $chatCfg -and $chatCfg.PSObject.Properties['assistantTitle'] -and -not [string]::IsNullOrWhiteSpace("$($chatCfg.assistantTitle)")) {
    "$($chatCfg.assistantTitle)"
} else {
    $cfg.DisplayName
}
$assistantIntro = if ($null -ne $chatCfg -and $chatCfg.PSObject.Properties['assistantIntro'] -and -not [string]::IsNullOrWhiteSpace("$($chatCfg.assistantIntro)")) {
    "$($chatCfg.assistantIntro)".Trim()
} else {
    "You are **$assistantTitle**, a practical specialist assistant built on the $($cfg.DisplayName) skill suite."
}
$modeGuidance = if ($null -ne $chatCfg -and $chatCfg.PSObject.Properties['modeGuidance'] -and -not [string]::IsNullOrWhiteSpace("$($chatCfg.modeGuidance)")) {
    "$($chatCfg.modeGuidance)".Trim()
} else {
    ""
}

$gemSb = [System.Text.StringBuilder]::new()
[void]$gemSb.AppendLine("# $assistantTitle")
[void]$gemSb.AppendLine("")
[void]$gemSb.AppendLine($assistantIntro)
[void]$gemSb.AppendLine("")

if ($generatedPacks.Count -gt 0) {
    [void]$gemSb.AppendLine("## Knowledge Pack Attachments")
    [void]$gemSb.AppendLine("Use the uploaded Knowledge Pack file(s) from ``dist/knowledge-pack/`` as your primary reference:")
    foreach ($gp in $generatedPacks) {
        $sub = if (-not [string]::IsNullOrWhiteSpace($gp.Subtitle)) { " — $($gp.Subtitle)" } else { "" }
        [void]$gemSb.AppendLine("- ``$($gp.FileName)``$sub")
    }
    [void]$gemSb.AppendLine("")
}

[void]$gemSb.AppendLine("## Available Skill Modes ($($skillsMeta.Count))")
[void]$gemSb.AppendLine("Select the most appropriate mode automatically based on the user's request:")
[void]$gemSb.AppendLine("")
foreach ($sm in $skillsMeta) {
    $desc = if (-not [string]::IsNullOrWhiteSpace($sm.Description)) { $sm.Description } else { "Specialized workflow." }
    [void]$gemSb.AppendLine("- **``$($sm.Name)``** — $desc")
}
[void]$gemSb.AppendLine("")

if (-not [string]::IsNullOrWhiteSpace($modeGuidance)) {
    [void]$gemSb.AppendLine("## Routing & Collaboration Guidance")
    [void]$gemSb.AppendLine($modeGuidance)
    [void]$gemSb.AppendLine("")
}

[void]$gemSb.AppendLine("## Response Style")
[void]$gemSb.AppendLine("Respond concisely and pragmatically in the user's language. Mark assumptions explicitly when input is incomplete.")

$gemAllInOneText = $gemSb.ToString().Trim() + "`r`n"
$gemAllInOnePath = Join-Path $gemDir 'gem-instructies-alles-in-een.md'
Write-Utf8 -Path $gemAllInOnePath -Content $gemAllInOneText

# 5. Claude Project Instructions
$claudeSb = [System.Text.StringBuilder]::new()
[void]$claudeSb.AppendLine($gemAllInOneText.Trim())
[void]$claudeSb.AppendLine("")
[void]$claudeSb.AppendLine("## Specific to Claude Projects")
if ($generatedPacks.Count -gt 0) {
    [void]$claudeSb.AppendLine("- Consult the uploaded Knowledge Pack file(s) before answering domain-specific questions and cite which file/section supports key claims.")
}
[void]$claudeSb.AppendLine("- Produce clean Markdown tables and fenced blocks whenever returning structured briefs, blueprints, reports, or templates so outputs can be copied directly.")
$claudePath = Join-Path $claudeDir 'claude-project-instructions.md'
Write-Utf8 -Path $claudePath -Content ($claudeSb.ToString().Trim() + "`r`n")

# 6. BUILD-INFO.md
$infoSb = [System.Text.StringBuilder]::new()
[void]$infoSb.AppendLine("# BUILD-INFO — $($cfg.DisplayName) Chat Bundles")
[void]$infoSb.AppendLine("")
[void]$infoSb.AppendLine("- **Built at:** ``$generatedAt``")
[void]$infoSb.AppendLine("- **Plugin name:** ``$($cfg.PluginName)``")
if ($cfg.HasKnowledgeBase) {
    [void]$infoSb.AppendLine("- **Knowledge Base (SSoT):** ``$kbPath``")
    [void]$infoSb.AppendLine("- **Config source:** ``$($cfg.KnowledgeBaseSource)`` (configured: ``$($cfg.RawKnowledgeBasePath)``)")
} else {
    [void]$infoSb.AppendLine("- **Mode:** Standalone (no external knowledge base)")
}
if (-not $cfg.RenderKbPlaceholders) {
    [void]$infoSb.AppendLine("- **KB placeholder rendering:** Disabled (literal docs mode)")
}
[void]$infoSb.AppendLine("- **Skills exported:** $($skillsMeta.Count)")
[void]$infoSb.AppendLine("")
[void]$infoSb.AppendLine("## Gemini Skills ZIP packages (``dist/gemini-skills/``)")
[void]$infoSb.AppendLine("")
if ($geminiSkillSummary.Count -gt 0) {
    [void]$infoSb.AppendLine("| Package | Size (KB) | Bundled extra files |")
    [void]$infoSb.AppendLine("| :--- | ---: | ---: |")
    foreach ($gs in $geminiSkillSummary) {
        [void]$infoSb.AppendLine("| ``$($gs.ZipName)`` | $($gs.ZipKB) | $($gs.RefCount) |")
    }
} else {
    [void]$infoSb.AppendLine("_No skills found under ``plugin/skills/``._")
}
[void]$infoSb.AppendLine("")
[void]$infoSb.AppendLine("**Import into Gemini:** open the Gemini app → **Customize → Skills → Import / Upload** and upload the desired ``.zip`` package(s) from ``dist/gemini-skills/``.")
[void]$infoSb.AppendLine("")
[void]$infoSb.AppendLine("## Knowledge Pack files (``dist/knowledge-pack/``)")
[void]$infoSb.AppendLine("")
if ($generatedPacks.Count -gt 0) {
    [void]$infoSb.AppendLine("| File | Size (KB) | Lines |")
    [void]$infoSb.AppendLine("| :--- | ---: | ---: |")
    foreach ($gp in $generatedPacks) {
        $pf = Get-Item -LiteralPath $gp.Path
        $kbSize = [math]::Round($pf.Length / 1KB, 1)
        $lineCount = [System.IO.File]::ReadAllLines($pf.FullName, [System.Text.Encoding]::UTF8).Count
        [void]$infoSb.AppendLine("| ``$($gp.FileName)`` | $kbSize | $lineCount |")
    }
} else {
    [void]$infoSb.AppendLine("_No knowledge packs configured in ``config.json``._")
}
[void]$infoSb.AppendLine("")
[void]$infoSb.AppendLine("## Updating after changes")
[void]$infoSb.AppendLine("")
[void]$infoSb.AppendLine("1. Re-run ``.\scripts\build-chat-bundles.ps1``.")
[void]$infoSb.AppendLine("2. **Gemini Skills:** re-import the updated ``.zip`` package(s) from ``dist/gemini-skills/`` via *Customize → Skills → Import / Upload*.")
[void]$infoSb.AppendLine("3. **Gemini Gem / Claude Project:** replace the attachment(s) from ``dist/knowledge-pack/``.")
[void]$infoSb.AppendLine("4. Only if a skill instruction changed: paste the updated text from ``dist/gemini-gem/gem-instructies-alles-in-een.md`` (or ``dist/claude-project/claude-project-instructions.md``).")
Write-Utf8 -Path (Join-Path $distRoot 'BUILD-INFO.md') -Content $infoSb.ToString()

# Console summary
Write-Host "Chat bundles built successfully at $generatedAt" -ForegroundColor Green
Write-Host "Plugin: $($cfg.DisplayName) ($($cfg.PluginName))"
if ($cfg.HasKnowledgeBase) {
    Write-Host "Knowledge Base: $kbPath (source: $($cfg.KnowledgeBaseSource))"
} else {
    Write-Host "Mode: Standalone (no external knowledge base)"
}
Write-Host "Gemini Skills ($($geminiSkillSummary.Count) ZIP package(s)):"
foreach ($gs in $geminiSkillSummary) {
    Write-Host "  - $($gs.ZipName) ($($gs.ZipKB) KB, $($gs.RefCount) bundled file(s))"
}
Write-Host "Knowledge Packs ($($generatedPacks.Count)):"
foreach ($gp in $generatedPacks) {
    $pf = Get-Item -LiteralPath $gp.Path
    $kbSize = [math]::Round($pf.Length / 1KB, 1)
    Write-Host "  - $($gp.FileName) ($kbSize KB)"
}
Write-Host "Gemini Gem (all-in-one): $gemAllInOnePath ($($gemAllInOneText.Length) chars)"
Write-Host "Gemini Gem (per-skill): $($skillsMeta.Count) file(s)"
Write-Host "Claude Project: $claudePath"
