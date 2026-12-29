# Safe, read-only connectivity check for the configured Supabase project.
# Reads .env / environment variables; never prints the anon key.
# Usage: .\tool\verify_supabase.ps1
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'supabase_defines.ps1')

$defines = Get-MgarhSupabaseDefines
$values = @{}
foreach ($define in $defines) {
    $pair = $define.Substring('--dart-define='.Length)
    $idx = $pair.IndexOf('=')
    if ($idx -gt 0) {
        $values[$pair.Substring(0, $idx)] = $pair.Substring($idx + 1)
    }
}
$baseUrl = $values['MGARH_SUPABASE_URL'].TrimEnd('/')
$anonKey = $values['MGARH_SUPABASE_ANON_KEY']
$headers = @{
    apikey        = $anonKey
    Authorization = "Bearer $anonKey"
}

function Test-Endpoint {
    param([string]$Name, [string]$Url, [hashtable]$Headers)
    try {
        $response = Invoke-WebRequest -Uri $Url -Headers $Headers -Method GET -UseBasicParsing -TimeoutSec 20
        Write-Host ("[OK]   {0} (HTTP {1})" -f $Name, $response.StatusCode)
        return $response
    } catch {
        $status = $null
        if ($_.Exception.Response) {
            $status = [int]$_.Exception.Response.StatusCode
        }
        if ($status) {
            Write-Host ("[FAIL] {0} (HTTP {1})" -f $Name, $status)
        } else {
            Write-Host ("[FAIL] {0} ({1})" -f $Name, $_.Exception.Message)
        }
        return $null
    }
}

Write-Host "Project host: $([Uri]::new($baseUrl).Host)"
Test-Endpoint -Name 'Auth health' -Url "$baseUrl/auth/v1/health" -Headers $headers | Out-Null
Test-Endpoint -Name 'REST properties table (anon read)' -Url "$baseUrl/rest/v1/properties?select=id&limit=1" -Headers $headers | Out-Null
Write-Host "For schema, RLS, RPC, Storage and Realtime checks run supabase/verify_setup.sql in the SQL editor."
