local menu = {
    rows = {}, editors = {}, people = {}, incoming = {},
    page = 1, pageSize = 8, sequence = 0,
    stats = {
        {'Soldat', 0, 10}, {'Ingenieur', 0, 10},
        {'Mecanicien', 0, 10}, {'Scientifique', 0, 10},
        {'Sante', 1, 1000}, {'Endurance', 1, 20},
        {'Dexterite', 1, 20}
    }
}
OWCheatMenu = menu

local factionTextures = {[1] = 'am.png', [2] = 'ar.png', [3] = 'ru.png'}
local defaultX, defaultY, defaultWidth, defaultHeight = 12, 72, 482, 320
local titleOffset, rowTop, rowHeight, footerHeight = 32, 38, 28, 54
local sizeResetWidth, gripSize = 24, 21
local defaultOuterHeight = defaultHeight + titleOffset
local minimumScale = 0.65
local buttonHeight = 24
local statRowHeight = 32
local allMaxX, allMaxWidth = 396, 76
local allMaxY = rowTop + (#menu.stats - 1) * statRowHeight + buttonHeight + 6

local function button(parent, x, y, width, text, callback)
    return getButtonEX_Gradient(parent, anchorLT, XYWH(x, y, width, 24),
        SKINTYPE_NONE, callback, GradButton_Grey_Dark, {text = text})
end

local function label(parent, x, y, width, text)
    return getLabelEX(parent, anchorLT, XYWH(x, y, width, 24),
        Tahoma_13, text, {font_colour = RGB(235, 239, 230)})
end

local function drawIcon(parent, segments, colour)
    parent.iconParts = {}
    for _, segment in ipairs(segments) do
        local graphic = getElementEX(parent, anchorLT, XYWH(segment[1], segment[2], segment[3], segment[4]),
            true, {nomouseevent = true, colour1 = colour})
        parent.iconParts[#parent.iconParts + 1] = {graphic, segment}
    end
end

local function available()
    return game and getVisible(game) and not getvalue(OWV_MULTIPLAYER)
end

local function dragHandle(widget, action)
    set_Callback(widget.ID, CALLBACK_MOUSEDOWN,
        (widget.callback_mousedown or '') .. 'OWCheatMenu.startDrag(' .. action .. ',%b,%x,%y)')
    set_Callback(widget.ID, CALLBACK_MOUSEMOVEANY,
        'OWCheatMenu.moveDrag(' .. action .. ',%x,%y)')
    set_Callback(widget.ID, CALLBACK_MOUSEUPANY,
        (widget.callback_mouseupany or '') .. 'OWCheatMenu.endDrag(' .. action .. ',%b,%x,%y)')
end

local function makeRow(index)
    local row = button(menu.panel, 12, rowTop + (index - 1) * rowHeight, 211, '',
        'OWCheatMenu.selectRow(' .. index .. ')')
    row.nameLabel = getLabelEX(row, anchorLT, XYWH(8, 0, 139, 24), Tahoma_13, '',
        {nomouseevent = true, text_valign = ALIGN_MIDDLE, scissor = true})
    row.campLabel = getLabelEX(row, anchorLT, XYWH(149, 0, 34, 24), Tahoma_13, '',
        {nomouseevent = true, text_halign = ALIGN_MIDDLE, text_valign = ALIGN_MIDDLE})
    row.factionIcon = getElementEX(row, anchorLT, XYWH(185, 2, 20, 20), false,
        {nomouseevent = true, colour1 = WHITE()})
    menu.rows[index] = row
    return row
end

function menu.build()
    menu.x, menu.y, menu.width, menu.height = defaultX, defaultY, defaultWidth, defaultOuterHeight
    menu.toggleButton = button(game, defaultX, defaultY, 114, 'StatsCheat', '')
    dragHandle(menu.toggleButton, 1)
    menu.positionReset = button(game, defaultX + 121, defaultY, 24, '', 'OWCheatMenu.resetPosition()')
    setHint(menu.positionReset, 'Position initiale')
    drawIcon(menu.positionReset, {
        {7, 6, 2, 2}, {5, 8, 2, 2}, {3, 10, 14, 2},
        {5, 12, 2, 2}, {7, 14, 2, 2}, {16, 11, 3, 6}, {10, 16, 8, 2}
    }, RGB(222, 226, 218))
    menu.treesButton = button(game, defaultX + 152, defaultY, 100, 'Sans arbres', 'OWCheatMenu.removeTrees()')
    setHint(menu.treesButton, 'Supprimer tous les arbres de la carte')
    menu.panel = getElementEX(game, anchorLT, XYWH(defaultX, defaultY + titleOffset, defaultWidth, defaultHeight), false, {
        colour1 = RGBA(22, 33, 31, 246), bevel = true,
        bevel_colour1 = RGB(95, 119, 106), bevel_colour2 = RGB(20, 38, 35)
    })
    local panel = menu.panel
    menu.rosterTitle = label(panel, 12, 8, 205, 'Personnages vivants')
    menu.title = label(panel, 238, 8, 191, 'Choisir un personnage')
    menu.closeButton = button(panel, 443, 8, 28, 'X', 'OWCheatMenu.close()')
    for i = 1, menu.pageSize do
        makeRow(i)
    end
    menu.previousPage = button(panel, 12, 268, 29, '<', 'OWCheatMenu.turnPage(-1)')
    menu.pageLabel = label(panel, 48, 268, 57, '')
    menu.nextPage = button(panel, 105, 268, 29, '>', 'OWCheatMenu.turnPage(1)')
    menu.refreshButton = button(panel, 140, 268, 83, 'Actualiser', 'OWCheatMenu.refresh()')
    for i, stat in ipairs(menu.stats) do
        local y = rowTop + (i - 1) * statRowHeight
        menu.editors[i] = {
            caption = label(panel, 238, y, 76, stat[1]),
            entry = getEditEX(panel, anchorLT, XYWH(317, y, 39, 24),
                Tahoma_13, '', '', COLOURS_DIALOG_EDIT, {}),
            apply = button(panel, 361, y, 72, 'Appliquer', 'OWCheatMenu.save(' .. i .. ')'),
            maximum = button(panel, 438, y, 34, 'MAX', 'OWCheatMenu.save(' .. i .. ',true)')
        }
    end
    menu.allMax = button(panel, allMaxX, allMaxY, allMaxWidth, 'all max', 'OWCheatMenu.saveAll()')
    setHint(menu.allMax, 'Mettre au maximum les statistiques du personnage choisi')
    menu.status = label(panel, 12, 295, 416, '')
    set_Property(menu.status.ID, PROP_SCISSOR, true)
    menu.sizeReset = button(panel, defaultWidth - 50, defaultHeight - 28, sizeResetWidth,
        '', 'OWCheatMenu.resetSize()')
    setHint(menu.sizeReset, 'Taille initiale')
    drawIcon(menu.sizeReset, {
        {6, 6, 5, 2}, {6, 6, 2, 5}, {13, 6, 5, 2}, {16, 6, 2, 5},
        {6, 16, 5, 2}, {6, 13, 2, 5}, {13, 16, 5, 2}, {16, 13, 2, 5}
    }, RGB(222, 226, 218))
    menu.sizeGrip = getElementEX(panel, anchorLT,
        XYWH(defaultWidth - gripSize, defaultHeight - gripSize, gripSize, gripSize),
        true, {colour1 = BLACKA(0)})
    local triangle = {}
    for y = 5, gripSize - 2 do
        local x = gripSize + 2 - y
        triangle[#triangle + 1] = {x, y, gripSize - x - 1, 1}
    end
    drawIcon(menu.sizeGrip, triangle, RGB(146, 169, 155))
    setHint(menu.sizeGrip, 'Redimensionner')
    dragHandle(menu.sizeGrip, 2)
end

local function message(text)
    setText(menu.status, text)
end

local function renderStats()
    local person = menu.selected
    local canApply = person ~= nil and menu.saving == nil and not menu.waiting
    setText(menu.title, person and person.name or 'Choisir un personnage')
    for i, edit in ipairs(menu.editors) do
        setText(edit.entry, person and tostring(person.stats[i]) or '')
        setEnabled(edit.entry, person ~= nil)
        setEnabled(edit.apply, canApply)
        setEnabled(edit.maximum, canApply)
    end
    setEnabled(menu.allMax, canApply)
end

local function renderRows()
    local pages = math.max(1, math.ceil(#menu.people / menu.pageSize))
    menu.page = math.max(1, math.min(menu.page, pages))
    setText(menu.pageLabel, menu.page .. ' / ' .. pages)
    local start = (menu.page - 1) * menu.pageSize
    for row, widget in ipairs(menu.rows) do
        local person = row <= menu.pageSize and menu.people[start + row]
        setVisible(widget, not not person)
        if person then
            local prefix = person == menu.selected and '> ' or ''
            setText(widget.nameLabel, prefix .. person.name)
            setText(widget.campLabel, '[' .. person.side .. ']')
            local texture = factionTextures[person.nation]
            if texture then setTexture(widget.factionIcon, texture) end
            setVisible(widget.factionIcon, texture ~= nil)
        end
    end
end

local function viewport()
    return getWidth({ID = 0}), getHeight({ID = 0})
end

local function pixels(value)
    return math.floor(value * menu.scale + 0.5)
end

local function scaleText(widget)
    if (widget.appliedFontScale or 1) == menu.scale then return end
    local font = widget.font_name
    if type(font) ~= 'string' then return end
    -- SGUI uses the absolute scale from the DFF descriptor.
    local base = tonumber(font:match('%.[dD][fF][fF];([^;]+)'))
    if base then
        setFontScale(widget, base * menu.scale)
    else
        local family, size, style = font:match('^(.- )(%d+)(,%d+)$')
        if family then
            setFontName(widget, family .. math.max(1, pixels(tonumber(size))) .. style)
        end
    end
    widget.appliedFontScale = menu.scale
end

local function layoutText(widget, x, y, width)
    setXYWHV(widget, pixels(x), pixels(y), pixels(width), pixels(buttonHeight))
    scaleText(widget)
end

local function scaleIcon(widget)
    for _, part in ipairs(widget.iconParts) do
        local rect = part[2]
        setXYWHV(part[1], pixels(rect[1]), pixels(rect[2]),
            math.max(1, pixels(rect[3])), math.max(1, pixels(rect[4])))
    end
end

local function placeWindow(x, y)
    local width, height = viewport()
    menu.x = math.max(0, math.min(x, width - menu.width))
    menu.y = math.max(0, math.min(y, height - menu.height))
    setXY(menu.toggleButton, menu.x, menu.y)
    setXY(menu.positionReset, menu.x + pixels(121), menu.y)
    setXY(menu.treesButton, menu.x + pixels(152), menu.y)
    setXY(menu.panel, menu.x, menu.y + pixels(titleOffset))
end

local function resizeWindow(width, height)
    local screenWidth, screenHeight = viewport()
    width = math.floor(math.max(math.ceil(defaultWidth * minimumScale), math.min(width, screenWidth)))
    height = math.floor(math.max(math.ceil(defaultOuterHeight * minimumScale), math.min(height, screenHeight)))
    if menu.width == width and menu.height == height and menu.laidOut then return end
    menu.width, menu.height, menu.laidOut = width, height, true
    menu.scale = math.min(1, width / defaultWidth, height / defaultOuterHeight)
    local panelHeight = height - pixels(titleOffset)
    local logicalWidth = width / menu.scale
    local logicalHeight = panelHeight / menu.scale
    setWHV(menu.panel, width, panelHeight)
    setWHV(menu.toggleButton, pixels(114), pixels(buttonHeight))
    scaleText(menu.toggleButton)
    setWHV(menu.positionReset, pixels(24), pixels(buttonHeight))
    scaleIcon(menu.positionReset)
    setWHV(menu.treesButton, pixels(100), pixels(buttonHeight))
    scaleText(menu.treesButton)
    placeWindow(menu.x, menu.y)

    local first = (menu.page - 1) * menu.pageSize
    menu.pageSize = math.max(8, math.floor((logicalHeight - rowTop - footerHeight) / rowHeight))
    menu.page = math.floor(first / menu.pageSize) + 1
    local shift = logicalWidth - defaultWidth
    for i = 1, math.max(#menu.rows, menu.pageSize) do
        local row = menu.rows[i] or makeRow(i)
        setXYWHV(row, pixels(12), pixels(rowTop + (i - 1) * rowHeight),
            pixels(211 + shift), pixels(buttonHeight))
        layoutText(row.nameLabel, 8, 0, 139 + shift)
        layoutText(row.campLabel, 149 + shift, 0, 34)
        setXYWHV(row.factionIcon, pixels(185 + shift), pixels(2), pixels(20), pixels(20))
    end
    layoutText(menu.rosterTitle, 12, 8, 205 + shift)
    layoutText(menu.title, 238 + shift, 8, 191)
    layoutText(menu.closeButton, 443 + shift, 8, 28)
    for i, edit in ipairs(menu.editors) do
        local y = rowTop + (i - 1) * statRowHeight
        layoutText(edit.caption, 238 + shift, y, 76)
        layoutText(edit.entry, 317 + shift, y, 39)
        layoutText(edit.apply, 361 + shift, y, 72)
        layoutText(edit.maximum, 438 + shift, y, 34)
    end
    layoutText(menu.allMax, allMaxX + shift, allMaxY, allMaxWidth)
    local navY = logicalHeight - 52
    layoutText(menu.previousPage, 12, navY, 29)
    layoutText(menu.pageLabel, 48, navY, 57)
    layoutText(menu.nextPage, 105, navY, 29)
    layoutText(menu.refreshButton, 140, navY, 83)
    layoutText(menu.status, 12, logicalHeight - 25, logicalWidth - 66)
    setXYWHV(menu.sizeReset, width - pixels(50), panelHeight - pixels(28),
        pixels(sizeResetWidth), pixels(buttonHeight))
    local grip = pixels(gripSize)
    setXYWHV(menu.sizeGrip, width - grip, panelHeight - grip, grip, grip)
    scaleIcon(menu.sizeReset)
    scaleIcon(menu.sizeGrip)
    renderRows()
end

function menu.resetPosition()
    placeWindow(defaultX, defaultY)
end

function menu.resetSize()
    resizeWindow(defaultWidth, defaultOuterHeight)
end

local function dragWidget(action)
    return action == 1 and menu.toggleButton or menu.sizeGrip
end

function menu.startDrag(action, buttonID, x, y)
    if buttonID ~= 0 or menu.drag then return end
    local widget = dragWidget(action)
    menu.drag = {
        action = action, mouseX = getAbsX(widget) + x, mouseY = getAbsY(widget) + y,
        x = menu.x, y = menu.y, width = menu.width, height = menu.height
    }
end

function menu.moveDrag(action, x, y)
    local drag = menu.drag
    if not drag or drag.action ~= action then return end
    local widget = dragWidget(action)
    local dx, dy = getAbsX(widget) + x - drag.mouseX, getAbsY(widget) + y - drag.mouseY
    if not drag.moved and math.max(math.abs(dx), math.abs(dy)) < 5 then return end
    drag.moved = true
    if drag.action == 1 then
        placeWindow(drag.x + dx, drag.y + dy)
    else
        local width, height = viewport()
        resizeWindow(math.min(drag.width + dx, width - drag.x),
            math.min(drag.height + dy, height - drag.y))
    end
end

function menu.endDrag(action, buttonID, x, y)
    local drag = menu.drag
    if buttonID ~= 0 or not drag or drag.action ~= action then return end
    menu.moveDrag(action, x, y)
    menu.drag = nil
    if action == 1 and not drag.moved then
        local handle = menu.toggleButton
        if x >= 0 and x < getWidth(handle) and y >= 0 and y < getHeight(handle) then
            menu.toggle()
        end
    end
end

function menu.selectRow(row)
    local person = menu.people[(menu.page - 1) * menu.pageSize + row]
    if not person or menu.waiting or menu.saving then return end
    menu.selected = person
    message('Modifier une valeur puis cliquer sur Appliquer.')
    renderRows()
    renderStats()
end

function menu.turnPage(step)
    menu.page = menu.page + step
    renderRows()
end

local function sortRoster(playerSide)
    table.sort(menu.people, function(a, b)
        local aOwned = playerSide and playerSide > 0 and a.side == playerSide
        local bOwned = playerSide and playerSide > 0 and b.side == playerSide
        if aOwned ~= bOwned then return aOwned end
        return a.id < b.id
    end)
end

function menu.refresh()
    if not available() or menu.waiting or menu.saving then return end
    menu.sequence = menu.sequence + 1
    menu.waiting = 0
    menu.incoming = {}
    message('Lecture des personnages...')
    renderStats()
    OW_CUSTOM_COMMAND(47110, menu.sequence, 0, 0, 0)
end

function menu.receive(sequence, id, side, ...)
    if not menu.waiting or menu.sequence ~= sequence then return end
    local unit = OW_GET_UNIT_INFO(id)
    local info = type(unit) == 'table' and unit.INFO
    local name = type(info) == 'table' and info[1]
    if type(name) == 'string' then
        name = name:match('^%s*(.-)%s*$')
    end
    if type(name) ~= 'string' or name == '' then
        name = 'Personnage ' .. id
    end
    menu.incoming[#menu.incoming + 1] = {
        id = id, name = name, side = side,
        nation = type(unit) == 'table' and unit.NATION or nil, stats = {...}
    }
end

function menu.complete(sequence)
    if not menu.waiting or menu.sequence ~= sequence then return end
    local oldID = menu.selected and menu.selected.id
    menu.waiting = nil
    menu.people = menu.incoming
    menu.selected = nil
    for _, person in ipairs(menu.people) do
        if oldID == person.id then menu.selected = person end
    end
    menu.playerSide = tonumber(getvalue(OWV_MYSIDE))
    sortRoster(menu.playerSide)
    renderRows()
    renderStats()
    message(#menu.people == 0 and 'Aucun personnage vivant.' or
        (#menu.people .. ' personnage(s)  |  [n] = camp'))
end

local function sendWrite(pending, value)
    menu.sequence = menu.sequence + 1
    pending.time = 0
    OW_CUSTOM_COMMAND(47111, menu.sequence, pending.id, pending.index, value)
end

local function save(index, atMaximum, all)
    if not available() or menu.waiting or menu.saving or not menu.selected then return end
    local stat = menu.stats[index]
    local value = atMaximum and stat[3] or tonumber(getText(menu.editors[index].entry))
    if not value or value ~= math.floor(value) or value < stat[2] or value > stat[3] then
        message(stat[1] .. ' : entrer un entier de ' .. stat[2] .. ' a ' .. stat[3] .. '.')
        return
    end
    menu.saving = {id = menu.selected.id, index = index, all = all}
    for _, edit in ipairs(menu.editors) do
        setEnabled(edit.apply, false)
        setEnabled(edit.maximum, false)
    end
    setEnabled(menu.allMax, false)
    message(all and 'Application des maxima...' or 'Application...')
    sendWrite(menu.saving, value)
end

function menu.save(index, atMaximum)
    save(index, atMaximum, false)
end

function menu.saveAll()
    save(1, true, true)
end

function menu.saved(sequence, result)
    local pending = menu.saving
    if not pending or pending.time == nil or menu.sequence ~= sequence then return end
    if result < 0 then
        menu.saving = nil
        menu.selected = nil
        renderStats()
        menu.refresh()
        return
    end
    if menu.selected and menu.selected.id == pending.id then
        menu.selected.stats[pending.index] = result
    end
    if pending.all and pending.index < #menu.stats then
        pending.index = pending.index + 1
        -- Dispatch the next write outside the SAIL confirmation callback.
        pending.time = nil
        return
    end
    menu.saving = nil
    renderStats()
    message(pending.all and 'Statistiques mises a jour.' or ('Valeur appliquee : ' .. result))
end

-- Asks the mission script (SAIL command 47112) to remove every tree.
-- Only missions whose code.bin contains CheatRemoveTrees answer.
function menu.removeTrees()
    if not available() or not menu.panel then return end
    setVisible(menu.panel, true)
    bringToFront(menu.panel)
    menu.sequence = menu.sequence + 1
    menu.treesSequence = menu.sequence
    message('Suppression des arbres...')
    menu.treesTime = 0
    OW_CUSTOM_COMMAND(47112, menu.sequence, 0, 0, 0)
end

function menu.treesRemoved(sequence, count)
    if menu.treesSequence ~= sequence then return end
    menu.treesSequence = nil
    message(count .. ' arbre(s) supprime(s). Pense a sauvegarder.')
end

function menu.close()
    setVisible(menu.panel, false)
    clearFocus()
end

function menu.toggle()
    if not available() then return end
    if getVisible(menu.panel) then
        menu.close()
    else
        menu.page = 1
        menu.playerSide = tonumber(getvalue(OWV_MYSIDE))
        sortRoster(menu.playerSide)
        setVisible(menu.panel, true)
        bringToFront(menu.panel)
        renderRows()
        renderStats()
        menu.refresh()
    end
end

function menu.tick(frameTime)
    local active = available()
    if active and not menu.panel then
        menu.build()
        resizeWindow(defaultWidth, defaultOuterHeight)
    end
    if not menu.panel then return end
    if active ~= menu.active then
        menu.active = active
        setVisible(menu.toggleButton, not not active)
        setVisible(menu.positionReset, not not active)
        setVisible(menu.treesButton, not not active)
        if not active then
            setVisible(menu.panel, false)
            menu.people, menu.incoming = {}, {}
            menu.selected, menu.waiting, menu.saving = nil, nil, nil
            menu.page, menu.playerSide = 1, nil
            menu.drag = nil
        end
    end
    if active and getVisible(menu.panel) then
        local side = tonumber(getvalue(OWV_MYSIDE))
        if side ~= menu.playerSide then
            menu.playerSide = side
            menu.page = 1
            sortRoster(side)
            renderRows()
        end
    end
    if menu.treesSequence then
        menu.treesTime = menu.treesTime + frameTime
        if menu.treesTime > 4 then
            menu.treesSequence = nil
            message('Pas de reponse : cette mission ne gere pas la suppression des arbres.')
        end
    end
    if menu.waiting then
        menu.waiting = menu.waiting + frameTime
        if menu.waiting > 4 then
            menu.waiting = nil
            menu.people, menu.selected = {}, nil
            renderRows()
            renderStats()
            message('Module SAIL indisponible. Verifier que la mission utilise le mod.')
        end
    elseif menu.saving then
        local pending = menu.saving
        if pending.time == nil then
            sendWrite(pending, menu.stats[pending.index][3])
        elseif pending.time + frameTime > 4 then
            menu.saving = nil
            renderStats()
            message('Aucune confirmation du jeu. Actualiser avant de reessayer.')
        else
            pending.time = pending.time + frameTime
        end
    end
end

regTickCallback('OWCheatMenu.tick(%frametime)')
