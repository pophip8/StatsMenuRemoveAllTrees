<#
.SYNOPSIS
    Installs StatsMenu+RemoveAllTrees into the game's Mods folder, ready to be compiled.

.DESCRIPTION
    For every campaign mission listed in missions.txt, copies the original
    mission sources into Mods\<ModName>\Missions, adds sail\OWCheat.src and
    registers it in sources.txt. Also installs the Lua menu and the .ini.
    Then compile in the map editor: Files > Mass Compile SAIL > Campaigns,
    with the <ModName> mod selected.

.PARAMETER GameDir
    Original War install folder.

.PARAMETER MissionSource
    Folder that holds the original campaign mission sources (__AM and __RU
    subfolders, each mission with its .src files, map files and sources.txt).

.EXAMPLE
    .\prepare-missions.ps1 -GameDir "C:\Steam\steamapps\common\Original War" -MissionSource "D:\ow-sources\Missions"
#>
param(
    [Parameter(Mandatory)] [string] $GameDir,
    [Parameter(Mandatory)] [string] $MissionSource,
    [string] $ModName = 'StatsMenuRemoveAllTrees'
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
$modDir = Join-Path $GameDir "Mods\$ModName"
$cheatSrc = Join-Path $repo 'sail\OWCheat.src'
$missions = Get-Content (Join-Path $PSScriptRoot 'missions.txt') | Where-Object { $_.Trim() }

# Lua menu and mod description
New-Item -ItemType Directory -Force (Join-Path $modDir 'lua') | Out-Null
Copy-Item (Join-Path $repo 'lua\*.lua') (Join-Path $modDir 'lua') -Force
Copy-Item (Join-Path $repo 'StatsMenuRemoveAllTrees.ini') (Join-Path $GameDir "Mods\$ModName.ini") -Force

foreach ($mission in $missions) {
    $from = Join-Path $MissionSource $mission
    $to = Join-Path $modDir "Missions\$mission"
    if (-not (Test-Path $from)) { Write-Warning "Missing sources: $from"; continue }

    New-Item -ItemType Directory -Force $to | Out-Null
    Get-ChildItem $from -File | Where-Object { $_.Name -notin 'code.bin', 'crc.bin' } |
        Copy-Item -Destination $to -Force
    Copy-Item $cheatSrc (Join-Path $to 'OWCheat.src') -Force

    $sources = Join-Path $to 'sources.txt'
    $lines = Get-Content $sources
    if (-not ($lines -match '^\s*ENABLED\s+OWCheat\s*$')) {
        $end = [array]::IndexOf($lines, ($lines -match '^END_OF_SOURCE_CODES')[0])
        $lines = $lines[0..($end - 1)] + '  ENABLED OWCheat' + $lines[$end..($lines.Count - 1)]
        Set-Content $sources $lines
    }
    Write-Host "Prepared $mission"
}

Write-Host "Done. Now compile: map editor > Files > Mass Compile SAIL > Campaigns (mod '$ModName')."
