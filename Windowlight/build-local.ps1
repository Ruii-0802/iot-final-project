# Run in Windows PowerShell or pwsh. No signing files or machine-local IDE settings are needed.
param([string]$DevEcoRoot = 'D:\DevEco Studio', [switch]$TestBundle, [switch]$Release)
$ErrorActionPreference = 'Stop'
$node = Join-Path $DevEcoRoot 'tools\node\node.exe'
$hvigor = Join-Path $DevEcoRoot 'tools\hvigor\bin\hvigorw.js'
if (!(Test-Path -LiteralPath $node) -or !(Test-Path -LiteralPath $hvigor)) {
  throw "Specify your DevEco Studio path with -DevEcoRoot"
}
$sdkBefore = $env:DEVECO_SDK_HOME
$javaBefore = $env:JAVA_HOME
$nodeBefore = $env:NODE_HOME
$pathBefore = $env:PATH
$tempBase = [System.IO.Path]::GetTempPath().TrimEnd('\')
if ($tempBase -match '[^a-zA-Z0-9_:.\\-]') { $tempBase = Join-Path $env:SystemRoot 'Temp' }
$work = Join-Path $tempBase ('Windowlight_Hvigor_' + [Guid]::NewGuid().ToString('N'))
$stage = New-Item -ItemType Directory -Path $work
try {
  $env:DEVECO_SDK_HOME = Join-Path $DevEcoRoot 'sdk'
  $env:JAVA_HOME = Join-Path $DevEcoRoot 'jbr'
  $env:NODE_HOME = Join-Path $DevEcoRoot 'tools\node'
  $env:Path = "$env:NODE_HOME;$env:JAVA_HOME\bin;$DevEcoRoot\tools\ohpm\bin;$pathBefore"
  # Hvigor cannot compile projects whose parents include CJK characters or spaces.
  # Stage a clean, unsigned build. Never include user settings or signing material.
  foreach ($part in 'AppScope', 'hvigor', 'entry\src', 'build-profile.json5', 'hvigorfile.ts', 'oh-package.json5', 'entry\build-profile.json5', 'entry\hvigorfile.ts', 'entry\oh-package.json5') {
    $dest = Join-Path $work $part
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $part) -Destination $dest -Recurse -Force
  }
  if ($TestBundle) {
    $appFile = Join-Path $work 'AppScope/app.json5'
    [IO.File]::WriteAllText($appFile, [IO.File]::ReadAllText($appFile).Replace('com.qiaotou.lantern','com.qiaotou.lanterncheck'), [Text.UTF8Encoding]::new($false))
  }
  $profile = Join-Path $work 'build-profile.json5'
  $config = Get-Content -Raw -LiteralPath $profile -Encoding UTF8 | ConvertFrom-Json
  $config.app.signingConfigs = @()
  foreach ($product in $config.app.products) { $product.PSObject.Properties.Remove('signingConfig') }
  [IO.File]::WriteAllText($profile, ($config | ConvertTo-Json -Depth 30), [Text.UTF8Encoding]::new($false))
  Push-Location -LiteralPath $work
  try {
    $flavour = if ($Release) { 'release' } else { 'debug' }
    & $node $hvigor --mode module -p module=entry@default -p product=default -p "buildMode=$flavour" assembleHap --no-daemon
    if ($LASTEXITCODE -ne 0) { throw "Hvigor returned $LASTEXITCODE" }
    $hap = Get-Item -LiteralPath "$work\entry\build\default\outputs\default\entry-default-unsigned.hap"
    $output = New-Item -ItemType Directory -Force -Path (Join-Path $PSScriptRoot 'entry\build\default\outputs\default')
    if ($Release) {
      $output = New-Item -ItemType Directory -Force -Path (Join-Path $PSScriptRoot 'entry/build/release')
    }
    if ($TestBundle) {
      $output = New-Item -ItemType Directory -Force -Path (Join-Path $PSScriptRoot 'entry/build/windowcheck')
    }
    Copy-Item -LiteralPath $hap.FullName -Destination $output.FullName -Force
    Write-Output "Unsigned HAP: $($output.FullName)\$($hap.Name)"
  } finally {
    Pop-Location
  }
} finally {
  $env:DEVECO_SDK_HOME = $sdkBefore
  $env:JAVA_HOME = $javaBefore
  $env:NODE_HOME = $nodeBefore
  $env:Path = $pathBefore
  $resolved = (Resolve-Path -LiteralPath $stage.FullName).Path
  if ($resolved -eq $work -and (Split-Path -Parent $resolved) -eq $tempBase -and (Split-Path -Leaf $resolved) -match '^Windowlight_Hvigor_[a-f0-9]{32}$') {
    Remove-Item -LiteralPath $resolved -Recurse -Force
  }
}
