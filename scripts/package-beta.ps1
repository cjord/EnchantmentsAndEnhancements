
[CmdletBinding()]
param([string]$OutputDirectory,[string]$PreviousAddonSource)

$ErrorActionPreference='Stop'
$project=Split-Path $PSScriptRoot -Parent
if (!$OutputDirectory) { $OutputDirectory=Join-Path $project 'dist' }
$name='EnchantmentsAndEnhancements'
$toc=Join-Path (Join-Path $project 'addon') "$name.toc"
$version=(Select-String -LiteralPath $toc -Pattern '^## Version:\s+([A-Za-z0-9.-]+)$').Matches.Groups[1].Value
if (!$version) {throw 'Missing or invalid addon version'}

# Reuse the installer so the ZIP and direct install use the same allowlist.
$staging=Join-Path ([IO.Path]::GetTempPath()) ('ee-package-'+[guid]::NewGuid())
$client=Join-Path $staging '_forever_'
$addonBase=Join-Path $client 'Interface\AddOns'
$payload=Join-Path $addonBase $name
New-Item -ItemType Directory -Path $addonBase -Force | Out-Null
& (Join-Path $PSScriptRoot 'deploy-local.ps1') -GameRoot $client | Out-Null
$filename="$name-$version.zip"
$stagedZip=Join-Path $staging $filename
Add-Type -AssemblyName System.IO.Compression.FileSystem
[IO.Compression.ZipFile]::CreateFromDirectory($payload,$stagedZip,[IO.Compression.CompressionLevel]::Optimal,$true)

# Check the exact ZIP in a separate temporary client. Source and extracted bytes must match.
$expanded=Join-Path $staging 'expanded'
[IO.Compression.ZipFile]::ExtractToDirectory($stagedZip,$expanded)
$extracted=Join-Path $expanded $name
$actual=@(Get-ChildItem -LiteralPath $extracted -File | Sort-Object Name)
$expected=@(Get-ChildItem -LiteralPath $payload -File | Sort-Object Name)
if ((Compare-Object $actual.Name $expected.Name) -or (Get-ChildItem -LiteralPath $extracted -Directory)) {
  throw 'ZIP layout does not match the runtime manifest'
}
if (@(Get-ChildItem -LiteralPath $expanded).Count -ne 1) {throw 'ZIP must contain one addon folder'}
foreach ($file in $expected) {
  $archived=Join-Path $extracted $file.Name
  if ((Get-FileHash -LiteralPath $archived).Hash -ne (Get-FileHash -LiteralPath $file.FullName).Hash) {
    throw "Archive file differs: $($file.Name)"
  }
}

$verification=Join-Path (Join-Path $staging 'verification') '_forever_'
$verifyBase=Join-Path $verification 'Interface\AddOns'
$verifyAddon=Join-Path $verifyBase $name
New-Item -ItemType Directory -Path $verifyBase -Force | Out-Null
# Keep a per-character settings fixture outside AddOns as the client would.
$savedPath=Join-Path $verification 'WTF\Account\Fixture\Realm\Character\SavedVariables'
New-Item -ItemType Directory -Path $savedPath -Force | Out-Null
$saved=Join-Path $savedPath "$name.lua"
Set-Content -LiteralPath $saved -Value 'EEPreferences = { spec = "Cat", minimapAngle = 2.5 }'
$savedHash=(Get-FileHash -LiteralPath $saved).Hash
$deploy=Join-Path $PSScriptRoot 'deploy-local.ps1'
& $deploy -GameRoot $verification -AddonSource $extracted | Out-Null
if ($PreviousAddonSource) {
  if (Test-Path -LiteralPath (Join-Path $PreviousAddonSource 'EnchantsAndEnhancements.toc')) {
    Move-Item -LiteralPath $verifyAddon -Destination (Join-Path $verification 'clean-test')
    $verifyAddon=Join-Path $verifyBase 'EnchantsAndEnhancements'
  }
  & $deploy -GameRoot $verification -AddonSource $PreviousAddonSource | Out-Null
}
Set-Content -LiteralPath (Join-Path $verifyAddon 'old-runtime.lua') -Value 'previous build'
& $deploy -GameRoot $verification -AddonSource $extracted | Out-Null
$verifyAddon=Join-Path $verifyBase $name
$backup=@(Get-ChildItem -LiteralPath $verification -Directory -Filter 'EE-backup-*' |
  Where-Object {Test-Path -LiteralPath (Join-Path $_.FullName "old-runtime.lua") -ErrorAction SilentlyContinue})
if ($backup.Count -ne 1 -or !(Test-Path -LiteralPath (Join-Path $backup[0].FullName 'old-runtime.lua')) -or
  (Test-Path -LiteralPath (Join-Path $verifyAddon 'old-runtime.lua')) -or
  (Get-FileHash -LiteralPath $saved).Hash -ne $savedHash) {
  throw 'ZIP upgrade did not preserve backup or saved preferences'
}
foreach ($file in $expected) {
  if ((Get-FileHash -LiteralPath (Join-Path $verifyAddon $file.Name)).Hash -ne (Get-FileHash -LiteralPath $file.FullName).Hash) {
    throw "Installed ZIP file differs: $($file.Name)"
  }
}

New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
$output=Join-Path (Get-Item -LiteralPath $OutputDirectory).FullName $filename
Copy-Item -LiteralPath $stagedZip -Destination $output -Force
Write-Host "Passed clean install and upgrade from the exact ZIP ($($expected.Count) runtime files)."
Get-FileHash -LiteralPath $output
