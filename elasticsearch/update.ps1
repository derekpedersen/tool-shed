$ErrorActionPreference = 'Stop'
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$repoRoot = (Resolve-Path (Join-Path $scriptDir '..')).Path
$updater = Join-Path $repoRoot 'update.ps1'
if (-not (Test-Path $updater)) { throw "Missing updater script: $updater" }
& $updater 'elasticsearch' @args
exit $LASTEXITCODE
