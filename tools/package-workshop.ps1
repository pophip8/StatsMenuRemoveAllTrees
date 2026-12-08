<#
.SYNOPSIS
    Builds the Steam Workshop package from a compiled mod.

.DESCRIPTION
    Copies only what the game needs (Lua menu, .ini, and each mission's
    compiled code.bin / crc.bin) into an output folder, leaving out sources
    and backups.

.EXAMPLE
    .\package-workshop.ps1 -GameDir "C:\Steam\steamapps\common\Original War" -OutDir ..\dist
#>
param(
    [Parameter(Mandatory)] [string] $GameDir,
    [Parameter(Mandatory)] [string] $OutDir,
    [string] $ModName = 'StatsMenuRemoveAllTrees'
)

$ErrorActionPreference = 'Stop'
$modDir = Join-Path $GameDir "Mods\$ModName"
$target = Join-Path $OutDir $ModName

New-Item -ItemType Directory -Force (Join-Path $target 'lua') | Out-Null
Copy-Item (Join-Path $modDir 'lua\*.lua') (Join-Path $target 'lua') -Force
Copy-Item (Join-Path $GameDir "Mods\$ModName.ini") $OutDir -Force

foreach ($mission in Get-Content (Join-Path $PSScriptRoot 'missions.txt') | Where-Object { $_.Trim() }) {
    $from = Join-Path $modDir "Missions\$mission"
    $to = Join-Path $target "Missions\$mission"
    New-Item -ItemType Directory -Force $to | Out-Null
    Copy-Item (Join-Path $from 'code.bin'), (Join-Path $from 'crc.bin') $to -Force
}

Write-Host "Workshop package ready in $OutDir"
