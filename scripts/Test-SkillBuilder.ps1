[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$repoRoot = Split-Path -Parent $PSScriptRoot
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
$passed = 0

function Assert-True {
    param(
        [Parameter(Mandatory = $true)][bool]$Condition,
        [Parameter(Mandatory = $true)][string]$Message
    )
    if (-not $Condition) {
        throw "ASSERTION FAILED: $Message"
    }
}

Write-Host "Running SkillBuilder regression suite (REG-001..REG-004)..." -ForegroundColor Cyan

# REG-001: Structural invariants, JSON validity, line counts, no duplicates, no always-on plugin rule
Write-Host "`n[REG-001] Validating config.json, plugin.json, SKILL.md line limits, and layout invariants..."
$config = [System.IO.File]::ReadAllText((Join-Path $repoRoot 'config.json'), [System.Text.Encoding]::UTF8) | ConvertFrom-Json
$manifest = [System.IO.File]::ReadAllText((Join-Path $repoRoot 'plugin\plugin.json'), [System.Text.Encoding]::UTF8) | ConvertFrom-Json

Assert-True ($manifest.name -eq $config.pluginName) "plugin.json name '$($manifest.name)' does not match config.json pluginName '$($config.pluginName)'"
Assert-True (-not (Test-Path -LiteralPath (Join-Path $repoRoot 'plugin\rules\AGENTS.md'))) "Always-on plugin/rules/AGENTS.md must not exist"

$skillDirs = @(Get-ChildItem -LiteralPath (Join-Path $repoRoot 'plugin\skills') -Directory | Sort-Object Name)
Assert-True ($skillDirs.Count -ge 1) "Expected at least 1 skill under plugin/skills"
foreach ($sd in $skillDirs) {
    Assert-True (-not (Test-Path -LiteralPath (Join-Path $repoRoot $sd.Name))) "Duplicate skill directory found in repo root: $($sd.Name)"
    $skillMd = Join-Path $sd.FullName 'SKILL.md'
    Assert-True (Test-Path -LiteralPath $skillMd) "Missing SKILL.md in $($sd.Name)"
    $lineCount = [System.IO.File]::ReadAllLines($skillMd, [System.Text.Encoding]::UTF8).Count
    Assert-True ($lineCount -lt 400) "SKILL.md for '$($sd.Name)' has $lineCount lines (must be < 400)"
}
Write-Host "  PASS: REG-001 ($($skillDirs.Count) skills validated, all < 400 lines)" -ForegroundColor Green
$passed++

# REG-002: Standalone suite scaffold + install + bundle build
Write-Host "`n[REG-002] Testing standalone suite scaffold, install, and bundle build..."
$tmpStandalone = Join-Path $env:TEMP ("sb-reg002-suite-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
$tmpStandaloneInst = Join-Path $env:TEMP ("sb-reg002-inst-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
try {
    & (Join-Path $repoRoot 'scripts\New-SkillSuite.ps1') `
        -OutputDir $tmpStandalone `
        -PluginName 'reg-standalone' `
        -DisplayName 'Reg Standalone' `
        -Description 'Standalone regression smoke test.' | Out-Null

    $demoDir = Join-Path $tmpStandalone 'plugin\skills\demo-helper'
    New-Item -ItemType Directory -Path $demoDir -Force | Out-Null
    [System.IO.File]::WriteAllText(
        (Join-Path $demoDir 'SKILL.md'),
        "---`nname: demo-helper`ndescription: Demo helper skill.`n---`n# Demo Helper`nRun cleanly.`n",
        $utf8NoBom
    )

    & (Join-Path $tmpStandalone 'scripts\install-agy-plugin.ps1') -TargetDir $tmpStandaloneInst | Out-Null
    & (Join-Path $tmpStandalone 'scripts\build-chat-bundles.ps1') | Out-Null

    Assert-True (Test-Path -LiteralPath (Join-Path $tmpStandaloneInst 'skills\demo-helper\SKILL.md')) "Standalone install missing demo-helper/SKILL.md"
    Assert-True (Test-Path -LiteralPath (Join-Path $tmpStandalone 'dist\gemini-skills\demo-helper.zip')) "Standalone build missing demo-helper.zip"
    Assert-True (Test-Path -LiteralPath (Join-Path $tmpStandalone 'dist\BUILD-INFO.md')) "Standalone build missing BUILD-INFO.md"
    Write-Host "  PASS: REG-002" -ForegroundColor Green
    $passed++
} finally {
    foreach ($d in @($tmpStandalone, $tmpStandaloneInst)) {
        if (Test-Path -LiteralPath $d) { Remove-Item -LiteralPath $d -Recurse -Force }
    }
}

# REG-003 & REG-004: KB-backed suite -> Gemini Skills ZIP POSIX paths + safe gemini-cli skills-only install
$tmpKb = Join-Path $env:TEMP ("sb-reg003-kb-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
$tmpKbSuite = Join-Path $env:TEMP ("sb-reg003-suite-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
$tmpCli = Join-Path $env:TEMP ("sb-reg004-cli-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
try {
    $kbDocs = Join-Path $tmpKb 'docs'
    New-Item -ItemType Directory -Path $kbDocs -Force | Out-Null
    [System.IO.File]::WriteAllText(
        (Join-Path $kbDocs 'guide.md'),
        "# Domain Guide`nAccents check: café, naïve → ok.`n",
        $utf8NoBom
    )

    & (Join-Path $repoRoot 'scripts\New-SkillSuite.ps1') `
        -OutputDir $tmpKbSuite `
        -PluginName 'reg-kb' `
        -DisplayName 'Reg KB Suite' `
        -Description 'KB-backed regression smoke test.' `
        -KnowledgeBasePath $tmpKb | Out-Null

    $kbSkillDir = Join-Path $tmpKbSuite 'plugin\skills\kb-reader'
    $kbLocalRefs = Join-Path $kbSkillDir 'references'
    New-Item -ItemType Directory -Path $kbLocalRefs -Force | Out-Null
    [System.IO.File]::WriteAllText(
        (Join-Path $kbLocalRefs 'local-note.md'),
        "# Local Note`nLocal skill reference.`n",
        $utf8NoBom
    )
    [System.IO.File]::WriteAllText(
        (Join-Path $kbSkillDir 'SKILL.md'),
        "---`nname: kb-reader`ndescription: Reads domain guide.`n---`n# KB Reader`nRead ``{{KB_PATH}}/docs/guide.md`` and ``references/local-note.md``.`n",
        $utf8NoBom
    )

    # REG-003
    Write-Host "`n[REG-003] Testing KB-backed Gemini Skills ZIP export (POSIX paths + bundled refs)..."
    & (Join-Path $tmpKbSuite 'scripts\build-chat-bundles.ps1') | Out-Null
    $zipPath = Join-Path $tmpKbSuite 'dist\gemini-skills\kb-reader.zip'
    Assert-True (Test-Path -LiteralPath $zipPath) "Missing kb-reader.zip"

    $archive = [System.IO.Compression.ZipFile]::OpenRead($zipPath)
    try {
        $entries = @($archive.Entries | ForEach-Object { $_.FullName })
        foreach ($entry in $entries) {
            Assert-True (-not $entry.Contains('\')) "Zip entry '$entry' contains backslash instead of POSIX '/'"
        }
        Assert-True ($entries -contains 'SKILL.md') "Zip missing root SKILL.md"
        Assert-True ($entries -contains 'references/docs/guide.md') "Zip missing KB ref references/docs/guide.md"
        Assert-True ($entries -contains 'references/local-note.md') "Zip missing local ref references/local-note.md"

        $reader = New-Object System.IO.StreamReader($archive.GetEntry('SKILL.md').Open(), [System.Text.Encoding]::UTF8)
        try { $zipSkillText = $reader.ReadToEnd() } finally { $reader.Dispose() }
        Assert-True (-not $zipSkillText.Contains('{{KB_PATH}}')) "Zip SKILL.md still contains unrendered {{KB_PATH}}"
        Assert-True ($zipSkillText.Contains('references/docs/guide.md')) "Zip SKILL.md did not rewrite to references/docs/guide.md"
        Assert-True ($zipSkillText.Contains('name: kb-reader')) "Zip SKILL.md lost YAML frontmatter"
    } finally {
        $archive.Dispose()
    }
    Write-Host "  PASS: REG-003" -ForegroundColor Green
    $passed++

    # REG-004
    Write-Host "`n[REG-004] Testing safe skills-only gemini-cli install (preserves unrelated skills)..."
    $unrelatedDir = Join-Path $tmpCli 'unrelated-existing-skill'
    New-Item -ItemType Directory -Path $unrelatedDir -Force | Out-Null
    [System.IO.File]::WriteAllText(
        (Join-Path $unrelatedDir 'SKILL.md'),
        "---`nname: unrelated`ndescription: Must survive install.`n---`n",
        $utf8NoBom
    )

    & (Join-Path $tmpKbSuite 'scripts\install-agy-plugin.ps1') -Target gemini-cli -TargetDir $tmpCli | Out-Null
    Assert-True (Test-Path -LiteralPath (Join-Path $unrelatedDir 'SKILL.md')) "Unrelated skill was deleted during skills-only install"
    $cliSkillPath = Join-Path $tmpCli 'kb-reader\SKILL.md'
    Assert-True (Test-Path -LiteralPath $cliSkillPath) "kb-reader SKILL.md missing in gemini-cli target"
    $cliSkillText = [System.IO.File]::ReadAllText($cliSkillPath, [System.Text.Encoding]::UTF8)
    Assert-True (-not $cliSkillText.Contains('{{KB_PATH}}')) "Unrendered {{KB_PATH}} found in gemini-cli install"
    Assert-True ($cliSkillText.Contains($tmpKb)) "gemini-cli SKILL.md did not render resolved KB path"
    Write-Host "  PASS: REG-004" -ForegroundColor Green
    $passed++
} finally {
    foreach ($d in @($tmpKb, $tmpKbSuite, $tmpCli)) {
        if (Test-Path -LiteralPath $d) { Remove-Item -LiteralPath $d -Recurse -Force }
    }
}

Write-Host "`nAll $passed/4 regression checks PASSED." -ForegroundColor Green
