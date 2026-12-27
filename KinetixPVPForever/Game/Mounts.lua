local _, ns = ...

-- The mounts, out of the game's own journal: those the character has, and the ones of PVP he has yet to earn. One of them is
-- the one picked, and he is seen on it, beside it, or without it (Figure.lua).

local Mounts = {}
ns.Mounts = Mounts
local Game, Character, Number = ns.Game, ns.Character, ns.Number
local Text = Game.Text

-- The mounts of PVP, by their numbers in the journal: the Horde's, then the Alliance's. Those of the ranks, and Alterac
-- Valley's. And the item each is got as.
local PVP = { { 82, 76, 79, 80, 108 }, { 75, 78, 81, 77, 109 } }
-- Whose each of the first four is, by the numbers of the races in the same order; and the rank those come with.
local RACES = { { 2, 6, 8, 5 }, { 1, 3, 4, 7 } }
Mounts.RANK = 11
local ITEMS = { [82] = 18245, [76] = 18247, [79] = 18246, [80] = 18248, [108] = 19029, [75] = 18241, [78] = 18244,
    [81] = 18242, [77] = 18243, [109] = 19030 }
-- The ways he can be seen with one; on foot, without it, where none of these is picked.
local WAYS = { ride = true, beside = true }

local mine, earn, by                                -- those he has, the others, and all by their numbers; nil: not read yet

-- What the journal knows of one; nil where that is nothing, or where the game itself would not show him on it.
local function Read(id)
    local journal = C_MountJournal
    local ok, name, spell, icon, _, _, _, favorite, _, _, hidden, has = pcall(journal.GetMountInfoByID, id)
    local its = { pcall(journal.GetMountInfoExtraByID, id) }
    name, spell = Text(name), Number(spell)
    if not (ok and its[1] and name and spell) or hidden == true or its[5] == true or its[10] == true then return nil end
    local display = Number(its[2])
    if not display then
        local all = Game.Ask(journal.GetMountAllCreatureDisplayInfoByID, id)
        display = type(all) == "table" and type(all[1]) == "table" and Number(all[1].creatureDisplayID) or nil
    end
    if not display then return nil end
    return { id = id, name = name, spell = spell, icon = Number(icon), mine = has == true, favorite = favorite == true,
        display = display, item = ITEMS[id], seat = Number(its[8]), kit = Number(its[9]) }
end

-- His own, those he marked as favorites in the journal before the rest, by their names; and the others in their own order.
local function Fill()
    mine, earn, by = {}, {}, {}
    if not C_MountJournal then return end
    for _, id in ipairs(Game.Ask(C_MountJournal.GetMountIDs) or ns.EMPTY) do
        local its = Read(id)
        if its and its.mine then mine[#mine + 1], by[id] = its, its end
    end
    table.sort(mine, function(a, b)
        if a.favorite ~= b.favorite then return a.favorite end
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    for _, id in ipairs(PVP[Game.Alliance() and 2 or 1]) do
        local its = not by[id] and Read(id)
        if its then earn[#earn + 1], by[id] = its, its end
    end
end

-- Both lists: { id, name, spell, icon, mine, favorite, display (how it looks, by the game's number), item (the one it is got
-- as, for those of PVP), seat and kit (how he sits on it) } each.
function Mounts.Lists()
    if not mine then Fill() end
    return mine, earn
end

-- The one picked, else the first there is; nil where the journal has none.
function Mounts.Picked()
    local own, others = Mounts.Lists()
    return by[ns.char.mount] or own[1] or others[1]
end

-- The one of his own race that comes with that rank; nil where the journal has it not.
function Mounts.OfRace()
    local side, race = Game.Alliance() and 2 or 1, Game.Body()
    Mounts.Lists()
    for i, one in ipairs(RACES[side]) do
        if one == race then return by[PVP[side][i]] end
    end
end

-- How he is seen with it: "ride", "beside", nil for on foot.
function Mounts.Way() return WAYS[ns.char.way] and Mounts.Picked() and ns.char.way or nil end

-- Another one picked, or another way to be seen with it.
function Mounts.Pick(id, way)
    ns.char.mount, ns.char.way = id, WAYS[way] and way or nil
end

-- The one a macro calls: the one picked, where he has that, else the first of his; { name, icon }, nil for none.
function Mounts.Ridden()
    local its = Mounts.Picked()
    if not (its and its.mine) then its = mine[1] end
    return its and { name = Character.SpellName(its.spell) or its.name, icon = its.icon } or nil
end

-- Read again: there may be a new one.
function Mounts.Renew() mine = nil end
ns.On({ "NEW_MOUNT_ADDED", "PLAYER_ENTERING_WORLD" }, function()
    Mounts.Renew()
    ns.Soon(ns.Again)
end)
