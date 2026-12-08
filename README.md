# StatsMenu+RemoveAllTrees

<p align="center"><img src="docs/logo.png" alt="StatsMenu+RemoveAllTrees" width="256"></p>

**English** · [Français](README.fr.md) · [Русский](README.ru.md)

Single-player mod for **Original War** (3.0.15.360 or later, OpenGL/SGUI build). It works in the American and Russian campaigns.

Version: **1.0.0**

## Features

- **StatsCheat panel**: lists the living characters and lets you edit their stats.
  - Skills: soldier, engineer, mechanic, scientist (0 to 10)
  - Health (1 to 1000)
  - Stamina and dexterity (1 to 20)
  - The **all max** button sets every stat of the selected character to its maximum.
- **"Sans arbres" button** ("No trees"): removes every tree from the current map. Rocks and other indestructible scenery stay in place. Save the game afterwards to keep the result.
- The window can be moved (drag the **StatsCheat** button) and resized (corner grip). Two small buttons restore the default position and size.

Commands are refused in multiplayer.

> The in-game interface is in French (labels such as *Appliquer*, *Actualiser*, *Sans arbres*).

## Installation

### Steam Workshop

Subscribe to the mod on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3853080267), then pick **StatsMenu+RemoveAllTrees** in the game's mod list.

### Manual

1. Download `StatsMenuRemoveAllTrees-1.0.0.zip` from the [Releases](../../releases) page.
2. Extract it into `Original War\Mods\`. You should get:
   ```
   Original War\Mods\StatsMenuRemoveAllTrees.ini
   Original War\Mods\StatsMenuRemoveAllTrees\
   ```
3. Launch the game with the **StatsMenu+RemoveAllTrees** mod.

## How it works

The interface is written in Lua (SGUI). It sends custom commands to the mission's SAIL script with `OW_CUSTOM_COMMAND`:

| Command | Purpose |
|---|---|
| 47110 | Read the living characters and their stats |
| 47111 | Change one stat |
| 47112 | Remove the trees (`IsEnvironmentDestroyable`, then `RemoveEnvironment`) |

The SAIL script answers the interface with `ToLua`. The environment functions do not exist in the interface Lua, which is why tree removal goes through each mission's script. Every campaign mission therefore has to be recompiled with `sail/OWCheat.src` added.

## Repository layout

```
StatsMenuRemoveAllTrees.ini  mod description (display name: StatsMenu+RemoveAllTrees)
lua/                         in-game menu (SGUI)
sail/OWCheat.src             SAIL code added to every campaign mission
tools/missions.txt           campaign missions covered (__AM, __RU)
tools/prepare-missions.ps1   installs the mod and prepares the sources for compilation
tools/package-workshop.ps1   builds the Workshop package
```

The original mission scripts are not included in this repository. You must provide them to compile.

## Building

1. Prepare the mod in the game folder:
   ```powershell
   .\tools\prepare-missions.ps1 -GameDir "C:\Steam\steamapps\common\Original War" -MissionSource "<mission sources folder>"
   ```
2. Open the editor `ow_editorOGL_SGUI.exe` and select the **StatsMenu+RemoveAllTrees** mod. In the wizard, choose **Mass Compile SAIL → Campaigns**. Expected result: "58 of 58 Compiled".
3. Build the Workshop package:
   ```powershell
   .\tools\package-workshop.ps1 -GameDir "C:\Steam\steamapps\common\Original War" -OutDir .\dist
   ```

## Compatibility

- Original War 3.0.15.360 or later, OpenGL/SGUI build.
- American and Russian campaigns (58 missions). Other missions and skirmishes do not answer the commands: the panel then shows a "no response" message.
- Probably incompatible with other mods that replace the campaign missions' scripts.

## Changelog

See [CHANGELOG.md](CHANGELOG.md).
