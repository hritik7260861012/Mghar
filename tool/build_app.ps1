# Builds MGARH with the Supabase configuration from .env (or process env vars),
# so the compiled build never silently loses `--dart-define` configuration.
#
# Examples:
#   .\tool\build_app.ps1 -Target web -Mode release
#   .\tool\build_app.ps1 -Target apk -Mode debug
#   .\tool\build_app.ps1 -Target apk -Mode release
param(
    [ValidateSet('web', 'apk')]
    [string]$Target = 'apk',
    [ValidateSet('debug', 'profile', 'release')]
    [string]$Mode = 'debug',
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$ExtraArgs
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'supabase_defines.ps1')

$defines = Get-MgarhSupabaseDefines
$flutterArgs = @('build', $Target, "--$Mode")
$flutterArgs += $defines
if ($ExtraArgs) { $flutterArgs += $ExtraArgs }

$displayArgs = $flutterArgs | ForEach-Object {
    if ($_ -like '--dart-define=MGARH_SUPABASE_ANON_KEY=*') {
        '--dart-define=MGARH_SUPABASE_ANON_KEY=[redacted]'
    } else { $_ }
}
Write-Host "Building: flutter $($displayArgs -join ' ')"
& flutter @flutterArgs
exit $LASTEXITCODE
