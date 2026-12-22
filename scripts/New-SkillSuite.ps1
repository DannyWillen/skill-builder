[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$OutputDir,
    [Parameter(Mandatory = $true)]
    [string]$PluginName,
    [Parameter(Mandatory = $true)]
    [string]$DisplayName,
    [string]$Description = "Taakgerichte agent skills.",
    [string]$KnowledgeBasePath = "",
    [string]$EnvVarName = "",
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot 'Resolve-Config.ps1')

if ($PluginName -notmatch '^[a-z0-9]+(-[a-z0-9]+)*$' -or $PluginName.Length -gt 64) {
    throw "Invalid PluginName '$PluginName'. Must be lowercase kebab-case (a-z, 0-9, single hyphens), max 64 chars."
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$templatesDir = Join-Path $repoRoot 'templates'
if (-not (Test-Path -LiteralPath $templatesDir)) {
    throw "Templates directory not found at: $templatesDir"
}

$resolvedOutputDir = Resolve-NormalizedPath -Path $OutputDir -BaseDir (Get-Location).Path
if ((Test-Path -LiteralPath $resolvedOutputDir) -and -not $Force) {
    $existing = @(Get-ChildItem -LiteralPath $resolvedOutputDir -Force)
    if ($existing.Count -gt 0) {
        throw "Output directory '$resolvedOutputDir' already exists and is not empty. Use -Force to overwrite scaffold files."
    }
}

$isKbBacked = -not [string]::IsNullOrWhiteSpace($KnowledgeBasePath)
$effectiveEnvVar = if ([string]::IsNullOrWhiteSpace($EnvVarName)) {
    ($PluginName.ToUpperInvariant() -replace '-', '_') + '_KB_PATH'
} else {
    $EnvVarName.Trim()
}

$kbPathJson = if ($isKbBacked) {
    $KnowledgeBasePath.Trim() | ConvertTo-Json -Compress
} else {
    'null'
}
$descriptionJson = $Description.Trim() | ConvertTo-Json -Compress
$displayNameJson = $DisplayName.Trim() | ConvertTo-Json -Compress
$pluginNameJson = $PluginName.Trim() | ConvertTo-Json -Compress
$envVarJson = $effectiveEnvVar | ConvertTo-Json -Compress

$modeLabel = if ($isKbBacked) { 'KB-Backed (losgekoppelde SSoT-kennisbank)' } else { 'Standalone (referenties in elke skill)' }
$kbDisplay = if ($isKbBacked) { $KnowledgeBasePath.Trim() } else { 'geen (standalone)' }
$today = (Get-Date).ToString('yyyy-MM-dd')

$tokens = @{
    '{{PLUGIN_NAME}}'      = $PluginName.Trim()
    '{{PLUGIN_NAME_JSON}}' = $pluginNameJson
    '{{DISPLAY_NAME}}'     = $DisplayName.Trim()
    '{{DISPLAY_NAME_JSON}}'= $displayNameJson
    '{{DESCRIPTION}}'      = $Description.Trim()
    '{{DESCRIPTION_JSON}}' = $descriptionJson
    '{{KB_PATH_JSON}}'     = $kbPathJson
    '{{KB_DISPLAY}}'       = $kbDisplay
    '{{ENV_VAR_NAME}}'     = $effectiveEnvVar
    '{{ENV_VAR_JSON}}'     = $envVarJson
    '{{MODE_LABEL}}'       = $modeLabel
    '{{DATE}}'             = $today
}

function Render-TemplateFile {
    param(
        [string]$TemplatePath,
        [string]$DestPath,
        [hashtable]$TokenMap
    )
    $text = Read-Utf8 -Path $TemplatePath
    foreach ($key in $TokenMap.Keys) {
        $text = $text.Replace($key, $TokenMap[$key])
    }
    Write-Utf8 -Path $DestPath -Content $text
}

# Create directories
New-Item -ItemType Directory -Path `
    (Join-Path $resolvedOutputDir 'plugin\skills'), `
    (Join-Path $resolvedOutputDir 'scripts') -Force | Out-Null

# Render templates
$templateMappings = @(
    @{ Source = '.gitignore.tmpl';       Dest = '.gitignore' },
    @{ Source = 'config.json.tmpl';      Dest = 'config.json' },
    @{ Source = 'plugin.json.tmpl';      Dest = 'plugin\plugin.json' },
    @{ Source = 'plugin-README.md.tmpl'; Dest = 'plugin\README.md' },
    @{ Source = 'AGENTS.md.tmpl';        Dest = 'AGENTS.md' },
    @{ Source = 'README.md.tmpl';        Dest = 'README.md' },
    @{ Source = 'ROADMAP.md.tmpl';       Dest = 'ROADMAP.md' }
)

foreach ($map in $templateMappings) {
    $srcPath = Join-Path $templatesDir $map.Source
    $dstPath = Join-Path $resolvedOutputDir $map.Dest
    Render-TemplateFile -TemplatePath $srcPath -DestPath $dstPath -TokenMap $tokens
}

# Copy generalized runtime scripts
$runtimeScripts = @('Resolve-Config.ps1', 'install-agy-plugin.ps1', 'build-chat-bundles.ps1')
foreach ($scriptName in $runtimeScripts) {
    $src = Join-Path $PSScriptRoot $scriptName
    $dst = Join-Path $resolvedOutputDir "scripts\$scriptName"
    Copy-Item -LiteralPath $src -Destination $dst -Force
}

Write-Host "Skill suite successfully scaffolded at: $resolvedOutputDir" -ForegroundColor Green
Write-Host "Plugin: $DisplayName ($PluginName)"
Write-Host "Mode: $modeLabel"
Write-Host "Env override: $effectiveEnvVar"
Write-Host "Next steps:"
Write-Host "  1. Add validated skills under plugin\skills\<skill-name>\SKILL.md"
Write-Host "  2. Update plugin\plugin.json suggestedPrompts & config.json chatBundles"
Write-Host "  3. Run .\scripts\install-agy-plugin.ps1 and .\scripts\build-chat-bundles.ps1"
