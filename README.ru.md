# StatsMenu+RemoveAllTrees

<p align="center"><img src="docs/logo.png" alt="StatsMenu+RemoveAllTrees" width="256"></p>

[English](README.md) · [Français](README.fr.md) · **Русский**

Мод для одиночной игры **Original War** (версия 3.0.15.360 или новее, сборка OpenGL/SGUI). Работает в американской и русской кампаниях.

Версия: **1.0.0**

## Возможности

- **Панель StatsCheat**: список живых персонажей и изменение их характеристик.
  - Навыки: солдат, инженер, механик, учёный (от 0 до 10)
  - Здоровье (от 1 до 1000)
  - Выносливость и ловкость (от 1 до 20)
  - Кнопка **all max** выставляет все характеристики выбранного персонажа на максимум.
- **Кнопка «Sans arbres»** («Без деревьев»): удаляет все деревья на текущей карте. Камни и другие неразрушаемые объекты остаются на месте. Сохраните игру, чтобы закрепить результат.
- Окно можно перемещать (перетаскивая кнопку **StatsCheat**) и менять его размер (уголок справа внизу). Две маленькие кнопки возвращают исходные положение и размер.

В мультиплеере команды не выполняются.

> Интерфейс в игре на французском языке. Основные надписи:
> *Personnages vivants* — живые персонажи; *Soldat / Ingenieur / Mecanicien / Scientifique* — солдат / инженер / механик / учёный; *Sante* — здоровье; *Endurance* — выносливость; *Dexterite* — ловкость; *Appliquer* — применить; *Actualiser* — обновить.

## Установка

### Steam Workshop

Подпишитесь на мод в [Мастерской Steam](https://steamcommunity.com/sharedfiles/filedetails/?id=3853080267), затем выберите **StatsMenu+RemoveAllTrees** в списке модов игры.

### Вручную

1. Скачайте `StatsMenuRemoveAllTrees-1.0.0.zip` на странице [Releases](../../releases).
2. Распакуйте его в `Original War\Mods\`. Должно получиться:
   ```
   Original War\Mods\StatsMenuRemoveAllTrees.ini
   Original War\Mods\StatsMenuRemoveAllTrees\
   ```
3. Запустите игру с модом **StatsMenu+RemoveAllTrees**.

## Как это работает

Интерфейс написан на Lua (SGUI). Он отправляет скрипту миссии на SAIL пользовательские команды через `OW_CUSTOM_COMMAND`:

| Команда | Назначение |
|---|---|
| 47110 | Получить список живых персонажей и их характеристики |
| 47111 | Изменить одну характеристику |
| 47112 | Удалить деревья (`IsEnvironmentDestroyable`, затем `RemoveEnvironment`) |

Скрипт SAIL отвечает интерфейсу через `ToLua`. Функций для работы с окружением в Lua интерфейса нет, поэтому деревья удаляет скрипт каждой миссии. Из-за этого все миссии кампаний перекомпилированы с добавленным `sail/OWCheat.src`.

## Структура репозитория

```
StatsMenuRemoveAllTrees.ini  описание мода (отображаемое имя: StatsMenu+RemoveAllTrees)
lua/                         игровое меню (SGUI)
sail/OWCheat.src             код SAIL, добавляемый в каждую миссию кампании
tools/missions.txt           список миссий кампаний (__AM, __RU)
tools/prepare-missions.ps1   устанавливает мод и готовит исходники к компиляции
tools/package-workshop.ps1   собирает пакет для Workshop
```

Оригинальные скрипты миссий в репозиторий не входят. Для компиляции их нужно взять отдельно.

## Сборка

1. Подготовьте мод в папке игры:
   ```powershell
   .\tools\prepare-missions.ps1 -GameDir "C:\Steam\steamapps\common\Original War" -MissionSource "<папка с исходниками миссий>"
   ```
2. Откройте редактор `ow_editorOGL_SGUI.exe` и выберите мод **StatsMenu+RemoveAllTrees**. В мастере выберите **Mass Compile SAIL → Campaigns**. Ожидаемый результат: «58 of 58 Compiled».
3. Соберите пакет для Workshop:
   ```powershell
   .\tools\package-workshop.ps1 -GameDir "C:\Steam\steamapps\common\Original War" -OutDir .\dist
   ```

## Совместимость

- Original War 3.0.15.360 или новее, сборка OpenGL/SGUI.
- Американская и русская кампании (58 миссий). Другие миссии и схватки не отвечают на команды: панель покажет сообщение «Pas de reponse» (нет ответа).
- Скорее всего, несовместим с другими модами, которые заменяют скрипты миссий кампаний.

## История изменений

См. [CHANGELOG.md](CHANGELOG.md).
