$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
if (Test-Path -LiteralPath 'C:/Program Files1/jbr/bin/java.exe') {
    $env:JAVA_HOME = 'C:/Program Files1/jbr'
    $env:Path = "$env:JAVA_HOME/bin;" + $env:Path
}
$adb = if (Test-Path 'C:/AndroidSDK/platform-tools/adb.exe') {'C:/AndroidSDK/platform-tools/adb.exe'} else {'adb'}
& $adb reverse tcp:9099 tcp:9099
if ($LASTEXITCODE -ne 0) { throw 'Connect one Android device and allow USB debugging.' }
& $adb reverse tcp:8080 tcp:18780
if ($LASTEXITCODE -ne 0) { throw 'Firestore port forwarding failed.' }
$state = Join-Path $env:LOCALAPPDATA 'QazaqAtlas/firebase-demo'
$arguments = @('emulators:start','--project','demo-qazaq-atlas','--only','auth,firestore','--export-on-exit',$state)
if (Test-Path -LiteralPath (Join-Path $state 'firebase-export-metadata.json')) { $arguments += @('--import',$state) }
& firebase.cmd @arguments
exit $LASTEXITCODE
