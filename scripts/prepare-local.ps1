[CmdletBinding(SupportsShouldProcess)]
param(
  [string]$Source='C:\workspace\EnchantmentsAndEnhancements',
  [string]$Projects=(Join-Path $HOME 'Documents\ChatGPT'),
  [string]$GameRoot='D:\World of Warcraft\_forever_'
)
$ErrorActionPreference='Stop'
$Projects=(Get-Item -LiteralPath $Projects).FullName
$target=Join-Path $Projects 'EnchantmentsAndEnhancements'
$raw=Join-Path $Projects 'RawSignal'
$Source=[IO.Path]::GetFullPath($Source).TrimEnd('\')
$moving=(Test-Path -LiteralPath $Source) -and $Source -ne $target
$repo=if($moving){$Source}else{$target}
if(!(Test-Path "$repo\.git" -PathType Container) -or !(Test-Path "$repo\addon\EnchantmentsAndEnhancements.toc")){throw "Missing addon checkout at $repo"}
if((git -C $repo remote get-url origin) -notmatch 'github\.com[:/]cjord/EnchantmentsAndEnhancements(\.git)?$'){throw 'Unexpected repository'}
$head=git -C $repo rev-parse HEAD
if(!$head){throw 'Missing Git revision'}
if($moving -and (Test-Path $target) -and (Get-ChildItem -LiteralPath $target -Force)){throw "Target is no longer empty: $target"}
$notes=@('Forever-Research.md','Forever-Development-Plan.md')
& "$repo\scripts\deploy-local.ps1" -GameRoot $GameRoot -WhatIf
if(!$PSCmdlet.ShouldProcess($target,'Relocate checkout and original planning notes, verify and install the addon')){return}
if($moving){
  if(!(Test-Path $target)){New-Item -ItemType Directory -Path $target | Out-Null}
  $done=@()
  try {
    foreach($item in @(Get-ChildItem -LiteralPath $Source -Force)){
      $to=Join-Path $target $item.Name
      if($item.PSIsContainer){[IO.Directory]::Move($item.FullName,$to)}
      else{[IO.File]::Move($item.FullName,$to)}
      $done+=$item.Name
    }
    if((git -C $target rev-parse HEAD) -ne $head){throw 'Checkout verification failed'}
  } catch {
    foreach($name in $done){
      Move-Item -LiteralPath (Join-Path $target $name) -Destination $Source -Force
    }
    throw
  }
  # Remove only the now-empty source directory. Never recurse.
  try {[IO.Directory]::Delete($Source,$false)} catch {Write-Warning "Empty source directory retained: $Source"}
}
foreach($name in $notes){
  $from=Join-Path $raw $name
  if(Test-Path -LiteralPath $from -PathType Leaf){
    $archive=Join-Path $target 'local-notes'
    New-Item -ItemType Directory -Force -Path $archive | Out-Null
    [IO.File]::Move($from,(Join-Path $archive $name))
  }
}
& "$target\scripts\test.ps1"
& "$target\scripts\deploy-local.ps1" -GameRoot $GameRoot
Write-Host "Open $target as your project. Restart Forever, enable the addon, then type /ee status and /ee."
