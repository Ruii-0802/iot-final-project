# Launch the local API 17 virtual phone. Pass -Update to replace the installed build, keeping saves.
param([string]$DevEcoRoot='D:\DevEco Studio',[string]$HarmonyRoot='D:\HarmonyOS',
      [string]$Target='127.0.0.1:5555',[switch]$Update,[switch]$Release,[switch]$Visible)
$ErrorActionPreference='Stop'
$hdc=Join-Path $DevEcoRoot 'sdk\default\openharmony\toolchains\hdc.exe'
$exe=Join-Path $DevEcoRoot 'tools\emulator\Emulator.exe'
$hap=Join-Path $PSScriptRoot 'entry\build\default\outputs\default\entry-default-unsigned.hap'
if ($Release) { $hap=Join-Path $PSScriptRoot 'entry\build\release\entry-default-unsigned.hap' }
$bundle='com.qiaotou.lantern'
function Invoke-BridgeDevice { & $hdc -t $Target @args }
function Test-BridgeConnected { return (@(& $hdc list targets) -contains $Target) }
if (!(Test-BridgeConnected) -and !(Get-Process -Name Emulator -ErrorAction SilentlyContinue)) {
  $argsPhone='-hvd Huawei_Phone -path "' + (Join-Path $HarmonyRoot 'Emulator') + '" -imageRoot "' + (Join-Path $HarmonyRoot 'sdk') + '"'
  if ($Visible) {
    Start-Process -FilePath $exe -WorkingDirectory (Split-Path $exe) -ArgumentList $argsPhone -WindowStyle Normal
  } else {
    Start-Process -FilePath $exe -WorkingDirectory (Split-Path $exe) -ArgumentList $argsPhone -WindowStyle Hidden
  }
}
$deadline=(Get-Date).AddSeconds(140)
do {
  if (Test-BridgeConnected) {
    $model=(Invoke-BridgeDevice shell param get const.product.model | Out-String).Trim()
    if ($model -eq 'emulator') {
      $apps=Invoke-BridgeDevice shell bm dump -a | Out-String
      if ($apps -match 'com\.') { break }
    }
  }
  if ((Get-Date) -gt $deadline) {throw "Local emulator unavailable on $Target"}
  Start-Sleep -Seconds 2
} while ($true)
if ($Update -or !$apps.Contains($bundle)) {
  if (!(Test-Path -LiteralPath $hap)) { & (Join-Path $PSScriptRoot 'build-local.ps1') -DevEcoRoot $DevEcoRoot -Release:$Release }
  $result=Invoke-BridgeDevice install -r $hap | Out-String
  if ($result -notmatch 'install bundle successfully') {throw $result}
  # After installing an update, the emulator can still be removing the old window.
  Start-Sleep -Milliseconds 1800
}
$started=Invoke-BridgeDevice shell aa start -a EntryAbility -b $bundle | Out-String
if ($started -notmatch 'start ability successfully') {throw $started}
Start-Sleep -Milliseconds 1100
$foreground=$false
foreach ($iteration in 1..8) {
  $missions=(Invoke-BridgeDevice shell aa dump -a | Out-String).Split([string[]]@('ExtensionRecords:'),[System.StringSplitOptions]::None)[0]
  foreach ($mission in ($missions -split 'Mission ID #')) {
    if ($mission.Contains("bundle name [$bundle]") -and $mission -match 'state #FOREGROUND\s+start') { $foreground=$true; break }
  }
  if ($foreground) { break }
  if ($iteration -eq 4) {
    $started=Invoke-BridgeDevice shell aa start -a EntryAbility -b $bundle | Out-String
    if ($started -notmatch 'start ability successfully') {throw $started}
  }
  Start-Sleep -Milliseconds 400
}
if (!$foreground) {throw "Unable to verify $bundle in foreground"}
Write-Output "Started $bundle on $Target"
