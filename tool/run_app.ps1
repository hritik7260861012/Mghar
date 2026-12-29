# Runs MGARH with the Supabase configuration from .env (or process env vars),
# so credentials are never lost when launching from the command line.
#
# Examples:
#   .\tool\run_app.ps1                     # chrome, debug
#   .\tool\run_app.ps1 -Device android
#   .\tool\run_app.ps1 -Device chrome -Release
param(
    [string]$Device = 'chrome',
    [switch]$Release,
    [switch]$Profile,
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$ExtraArgs
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'supabase_defines.ps1')

$defines = Get-MgarhSupabaseDefines
$flutterArgs = @('run', '-d', $Device)
if ($Release) {
    $flutterArgs += '--release'
} elseif ($Profile) {
    $flutterArgs += '--profile'
}
$flutterArgs += $defines
if ($ExtraArgs) { $flutterArgs += $ExtraArgs }

$displayArgs = $flutterArgs | ForEach-Object {
    if ($_ -like '--dart-define=MGARH_SUPABASE_ANON_KEY=*') {
        '--dart-define=MGARH_SUPABASE_ANON_KEY=[redacted]'
    } else { $_ }
}
Write-Host "Running: flutter $($displayArgs -join ' ')"
& flutter @flutterArgs
exit $LASTEXITCODE
