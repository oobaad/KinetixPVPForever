local _, ns = ...

-- The challenges of the window's other half: dungeons and raids. How they work, and how far he is told to others, is in
-- Feats.lua and Delve.lua; here is what they are, and how far he is with each: by the game's own count of every last boss he
-- ever killed, where it has one, else by his runs, which are written down since version 2.0.0.

local Feats, Game, Dungeons, Count = ns.Feats, ns.Game, ns.Dungeons, ns.Count

local TOP = 52                          -- the dungeons for the highest level are those nobody is meant to enter below this
-- In this order they are told to others: a new one comes after the last, and none is ever taken out or moved.
local LIST = {
    { key = "cleared", kind = "dungeon", steps = { 10, 50, 100, 250, 500 } },
    { key = "kinds", kind = "dungeon", steps = { 5, 10, 15, 20, 30 } },
    { key = "top", kind = "dungeon", steps = { 1, 3, 5, 7, 9 } },
    { key = "flawless", kind = "dungeon", steps = { 1, 5, 10, 25, 50 }, log = true },
    { key = "full", kind = "dungeon", steps = { 1, 5, 10, 25, 50 }, log = true },
    { key = "day", kind = "dungeon", steps = { 2, 3, 5, 7, 10 }, log = true },
    { key = "bosses", kind = "raid", steps = { 5, 25, 50, 100, 250 }, log = true },
    { key = "heads", kind = "raid", steps = { 3, 6, 12, 18, 23 }, log = true },
    { key = "raids", kind = "raid", steps = { 1, 3, 5, 10, 25 } },
    { key = "guildruns", kind = "with", steps = { 5, 10, 25, 50, 100 }, log = true },
    { key = "people", kind = "with", steps = { 10, 25, 50, 100, 250 }, log = true },
    { key = "keys", kind = "hero", steps = { 1, 3, 5, 7, 10 } },
    { key = "epics", kind = "hero", steps = { 1, 4, 8, 12, 16 } },
    { key = "factions", kind = "hero", steps = { 1, 3, 5, 10, 15 } },
}
local EPICS, FACTIONS = 927, 377        -- the game's counts of the places he has worn an epic piece in, and of the most
                                        -- factions he was exalted with

local function Reckon(sum)
    for _, key in ipairs({ "cleared", "kinds", "top", "flawless", "full", "day", "bosses", "heads", "raids", "guildruns",
        "people", "keys" }) do sum[key] = 0 end
    for _, its in ipairs(Dungeons.LIST) do
        local many = Count.Cleared(its.key)
        if its.raid then
            sum.raids, sum.bosses = sum.raids + many, sum.bosses + Count.Bosses(its.key)
            sum.heads = sum.heads + ns.Delve.Killed(its)
        elseif many > 0 then
            sum.cleared, sum.kinds = sum.cleared + many, sum.kinds + 1
            if its.low >= TOP then sum.top = sum.top + 1 end
        end
    end
    local days, met = {}, {}
    for _, one in ipairs(Count.Runs()) do
        local its = one.key and Dungeons.Get(one.key)
        if one.cleared then
            for _, n in ipairs(one.run.with or ns.EMPTY) do
                sum.people, met[n] = sum.people + (met[n] and 0 or 1), true
            end
            if one.run.guild then sum.guildruns = sum.guildruns + 1 end
        end
        if one.cleared and its and not its.raid then
            if one.deaths == 0 then sum.flawless = sum.flawless + 1 end
            if one.dead >= one.of then sum.full = sum.full + 1 end
            days[one.run.day] = (days[one.run.day] or 0) + 1
            sum.day = math.max(sum.day, days[one.run.day])
        end
    end
    for _, its in ipairs(ns.Keys.All()) do sum.keys = sum.keys + (its.had and 1 or 0) end
    sum.epics, sum.factions = Game.Statistic(EPICS) or 0, Game.Statistic(FACTIONS) or 0
end

Feats.Add(LIST, { "dungeon", "raid", "with", "hero" }, Reckon)
