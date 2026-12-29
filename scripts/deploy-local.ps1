[CmdletBinding(SupportsShouldProcess)]
param(
  [string]$GameRoot='D:\World of Warcraft\_forever_',
  [string]$AddonSource
)
$ErrorActionPreference='Stop'
$name='EnchantsAndEnhancements'
if (!$AddonSource) { $AddonSource=Join-Path (Split-Path $PSScriptRoot -Parent) 'addon' }
$source=(Get-Item -LiteralPath $AddonSource).FullName
$root=(Get-Item -LiteralPath $GameRoot).FullName
if ((Split-Path $root -Leaf) -ne '_forever_') {throw 'Expected the _forever_ client folder'}
$base=(Get-Item -LiteralPath (Join-Path $root 'Interface\AddOns')).FullName
$dest=Join-Path $base $name
$toc="$name.toc"
$files=@($toc)+@(Get-Content -LiteralPath (Join-Path $source $toc) | ForEach-Object {$_.Trim()} | Where-Object {$_ -and !$_.StartsWith('#')})
if (Test-Path -LiteralPath (Join-Path $source 'Editor.html') -PathType Leaf) { $files+='Editor.html' }
if ($files.Count -lt 2) {throw 'Empty manifest'}
foreach ($file in $files) {
  if (($file -ne 'Editor.html' -and $file -notmatch '^[\w-]+\.(lua|toc|xml)$') -or !(Test-Path -LiteralPath (Join-Path $source $file) -PathType Leaf)) {throw "Invalid manifest entry $file"}
}
$old=Test-Path -LiteralPath $dest
if ($old -and (((Get-Item -LiteralPath $dest).Attributes -band [IO.FileAttributes]::ReparsePoint) -or !(Test-Path -LiteralPath (Join-Path $dest $toc) -PathType Leaf))) {throw 'Unrecognized existing destination. Leaving it untouched.'}
if (!$PSCmdlet.ShouldProcess($dest,"Install $($files.Count) runtime files and retain previous installation")) {return}
$id=[guid]::NewGuid().ToString('N')
$stage=Join-Path $root "EE-stage-$id"
$backup=Join-Path $root "EE-backup-$id"
New-Item -ItemType Directory -Path $stage | Out-Null
foreach ($file in $files) {
  $from=Join-Path $source $file
  $to=Join-Path $stage $file
  Copy-Item -LiteralPath $from -Destination $to
  if ((Get-FileHash -LiteralPath $from).Hash -ne (Get-FileHash -LiteralPath $to).Hash) {throw "Copy failed: $file"}
}
if ($old) {
  Move-Item -LiteralPath $dest -Destination $backup
  Write-Host "Previous installation retained at $backup"
}
try {
  [IO.Directory]::Move($stage,$dest)
} catch {
  if ($old -and !(Test-Path -LiteralPath $dest)) {Move-Item -LiteralPath $backup -Destination $dest}
  throw
}
Write-Host "Installed $dest. Restart for first installation or manifest changes. Otherwise use /reload."
