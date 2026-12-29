# Shared helper: resolves MGARH Supabase configuration from environment
# variables and the gitignored `.env` file, validates it, and returns
# `--dart-define=KEY=VALUE` arguments for Flutter.

function Read-MgarhDotEnv {
    param([string]$Path)
    $values = @{}
    if (-not (Test-Path -LiteralPath $Path)) { return $values }
    foreach ($rawLine in Get-Content -LiteralPath $Path) {
        $line = $rawLine.Trim()
        if ($line.Length -eq 0 -or $line.StartsWith('#')) { continue }
        $idx = $line.IndexOf('=')
        if ($idx -le 0) { continue }
        $key = $line.Substring(0, $idx).Trim()
        $value = $line.Substring($idx + 1).Trim()
        if (($value.StartsWith('"') -and $value.EndsWith('"')) -or
            ($value.StartsWith("'") -and $value.EndsWith("'"))) {
            if ($value.Length -ge 2) {
                $value = $value.Substring(1, $value.Length - 2)
            }
        }
        $values[$key] = $value
    }
    return $values
}

function Get-MgarhSupabaseDefines {
    $repoRoot = Split-Path -Parent $PSScriptRoot
    $dotEnvPath = Join-Path $repoRoot '.env'
    if (-not (Test-Path -LiteralPath $dotEnvPath)) {
        throw "Missing .env file at $dotEnvPath. Copy .env.example to .env and fill in MGARH_SUPABASE_URL and MGARH_SUPABASE_ANON_KEY."
    }
    $dotEnv = Read-MgarhDotEnv -Path $dotEnvPath

    $names = @(
        'MGARH_SUPABASE_URL',
        'MGARH_SUPABASE_ANON_KEY',
        'MGARH_SUPPORT_EMAIL',
        'MGARH_PRIVACY_POLICY_URL'
    )
    $resolved = @{}
    foreach ($name in $names) {
        $fromEnv = [Environment]::GetEnvironmentVariable($name)
        $fromFile = $dotEnv[$name]
        if (-not [string]::IsNullOrWhiteSpace($fromEnv)) {
            $resolved[$name] = $fromEnv.Trim()
        } elseif ($null -ne $fromFile -and -not [string]::IsNullOrWhiteSpace([string]$fromFile)) {
            $resolved[$name] = ([string]$fromFile).Trim()
        } else {
            $resolved[$name] = ''
        }
    }

    $url = $resolved['MGARH_SUPABASE_URL']
    $anonKey = $resolved['MGARH_SUPABASE_ANON_KEY']
    if ([string]::IsNullOrWhiteSpace($url) -or [string]::IsNullOrWhiteSpace($anonKey)) {
        throw "MGARH_SUPABASE_URL and MGARH_SUPABASE_ANON_KEY must be set in .env (or the environment). See docs/SUPABASE_SETUP.md."
    }
    $upperUrl = $url.ToUpperInvariant()
    $upperKey = $anonKey.ToUpperInvariant()
    if ($upperUrl.Contains('REPLACE') -or $upperUrl.Contains('YOUR_PROJECT') -or
        $upperUrl.Contains('YOUR-PROJECT') -or $upperUrl -match '[<>]' -or
        $upperKey.Contains('REPLACE') -or $upperKey.Contains('YOUR_') -or
        $upperKey -match '[<>]') {
        throw "Supabase configuration still contains placeholder values. Fill .env with your real project URL and publishable key."
    }
    if ($upperKey.StartsWith('SB_SECRET_') -or $upperKey.StartsWith('SERVICE_ROLE')) {
        throw "Refusing to use a service_role/secret key. Use the public anon/publishable key only."
    }
    $uri = $null
    if (-not [Uri]::TryCreate($url, [UriKind]::Absolute, [ref]$uri) -or
        $uri.Scheme -ne 'https' -or
        -not $uri.Host.EndsWith('.supabase.co', [StringComparison]::OrdinalIgnoreCase)) {
        throw "MGARH_SUPABASE_URL must be an https://*.supabase.co project URL (got: $url)."
    }
    $isPublishable = $anonKey.StartsWith('sb_publishable_') -and $anonKey.Length -gt 15
    $isJwt = ($anonKey -split '\.').Count -eq 3 -and $anonKey.Length -ge 40 -and $anonKey -match '^[A-Za-z0-9_.-]+$'
    if (-not $isPublishable -and -not $isJwt) {
        throw "MGARH_SUPABASE_ANON_KEY does not look like a Supabase anon/publishable key."
    }

    $defines = @()
    foreach ($name in $names) {
        if (-not [string]::IsNullOrWhiteSpace($resolved[$name])) {
            $defines += "--dart-define=$name=$($resolved[$name])"
        }
    }
    return $defines
}
