local _, ns = ...
if not ns.NAME then return end

-- The page Settings. Along its top its three parts, Addon, Game and Profiles, and a field that looks through all of them.
-- Addon and Game are built alike: at the left their groups, all in view, each with a box for the whole group and, only where
-- some of it is off, how many are on; at the right the switches of the group that is picked (Switches.lua,
-- GameSettings.lua), each with one line that says what it does. What a group is about stands on the stage. The profiles
-- (Profiles.lua) are rows with all that can be done to one in plain sight. While something is looked for, what is found
-- takes the whole width, each with the place it stands in, which leads there.
-- Under the groups one click puts everything of the addon's back to how it came, where anything is not, and asks first; of
-- the game's settings it turns on all that are still off, and another click takes that back, for as long as nothing has
-- changed since, after a /reload too.

local SettingsPage = {}
ns.SettingsPage = SettingsPage
local W, Game, Character, GameSettings, Profiles, Switches = ns.W, ns.Game, ns.Character, ns.GameSettings, ns.Profiles,
    ns.Switches
local Look, Controls, Art = ns.Look, ns.Controls, ns.Art

local PARTS = { "addon", "game", "profiles" }
local LINE = Look.FIRST                             -- the middle of the first line: the parts, and the field
-- where the lists begin and end; the middle of the plate under the groups
local TOP, END, FOOT = 108, Look.FOOT, 565
local BEFORE = 6                                    -- a row's ground before its box
local LIST, ACROSS, GROUP, APART = Look.LEFT, 170, 30, 9    -- the groups: their left, how wide, how high one is, a gap
local BAR = 696                                     -- the thin line between them and the switches
local X = 712                                       -- the switches: their left, and how wide a row is
local WIDE = Look.RIGHT - X
local WHOLE = Look.RIGHT - LIST                     -- how wide it is where there are no groups at the left
local WORDS = 23                                    -- from the box to the name
local LOW, HIGH, MORE = 24, 40, 14                  -- a row: with a name alone, with a line under it, each line more
local ONE, TWO = 15, 31                             -- the middles of the name and the line
local REACH = 9                                     -- so far the light under a picked word goes beyond it (Controls.Choice)
local HEAD, BREAK = 22, 10                          -- the room for a small word over some of them, and after the part before
local PROFILE, NAME = 46, 150                       -- a profile's row; the field a name is written in
local TITLE, SAID, STEP, NOTE = 446, 480, 20, 24    -- on the stage: the name, what it is about, its lines; on to a note
local LETTERS, WHEEL = 24, 80
local ASKED = 26                                    -- so many the question names at most
local GUILD = { 0.42, 0.88, 0.42 }                  -- the color of the guild's chat

local whole, page, field, parts, pane, bar, none, foot, title, words, note
local groups, rows, heads, cards = {}, {}, {}, {}   -- pieces: the groups', the switches', the small words', the profiles'
local part, open = "addon", {}                      -- the part in view, and in each the group that is picked
local lit                                           -- the switch he was led to, by its key
local top = true                                    -- whether the switches are to be seen from their beginning
local Written                                       -- the field for a name is done with
local add, name, writing                            -- a new profile: its plate; the field for a name, and whose it is for:
                                                    -- that profile's, or true, a new one's

-- What the game forbids in a fight is not begun there.
local function Free()
    if not ns.InFight() then return true end
    Character.Refuse(ERR_NOT_IN_COMBAT or W.IN_FIGHT)
end
local function Ticked(on) Look.Sound(on and "IG_MAINMENU_OPTION_CHECKBOX_ON" or "IG_MAINMENU_OPTION_CHECKBOX_OFF") end
local function Tab() Look.Sound("IG_CHARACTER_INFO_TAB") end

------------------------------------------------------------------ what there is

-- Of a switch of the guild's chat, the very line that is posted: with a rank, a faction and names as there might be.
local WITH = { "Velka", "Mortis" }
local SAYS = {
    rank = function() return W.TELL_RANK:format(ns.News.Rank(11)) end,
    exalted = function()
        local force = Game.Reputation(Game.FIELDS[1])
        return force and force.name and W.TELL_BEST:format(Game.StandingName(Game.BEST) or "", force.name)
    end,
    run = function() return W.WON_RUN:format(10) end,
    legend = function()
        local feat = ns.Challenges.Get("best")
        return W.LEGEND_SAY:format("", ns.Challenges.Did(feat, feat.steps[feat.legend]))
    end,
    key = function() return W.TELL_KEY:format(ns.Dungeons.Name(ns.Dungeons.Key(839)) or "") end,
    raid = function() return W.TELL_FIRST:format(ns.Dungeons.Name(ns.Dungeons.Key(838)) or "") end,
    wins = function() return ns.Wins.Field(Game.FieldName(Game.FIELDS[2]) or "", { 2000, 1480 }, WITH, 3) end,
    clears = function() return ns.Wins.Run(ns.Dungeons.Name(ns.Dungeons.Key(797)) or "", 48 * 60, WITH) end,
}

-- What a plate does, by the key it stands at: its word, nil where there is nothing to do; Do(); its tooltip.
local ACTS = {
    middle = { Word = function() return W.CENTER end, tip = W.CENTER_TIP, Dim = function() return not ns.char.place end,
        Do = function()
            ns.char.place = nil
            ns.Resize()
        end },
    place = { Word = function() return ns.CardSpot.Moving() and W.DONE_MOVING or W.MOVE_IT end, tip = W.MOVE_TIP,
        Do = function() ns.CardSpot.Move(not ns.CardSpot.Moving()) end },
    version = { Word = function() return ns.NewVersion.Newest() and W.GET_IT end, tip = W.GET_IT_TIP,
        Do = function() ns.OpenUpdate() end },
    report = { Word = function() return W.COPY_IT end, tip = W.REPORT_TIP,
        Do = function()
            ns.Dialog.Copy(whole, W.REPORT, ns.Report.Words(), W.REPORT_NOTE:format(ns.Report.Mac() and "Cmd" or "Ctrl"))
        end },
}

-- One of the addon's own, as a row has it: { key, name, line, tip: what more there is to say of it, find }.
local function Own(key, group)
    local club, kind = key:match("^club:(.+)$"), key:match("^post:(%a+)$")
    local its = W.SWITCHES[club and "club" or key] or ns.EMPTY
    local one = { key = key, group = group, name = its[1], line = its[2], tip = its.tip, find = its.find }
    if club then
        club = ns.Share.Community(club)
        local side = club and club.both and Game.Ask(UnitFactionGroup, "player")
        one.name, one.also = club and club.name or "", side and W.SIDE_ONLY:format(side) or nil
    elseif key:find("^bg:") then
        one.name, one.title = ns.Totals.Short(Game.FieldName(key) or "", key), Game.FieldName(key)
        one.tip, one.find = W.UP_FOR_FIELD, "card alert popup"
    elseif kind then
        one.line, one.tone = SAYS[kind]() or "", GUILD
    elseif key == "version" then
        local newest = ns.NewVersion.Newest()
        one.name, one.line = W.VERSION:format(ns.VERSION), newest and W.VERSION_OUT:format(newest) or W.NO_NEWER
        one.tip = W.VERSION_TIP
    end
    return one
end

-- The groups of the part in view, or of one: { key, name, tip, box, apart, game, list: all there are in it, parts: { word,
-- two, list } each }.
local function OfAddon()
    local list = {}
    for i, group in ipairs(Switches.GROUPS) do
        local its = { key = group.key, name = W.SWITCH_GROUPS[group.key][1], tip = W.SWITCH_GROUPS[group.key][2],
            box = group.box, apart = group.apart, own = group, list = {}, parts = {} }
        for n, some in ipairs(Switches.Parts(group)) do
            its.parts[n] = { word = some.word and W.SWITCH_PARTS[some.word], two = some.two, list = {} }
            for _, key in ipairs(some) do
                -- On a small screen there is only one size.
                if key ~= "size" or ns.Window.Sizes()[2] then
                    local one = Own(key, its)
                    table.insert(its.parts[n].list, one)
                    its.list[#its.list + 1] = one
                end
            end
        end
        list[i] = its
    end
    return list
end
local function OfGame()
    local list = {}
    for i, group in ipairs(GameSettings.Groups()) do
        local its = { key = group.key, name = W.OPTION_GROUPS[group.key][1], tip = W.OPTION_GROUPS[group.key][2], box = true,
            game = true, list = {} }
        for n, one in ipairs(group.list) do
            local told = W.OPTIONS[one[1]]
            its.list[n] = { key = one[1], group = its, option = one, name = told[1], line = told[3], tip = told[2],
                also = GameSettings.Own(one) and W.OWN_SETTING or nil }
        end
        its.parts = { { list = its.list } }
        list[i] = its
    end
    return list
end
local function Groups(which) return which == "game" and OfGame() or which == "addon" and OfAddon() or {} end

local function IsSwitch(its) return its.option ~= nil or not its.profile and Switches.Is(its.key) end
local function On(its)
    if its.option then return GameSettings.On(its.option) end
    return Switches.On(its.key)
end
local function Many(group)
    if not group.game then return Switches.Many(group.own) end
    local many = 0
    for _, its in ipairs(group.list) do many = many + (On(its) and 1 or 0) end
    return many, #group.list
end

------------------------------------------------------------------ the groups

-- A part, and in it a group, and one of its switches lit.
local function Lead(which, group, key)
    part, open[which], lit, top = which, group or open[which], key, true
    Written()
    if field then
        field:SetText("")
        field:ClearFocus()
    end
end

local function Group(i)
    local row = CreateFrame("Button", nil, page)
    Controls.Ground(row)
    row.name, row.many = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Write(row, Look.SMALL, Look.COLD)
    Look.Tip(row, function()
        return row.its.key ~= open[part] and { row.its.name, row.its.tip, long = true } or nil
    end)
    row:RegisterForClicks("LeftButtonUp")
    ns.Script(row, "OnClick", function()
        if open[part] == row.its.key then return end
        Tab()
        Lead(part, row.its.key)
        ns.Redraw()
    end)
    row.tick = CreateFrame("Button", nil, row)
    row.box = Controls.Box(row.tick)
    Look.Tip(row.tick, function() return { row.its.name, Many(row.its) > 0 and W.GROUP_OFF or W.GROUP_ON } end)
    row.tick:RegisterForClicks("LeftButtonUp")
    ns.Script(row.tick, "OnClick", function()
        if row.its.game then
            if not Free() then return end
            local on = Many(row.its) == 0
            for _, its in ipairs(row.its.list) do GameSettings.Switch(its.option, on) end
            if Many(row.its) ~= (on and #row.its.list or 0) then Character.Refuse(W.UNCHANGED) end
        else
            Switches.Turn(row.its.own)
        end
        Ticked(Many(row.its) > 0)
        ns.Redraw()
    end)
    groups[i] = row
    return row
end

local function DrawGroups(list)
    local y = TOP
    for i, its in ipairs(list) do
        local row, on, of = groups[i] or Group(i), 0, 0
        if its.box then on, of = Many(its) end
        if its.apart then y = y + APART end
        row.its = its
        Look.Place(row, LIST - BEFORE, y, ACROSS + 2 * BEFORE, GROUP)
        row.Ground(ACROSS + 2 * BEFORE, GROUP, its.key == open[part], false, 0.18)
        row.tick:SetShown(its.box == true)
        Look.Place(row.tick, 0, 0, BEFORE + WORDS - 3, GROUP)
        if its.box then row.box.Put(BEFORE, GROUP / 2, on == of and "on" or on > 0 and "some" or "off") end
        local some = on > 0 and on < of
        row.many:SetShown(some)
        local long = some and Look.Say(row.many, W.OF:format(on, of), "RIGHT", ACROSS + BEFORE, GROUP / 2) or 0
        Look.Say(row.name, its.name, "LEFT", BEFORE + WORDS, GROUP / 2, ACROSS - WORDS - long - 6, Look.SMALL)
        Look.Tone(row.name, its.key == open[part] and Look.BRIGHT or its.box and on == 0 and Look.COLD or Look.CREAM)
        row:Show()
        y = y + GROUP
    end
    for i = #list + 1, #groups do groups[i]:Hide() end
end

------------------------------------------------------------------ the switches

local function Click(row)
    local its = row.its
    if not IsSwitch(its) or its.option and not Free() then return end
    local on = not On(its)
    Ticked(on)
    if not its.option then
        Switches.Set(its.key, on)
    elseif not GameSettings.Switch(its.option, on) then
        Character.Refuse(W.UNCHANGED)
    end
    ns.Redraw()
end

local function Row(i)
    local row = CreateFrame("Button", nil, pane.content)
    Controls.Ground(row)
    row.box, row.name = Controls.Box(row), Look.Write(row, Look.PLAIN, Look.CREAM)
    row.does = Look.Lines(row, Look.SMALL, Look.COLD)
    -- What its line does not say already.
    Look.Tip(row, function()
        local its = row.its
        if not (its.tip or its.also or its.title) then return nil end
        return { its.title or its.name, its.tip or its.also, its.tip and its.also or nil, long = true }
    end)
    row:RegisterForClicks("LeftButtonUp")
    ns.Script(row, "OnClick", function() Click(row) end)
    row.act = Look.Chip(row, function()
        Tab()
        if row.its.profile then
            Profiles.Switch(row.its.name)
        else
            ACTS[row.its.key].Do()
        end
        ns.Redraw()
    end, function()
        local act = ACTS[row.its.key]
        return act and act.tip and { act.tip, long = true } or nil
    end)
    row.pick = Controls.Switch(row, Look.PLAIN, function(size)
        Tab()
        ns.Resize(size)
        ns.Redraw()
    end, nil, 16)
    -- Where it stands, of one that was found: a click leads there.
    row.place = Controls.Word(row, Look.SMALL, function()
        Tab()
        Lead(row.where, row.its.group and row.its.group.key, row.its.key)
        ns.Redraw()
    end, function() return { W.GO_THERE } end)
    rows[i] = row
    return row
end

-- The letters that were looked for, in gold: where a word of the text begins with them.
local function Marked(text, sought)
    if not sought then return text end
    local low, at, out, held = text:lower(), {}, "", ""
    for word in Character.Plain(sought):gmatch("%S+") do
        local a, b = low:find(word, 1, true)
        while a do
            if a == 1 or word:find("[\128-\255]") or low:find("^[%s%p]", a - 1) then
                for n = a, b do at[n] = true end
            end
            a, b = low:find(word, b + 1, true)
        end
    end
    for n = 1, #text + 1 do
        if at[n] then
            held = held .. text:sub(n, n)
        else
            if held ~= "" then out, held = out .. Look.Signed(held, Look.GOLD), "" end
            out = out .. text:sub(n, n)
        end
    end
    return out
end

-- One switch, or what else can be set. x, y: its ground's left and its top; wide: from its box to its right end; found:
-- { what is looked for, its place in words, its part }. How high it is.
local function Put(number, its, x, y, wide, found)
    local row, tick, right, sought = rows[number] or Row(number), IsSwitch(its), wide, found and found[1]
    local on, act = tick and On(its), its.profile and { Word = function() return its.used and W.IN_USE or W.USE_IT end,
        Dim = function() return its.used end } or ACTS[its.key]
    row.its = its
    if tick then row.box.Put(BEFORE, ONE, on and "on" or "off") else row.box.Hide() end
    local word = act and act.Word()
    if word then
        row.act.Put(word, "RIGHT", BEFORE + wide, HIGH / 2, { least = 62, pad = 10 })
        Look.Dim(row.act, act.Dim ~= nil and act.Dim())
        right = right - row.act.wide - 10
    else
        row.act:Hide()
    end
    if its.key == "size" then
        local list = {}
        for i, size in ipairs(ns.Window.Sizes()) do list[i] = { size, ("%.0f%%"):format(size * 100) } end
        right = right - REACH
        right = right - row.pick.Put(list, ns.Window.Size(), "RIGHT", BEFORE + right, ONE + 1) - 10
    else
        row.pick.Hide()
    end
    row.place:SetShown(found ~= nil)
    if found then
        row.where = found[3]
        right = right - row.place.Put(found[2], BEFORE + right, ONE, "RIGHT", Look.COLD) - 14
    end
    Look.Say(row.name, Marked(its.name, sought), "LEFT", BEFORE + WORDS, ONE, right - WORDS, 11)
    -- What is off is an empty box, and quieter; it is not grayed out, as it can be clicked.
    Look.Tone(row.name, (on or not tick) and Look.CREAM or Look.COLD)
    local high = its.key == "size" and 32 or LOW
    if its.line then
        local last = row.does.Put(Marked(its.line, sought), BEFORE + WORDS, TWO, (word and right or wide) - WORDS, MORE)
        for _, line in ipairs(row.does) do Look.Tone(line, tick and not on and Look.GRAY or its.tone or Look.COLD) end
        high = last + HIGH - TWO
    else
        row.does.Hide()
    end
    Look.Place(row, x, y, wide + BEFORE, high)
    row.Ground(wide + BEFORE, high, lit == its.key, false, 0.18)
    row:Show()
    return high
end

local function Word(number, text, y)
    heads[number] = heads[number] or Look.Write(pane.content, Look.SMALL, Look.COLD)
    Look.Say(heads[number], text, "LEFT", BEFORE, y + ONE - 1)
end

-- Those of a group. How many rows and small words that takes, how high all of it is, and where the one he was led to is.
local function DrawSwitches(group)
    local number, small, y, at = 0, 0, 0, nil
    for _, its in ipairs(group.parts) do
        if its.word then
            if y > 0 then y = y + BREAK end
            small = small + 1
            Word(small, its.word, y)
            y = y + HEAD
        end
        -- Two to a line, but for a community, whose name may be long.
        local left = false
        for _, one in ipairs(its.list) do
            local half = its.two and not one.key:find("^club:")
            if left and not half then y, left = y + LOW, false end
            number = number + 1
            if one.key == lit then at = y end
            local high = Put(number, one, half and left and WIDE / 2 or 0, y, half and WIDE / 2 - 2 * BEFORE or WIDE)
            if not half or left then y = y + high end
            left = half and not left
        end
        if left then y = y + LOW end
    end
    return number, small, y, at
end

------------------------------------------------------------------ what is found

-- In all three parts: those whose name has it first, then those where only their line, their group or another word has.
local function Find()
    local sought, by = field.Sought(), { {}, {} }
    local function Try(its, where, place, rest)
        local how = Character.HasWords(its.name, sought) and 1
            or Character.HasWords(its.name .. " " .. (its.line or "") .. " " .. rest, sought) and 2
        if how then table.insert(by[how], { its = its, found = { sought, place, where } }) end
    end
    for _, group in ipairs(OfAddon()) do
        for _, its in ipairs(group.list) do Try(its, "addon", group.name, group.name .. " " .. (its.find or "")) end
    end
    for _, group in ipairs(OfGame()) do
        for _, its in ipairs(group.list) do Try(its, "game", W.IN_GAME:format(group.name), group.name) end
    end
    for _, its in ipairs(Profiles.List()) do
        local used = its.name == Profiles.Shown()
        Try({ key = "profile:" .. its.name, name = its.name, profile = true, used = used, line = used and W.PROFILE_USED
            or Profiles.Known(its.name) and W.PROFILE_OTHER or W.PROFILE_FRESH }, "profiles", W.SETTINGS.profiles,
            W.PROFILE_FIND)
    end
    for _, its in ipairs(by[2]) do table.insert(by[1], its) end
    return by[1]
end

------------------------------------------------------------------ the profiles

-- The field, where a name is written: for a new one (true), or anew for one.
local function Write(whose)
    writing = whose
    name:SetText(whose ~= true and whose or "")
    name:Show()
    name:SetFocus()
    if whose ~= true then name:HighlightText() end
    ns.Redraw()
end
function Written()
    if not writing then return end
    writing, name.tone = nil, nil
    name:Hide()
    name:ClearFocus()
    name:SetText("")
    ns.Soon(ns.Again)
end
local function Enter()
    local its = Profiles.Clean(name:GetText())
    if its == "" then return Written() end
    local new = writing == true
    if new and Profiles.Add(its) or writing and not new and Profiles.Rename(writing, its) then Written() end
end

local PLATES = { "use", "anew", "drop", "keep", "leave" }
local function Card(i)
    local row = CreateFrame("Frame", nil, pane.content)
    Controls.Ground(row)
    row.check = Look.Picture(row, Art.CHECK, "ARTWORK")
    row.name, row.does = Look.Write(row, Look.LARGE, Look.CREAM), Look.Write(row, Look.SMALL, Look.COLD)
    row.use = Look.Chip(row, function()
        if Profiles.Switch(row.profile) then Tab() end
        ns.Redraw()
    end)
    row.anew = Look.Chip(row, function() Write(row.profile) end)
    row.drop = Look.Chip(row, function()
        local its = row.profile
        ns.Dialog.Open(whole, { question = W.DELETE_ASK:format(its), list = {}, note = W.DELETE_NOTE, answer = W.DELETE },
            function() Profiles.Drop(its) end)
    end)
    row.keep, row.leave = Look.Chip(row, Enter), Look.Chip(row, Written)
    cards[i] = row
    return row
end

-- The rows, the one whose name is written anew with the field in the name's place; and under them the plate for a new one,
-- or the field for its name. How high all of it is.
local function DrawProfiles()
    local list = Profiles.List()
    for i, its in ipairs(list) do
        local row, used, now = cards[i] or Card(i), its.name == Profiles.Shown(), writing == its.name
        local y = (i - 1) * PROFILE
        row.profile = its.name
        Look.Place(row, BEFORE, y, WHOLE, PROFILE)
        row.Ground(WHOLE, PROFILE, used, i % 2 == 0)
        row.check:SetShown(used)
        Look.Around(row.check, 16, 15, 9)
        for _, key in ipairs(PLATES) do row[key]:Hide() end
        local right, gap, middle = WHOLE - 12, 6, PROFILE / 2
        if now then
            row.leave.Put(W.CANCEL, "RIGHT", right, middle, { least = 62, pad = 10 })
            row.keep.Put(W.SAVE, "RIGHT", right - row.leave.wide - gap, middle, { least = 62, pad = 10, lit = true })
            name.Put(BEFORE + 23, y + middle, NAME)
        else
            -- In the same place in every row; the one in use can not be deleted.
            row.drop.Put(W.DELETE, "RIGHT", right, middle, { least = 62, pad = 9 })
            row.anew.Put(W.RENAME, "RIGHT", right - row.drop.wide - gap, middle, { least = 72, pad = 9 })
            right = right - row.drop.wide - row.anew.wide - 2 * gap
            row.use.Put(W.USE_IT, "RIGHT", right, middle, { least = 62, pad = 9, lit = true })
            row.drop:SetShown(not used)
            row.use:SetShown(not used)
            right = right - (used and 0 or row.use.wide + gap)
        end
        Look.Say(row.name, its.name, "LEFT", 32, 15, right - 40, Look.PLAIN)
        Look.Tone(row.name, used and Look.BRIGHT or Look.CREAM)
        local does = used and W.PROFILE_USED or Profiles.Known(its.name) and W.PROFILE_OTHER or W.PROFILE_FRESH
        Look.Say(row.does, does, "LEFT", 32, 33, right - 40, 10)
        row.name:SetShown(not now)
        row.does:SetShown(not now)
        row:Show()
    end
    for i = #list + 1, #cards do cards[i]:Hide() end
    local y, new = #list * PROFILE + 30, writing == true
    add:SetShown(not new)
    add.keep:SetShown(new)
    add.leave:SetShown(new)
    if new then
        name.Put(BEFORE, y, NAME)
        add.keep.Put(W.CREATE, "LEFT", BEFORE + NAME + 8, y, { least = 62, pad = 10, lit = true })
        add.leave.Put(W.CANCEL, "LEFT", BEFORE + NAME + 14 + add.keep.wide, y, { least = 62, pad = 10 })
        -- Under the field: beside it there is no room for it.
        Look.Say(add.does, W.PROFILE_NEW, "LEFT", BEFORE, y + 26, WHOLE - BEFORE, 10)
        return y + 26 + ONE
    end
    add.Put(W.NEW_PROFILE, "LEFT", BEFORE, y, { least = 98, pad = 10 })
    Look.Say(add.does, W.PROFILE_NEW, "LEFT", BEFORE + add.wide + 12, y, WHOLE - BEFORE - add.wide - 12, 10)
    return y + Look.PLATE / 2 + 2
end
local function HideProfiles()
    for _, row in ipairs(cards) do row:Hide() end
    for _, piece in ipairs({ add, add.keep, add.leave, add.does, name }) do piece:Hide() end
end

------------------------------------------------------------------ all of them at once

-- Whether what "Turn all on" did can be taken back: in the profile it was done in, with nothing changed since. What it did
-- is kept with the character (char.undo: the profile, what all and what he alone had before, what all had after it).
local function Undo()
    local undo = ns.char.undo
    return undo ~= nil and undo[1] == Profiles.Used() and undo[4] == GameSettings.Print()
end

-- All of the game's on; or, once that was done and nothing else since, back to what they held before.
local function TurnAll()
    if not Free() then return end
    if Undo() then
        local undo = ns.char.undo
        ns.char.undo = nil
        GameSettings.Write(undo[2], undo[3])
        Ticked(false)
    elseif GameSettings.Left()[1] then
        local all, mine = GameSettings.Read()
        for _, its in ipairs(GameSettings.Left()) do GameSettings.Switch(its, true) end
        if GameSettings.Left()[1] then Character.Refuse(W.UNCHANGED) end
        ns.char.undo = { Profiles.Used(), all, mine, GameSettings.Print() }
        Ticked(true)
    end
    ns.Redraw()
end

-- The question before the addon's own are as they came: each of those that change, with its group.
local function Back()
    local list, changed = {}, Switches.Changed()
    for i, key in ipairs(changed) do
        list[i] = { name = Own(key).name, key = W.SWITCH_GROUPS[Switches.Group(key).key][1] }
    end
    if #list > ASKED then
        list[ASKED] = { name = W.MORE_OF_THEM:format(#list - ASKED + 1) }
        for i = #list, ASKED + 1, -1 do list[i] = nil end
    end
    ns.Dialog.Open(whole, { question = #changed == 1 and W.DEFAULTS_ASK_ONE or W.DEFAULTS_ASK:format(#changed), list = list,
        note = W.DEFAULTS_NOTE, answer = W.PUT_BACK }, function()
            Switches.Reset()
            Ticked(true)
            ns.Redraw()
        end)
end

------------------------------------------------------------------ the page

function SettingsPage.Make(window)
    whole = window
    page = ns.Stage.Page(window)
    title = Look.Write(page.caption, Look.BIG, Look.GOLD)
    words, note = Look.Lines(page.caption, Look.PLAIN, Look.CREAM), Look.Lines(page.caption, Look.SMALL, Look.COLD)
    parts = Controls.Switch(page, Look.PLAIN, function(key)
        Tab()
        Lead(key)
        ns.Redraw()
    end, function(key) return { W.SETTINGS[key], W.SETTINGS_TIPS[key], long = true } end)
    field = Controls.Search(page, LETTERS, function() return { W.SEARCH_ALL, W.SEARCH_ALL_TIP, long = true } end, function()
        top = true
        if field.Sought() then
            lit = nil
            Written()
        end
        ns.Soon(ns.Again)
    end)
    bar = Look.Flat(page, "ARTWORK", 0, Look.WHITE, 0.10)
    none = Look.Write(page, Look.PLAIN, Look.GRAY)
    pane = ns.ScrollPane.New(page, X - BEFORE, WIDE + BEFORE, WHEEL, function() end)
    foot = Look.Chip(page, function() if part == "game" then TurnAll() else Back() end end, function()
        if part == "addon" then return { W.DEFAULTS, W.DEFAULTS_TIP, long = true } end
        return { Undo() and W.UNDO or W.ALL_ON, Undo() and W.ALL_ON_UNDO or W.ALL_ON_TIP, long = true }
    end)
    name = Controls.Field(pane.content, Profiles.LONGEST, 9, nil, Enter)
    name:SetFrameLevel(pane.content:GetFrameLevel() + 3)        -- over the rows, one of which it stands in
    ns.Script(name, "OnTextChanged", function()
        local its = Profiles.Clean(name:GetText())
        name.tone = its ~= "" and Profiles.Taken(its, writing) and Look.RED or nil
        name.Light()
    end)
    ns.Script(name, "OnEscapePressed", Written)
    name:Hide()
    add = Look.Chip(pane.content, function() Write(true) end)
    add.keep, add.leave = Look.Chip(pane.content, Enter), Look.Chip(pane.content, Written)
    add.does = Look.Write(pane.content, Look.SMALL, Look.COLD)
end

function SettingsPage.Draw()
    local sought, list, group = field.Sought(), {}, nil
    for i, key in ipairs(PARTS) do list[i] = { key, W.SETTINGS[key] } end
    parts.Put(list, not sought and part or nil, "LEFT", Look.LEFT, LINE)
    field.Stand(Look.RIGHT, LINE)

    list = not sought and Groups(part) or {}
    for _, its in ipairs(list) do if its.key == open[part] then group = its end end
    group = group or list[1]
    if group then open[part] = group.key end
    DrawGroups(list)
    bar:SetShown(group ~= nil)
    Look.Place(bar, BAR, TOP, 1, END - TOP - 6)

    -- The switches, the profiles, or what is found.
    local number, small, long, at = 0, 0, 0, nil
    pane.Wide(group and X - BEFORE or LIST - BEFORE, (group and WIDE or WHOLE) + BEFORE)
    if group then
        number, small, long, at = DrawSwitches(group)
    elseif sought then
        for i, its in ipairs(Find()) do
            number, long = i, long + Put(i, its.its, 0, long, WHOLE - 8, its.found)
        end
    end
    none:SetShown(sought ~= nil and number == 0)
    if sought and number == 0 then Look.Say(none, W.NO_SETTING, "LEFT", Look.LEFT, TOP + ONE) end
    for i = number + 1, #rows do rows[i]:Hide() end
    for i = small + 1, #heads do heads[i]:Hide() end
    local all = part == "profiles" and not sought
    if all then long = DrawProfiles() else HideProfiles() end
    local high = END - TOP
    pane.Put(TOP, high)
    -- The one he was led to is in view; so is the field for a new profile's name.
    local down = top and 0 or nil
    if top and at and at + HIGH > high then down = at + HIGH - high / 2 end
    if all and writing == true then down = long end
    pane.Set(long, down)
    top = false

    -- Under the groups: the game's settings all on, or the addon's as they came, where any are not.
    local plate = nil
    if part == "game" then plate = Undo() and W.UNDO or GameSettings.Left()[1] and W.ALL_ON
    elseif Switches.Changed()[1] then plate = W.DEFAULTS end
    if group and plate then foot.Put(plate, "LEFT", LIST, FOOT, { least = 98, pad = 10 }) else foot:Hide() end

    -- On the stage.
    local its, about = W.SETTINGS[part], part == "profiles" and W.PROFILE_TIP or W.SETTINGS_TIPS[part]
    if group then its, about = group.name, group.tip end
    if sought then its, about = W.SEARCHED, W.SEARCHED_TIP end
    Look.Say(title, its, "LEFT", Look.SIDE, TITLE, Look.END - Look.SIDE, Look.LARGE)
    local y = words.Put(about, Look.SIDE, SAID, Look.END - Look.SIDE, STEP)
    note.Put(group and group.game and W.IN_PROFILE:format(Profiles.Shown()) or "", Look.SIDE, y + NOTE, Look.END - Look.SIDE,
        STEP - 4)
end

function SettingsPage.Stage()
    return { x = 234, y = 410, high = 300, ride = true, mount = { 432, 376 }, top = TITLE }
end

function SettingsPage.Show(on)
    page.Turn(on)
    if not on then SettingsPage.Off() end
end

-- What was begun or looked for is done with as the page is left.
function SettingsPage.Off()
    Written()
    if field and field:GetText() ~= "" then field:SetText("") end
    if field then field:ClearFocus() end
    lit = nil
    ns.CardSpot.Off()
end

-- One of the addon's own, by its key, to be lit as the page opens, in its group.
function SettingsPage.Pick(key) Lead("addon", Switches.Group(key).key, key) end

ns.Pages.Add(SettingsPage, { key = "settings", menu = 100, stays = true })

-- Its pieces, for the tests.
function SettingsPage.Parts()
    return { page = page, caption = page.caption, parts = parts, field = field, groups = groups, rows = rows, heads = heads,
        cards = cards, add = add, name = name, pane = pane, none = none, foot = foot, title = title, words = words,
        note = note, part = part, open = open[part], Lead = Lead, Back = Back }
end
