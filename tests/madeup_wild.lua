-- What the made-up game (madeup_game.lua) has of the world outside: where he stands on his zone's map, being killed there by
-- another player or by anything else, killing one, a duel, the player he has picked out, the reputation with a battleground's
-- side, the pictures a zone's map is made of, and the pin on it. Names, and what each is given and hands back, are the
-- client's own (Blizzard_APIDocumentationGenerated: MapDocumentation, MapExplorationDocumentation,
-- SuperTrackManagerDocumentation, DuelInfoDocumentation, ReputationInfoDocumentation, UnitDocumentation).
-- In the made-up game's figures (w.game): at: { x, y }, where he stands, as shares of his map; noSpot: the game does not tell;
-- foe: the one he has picked out, { name ("Grimtusk Ironjaw"), class, race, level (60), friend (one he cannot fight), dead };
-- slowCount: so many seconds the game's statistics take to go up; silent: the game tells of nobody's blow; unseen: nor has it
-- a word for one it tells of by its number; pet: the number of his own; noPins: no pin can be put on a map; mapless: it has no pictures
-- of maps.
-- It notes: w.pin: { map, x, y } or nil; w.tracked: the pin is the one the arrow leads to.
-- For the tests: w.die(by): he is killed, by another player ("player") or not; w.slay(foe, by, picked): one is killed out
-- there, by him or by the one with that number ("other": somebody of his group); picked false: he has not picked him out;
-- w.duel(result, foe): one ends; w.rep(id, by): a faction thinks so much more of him.
local DEATHS, WON, LOST, BLOWS, ALL = 1501, 319, 320, 1488, 1197

-- What the game's group finder has: number = { name, map, how many, kind (2 dungeons, 114 raids, 116 quests and zones, 118
-- battlegrounds) }: as the real game's own table, as far as it is needed here.
local FINDER = {
    [805] = { "Scarlet Monastery - Graveyard", 189, 5, 2 }, [808] = { "Zul'Farrak", 209, 5, 2 },
    [809] = { "Maraudon", 349, 5, 2 }, [810] = { "Sunken Temple", 109, 5, 2 }, [811] = { "Blackrock Depths", 230, 5, 2 },
    [812] = { "Lower Blackrock Spire", 229, 5, 2 }, [813] = { "Dire Maul (East)", 429, 5, 2 },
    [814] = { "Dire Maul (West)", 429, 5, 2 }, [815] = { "Dire Maul (North)", 429, 5, 2 },
    [816] = { "Stratholme (Main Gate)", 329, 5, 2 }, [797] = { "Scholomance", 289, 5, 2 }, [837] = { "Upper Blackrock Spire", 229,
        10, 2 }, [807] = { "Uldaman", 70, 5, 2 }, [806] = { "Razorfen Downs", 129, 5, 2 },
    [828] = { "Scarlet Monastery - Cathedral", 189, 5, 2 }, [827] = { "Scarlet Monastery - Armory", 189, 5, 2 },
    [829] = { "Scarlet Monastery - Library", 189, 5, 2 }, [838] = { "Onyxia's Lair", 249, 40, 114 },
    [866] = { "Arathi Highlands", 0, 5, 116 }, [873] = { "Alterac Mountains", 0, 5, 116 },
    [1603] = { "Stratholme (Service Gate)", 329, 5, 2 }, [932] = { "Alterac Valley", 30, 5, 118 },
    [1992] = { "Darkspear Islands", 2997, 15, 118 },
    -- These two the real one's file does not have; the game's server may add them, by numbers nobody here knows.
    [2101] = { "The Barrow Deeps", 3052, 10, 114 }, [2102] = { "Hyjal Summit", 2981, 20, 114 },
}
for i = 0, 5 do FINDER[919 + i] = { "Warsong Gulch", 489, 10, 118 } end
for i = 0, 4 do FINDER[926 + i] = { "Arathi Basin", 529, 15, 118 } end
for i = 0, 2 do FINDER[1995 + i] = { "Darkspear Islands", 2997, 15, 118 } end

return function(w, env, g)
    g.stats[ALL] = g.stats[ALL] or "4,812"
    local function Up(id)
        env.C_Timer.After(g.slowCount or 0.4, function()
            g.stats[id] = tostring((tonumber((tostring(g.stats[id] or "0"):gsub("%D", ""))) or 0) + 1)
            w.fire("CRITERIA_UPDATE")
        end)
    end
    function w.die(by)
        w.fire("PLAYER_DEAD")
        if by == "player" then Up(DEATHS) end
    end
    function w.slay(foe, by, picked)
        local id = "Player-9-" .. foe.name:gsub(" ", "")
        if picked ~= false then
            g.foe = foe
            w.fire("PLAYER_TARGET_CHANGED")
            foe.dead = true
        end
        if not g.silent then w.fire("PARTY_KILL", by == "other" and "Player-9-Other" or by or env.UnitGUID("player"), id) end
        w.kill()
        if by ~= "other" then Up(BLOWS) end
        if picked ~= false then
            g.foe, foe.dead = nil, nil
            w.fire("PLAYER_TARGET_CHANGED")
        end
    end
    function w.duel(result, foe)
        g.foe = foe
        if foe then w.fire("PLAYER_TARGET_CHANGED") end
        w.fire("DUEL_INBOUNDS")
        w.fire("DUEL_FINISHED")
        g.foe = nil
        if foe then w.fire("PLAYER_TARGET_CHANGED") end
        if result == "won" then Up(WON) elseif result == "lost" then Up(LOST) end
    end
    function w.rep(id, by)
        local its = g.reputation[id]
        its[1] = its[1] + by
        w.fire("UPDATE_FACTION")
    end

    ------------------------------------------------------------------ the one he has picked out

    local function Foe(unit) return unit == "target" and g.foe or nil end
    local Name, Class, Race = env.UnitName, env.UnitClass, env.UnitRace
    env.UnitName = function(unit)
        local its = Foe(unit)
        if not its then return Name(unit) end
        return its.name:match("^(%S+)"), its.name:match(" (.+)$")
    end
    env.UnitClass = function(unit)
        local its = Foe(unit)
        if not its then return Class(unit) end
        return its.class:lower(), its.class, 1
    end
    env.UnitRace = function(unit)
        local its = Foe(unit)
        if not its then return Race(unit) end
        return its.race or "Orc", its.race or "Orc", 2
    end
    -- His level, -1 for one far above; and the game's own number for him, by his name here.
    local Level, Guid = env.UnitLevel, env.UnitGUID
    env.UnitLevel = function(unit)
        local its = Foe(unit)
        return its and (its.level or 60) or not its and Level(unit) or nil
    end
    env.UnitGUID = function(unit)
        if unit == "pet" then return g.pet end
        local its = Foe(unit)
        return its and "Player-9-" .. its.name:gsub(" ", "") or not its and Guid(unit) or nil
    end
    env.UnitTokenFromGUID = function(guid)
        if type(guid) ~= "string" then error("whose?") end
        return not g.unseen and g.foe and env.UnitGUID("target") == guid and "target" or nil
    end
    local Dead = env.UnitIsDeadOrGhost
    env.UnitIsDeadOrGhost = function(unit)
        local its = Foe(unit)
        if its then return its.dead == true end
        return Dead ~= nil and Dead(unit)
    end
    env.UnitIsPlayer = function(unit) return unit == "player" or Foe(unit) ~= nil or w.unit(unit) ~= nil end
    env.UnitCanAttack = function(one, other) return one == "player" and Foe(other) ~= nil and not g.foe.friend end

    ------------------------------------------------------------------ maps

    env.C_Map.GetPlayerMapPosition = function(map, unit)
        if type(map) ~= "number" or type(unit) ~= "string" then error("whose place, and on which map?") end
        if unit ~= "player" or g.noSpot or g.field or g.inside then return nil end
        local at = g.at or { 0.42, 0.37 }
        return { x = at[1], y = at[2], GetXY = function(its) return its.x, its.y end }
    end
    -- A zone's map: one layer, its art in tiles of 256, twelve of them (four across, three down), 1002 by 668 in all.
    env.C_Map.GetMapArtLayers = function(map)
        if g.mapless or not env.C_Map.GetMapInfo(map) then return nil end
        return { { layerWidth = 1002, layerHeight = 668, tileWidth = 256, tileHeight = 256, minScale = 0.3, maxScale = 1,
            additionalZoomSteps = 1 } }
    end
    env.C_Map.GetMapArtLayerTextures = function(map, layer)
        if g.mapless or layer ~= 1 or not env.C_Map.GetMapInfo(map) then return nil end
        local list = {}
        for i = 1, 12 do list[i] = 270000 + i end
        return list
    end
    env.C_MapExplorationInfo = { GetExploredMapTextures = function(map)
        if g.mapless or not env.C_Map.GetMapInfo(map) then return nil end
        return { { textureWidth = 300, textureHeight = 200, offsetX = 100, offsetY = 50, isShownByMouseOver = false,
            isDrawOnTopLayer = false, fileDataIDs = { 271001, 271002 }, hitRect = {} } }
    end }
    env.C_Map.CanSetUserWaypointOnMap = function(map) return not g.noPins and env.C_Map.GetMapInfo(map) ~= nil end
    env.C_Map.SetUserWaypoint = function(point)
        if type(point) ~= "table" or not (point.uiMapID and point.position) then error("where to?") end
        w.pin = { point.uiMapID, point.position.x, point.position.y }
    end
    env.C_Map.ClearUserWaypoint = function() w.pin = nil end
    env.C_Map.GetUserWaypoint = function() return w.pin and { uiMapID = w.pin[1] } or nil end
    env.C_SuperTrack = { SetSuperTrackedUserWaypoint = function(on) w.tracked = on end }
    env.UiMapPoint = { CreateFromCoordinates = function(map, x, y, z)
        if type(map) ~= "number" or type(x) ~= "number" or type(y) ~= "number" then error("no point") end
        return { uiMapID = map, position = { x = x, y = y }, z = z }
    end }

    ------------------------------------------------------------------ quests in his log, and the group finder

    -- g.taken[id] = { have, need, ready }: a quest in his log.
    g.taken = g.taken or {}
    env.C_QuestLog.IsOnQuest = function(id) return g.taken[id] ~= nil end
    env.C_QuestLog.IsComplete = function(id) return g.taken[id] ~= nil and g.taken[id][3] == true end
    env.C_QuestLog.GetQuestObjectives = function(id)
        local its = g.taken[id]
        if not its or g.noParts then return nil end
        return { { text = its[1] .. "/" .. its[2] .. " done", type = "monster", finished = its[1] >= its[2],
            numFulfilled = its[1], numRequired = its[2] } }
    end
    -- g.finder = { 797, 816 }: what his own group is listed for there, by its numbers, sixteen at most. The game has them in
    -- no order (g.finder is what it is, each time as it lies). Or g.listed = { a number, its name, how many }: one that is
    -- not in the table above; g.activities[number] = { name, how many, short }: another name for one, false: it has none.
    -- g.ticked: the roles he has ticked there, "TD". g.finderLate: after a login or a reload it knows of the listing only so
    -- many seconds later (w.fire tells it then).
    env.C_LFGList = {
        HasActiveEntryInfo = function() return env.C_LFGList.GetActiveEntryInfo() ~= nil end,
        GetActiveEntryInfo = function()
            local ids = g.finder or g.listed and { g.listed[1] }
            if not ids or not ids[1] then return nil end
            if #ids > 16 then error("the game takes sixteen at most") end
            local list = {}
            for i, id in ipairs(ids) do list[i] = id end
            return { activityIDs = list, autoAccept = false, duration = 0 }
        end,
        GetSearchResultInfo = function(number)
            local its = (g.social or {})[number]
            return its and its.listed and { searchResultID = number, activityIDs = its.listed, numMembers = #its.members } or nil
        end,
        GetActivityInfoTable = function(id)
            local its = g.activities and g.activities[id] or g.listed and g.listed[1] == id and { g.listed[2], g.listed[3] }
            if its then
                return { fullName = its[1], shortName = its[3] or its[1], maxNumPlayers = its[2], categoryID = 2, mapID = 1 }
            end
            its = not (g.activities and g.activities[id] == false) and FINDER[id]
            return its and { fullName = its[1], shortName = its[1], maxNumPlayers = its[3], categoryID = its[4], mapID = its[2] }
                or nil
        end,
    }
    env.C_LFGListRoles = { GetRoles = function()
        local plays = g.ticked or ""
        return { tank = plays:find("T") ~= nil, healer = plays:find("H") ~= nil, dps = plays:find("D") ~= nil }
    end }
    -- He lists his group for those from now on, or no longer (nil).
    function w.lists(...)
        g.finder = (...) and { ... } or nil
        w.fire("LFG_LIST_ACTIVE_ENTRY_UPDATE", g.finder ~= nil)
    end
end
