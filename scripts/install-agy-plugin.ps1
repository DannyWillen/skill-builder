[CmdletBinding()]
param(
    [string]$KnowledgeBasePath,
    [ValidateSet('antigravity', 'gemini-cli', 'claude-code')]
    [string]$Target = 'antigravity',
    [string]$TargetDir,
    [switch]$SkillsOnly
)

$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot 'Resolve-Config.ps1')

function Invoke-RenderAndVerifyMdFiles {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Directory,
        [Parameter(Mandatory = $true)]
        [pscustomobject]$Cfg
    )
    if (-not $Cfg.RenderKbPlaceholders) {
        return
    }

    $markdownFiles = @(Get-ChildItem -LiteralPath $Directory -Filter '*.md' -Recurse -File)
    $filesWithPlaceholder = New-Object System.Collections.Generic.List[string]
    foreach ($md in $markdownFiles) {
        $content = Read-Utf8 -Path $md.FullName
        if ($content.Contains('{{KB_PATH}}')) {
            if (-not $Cfg.HasKnowledgeBase) {
                $filesWithPlaceholder.Add($md.FullName)
                continue
            }
            $rendered = Render-KbPlaceholder -Text $content -KbPath $Cfg.KnowledgeBasePath
            Write-Utf8 -Path $md.FullName -Content $rendered
        }
    }

    if ($filesWithPlaceholder.Count -gt 0) {
        throw "Found {{KB_PATH}} placeholder(s) but no knowledgeBasePath is configured. Set knowledgeBasePath in config.json / config.local.json, set env:$($Cfg.EnvVarName), or pass -KnowledgeBasePath. Files: $($filesWithPlaceholder.ToArray() -join ', ')"
    }

    $leftoverPlaceholders = New-Object System.Collections.Generic.List[string]
    foreach ($md in @(Get-ChildItem -LiteralPath $Directory -Filter '*.md' -Recurse -File)) {
        $installedContent = Read-Utf8 -Path $md.FullName
        if ($installedContent.Contains('{{KB_PATH}}')) {
            $leftoverPlaceholders.Add($md.FullName)
        }
    }
    if ($leftoverPlaceholders.Count -gt 0) {
        throw "Unrendered {{KB_PATH}} placeholder(s) found after install in: $($leftoverPlaceholders.ToArray() -join ', ')"
    }
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$cfg = Resolve-SkillSuiteConfig -RepoRoot $repoRoot -KnowledgeBasePathOverride $KnowledgeBasePath
$pluginName = $cfg.PluginName
$kbPath = $cfg.KnowledgeBasePath
$isSkillsOnly = $SkillsOnly.IsPresent -or ($Target -ne 'antigravity')

$sourceDir = Join-Path $repoRoot 'plugin'
$skillsSourceDir = Join-Path $sourceDir 'skills'
$manifestPath = Join-Path $sourceDir 'plugin.json'
if (-not (Test-Path -LiteralPath $manifestPath)) {
    throw "plugin.json not found at: $manifestPath"
}

# Validate plugin.json
try {
    $manifest = Read-Utf8 -Path $manifestPath | ConvertFrom-Json
} catch {
    throw "plugin.json contains invalid JSON: $($_.Exception.Message)"
}

if (-not $isSkillsOnly -and $manifest.name -ne $pluginName) {
    Write-Warning "manifest.name ('$($manifest.name)') differs from config.pluginName ('$pluginName'). Install directory uses '$pluginName'."
}

if ($cfg.HasKnowledgeBase -and -not (Test-Path -LiteralPath $kbPath)) {
    Write-Warning "Configured knowledgeBasePath does not exist: $kbPath (source: $($cfg.KnowledgeBaseSource), value: '$($cfg.RawKnowledgeBasePath)')"
}

$userProfile = Get-UserProfilePath
if ([string]::IsNullOrWhiteSpace($TargetDir)) {
    switch ($Target) {
        'antigravity' {
            $targetRoot = Join-Path $userProfile '.gemini\config\plugins'
            $resolvedTargetDir = Join-Path $targetRoot $pluginName
        }
        'gemini-cli' {
            $resolvedTargetDir = Join-Path $userProfile '.gemini\skills'
            $targetRoot = Split-Path -Parent $resolvedTargetDir
        }
        'claude-code' {
            $resolvedTargetDir = Join-Path $userProfile '.claude\skills'
            $targetRoot = Split-Path -Parent $resolvedTargetDir
        }
    }
} else {
    $resolvedTargetDir = Resolve-NormalizedPath -Path $TargetDir -BaseDir (Get-Location).Path
    $targetRoot = Split-Path -Parent $resolvedTargetDir
}

if (-not [string]::IsNullOrWhiteSpace($targetRoot) -and -not (Test-Path -LiteralPath $targetRoot)) {
    New-Item -ItemType Directory -Path $targetRoot -Force | Out-Null
}

if ($isSkillsOnly) {
    # Skills-only mode: NEVER delete the parent directory (preserve unrelated skills)
    if (-not (Test-Path -LiteralPath $resolvedTargetDir)) {
        New-Item -ItemType Directory -Path $resolvedTargetDir -Force | Out-Null
    }
    if (-not (Test-Path -LiteralPath $skillsSourceDir)) {
        throw "Skills source directory not found at: $skillsSourceDir"
    }

    $installedSkillFolders = New-Object System.Collections.Generic.List[string]
    $skillDirs = @(Get-ChildItem -LiteralPath $skillsSourceDir -Directory | Sort-Object Name)
    foreach ($sd in $skillDirs) {
        $skillName = $sd.Name
        $destSkillDir = Join-Path $resolvedTargetDir $skillName
        if (Test-Path -LiteralPath $destSkillDir) {
            Remove-Item -LiteralPath $destSkillDir -Recurse -Force
        }
        New-Item -ItemType Directory -Path $destSkillDir -Force | Out-Null
        Copy-Item -Path (Join-Path $sd.FullName '*') -Destination $destSkillDir -Recurse -Force

        Invoke-RenderAndVerifyMdFiles -Directory $destSkillDir -Cfg $cfg
        $installedSkillFolders.Add($skillName)
    }

    Write-Host "Skills successfully installed for target '$Target' to: $resolvedTargetDir" -ForegroundColor Green
    Write-Host "Mode: skills-only (unrelated skills in target directory preserved)"
    if ($cfg.HasKnowledgeBase) {
        Write-Host "Knowledge Base: $kbPath"
        Write-Host "  (source: $($cfg.KnowledgeBaseSource), configured: '$($cfg.RawKnowledgeBasePath)')"
    } else {
        Write-Host "Suite mode: Standalone (no external knowledge base)"
    }
    if (-not $cfg.RenderKbPlaceholders) {
        Write-Host "KB placeholder rendering: disabled (literal docs mode)"
    }
    Write-Host "Installed skills ($($installedSkillFolders.Count)):"
    foreach ($skillFolder in $installedSkillFolders) {
        Write-Host "  - $skillFolder"
    }
} else {
    # Full Antigravity plugin mode: clean mirror-copy
    if (Test-Path -LiteralPath $resolvedTargetDir) {
        Remove-Item -LiteralPath $resolvedTargetDir -Recurse -Force
    }
    New-Item -ItemType Directory -Path $resolvedTargetDir -Force | Out-Null
    Copy-Item -Path (Join-Path $sourceDir '*') -Destination $resolvedTargetDir -Recurse -Force

    Invoke-RenderAndVerifyMdFiles -Directory $resolvedTargetDir -Cfg $cfg

    # Post-install manifest verification
    $installedManifestPath = Join-Path $resolvedTargetDir 'plugin.json'
    $null = Read-Utf8 -Path $installedManifestPath | ConvertFrom-Json

    $skillsDir = Join-Path $resolvedTargetDir 'skills'
    $skills = if (Test-Path -LiteralPath $skillsDir) {
        @(Get-ChildItem -Path $skillsDir -Filter 'SKILL.md' -Recurse | Sort-Object FullName)
    } else {
        @()
    }

    Write-Host "Plugin successfully installed to: $resolvedTargetDir" -ForegroundColor Green
    Write-Host "Name: $($manifest.displayName) ($($manifest.name) v$($manifest.version))"
    if ($cfg.HasKnowledgeBase) {
        Write-Host "Knowledge Base: $kbPath"
        Write-Host "  (source: $($cfg.KnowledgeBaseSource), configured: '$($cfg.RawKnowledgeBasePath)')"
    } else {
        Write-Host "Mode: Standalone (no external knowledge base)"
    }
    if (-not $cfg.RenderKbPlaceholders) {
        Write-Host "KB placeholder rendering: disabled (literal docs mode)"
    }
    Write-Host "Installed skills ($($skills.Count)):"
    foreach ($s in $skills) {
        $skillFolder = Split-Path -Leaf $s.DirectoryName
        Write-Host "  - $skillFolder"
    }
    if ([string]::IsNullOrWhiteSpace($TargetDir)) {
        Write-Host ""
        Write-Host "Manage in Antigravity: customization://$pluginName"
    }
}
