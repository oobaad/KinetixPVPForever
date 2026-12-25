local _, ns = ...

-- The macros of the list (MacroList.lua) as they are for this character now: with the names of his own weapons, trinket,
-- bandage and mount in them, and which of them stand among the game's own macros already, whoever made them; making one
-- there, and bringing up to date those that were made here.

local MacroMaker = {}
ns.MacroMaker = MacroMaker
local W, Game, Character, Weapons = ns.W, ns.Game, ns.Character, ns.Weapons

local MOST, LONGEST = 255, 16                       -- so many letters a macro holds, and its name
local QUESTION = 134400                             -- the picture that tells the game to show that of what the macro does

-- The bandages, the best first; and the trinkets that free him, his side's of today before the older ones of the classes.
local BANDAGES = { 14530, 14529, 8545, 8544, 6451, 6450, 3531, 3530, 2581, 1251 }
local INSIGNIAS = { { 274444, 18834, 18845, 18846, 18849, 18850, 18851, 18852, 18853 },
    { 274445, 18854, 18856, 18857, 18858, 18859, 18862, 18863, 18864 } }
local FREES = {}
for _, list in ipairs(INSIGNIAS) do
    for _, id in ipairs(list) do FREES[id] = true end
end
-- The level from which on some things can be used: potions, soulstones, rage, runes, poisons and the trinkets of today. A
-- bandage and a grenade ask for skill instead: about the level one has it at.
local FROM = { [17348] = 45, [13446] = 45, [17349] = 35, [3928] = 35, [18839] = 35, [1710] = 21, [929] = 12, [858] = 3,
    [16896] = 60, [16895] = 50, [16893] = 40, [16892] = 30, [5232] = 18, [13442] = 46, [5633] = 25, [5631] = 4,
    [13444] = 49, [13443] = 41, [6149] = 31, [3827] = 22, [3385] = 14, [2455] = 5, [20520] = 45, [12662] = 45,
    [8928] = 60, [8927] = 52, [8926] = 44, [6950] = 36, [6949] = 28, [6947] = 20, [20844] = 60, [8985] = 54, [8984] = 46,
    [2893] = 38, [2892] = 30, [3776] = 50, [3775] = 20, [10922] = 56, [10921] = 48, [10920] = 40, [10918] = 32, [9186] = 52,
    [6951] = 38, [5237] = 24,
    [274444] = 60, [274445] = 60 }
local ABOUT = { [14530] = 55, [14529] = 50, [8545] = 45, [8544] = 40, [6451] = 35, [6450] = 30, [3531] = 25, [3530] = 20,
    [2581] = 10, [15993] = 50 }

-- Whether the line /startattack is in those that hit: as the player has it, and he has it on to begin with. Who fights with
-- spells has none of them. Who can hide has it only while he does not: a swing from there would give him away before his
-- opener.
local CASTS = { MAGE = true, WARLOCK = true, PRIEST = true }
local HIDES, MELD = { ROGUE = true, DRUID = true }, 20580
function MacroMaker.Hits() return not CASTS[Character.Class()] end
function MacroMaker.Attack() return ns.char.attack ~= false end
local function Swings() return MacroMaker.Hits() and MacroMaker.Attack() end
local function Swing() return (HIDES[Character.Class()] or Character.Knows(MELD)) and "/startattack [nostealth]"
    or "/startattack" end

------------------------------------------------------------------ what they are for him now

-- The first of these items he wears; else the first he has with him and can use; else the first he could at his level.
local function First(list)
    local level = Character.Level()
    local function Ready(id) return level >= (FROM[id] or 0) and Character.Carries(id) end
    local function Fits(id) return level >= (FROM[id] or ABOUT[id] or 0) end
    for _, Is in ipairs({ Character.Wears, Ready, Fits }) do
        for _, id in ipairs(list) do
            if Is(id) then return id end
        end
    end
    return list[#list]
end
-- That of the several in a text; nil where there are none.
local function Best(text)
    local ids = {}
    for id in (text:match("{best:([%d,]+)}") or ""):gmatch("%d+") do ids[#ids + 1] = tonumber(id) end
    return ids[1] and First(ids)
end

-- What the texts leave open, by its word: items, by their numbers; what is written there as it is; and the pictures of
-- those that have one of their own.
local function Words()
    local items, shoots, mount = Weapons.Now(), Character.Shoots(), ns.Mounts.Ridden() or ns.EMPTY
    items.bandage, items.insignia = First(BANDAGES), First(INSIGNIAS[Game.Alliance() and 2 or 1])
    local icons = { mount = mount.icon or QUESTION }
    for i = 1, 2 do
        local id = Character.Trinket(i)
        icons["trinket" .. i] = id and Character.ItemIcon(id) or QUESTION
    end
    return items, { shields = Character.Shields(), bear = Character.SpellName(Character.Knows(9634) and 9634 or 5487),
        mount = mount.name,
        shoot = shoots and Character.SpellName(shoots) }, icons
end

-- What stands for a whole line or more: the stones that heal, the best first; the trinket that is not the one that frees
-- him; and a druid's form taken anew, whichever of them he is in.
local STONES = { 9421, 5510, 5509, 5511, 5512 }
local FORMS = { { 1, 5487 }, { 2, 1066 }, { 3, 768 }, { 4, 783 } }   -- as the game numbers them for who has them all
local BEARS = { [5487] = true, [9634] = true }                       -- either bear is the first, whichever he has
local function Lines()
    local stones, forms, told = {}, {}, Character.Forms()
    for i, id in ipairs(STONES) do stones[i] = "/use {item:" .. id .. "}" end
    for i, its in ipairs(told[1] and told or FORMS) do
        forms[i] = ("[form:%d] !{%s}"):format(its[1], BEARS[its[2]] and "bear" or its[2])
    end
    return { ["{stones}"] = table.concat(stones, "\n"), ["{use}"] = "/use " .. (FREES[Character.Trinket(2) or 0] and 13
        or 14),
        ["{forms}"] = "/cast " .. table.concat(forms, "; "), ["{group}"] = Character.Speaks() }
end
-- The number the game has a form under: he may have one more or less than others.
local function Form(id)
    for _, its in ipairs(Character.Forms()) do
        if its[2] == id or BEARS[id] and BEARS[its[2]] then return its[1] end
    end
    for _, its in ipairs(FORMS) do
        if its[2] == id then return its[1] end
    end
end

-- A text with what it leaves open filled in; nil where he has not got what it wants, or where it is longer than a macro is.
local function Fill(text, items, words)
    local whole = true
    text = text:gsub("{([?!])(%d+)}([^\n]*\n?)", function(how, id, line)
        return Character.Knows(tonumber(id)) == (how == "?") and line or ""
    end)
    text = text:gsub("{best:[%d,]+}", function(list) return "{item:" .. Best(list) .. "}" end)
    text = text:gsub("{%a+}", Lines()):gsub("{n:(%d+)}", function(id) return Form(tonumber(id)) end)
    text = text:gsub("{rank:(%d+):(%d+)}", function(id, rank) return Character.Rank(tonumber(id), tonumber(rank)) end)
    if Swings() then
        text = text:gsub("{attack}", Swing()):gsub("{auto}", "/cast !{75}")
    else
        text = text:gsub("{attack}[^\n]*\n?", ""):gsub("\n?{auto}", "")
    end
    text = text:gsub("\n$", "")
    local filled = text:gsub("{(.-)}", function(word)
        local id = items[word] or tonumber(word:match("^item:(%d+)$"))
        local its = id and (Character.ItemName(id) or "item:" .. id) or words[word] or Character.SpellName(tonumber(word))
        whole = whole and its ~= nil
        return its or ""
    end)
    return whole and #filled <= MOST and filled or nil
end

-- A text without what makes no difference between two that do the same: the tooltip they ask for, spaces, large letters and
-- the weapon set swinging, but for those that are there only for that (plain).
local function Bare(text, plain)
    local parts = {}
    for line in text:gmatch("[^\n]+") do
        line = line:gsub("%s", ""):lower()
        if line ~= "" and not line:match("^#show") and (plain or not line:match("^/startattack")) then
            parts[#parts + 1] = line
        end
    end
    return table.concat(parts, "\n")
end

-- Whether he has learned an ability, or all of several.
local function Learned(its)
    for _, id in ipairs(type(its) == "table" and its or { its }) do
        if id > 0 and not Character.Knows(id) then return false end
    end
    return true
end

-- The name of the ability a macro can stand for on a key; nil for one that does something else, or does it to the focus.
local function Stands(its)
    if its.extra or its.still or its.item or type(its[3]) ~= "number" or its[4]:find("@focus") then return nil end
    return Character.SpellName(its[3])
end

-- The ability one shows, by its number: of several the first he has learned; 0 for none.
local function Shows(its)
    local id = its[3]
    if id == "shoot" then return Character.Shoots() or 0 end
    if type(id) == "number" then return id end
    for _, one in ipairs(id) do
        if Character.Knows(one) then return one end
    end
    return id[#id]
end

-- A name as long as a macro's may be, with room left for so many more letters; never through the middle of one.
local function Short(name, more)
    while #name > LONGEST - (more or 0) do name = name:gsub("[%z\1-\127\194-\244][\128-\191]*$", "", 1) end
    return name
end

-- Every macro there is for him, in the order of the list: { name, group (what it is for), text, icon (a picture), id (the
-- ability it shows), known, from (the level it wants, where he has not got there), still, basic, ability (what it can stand
-- for), made (the one in the game's list that does the same: Character.Macros) } each. And those that are nothing but their
-- ability while he does not want /startattack. One of his class takes the place of the one everybody has. Of those that are
-- for one half of the window alone only that half's which is in view; both: all of them.
function MacroMaker.List(both)
    local all, idle, list, half = {}, {}, ns.MacroList, ns.Pve() and "pve" or "pvp"
    local items, words, icons = Words()
    local there, whole, his, level = {}, {}, {}, Character.Level()
    for _, its in ipairs(Character.Macros()) do
        local bare, full = Bare(its.body), Bare(its.body, true)
        there[bare], whole[full] = there[bare] or its, whole[full] or its
    end
    for _, part in ipairs({ list[Character.Class()] or ns.EMPTY, list.ALL }) do
        for _, its in ipairs(part) do
            local id = Shows(its)
            local known, name = Learned(its.knows or id), Short(its[2] or Character.SpellName(id) or "")
            local text = (both or (its.half or half) == half) and not his[name]
                and (Fill(its[4], items, words) or its[5] and Fill(its[5], items, words))
            if text and (known or not its.talent and not its.plain) then
                local item, ability = its.item == "best" and Best(its[4]) or items[its.item] or its.item, Stands(its)
                local from = its.from and level < its.from and its.from or nil
                local icon = type(its.still) == "number" and its.still or icons[its.item]
                    or type(item) == "number" and Character.ItemIcon(item) or Character.SpellIcon(id)
                local made
                if its.plain then made = whole[Bare(text, true)] else made = there[Bare(text)] end
                local to = its.plain and not Swings() and idle or all
                his[name] = true
                to[#to + 1] = { name = name, group = half == "pve" and its.pve or its[1], text = text, icon = icon, id = id,
                    known = known and not from, from = from, still = its.still ~= nil, ability = ability, made = made,
                    basic = its.basic == true or its.basic == half or its.basic == nil and ability ~= nil }
            end
        end
    end
    return all, idle
end

------------------------------------------------------------------ among the game's own

-- Whether one in the game's list is this character's alone: of his own, or made among those of all his characters as he had
-- no room left (MacroMaker.Uses) and used by no other.
local function Alone(macro)
    if macro.own then return true end
    local who, his, me, first = ns.db.common[macro.name], false, ns.Share.Me(), ns.Game.Name()
    for name in pairs(who or ns.EMPTY) do
        if name ~= me and name ~= first then return false end
        his = true
    end
    return his
end

-- One made here before, and not changed by the player since: its number, and its text. One that another of his characters
-- may use is left as it is.
local function Older(its, macros)
    local text = ns.char.macros[its.name]
    for _, macro in ipairs(text and (macros or Character.Macros()) or ns.EMPTY) do
        if macro.body == text and Alone(macro) then return macro.number, text end
    end
end

-- Whether one has to be made anew, which takes room in the game's list.
function MacroMaker.IsNew(its) return not its.made and not Older(its) end

-- Its name there: no two have the same, as a bar tells its macros by their names alone.
local function Name(name)
    local taken, free, n = {}, name, 1
    for _, macro in ipairs(Character.Macros()) do taken[macro.name] = true end
    while taken[free] do
        n = n + 1
        free = Short(name, #tostring(n) + 1) .. " " .. n
    end
    return free
end

-- The game's own window for macros forgets what is being written in it as one is changed or made, and keeps it as the window
-- closes: it is closed before.
local function Shut()
    if MacroFrame and MacroFrame:IsShown() then HideUIPanel(MacroFrame) end
end

-- One made among those of all his characters, as this one had no room for more of his own, may stand on another one's bars
-- by now: who uses it is kept with its name (ns.db.common), so that it goes with the last of them alone. Of one made before
-- that was kept nobody knows, and it stays. new: it has just been made. Whether it is one of them.
function MacroMaker.Uses(called, new)
    local common, me = ns.db.common, ns.Share.Me()
    if new then common[called] = {} end
    if common[called] and me then common[called][me] = true end
    return common[called] ~= nil
end
local function IsLast(called)
    local who = ns.db.common[called]
    if not who then return false end
    -- (0.12.0 kept him by his first name alone.)
    who[ns.Share.Me() or ""], who[ns.Game.Name() or ""] = nil, nil
    if next(who) then return false end
    ns.db.common[called] = nil
    return true
end

-- Its number in the game's list: the one there already, else the one made here before, brought up to date, else a new one,
-- and then, or where it was made for another of his characters, its name there too. nil and why, where the game has no room
-- for it or does not make it. Not in a fight.
function MacroMaker.Ready(its)
    local made = its.made
    if made then
        if made.own or not MacroMaker.Uses(made.name) then return made.number end
        ns.char.macros[its.name] = made.body
        return made.number, nil, made.name
    end
    Shut()
    local number, full, name = Older(its), false, nil
    if number then
        number = Character.Change(number, its.text)
    else
        name = Name(its.name)
        number, full = Character.Make(name, its.still and its.icon or QUESTION, its.text)
    end
    if not number then return nil, full and W.FULL_MACROS or W.NO_MACRO end
    if name and not Character.IsOwn(number) then MacroMaker.Uses(name, true) end
    ns.char.macros[its.name] = its.text
    return number, nil, name
end

-- All that were made here and not changed by the player, brought up to date: with the weapon he uses now, with /startattack
-- or without it. clicked: the player has asked for it; else only as he wants it (Switches.lua: "auto:macros"). In a fight
-- the game forbids it, and while he has its window for macros open he may be writing in that: then it is done after the
-- fight, or with the next one.
local late, nameless = false, false
function MacroMaker.Renew(clicked)
    if not (clicked or ns.Wants("auto:macros")) then return end
    late = ns.InFight() or not clicked and MacroFrame ~= nil and MacroFrame:IsShown() == true
    if late then return end
    nameless = false
    local macros = Character.Macros()
    for _, list in ipairs({ MacroMaker.List(true) }) do
        for _, its in ipairs(list) do
            local number, text = Older(its, macros)
            -- Of an item whose name the game has yet to ask for there is only its number, for a moment.
            if number and text ~= its.text then
                if its.text:find("item:%d") then
                    nameless = true
                else
                    Shut()
                    if Character.Change(number, its.text) then ns.char.macros[its.name] = its.text end
                end
            end
        end
    end
end
ns.On({ "PLAYER_REGEN_ENABLED" }, function() if late then ns.Soon(MacroMaker.Renew) end end)

-- And whenever what is in them may be another: he has learned something, has a form more, wears other things, has used up
-- his bandages, his party is a raid by now, or the game has the name it was asked for. Many of these come at once, and one
-- with each thing he picks up: it is done some time after the first of them.
local PAUSE, waiting, speaks = 3, false, nil
ns.On({ "SPELLS_CHANGED", "UPDATE_SHAPESHIFT_FORMS", "PLAYER_LEVEL_UP", "PLAYER_EQUIPMENT_CHANGED", "BAG_UPDATE_DELAYED",
    "SPELL_TEXT_UPDATE", "GET_ITEM_INFO_RECEIVED", "GROUP_ROSTER_UPDATE" }, function(event)
    if waiting or not ns.char or not next(ns.char.macros) then return end
    if event == "GROUP_ROSTER_UPDATE" then
        local now = Character.Speaks()
        if now == speaks then return end
        speaks = now
    end
    if event == "GET_ITEM_INFO_RECEIVED" and not nameless then return end
    waiting = true
    ns.After(PAUSE, function()
        waiting = false
        MacroMaker.Renew()
    end)
end)

-- One that was made here, by its name in this list and the one it got in the game's, taken out of that again; not where the
-- player has changed it since, or another of his characters uses it.
function MacroMaker.Drop(name, called)
    for _, macro in ipairs(Character.Macros()) do
        if macro.name == called and macro.body == ns.char.macros[name] then
            if macro.own or IsLast(called) then
                Shut()
                Character.Delete(macro.number)
                ns.char.macros[name] = nil
            end
            return
        end
    end
end

-- Whether a macro stands on a bar, on those there are now or those of any of his profiles.
function MacroMaker.OnBars(name)
    local all = { ns.ActionBars.Read() or ns.EMPTY }
    for _, its in pairs(ns.char.profiles) do
        for spec = 1, 2 do
            -- Those of the one in use are read above: what is kept of them is older.
            local mine = its[spec]
            if mine and mine.bars and mine ~= ns.Profiles.Mine() then all[#all + 1] = mine.bars end
        end
    end
    for _, places in ipairs(all) do
        for _, word in pairs(places) do
            if ns.ActionBars.Called(word) == name then return true end
        end
    end
    return false
end

-- One of those of all characters may have come to his bars by the player's own hand: as he leaves, it is kept that he uses
-- it.
ns.On({ "PLAYER_LOGOUT" }, function()
    for called in pairs(ns.char and ns.db.common or ns.EMPTY) do
        if MacroMaker.OnBars(called) then MacroMaker.Uses(called) end
    end
end)
