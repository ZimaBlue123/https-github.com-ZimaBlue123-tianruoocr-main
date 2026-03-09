#Requires -Version 5.0

# NOTE:
# Windows PowerShell 5.1 may parse UTF-8 files without BOM using the system ANSI codepage,
# which can break scripts that contain non-ASCII text. To avoid that, this script is kept
# ASCII-only and delegates all work to build.bat.

$ErrorActionPreference = "Stop"

Write-Host "Running build.bat..." -ForegroundColor Cyan
& cmd /c ".\build.bat"
$exitCode = $LASTEXITCODE
if ($exitCode -ne 0) { exit $exitCode }
