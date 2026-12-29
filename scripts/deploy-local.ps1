[CmdletBinding(SupportsShouldProcess)]
param(
  [string]$GameRoot='D:\World of Warcraft\_forever_',
  [string]$AddonSource
)
$ErrorActionPreference='Stop'
$name='EnchantmentsAndEnhancements'
if (!$AddonSource) { $AddonSource=Join-Path (Split-Path $PSScriptRoot -Parent) 'addon' }
$source=(Get-Item -LiteralPath $AddonSource).FullName
$root=(Get-Item -LiteralPath $GameRoot).FullName
if ((Split-Path $root -Leaf) -ne '_forever_') {throw 'Expected the _forever_ client folder'}
$base=(Get-Item -LiteralPath (Join-Path $root 'Interface\AddOns')).FullName
$legacy='EnchantsAndEnhancements'
# Accept a previous package when exercising the installer upgrade path.
if (!(Test-Path -LiteralPath (Join-Path $source "$name.toc")) -and (Test-Path -LiteralPath (Join-Path $source "$legacy.toc"))) { $name=$legacy }
$dest=Join-Path $base $name
$previous=$dest
$legacyPath=Join-Path $base $legacy
if ($name -ne $legacy -and (Test-Path -LiteralPath $legacyPath)) {
  if (Test-Path -LiteralPath $dest) {throw 'Both addon folders exist. Move the older EnchantsAndEnhancements folder outside AddOns before retrying.'}
  $previous=$legacyPath
}
$toc="$name.toc"
$files=@($toc)+@(Get-Content -LiteralPath (Join-Path $source $toc) | ForEach-Object {$_.Trim()} | Where-Object {$_ -and !$_.StartsWith('#')})
if (Test-Path -LiteralPath (Join-Path $source 'Editor.html') -PathType Leaf) { $files+='Editor.html' }
if ($files.Count -lt 2) {throw 'Empty manifest'}
foreach ($file in $files) {
  if (($file -ne 'Editor.html' -and $file -notmatch '^[\w-]+\.(lua|toc|xml)$') -or !(Test-Path -LiteralPath (Join-Path $source $file) -PathType Leaf)) {throw "Invalid manifest entry $file"}
}
$old=Test-Path -LiteralPath $previous
$oldToc=(Split-Path $previous -Leaf)+'.toc'
if ($old -and (((Get-Item -LiteralPath $previous).Attributes -band [IO.FileAttributes]::ReparsePoint) -or !(Test-Path -LiteralPath (Join-Path $previous $oldToc) -PathType Leaf))) {throw 'Unrecognized existing destination. Leaving it untouched.'}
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
  if ($previous -ne $dest) {
    $accounts=Join-Path $root 'WTF\Account'
    if (Test-Path -LiteralPath $accounts) {
      if (Get-Process -Name Wow,WowClassic,WowForever -ErrorAction SilentlyContinue) {throw 'Close WoW before migrating settings.'}
      foreach ($pattern in @('*\SavedVariables','*\*\*\SavedVariables')) {
        foreach ($folder in Get-Item -Path (Join-Path $accounts $pattern)) {
          $before=Join-Path $folder.FullName "$legacy.lua"
          $after=Join-Path $folder.FullName "$name.lua"
          if ((Test-Path -LiteralPath $before -PathType Leaf) -and !(Test-Path -LiteralPath $after)) {
            [IO.File]::Copy($before,$after,$false)
          }
        }
      }
    }
  }
  Move-Item -LiteralPath $previous -Destination $backup
  Write-Host "Previous installation retained at $backup"
}
try {
  [IO.Directory]::Move($stage,$dest)
} catch {
  if ($old -and !(Test-Path -LiteralPath $dest)) {Move-Item -LiteralPath $backup -Destination $previous}
  throw
}
Write-Host "Installed $dest. Restart for first installation or manifest changes. Otherwise use /reload."
