$ErrorActionPreference='Stop'
$project=Split-Path $PSScriptRoot -Parent
$root=Join-Path ([IO.Path]::GetTempPath()) ("ee-"+[guid]::NewGuid()+"\_forever_")
$base=Join-Path $root 'Interface\AddOns'
New-Item -ItemType Directory -Path $base -Force | Out-Null
$dest=Join-Path $base 'EnchantsAndEnhancements'
$deploy=Join-Path $PSScriptRoot 'deploy-local.ps1'
& $deploy -GameRoot $root -WhatIf
if(Test-Path $dest){throw 'Dry run wrote files'}
& $deploy -GameRoot $root
if (!(Test-Path (Join-Path $dest 'Editor.html'))) {throw 'Missing editor'}
Set-Content (Join-Path $dest 'old.txt') 'old'
& $deploy -GameRoot $root
if((Test-Path "$dest\old.txt") -or !(Test-Path "$root\EE-backup-*\old.txt") -or !(Test-Path "$dest\Core.lua")){throw 'Replacement or backup failed'}
Rename-Item "$dest\EnchantsAndEnhancements.toc" 'unknown.txt'
$blocked=$false
try { & $deploy -GameRoot $root } catch { $blocked=$_.Exception.Message -like 'Unrecognized existing*' }
if(!$blocked){throw 'Unknown destination protection failed'}
$rows=@(Get-Content -Encoding UTF8 "$dest\Tiers.lua" | Where-Object {$_ -match '^  \{'} | ForEach-Object {,(ConvertFrom-Json ('['+$_.Trim().TrimEnd(',').Trim('{}')+']'))})
$doc=Get-Content -Encoding UTF8 "$project\docs\Tiers.md"
$seen=@{}
foreach($r in $rows){
  $key=$r[0,1,2,4] -join '|'
  $line='|'+($r[0,1,2,3,4,5,7] -join '|')+'|'
  if($seen[$key] -or $r[6] -ne 'Unverified' -or $doc -notcontains $line){throw "Invalid row $key"}
  $seen[$key]=$true
}
if($rows.Count -lt 1){throw 'No tiers'}
Write-Host "Passed deployment checks and $($rows.Count) catalog comparisons."
$utility=@($rows | Where-Object {$_[3] -eq 'Utility'})
if(!$utility.Count -or @($utility | Where-Object {$_[0] -ne 'All'}).Count){throw 'Shared utility missing'}
foreach($rank in 'Greater'){
  $pair=@($rows | Where-Object {$_[0] -eq 'Cat' -and $_[2] -eq 'Gloves' -and $_[4] -in "$rank Strength","$rank Agility"})
  if($pair.Count -ne 2 -or $pair[0][3] -ne $pair[1][3]){throw "Cat tier mismatch for $rank"}
}

if($rows | Where-Object {($_[2] -eq 'Gloves' -and $_[4] -in 'Superior Agility','Healing Power') -or ($_[2] -eq 'Back' -and $_[4] -in 'Dodge','Subtlety')}){throw 'Unsupported raid formula'}
