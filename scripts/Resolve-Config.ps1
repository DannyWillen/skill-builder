$script:Utf8NoBom = [System.Text.UTF8Encoding]::new($false)

function Read-Utf8 {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )
    if (-not (Test-Path -LiteralPath $Path)) {
        throw "Required source file not found: $Path"
    }
    return [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
}

function Write-Utf8 {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path,
        [Parameter(Mandatory = $true)]
        [AllowEmptyString()]
        [string]$Content
    )
    $parent = Split-Path -Parent $Path
    if (-not [string]::IsNullOrWhiteSpace($parent) -and -not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    [System.IO.File]::WriteAllText($Path, $Content, $script:Utf8NoBom)
}

function Get-UserProfilePath {
    $profilePath = [Environment]::GetFolderPath('UserProfile')
    if ([string]::IsNullOrWhiteSpace($profilePath)) {
        $profilePath = $HOME
    }
    return $profilePath
}

function Resolve-NormalizedPath {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path,
        [Parameter(Mandatory = $true)]
        [string]$BaseDir
    )
    $trimmed = $Path.Trim()
    $userProfile = Get-UserProfilePath
    if ($trimmed -eq '~') {
        $expanded = $userProfile
    } elseif ($trimmed -match '^~[/\\](.*)$') {
        $expanded = Join-Path $userProfile $Matches[1]
    } else {
        $expanded = $trimmed
    }

    if ([System.IO.Path]::IsPathRooted($expanded)) {
        $candidate = $expanded
    } else {
        $candidate = [System.IO.Path]::Combine($BaseDir, $expanded)
    }

    $full = [System.IO.Path]::GetFullPath($candidate)
    $root = [System.IO.Path]::GetPathRoot($full)
    if (-not [string]::IsNullOrEmpty($root) -and $full.Length -gt $root.Length) {
        $full = $full.TrimEnd('\', '/')
    }
    return $full
}

function Resolve-SkillSuiteConfig {
    param(
        [Parameter(Mandatory = $true)]
        [string]$RepoRoot,
        [string]$KnowledgeBasePathOverride
    )

    $configPath = Join-Path $RepoRoot 'config.json'
    if (-not (Test-Path -LiteralPath $configPath)) {
        throw "config.json not found at: $configPath"
    }

    $config = Read-Utf8 -Path $configPath | ConvertFrom-Json
    $pluginName = if ($config.PSObject.Properties['pluginName']) { "$($config.pluginName)" } else { '' }
    $displayName = if ($config.PSObject.Properties['displayName'] -and -not [string]::IsNullOrWhiteSpace("$($config.displayName)")) { "$($config.displayName)" } else { $pluginName }
    $envVarName = if ($config.PSObject.Properties['envVarName'] -and -not [string]::IsNullOrWhiteSpace("$($config.envVarName)")) { "$($config.envVarName)".Trim() } else { 'SKILL_SUITE_KB_PATH' }
    $renderKbPlaceholders = if ($config.PSObject.Properties['renderKbPlaceholders'] -and $null -ne $config.renderKbPlaceholders) { [bool]$config.renderKbPlaceholders } else { $true }
    $chatBundles = if ($config.PSObject.Properties['chatBundles']) { $config.chatBundles } else { $null }

    $rawKbPath = ''
    if ($config.PSObject.Properties['knowledgeBasePath'] -and $null -ne $config.knowledgeBasePath) {
        $rawKbPath = "$($config.knowledgeBasePath)"
    }
    $kbSource = 'config.json'
    $kbBaseDir = $RepoRoot

    $localConfigPath = Join-Path $RepoRoot 'config.local.json'
    if (Test-Path -LiteralPath $localConfigPath) {
        $localConfig = Read-Utf8 -Path $localConfigPath | ConvertFrom-Json
        if ($localConfig.PSObject.Properties['pluginName'] -and -not [string]::IsNullOrWhiteSpace("$($localConfig.pluginName)")) {
            $pluginName = "$($localConfig.pluginName)"
        }
        if ($localConfig.PSObject.Properties['displayName'] -and -not [string]::IsNullOrWhiteSpace("$($localConfig.displayName)")) {
            $displayName = "$($localConfig.displayName)"
        }
        if ($localConfig.PSObject.Properties['envVarName'] -and -not [string]::IsNullOrWhiteSpace("$($localConfig.envVarName)")) {
            $envVarName = "$($localConfig.envVarName)".Trim()
        }
        if ($localConfig.PSObject.Properties['renderKbPlaceholders'] -and $null -ne $localConfig.renderKbPlaceholders) {
            $renderKbPlaceholders = [bool]$localConfig.renderKbPlaceholders
        }
        if ($localConfig.PSObject.Properties['knowledgeBasePath']) {
            if ($null -eq $localConfig.knowledgeBasePath -or [string]::IsNullOrWhiteSpace("$($localConfig.knowledgeBasePath)")) {
                $rawKbPath = ''
            } else {
                $rawKbPath = "$($localConfig.knowledgeBasePath)"
            }
            $kbSource = 'config.local.json'
            $kbBaseDir = $RepoRoot
        }
    }

    $envValue = [Environment]::GetEnvironmentVariable($envVarName)
    if (-not [string]::IsNullOrWhiteSpace($envValue)) {
        $rawKbPath = $envValue
        $kbSource = "env:$envVarName"
        $kbBaseDir = $RepoRoot
    }

    if (-not [string]::IsNullOrWhiteSpace($KnowledgeBasePathOverride)) {
        $rawKbPath = $KnowledgeBasePathOverride
        $kbSource = 'CLI (-KnowledgeBasePath)'
        $kbBaseDir = (Get-Location).Path
    }

    if ([string]::IsNullOrWhiteSpace($pluginName)) {
        throw "pluginName is missing in config.json (and config.local.json)."
    }

    $hasKb = -not [string]::IsNullOrWhiteSpace($rawKbPath)
    $resolvedKbPath = $null
    if ($hasKb) {
        $resolvedKbPath = Resolve-NormalizedPath -Path $rawKbPath -BaseDir $kbBaseDir
    } else {
        $kbSource = 'none (standalone)'
    }

    return [pscustomobject]@{
        PluginName           = $pluginName.Trim()
        DisplayName          = $displayName.Trim()
        EnvVarName           = $envVarName
        HasKnowledgeBase     = $hasKb
        RenderKbPlaceholders = $renderKbPlaceholders
        RawKnowledgeBasePath = if ($hasKb) { $rawKbPath.Trim() } else { $null }
        KnowledgeBasePath    = $resolvedKbPath
        KnowledgeBaseSource  = $kbSource
        ChatBundles          = $chatBundles
        RawConfig            = $config
    }
}

function Render-KbPlaceholder {
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyString()]
        [string]$Text,
        [Parameter(Mandatory = $true)]
        [string]$KbPath
    )
    $cleanKb = $KbPath.TrimEnd('\', '/')
    $sep = [string][System.IO.Path]::DirectorySeparatorChar
    $evaluator = [System.Text.RegularExpressions.MatchEvaluator]{
        param($match)
        $sub = $match.Groups[1].Value
        if ([string]::IsNullOrEmpty($sub)) {
            return $cleanKb
        }
        return $cleanKb + ($sub -replace '/', $sep)
    }
    return [regex]::Replace($Text, '\{\{KB_PATH\}\}(/[^\s\)\`"]*)?', $evaluator)
}
