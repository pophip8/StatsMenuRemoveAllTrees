# StatsMenu+RemoveAllTrees

<p align="center"><img src="docs/logo.png" alt="StatsMenu+RemoveAllTrees" width="256"></p>

[English](README.md) · **Français** · [Русский](README.ru.md)

Mod solo pour **Original War** (version 3.0.15.360 ou plus, rendu OpenGL/SGUI). Il fonctionne dans les campagnes américaine et russe.

Version : **1.0.0**

## Fonctions

- **Panneau StatsCheat** : liste les personnages vivants et modifie leurs statistiques.
  - Compétences : soldat, ingénieur, mécanicien, scientifique (0 à 10)
  - Santé (1 à 1000)
  - Endurance et dextérité (1 à 20)
  - Le bouton **all max** met toutes les statistiques du personnage choisi au maximum.
- **Bouton « Sans arbres »** : supprime tous les arbres de la carte en cours. Les rochers et les autres décors indestructibles restent en place. Sauvegardez ensuite pour garder le résultat.
- La fenêtre se déplace (glisser le bouton **StatsCheat**) et se redimensionne (poignée en bas à droite). Deux petits boutons rétablissent la position et la taille d'origine.

Les commandes sont refusées en multijoueur.

## Installation

### Workshop Steam

S'abonner au mod sur le [Workshop Steam](https://steamcommunity.com/sharedfiles/filedetails/?id=3853080267), puis choisir **StatsMenu+RemoveAllTrees** dans la liste des mods du jeu.

### Manuelle

1. Télécharger `StatsMenuRemoveAllTrees-1.0.0.zip` depuis la page [Releases](../../releases).
2. L'extraire dans `Original War\Mods\`. On doit obtenir :
   ```
   Original War\Mods\StatsMenuRemoveAllTrees.ini
   Original War\Mods\StatsMenuRemoveAllTrees\
   ```
3. Lancer le jeu avec le mod **StatsMenu+RemoveAllTrees**.

## Fonctionnement

L'interface est écrite en Lua (SGUI). Elle envoie des commandes personnalisées au script SAIL de la mission avec `OW_CUSTOM_COMMAND` :

| Commande | Rôle |
|---|---|
| 47110 | Lire les personnages vivants et leurs statistiques |
| 47111 | Modifier une statistique |
| 47112 | Supprimer les arbres (`IsEnvironmentDestroyable` puis `RemoveEnvironment`) |

Le script SAIL répond à l'interface avec `ToLua`. Les fonctions d'environnement n'existent pas dans le Lua de l'interface. C'est pour ça que la suppression des arbres passe par le script de chaque mission, et que chaque mission de campagne est recompilée avec `sail/OWCheat.src`.

## Arborescence

```
StatsMenuRemoveAllTrees.ini  description du mod (nom affiché : StatsMenu+RemoveAllTrees)
lua/                         menu en jeu (SGUI)
sail/OWCheat.src             code SAIL ajouté à chaque mission de campagne
tools/missions.txt           missions de campagne concernées (__AM, __RU)
tools/prepare-missions.ps1   installe le mod et prépare les sources à compiler
tools/package-workshop.ps1   construit le paquet Workshop
```

Les scripts originaux des missions ne sont pas inclus dans ce dépôt. Il faut les fournir pour compiler.

## Compiler

1. Préparer le mod dans le dossier du jeu :
   ```powershell
   .\tools\prepare-missions.ps1 -GameDir "C:\Steam\steamapps\common\Original War" -MissionSource "<dossier des sources de missions>"
   ```
2. Ouvrir l'éditeur `ow_editorOGL_SGUI.exe` et choisir le mod **StatsMenu+RemoveAllTrees**. Dans l'assistant, choisir **Mass Compile SAIL → Campaigns**. Le résultat attendu est « 58 of 58 Compiled ».
3. Construire le paquet Workshop :
   ```powershell
   .\tools\package-workshop.ps1 -GameDir "C:\Steam\steamapps\common\Original War" -OutDir .\dist
   ```

## Compatibilité

- Original War 3.0.15.360 ou plus, rendu OpenGL/SGUI.
- Campagnes américaine et russe (58 missions). Les autres missions et les escarmouches ne répondent pas aux commandes : le panneau affiche alors un message « Pas de réponse ».
- Probablement incompatible avec les autres mods qui remplacent les scripts des missions de campagne.

## Historique

Voir [CHANGELOG.md](CHANGELOG.md).
