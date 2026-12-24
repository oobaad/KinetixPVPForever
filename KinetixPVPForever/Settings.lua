local _, ns = ...

-- The page Settings, all of it in view at once, each with a box to tick: in two columns the game's own settings that are
-- worth having on in PVP, or in dungeons and raids (Options.lua), and in the third one the addon's own (Own.lua), which
-- scrolls only where he is in a community. Whatever the pointer is on, a setting or any other piece of the page, is
-- explained on the stage. Over the game's settings stand the profiles, the one in use lit (Profiles.lua): a click switches
-- to one; a click on the
-- one in use, and a right-click on any of them, gives it another name in a field in its place; the cross beside one under
-- the pointer asks whether to delete it; and the plus makes a new one, in a field in its place, as long as there is room
-- for one more; a name another one has turns the field red. At the foot one click turns on all of the game's settings that
-- are still off, and another takes that back, for as long as nothing has changed since, after a /reload too; the addon's
-- version; and what to send when something is wrong (Report.lua).

local Settings = {}
ns.Settings = Settings
local W, Kit, Options, Profiles, Own = ns.W, ns.Kit, ns.Options, ns.Profiles, ns.Own
local Look, Art, Columns, Game = ns.Look, ns.Art, ns.Columns, ns.Game

local LINE = Look.FIRST                             -- the middle of the columns' heads, and of the profiles
local X = { Look.LEFT, Look.LEFT + 180, Look.LEFT + 354 }   -- the three columns
local WIDE, BEFORE = { 168, 168, 156 }, 6           -- how wide a row is in each; its ground before its box
local TOP, END, WORD = 116, 496, 8                  -- where the settings begin; where the addon's end; a group's word
local GAP = { head = 20, row = 22, apart = 6 }      -- the room for a group's word, for a row, and after a group
-- The column of each of the game's groups.
local PLACE = { nameplates = 1, target = 1, group = 1, you = 2, view = 2, camera = 2 }
local SIZE, SIZES, FOOT = 508, 530, 561             -- the middles of the word over the sizes, of these, of the page's foot
local TITLE, SAID, STEP, NOTE = 446, 480, 20, 22    -- on the stage: the name, what it does, its lines; on to a note
local APART, DOWN, LINES = 18, 28, 4                -- the profiles: from one to the next, from line to line, so many lines
local DEEP = 96                                     -- all the lines after the first together are no higher than that
local CLOSE, BESIDE = 14, 20                        -- the room for the cross of one; from one of the sizes to the next
local FIELD, LOW = 104, 22                          -- the field a name is written in, under the light of the line above it
local WHEEL = 81

local whole, page, game, addon, button, head, plus, field, sizes, version, report, size
local title, words, note                            -- what is written on the stage
local measure, begin                                -- what measures a name; where the first name begins
local pane, heads, ownHeads                         -- the addon's own options, which may scroll; the groups' words
local names, rows, own = {}, {}, {}
local renaming                                      -- the profile whose name is being written anew in the field
local said                                          -- what is explained on the stage: { key, Tell }
local seek                                          -- whether it is still to be brought into view, another page opening this
local half                                          -- the half of the window it was drawn for

-- What the game forbids in a fight is not begun there.
local function Free()
    if not ns.InFight() then return true end
    Kit.Refuse(ERR_NOT_IN_COMBAT or W.IN_FIGHT)
end

------------------------------------------------------------------ what is explained

-- Tell() gives its name, what it does, and one thing more to know, if there is any.
local function Explain()
    local its, does, more = said.Tell()
    Look.Say(title, its, "LEFT", Look.SIDE, TITLE, Look.END - Look.SIDE, Look.LARGE)
    local y = words.Put(does or "", Look.SIDE, SAID, Look.END - Look.SIDE, STEP)
    note.Put(more or "", Look.SIDE, y + NOTE, Look.END - Look.SIDE, STEP - 4)
end

-- As the pointer comes onto a piece, which has no tooltip but this: its key, and Tell.
local function Point(key, Tell)
    said = { key = key, Tell = Tell }
    Explain()
    for _, list in ipairs({ rows, own }) do
        for _, row in ipairs(list) do row.Lit(row.key == key) end
    end
end

------------------------------------------------------------------ the profiles

-- The field, where a name is written: for a new one, or anew for one (renaming); whether another one has that name.
local function Open(name)
    renaming = name
    field:SetText(name or "")
    field:Show()
    field:SetFocus()
    if name then field:HighlightText() end
    ns.Redraw()
end

-- Where things so wide stand, one after the other in the line of the profiles and in more of them under it: how far from the
-- left each is and in which line, and how many lines that takes.
local function Flow(list)
    local x, line, places = begin, 1, {}
    for i, wide in ipairs(list) do
        if x + wide > X[3] - APART and x > X[2] then x, line = X[2], line + 1 end
        places[i] = { x, line }
        x = x + wide + APART
    end
    return places, line
end
local function Long(name)
    local long = Look.Say(measure, name, "LEFT", 0, 0)
    measure:Hide()
    return math.min(long, X[3] - X[2] - APART - CLOSE)
end

-- How wide each of them is, the one being renamed as the field in its place, or as the name given.
local function Wide(name)
    local list = {}
    for i, its in ipairs(Profiles.List()) do
        list[i] = its.name == renaming and (name and Long(name) or FIELD) or Long(its.name)
    end
    return list
end

-- Whether there is room for this name, as a new one or in place of the one being renamed, and for the plus after them all.
local function Fits(name)
    local list = Wide(name)
    if not renaming then list[#list + 1] = Long(name) end
    list[#list + 1] = Long("+")
    return select(2, Flow(list)) <= LINES
end

-- The field is red where the name in it is another one's, or too long for what is left of the lines.
local function Check()
    local name = Profiles.Clean(field:GetText())
    field.tone = name ~= "" and (Profiles.Taken(name, renaming) or not Fits(name)) and Look.RED or nil
    field.Light()
end

-- What one holds, and what a click and a right-click do: the one in use takes in what is changed; another one has his bars
-- as he left them in it, where he has been in it in this specialization.
local function Told(profile)
    local lit = profile == Profiles.Shown()
    local holds = lit and W.PROFILE_USED or Profiles.Known(profile) and W.PROFILE_OTHER or W.PROFILE_FRESH
    return profile, holds, lit and W.RENAME_USED or W.USE_IT .. ". " .. W.RENAME_IT
end
local function OnProfile(name) Point("profile:" .. name, function() return Told(name) end) end

-- The question before one is gone, for all characters. The one in use is explained in its place then.
local function Drop(name)
    ns.Ask.Open(whole, { question = W.DELETE_ASK:format(name), list = {}, note = W.DELETE_NOTE, answer = W.DELETE },
        function()
            Profiles.Drop(name)
            OnProfile(Profiles.Shown())
        end)
end

local function Name()
    local name
    name = Look.Choice(page, Look.PLAIN, function() end, function() OnProfile(name.profile) end)
    name:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    ns.Script(name, "OnClick", function(_, mouse)
        if mouse == "RightButton" or name.profile == Profiles.Shown() then return Open(name.profile) end
        if Profiles.Switch(name.profile) then Look.Sound("IG_CHARACTER_INFO_TAB") end
        ns.Redraw()
    end)
    name.cross = CreateFrame("Button", nil, name)
    name.cross.art = Look.Picture(name.cross, Art.CROSS, "ARTWORK")
    Look.Tip(name.cross, function()
        local profile = name.profile
        Point("drop:" .. profile, function() return W.DELETE_IT:format(profile), W.DELETE_NOTE end)
    end)
    ns.Script(name.cross, "OnClick", function() Drop(name.profile) end)
    -- The cross is there only under the pointer, and never at the one in use.
    local Plain = name.Light
    function name.Light()
        local over = name:IsMouseOver()
        Plain(over)
        name.cross:SetShown(over and not name.lit and name.profile ~= Profiles.Used())
        Look.Tint(name.cross.art, name.cross:IsMouseOver() and Look.WHITE or Look.PALE)
    end
    name.cross.Light = name.Light
    names[#names + 1] = name
    return name
end

-- The names, the one being renamed as the field in its place, and after them the plus, gray where there is no room left for
-- one more, or the field for a new one. How far that takes down what is under them.
local function DrawProfiles()
    local long = Look.Say(head, W.PROFILE, "LEFT", X[2], LINE)
    head.over.Put(X[2], LINE - 10, long, 20)
    begin = X[2] + long + 11
    local list, all, writing = Profiles.List(), Wide(), field:IsShown()
    all[#list + 1] = FIELD
    plus.room = select(2, Flow(all)) <= LINES
    if not writing or renaming then all[#list + 1] = Long("+") end
    local places, lines = Flow(all)
    local down = lines > 1 and math.min(DOWN, DEEP / (lines - 1)) or 0
    for _, place in ipairs(places) do place[2] = LINE + (place[2] - 1) * down end
    for i, its in ipairs(list) do
        local name = names[i] or Name()
        name.profile = its.name
        if renaming == its.name then
            name:Hide()
            field.Put(places[i][1], places[i][2], FIELD, LOW)
        else
            local wide = name.Put(its.name, places[i][1], places[i][2], its.name == Profiles.Shown(), { pad = CLOSE - 6,
                most = all[i] })
            Look.Place(name.cross, wide + 11, 0, CLOSE, name.high)
            Look.Around(name.cross.art, CLOSE / 2, name.high / 2, 4)
        end
    end
    for i = #list + 1, #names do names[i]:Hide() end
    local last = places[#list + 1]
    if writing and not renaming then
        plus:Hide()
        field.Put(last[1], last[2], FIELD, LOW)
    else
        plus.Put("+", last[1], last[2], false, { tone = not plus.room and Look.GRAY or nil })
    end
    return (lines - 1) * down
end

-- The field closes: Enter makes a new one or renames one; Escape and a click elsewhere do neither.
local function Close()
    if not field:IsShown() then return end
    renaming = nil
    field:Hide()
    field:ClearFocus()
    field:SetText("")
    field.tone = nil
    ns.Soon(ns.Redraw)
end
local function Enter()
    local name = Profiles.Clean(field:GetText())
    if name == "" then return Close() end
    if not Fits(name) then return Kit.Refuse(W.NAME_ROOM) end
    if renaming and Profiles.Rename(renaming, name) or not renaming and Profiles.Add(name) then
        OnProfile(name)
        Close()
    end
end

------------------------------------------------------------------ the rows

local function Ticked(on) Look.Sound(on and "IG_MAINMENU_OPTION_CHECKBOX_ON" or "IG_MAINMENU_OPTION_CHECKBOX_OFF") end
local function OnRow(row) Point(row.key, row.Told) end
-- Whether what is explained is still there: he may have left a community since.
local function There() return not said.key:find("^club:") or ns.Share.Community(said.key:sub(6)) ~= nil end

-- One of the game's.
local function Row(i)
    local row
    row = Columns.Tick(page, OnRow, function()
        if not Free() then return end
        local on = not Options.On(row.its)
        Ticked(on)
        if not Options.Switch(row.its, on) then Kit.Refuse(W.UNCHANGED) end
        ns.Redraw()
    end)
    function row.Told()
        local its = row.its
        return W.OPTIONS[its[1]][1], W.OPTIONS[its[1]][2], Options.Own(its) and W.OWN_SETTING or nil
    end
    rows[i] = row
    return row
end

-- One of the addon's: a community's name, a battleground's; what it does.
local function Named(key)
    if W.OWN[key] then return W.OWN[key][1], W.OWN[key][2] end
    if not key:find("^club:") then return Game.FieldName(key), W.OWN_CALL end
    local club, _, side = ns.Share.Community(key:sub(6)), Game.Ask(UnitFactionGroup, "player")
    return club and club.name or "", W.OWN_CLUB, club and club.both and side and W.OWN_SIDE:format(side) or nil
end
local function OwnRow(i)
    local row
    row = Columns.Tick(pane.content, OnRow, function()
        local on = not Own.On(row.key)
        Ticked(on)
        Own.Switch(row.key, on)
        ns.Redraw()
    end)
    function row.Told() return Named(row.key) end
    own[i] = row
    return row
end

-- The groups of a column under one another, from the number of the first head there; Put(its, x, y) shows what is in a row.
-- Where they end, and the number of the next head.
local function Stack(of, number, groups, x, y, Put)
    for _, group in ipairs(groups) do
        of.Put(number, group, x, y + WORD)
        number, y = number + 1, y + GAP.head
        for _, its in ipairs(group.list) do
            Put(its, x, y)
            y = y + GAP.row
        end
        y = y + GAP.apart
    end
    return y - GAP.apart, number
end

local function DrawOwn(groups)
    local many, at = 0, nil
    local long, number = Stack(ownHeads, 1, groups, BEFORE, 0, function(key, x, y)
        many = many + 1
        local row = own[many] or OwnRow(many)
        row.key = key
        said = said or { key = key, Tell = row.Told }
        local its = key:find("^bg:") and ns.Totals.Short(Game.FieldName(key), key) or (Named(key))
        row.Put(its, Own.On(key), x, y, GAP.row - 1, WIDE[3], said.key == key)
        if seek and said.key == key then at = y - (END - TOP) / 2 end
    end)
    ownHeads.Hide(number)
    for i = many + 1, #own do own[i]:Hide() end
    pane.Put(TOP, END - TOP)
    pane.Set(long, at)
    seek = nil
end

local function DrawGame(down)
    local many, number, columns = 0, 1, { {}, {} }
    for _, group in ipairs(Options.Groups()) do
        table.insert(columns[PLACE[group.key]], { key = group.key, word = W.OPTION_GROUPS[group.key],
            tip = W.OPTION_GROUP_TIPS[group.key], list = group.list })
    end
    for i, groups in ipairs(columns) do
        local _, next_ = Stack(heads, number, groups, X[i], TOP + (i == 2 and down or 0), function(its, x, y)
            many = many + 1
            local row = rows[many] or Row(many)
            row.its, row.key = its, its[1]
            said = said or { key = row.key, Tell = row.Told }
            row.Put(W.OPTIONS[its[1]][1], Options.On(its), x, y, GAP.row - 1, WIDE[i], said.key == row.key)
        end)
        number = next_
    end
    heads.Hide(number)
    for i = many + 1, #rows do rows[i]:Hide() end
end

------------------------------------------------------------------ all of the game's at once

-- Whether what "Turn all on" did can be taken back: in the profile it was done in, with nothing changed since. What it did
-- is kept with the character (char.undo: the profile, what all and what he alone had before, what all had after it).
local function Undo()
    local undo = ns.char.undo
    return undo ~= nil and undo[1] == Profiles.Used() and undo[4] == Options.Print()
end

-- All of them on; or, once that was done and nothing else since, back to what they held before.
local function TurnAll()
    if not Free() then return end
    if Undo() then
        local undo = ns.char.undo
        ns.char.undo = nil
        Options.Write(undo[2], undo[3])
        Ticked(false)
    elseif Options.Left()[1] then
        local all, mine = Options.Read()
        for _, its in ipairs(Options.Left()) do Options.Switch(its, true) end
        if Options.Left()[1] then Kit.Refuse(W.UNCHANGED) end
        ns.char.undo = { Profiles.Used(), all, mine, Options.Print() }
        Ticked(true)
    end
    ns.Redraw()
end
local function ToldAll()
    if Undo() then return W.UNDO, W.ALL_ON_UNDO end
    local list = {}
    for i, its in ipairs(Options.Left()) do list[i] = W.OPTIONS[its[1]][1] end
    return W.ALL_ON, list[1] and table.concat(list, ", ") .. "." or W.ALL_ARE_ON
end

------------------------------------------------------------------ the page

-- A word over a column, or in front of a line, which is explained as the others are.
local function Headed(text, key, Tell)
    text.over = Look.Over(page, function() Point(key, Tell) end)
    function text.Put(its, x, y) text.over.Put(x, y - 11, Look.Say(text, its, "LEFT", x, y), 22) end
    return text
end

function Settings.Make(window)
    whole = window
    page = ns.Stage.Page(window)
    title = Look.Write(page.caption, Look.BIG, Look.GOLD)
    words, note = Look.Lines(page.caption, Look.PLAIN, Look.CREAM), Look.Lines(page.caption, Look.SMALL, Look.COLD)
    game = Headed(Look.Write(page, Look.LARGE, Look.GOLD), "game",
        function() return W.SETTINGS.game, ns.Pve() and W.SETTINGS_TIPS.pve or W.SETTINGS_TIPS.game end)
    addon = Headed(Look.Write(page, Look.LARGE, Look.GOLD), "addon",
        function() return W.SETTINGS.addon, W.SETTINGS_TIPS.addon end)
    head = Headed(Look.Write(page, Look.SMALL, Look.COLD), "profiles", function() return W.PROFILE, W.PROFILE_TIP end)
    size = Headed(Look.Write(page, Look.SMALL, Look.COLD), "size", function() return W.SIZE, W.SIZE_TIP end)
    version = Headed(Look.Write(page, Look.SMALL, Look.COLD), "version",
        function() return W.VERSION:format(ns.VERSION), W.VERSION_TIP end)
    report = Look.Word(page, Look.PLAIN, function()
        ns.Ask.Copy(whole, W.REPORT, ns.Report.Words(), W.REPORT_NOTE:format(ns.Report.Mac() and "Cmd" or "Ctrl"))
    end, function() Point("report", function() return W.REPORT, W.REPORT_TIP end) end)
    button = Look.Chip(page, TurnAll, function() Point("all", ToldAll) end)
    sizes = Look.Switch(page, Look.PLAIN, function(its)
        Look.Sound("IG_CHARACTER_INFO_TAB")
        Own.Resize(its)
        ns.Redraw()
    end, function() Point("size", function() return W.SIZE, W.SIZE_TIP end) end, BESIDE)
    plus = Look.Choice(page, Look.LARGE, function()
        if plus.room then Open(nil) end
    end, function()
        Point("plus", function() return W.NEW_PROFILE, plus.room and W.PROFILE_NEW or W.PROFILE_FULL end)
    end)
    field = Look.Field(page, Profiles.LONGEST, 9, Close, Enter)
    ns.Script(field, "OnTextChanged", Check)
    field:Hide()
    measure = Look.Write(page, Look.PLAIN, Look.PALE)
    measure:Hide()
    local function Group(group) Point("group:" .. group.key, function() return group.word, group.tip end) end
    heads = Columns.Heads(page, Group)
    pane = ns.Pane(page, X[3] - BEFORE, WIDE[3], WHEEL, function() end)
    ownHeads = Columns.Heads(pane.content, Group)
end

function Settings.Draw()
    -- What was explained may stand on the page of the other half alone.
    if half ~= ns.Tabs.Side() then half, said = ns.Tabs.Side(), seek and said or nil end
    local groups = {}
    for i, group in ipairs(Own.Groups()) do
        groups[i] = { key = group.key, word = W.OWN_GROUPS[group.key], tip = W.OWN_GROUP_TIPS[group.tip or group.key],
            list = group }
    end
    if said and not There() then said = nil end
    game.Put(W.SETTINGS.game, X[1], LINE)
    addon.Put(W.SETTINGS.addon, X[3], LINE)
    DrawGame(DrawProfiles())
    DrawOwn(groups)

    local list = {}
    for i, its in ipairs(Own.Sizes()) do list[i] = { its, ("%.0f%%"):format(its * 100) } end
    size:SetShown(list[2] ~= nil)
    size.over:SetShown(list[2] ~= nil)
    if list[2] then
        size.Put(W.SIZE, X[3], SIZE)
        sizes.Put(list, Own.Size(), "LEFT", X[3], SIZES)
    else
        sizes.Hide()
    end
    if Options.Left()[1] or Undo() then
        button.Put(Undo() and W.UNDO or W.ALL_ON, "LEFT", X[1], FOOT, { least = 98, pad = 10 })
    else
        button:Hide()
    end
    version.Put(W.VERSION:format(ns.VERSION), X[2], FOOT)
    report.Put(W.REPORT, Look.RIGHT, FOOT, "RIGHT", Look.PALE)
    Explain()
end

function Settings.Stage()
    return { x = 234, y = 410, high = 300, ride = true, mount = { 432, 376 }, top = TITLE }
end

function Settings.Show(on)
    page.Turn(on)
    if not on then Settings.Off() end
end

-- What was begun is forgotten as the page is left.
function Settings.Off()
    if field then Close() end
end

-- One of the addon's own, by its key (Own.lua), to be the one explained as the page opens, and in view.
function Settings.Pick(key) said, seek = { key = key, Tell = function() return Named(key) end }, true end

-- Its pieces, for the tests.
function Settings.Parts()
    return { page = page, caption = page.caption, game = game, addon = addon, button = button, head = head, plus = plus,
        field = field, names = names, heads = heads, ownHeads = ownHeads, rows = rows, own = own, size = size, sizes = sizes,
        version = version, report = report, pane = pane, title = title, words = words, note = note,
        said = said }
end
