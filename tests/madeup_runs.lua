-- What the made-up game (madeup_game.lua) has of dungeons and raids: going into one and out again, each copy with a number of
-- its own that stands in the names of his own spells there, the fights with bosses, what drops, experience, what of the raids
-- is dead this week, and the role he and the others are down for. Names, and what each is given and hands back, are the
-- client's own (Blizzard_APIDocumentationGenerated: EncounterInfoDocumentation, InstanceDocumentation, UnitDocumentation;
-- its raid window for GetSavedInstanceInfo).
-- In the made-up game's figures (w.game): copy: the number of the copy he is in; role: what he is down for; xp: { have, of };
-- saves: { { map, name, left (seconds), dead: { a boss's name = true }, bosses: { names }, extended } }, what the game has him
-- saved to; noCopies: his spells' names do not tell the copy; places: { [a map] = its name } in the game's own tongue;
-- activities: { [a number] = { name, players, a short name } }.
-- For the tests: w.dungeon(map, copy): he goes into one, another copy each time unless one is named; w.out(zone): out of it;
-- w.casts(spell): he casts a spell; w.boss(id, name, seconds, left): a fight with a boss, won, or lost where left
-- says how much of its health remained; w.loots(id, worth, many, price): he gets something, so many of it, for each of
-- which a vendor gives so much copper; w.earns(copper): his gold goes up by that, or down; w.gains(xp): experience, a new
-- level with it; w.raidsAsked: how often the raids were asked for.
-- In w.game also: fallen: { [a name] = true }, who of his group is dead; of one of its members level: his (60).
local PLACES = { [389] = "Ragefire Chasm", [43] = "Wailing Caverns", [36] = "The Deadmines", [189] = "Scarlet Monastery",
    [229] = "Blackrock Spire", [230] = "Blackrock Depths", [289] = "Scholomance", [329] = "Stratholme", [429] = "Dire Maul",
    [109] = "The Temple of Atal'Hakkar", [349] = "Maraudon", [249] = "Onyxia's Lair", [2981] = "Hyjal Summit",
    [3052] = "The Barrow Deeps", [409] = "Molten Core", [2959] = "City of Dalaran", [9999] = "Somewhere Else" }
local KNOWN = dofile("tests/key_things.lua")
local RAIDS = { [249] = 40, [2981] = 20, [3052] = 10, [409] = 40 }

return function(w, env, g)
    g.copy, g.copies = g.copy or 0, g.copies or 7000
    g.xp = g.xp or { 0, 0 }
    w.raidsAsked = 0
    env.LOOT_ITEM_SELF, env.LOOT_ITEM_SELF_MULTIPLE = "You receive loot: %s.", "You receive loot: %sx%d."
    env.INSTANCE_RESET_SUCCESS = "%s has been reset."

    ------------------------------------------------------------------ where he is

    local Info, Zone = env.GetInstanceInfo, env.GetRealZoneText
    env.GetInstanceInfo = function()
        if not (g.inside and PLACES[g.inside.id] and not g.field) then return Info() end
        local map = g.inside.id
        return g.inside.name, g.inside.kind, 0, "", RAIDS[map] or 5, 0, false, map, 5, nil, false
    end
    env.GetRealZoneText = function(map)
        if map ~= nil then return g.places and g.places[map] or PLACES[map] or "" end
        return g.inside and g.inside.name or Zone()
    end
    local been = {}
    function w.dungeon(map, copy)
        if not copy then
            g.copies = g.copies + 1
            copy = g.copies
        end
        g.copy = copy
        if map then been[map] = true end
        w.travel({ name = g.places and g.places[map] or PLACES[map], kind = RAIDS[map] and "raid" or "party", id = map })
    end
    function w.out(zone) w.travel(zone or 1446) end
    -- Every dungeon he has been in can be reset, all of them at once: the game asks him first (w.resets). w.agrees(): he
    -- says yes to that, and it tells of each.
    env.RESET_INSTANCES = "Reset all instances"
    env.CanShowResetInstances = function() return next(been) ~= nil end
    env.StaticPopup_Show = function(which)
        if which ~= "CONFIRM_RESET_INSTANCES" then error("the game has no such question: " .. tostring(which)) end
        w.resets = true
    end
    function w.agrees()
        if not w.resets then error("nobody has asked him") end
        w.resets = nil
        for map in pairs(been) do
            if not RAIDS[map] then
                been[map] = nil
                w.fire("CHAT_MSG_SYSTEM", w.heard(env.INSTANCE_RESET_SUCCESS:format(env.GetRealZoneText(map))))
            end
        end
    end

    ------------------------------------------------------------------ his spells, and the fights with bosses

    -- A creature's name, in which that number stands too, is one of those the game keeps from addons.
    local Guid = env.UnitGUID
    env.UnitGUID = function(unit)
        return Guid(unit) or (unit == "target" or unit == "mouseover") and w.secret("Creature-0-4372-1-1-9019-0000001267") or nil
    end
    local casts = 0
    function w.casts(spell, unit)
        casts = casts + 1
        w.fire("UNIT_SPELLCAST_SUCCEEDED", unit or "player", ("Cast-3-4372-%d-%d-%d-00%08X"):format(g.inside and g.inside.id or 1,
            g.noCopies and 0 or g.copy, spell or 78, casts), spell or 78)
    end
    function w.boss(id, name, seconds, left)
        w.fire("ENCOUNTER_START", id, name, 1, 5)
        w.pass(seconds or 60)
        local status = { { creatureID = 1, creatureName = name, remainingHealthPercent = left or 0 } }
        if not left then w.fire("BOSS_KILL", id, name) end
        w.fire("ENCOUNTER_END", id, name, 1, 5, left and 0 or 1, status)
        if not left then
            for _, save in ipairs(g.saves or {}) do
                if g.inside and save.map == g.inside.id then save.dead[name] = true end
            end
        end
    end

    ------------------------------------------------------------------ what he gets

    local worths, prices = {}, {}
    local Quality, Told = env.C_Item.GetItemQualityByID, env.C_Item.GetItemInfo
    local function Link(id) return ("|cff0070dd|Hitem:%d::::::::60:::::|h[Item %d]|h|r"):format(id, id) end
    env.C_Item.GetItemQualityByID = function(which)
        return worths[tonumber(which) or 0] or Quality(which)
    end
    env.C_Item.GetItemInfo = function(which)
        local id = tonumber(which) or tonumber(tostring(which):match("item:(%d+)"))
        if not prices[id] or g.strange[id] then return Told(which) end
        return "Item " .. id, Link(id), worths[id], 60, 0, "Junk", "Junk", 20, "", 134400, prices[id], 15, 0
    end
    function w.loots(id, worth, many, price)
        worths[id], prices[id] = worth, price
        w.fire("CHAT_MSG_LOOT", many and env.LOOT_ITEM_SELF_MULTIPLE:format(Link(id), many) or env.LOOT_ITEM_SELF:format(Link(id)))
    end
    function w.earns(copper)
        g.gold = (g.gold or 0) + copper / 10000
        w.fire("PLAYER_MONEY")
    end
    env.GetAverageItemLevel = function() return (g.gearLevel or 0) + 0.8, g.gearLevel or 0, g.gearLevel or 0 end
    env.UnitResistance = function(_, school) return 0, g.resists and g.resists[school] or 0, g.resists and g.resists[school] or 0, 0 end
    env.UnitXP = function(unit) return unit == "player" and g.xp[1] or 0 end
    env.UnitXPMax = function(unit) return unit == "player" and g.xp[2] or 0 end
    function w.gains(more)
        g.xp = { g.xp[1] + more, g.xp[2] }
        if g.xp[1] >= g.xp[2] then g.xp, g.level = { g.xp[1] - g.xp[2], g.xp[2] + 1000 }, g.level + 1 end
        w.fire("PLAYER_XP_UPDATE", "player")
    end

    ------------------------------------------------------------------ attunements and keys

    -- The places' names; the quests', which come once they are asked for (w.answer); the things.
    local Area = env.C_Map.GetAreaInfo
    env.C_Map.GetAreaInfo = function(area) return Area(area) or KNOWN.areas[area] end
    for id, name in pairs(KNOWN.quests) do g.quests[id] = g.quests[id] or { name = name } end
    local Items = env.C_Item
    local Name, Icon, Worth = Items.GetItemNameByID, Items.GetItemIconByID, Items.GetItemQualityByID
    Items.GetItemNameByID = function(id) return KNOWN.items[id] and KNOWN.items[id][1] or Name(id) end
    Items.GetItemIconByID = function(id) return KNOWN.items[id] and KNOWN.items[id][2] or Icon(id) end
    Items.GetItemQualityByID = function(id) return KNOWN.items[id] and KNOWN.items[id][3] or Worth(id) end

    ------------------------------------------------------------------ the roles

    local Role = env.UnitGroupRolesAssigned
    env.UnitGroupRolesAssigned = function(unit)
        local its = w.unit(unit)
        if (unit == "player" or its and its.me) and not g.field then return g.role or "NONE" end
        return Role(unit)
    end
    env.UnitGetAvailableRoles = function(unit)
        if type(unit) ~= "string" then error("whose roles?") end
        local can = ({ WARRIOR = { true, false, true }, PALADIN = { true, true, true }, DRUID = { true, true, true },
            PRIEST = { false, true, true }, SHAMAN = { true, true, true } })[g.class or "WARRIOR"] or { false, false, true }
        return can[1], can[2], can[3]
    end

    ------------------------------------------------------------------ what is dead this week

    env.GetNumSavedInstances = function() return #(g.saves or {}) end
    env.GetSavedInstanceInfo = function(i)
        local its = g.saves[i]
        local dead = 0
        for _ in pairs(its.dead) do dead = dead + 1 end
        return its.name or PLACES[its.map], 1000 + i, its.left - (w.server - (its.from or w.server)), 1, its.left > 0,
            its.extended == true, 0, true, RAIDS[its.map] or 40, "Normal", #its.bosses, dead, false, its.map
    end
    env.GetSavedInstanceEncounterInfo = function(i, k)
        local its = g.saves[i]
        return its.bosses[k], nil, its.dead[its.bosses[k]] == true, false
    end
    env.RequestRaidInfo = function()
        w.raidsAsked = w.raidsAsked + 1
        env.C_Timer.After(0.3, function() w.fire("UPDATE_INSTANCE_INFO") end)
    end
end
