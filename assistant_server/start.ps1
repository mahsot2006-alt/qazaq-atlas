$ErrorActionPreference = 'Stop'
$adb = Get-Command adb -ErrorAction SilentlyContinue
if ($adb) {
    $adbPath = $adb.Source
} elseif (Test-Path -LiteralPath 'C:/AndroidSDK/platform-tools/adb.exe') {
    $adbPath = 'C:/AndroidSDK/platform-tools/adb.exe'
} else {
    throw 'Android platform-tools not found. Add adb to PATH.'
}
& $adbPath reverse tcp:8765 tcp:8765
if ($LASTEXITCODE -ne 0) {
    throw 'Connect one Android device via USB debugging or start one Android emulator, then run this file again.'
}
& python -X utf8 (Join-Path $PSScriptRoot 'server.py')
exit $LASTEXITCODE
