-- What the made-up game (madeup_game.lua) has of the battlegrounds' queues, of the player's own group, of inviting others and
-- being asked by them, of the chat, and of the queues its friends and guildmates stand in. Names, and what each is given and
-- hands back, are the client's own (Blizzard_APIDocumentationGenerated: PartyInfoDocumentation, SocialQueueDocumentation,
-- ChatInfoDocumentation; the queues' older calls as its battlefield windows use them).
-- In the made-up game's figures (w.game): level: his level (60); queues: { { name (the battleground's, as the game says it),
-- status ("queued" by default, "confirm", "active"), since (w.now as he came into it), average (ms), together (queued with
-- his group) } }, three at most, an empty place false; noWaits: how long he waits is not told; group: { raid, members:
-- { { name ("Name Surname"), class, lead, helps } } },
-- him not among them; lead, helps: whether he leads it or may invite; social: { { guid, queue (a battleground's name),
-- members: { their numbers } } }, noSocial: the game says there is no such thing; slowNames: so many times each name of the
-- group is "Unknown" before the game knows it.
-- beside: { [a number from 1 to 9] = one as in a group's members }: who stands there in a battleground instead of a stranger.
-- It notes: w.invited, w.requested: { a name or a game account's number }, w.told: { { text, kind, to } }, the chat's lines.
-- For the tests: w.queue(name, status, average, together), w.leaves(name), w.joins(members, lead, raid).
local HOME, INSTANCE = 1, 2
local CLASSES = { WARRIOR = "Warrior", PALADIN = "Paladin", HUNTER = "Hunter", ROGUE = "Rogue", PRIEST = "Priest",
    SHAMAN = "Shaman", MAGE = "Mage", WARLOCK = "Warlock", DRUID = "Druid" }

return function(w, env, g)
    g.queues, g.level = g.queues or {}, g.level or 60
    w.invited, w.requested, w.told = {}, {}, {}
    env.LE_PARTY_CATEGORY_HOME, env.LE_PARTY_CATEGORY_INSTANCE = HOME, INSTANCE
    env.UNKNOWNOBJECT = "Unknown"
    env.SOUNDKIT.UI_71_SOCIAL_QUEUEING_TOAST, env.SOUNDKIT.READY_CHECK = 79739, 8960
    env.SOUNDKIT.UI_LEGENDARY_LOOT_TOAST, env.SOUNDKIT.UI_PVP_HONOR_PRESTIGE_RANK_UP = 63971, 77003
    env.LOCALIZED_CLASS_NAMES_FEMALE = env.LOCALIZED_CLASS_NAMES_MALE

    ------------------------------------------------------------------ the queues

    env.GetMaxBattlefieldID = function() return 3 end
    env.GetBattlefieldStatus = function(i)
        if type(i) ~= "number" then error("a queue is asked for by its place") end
        local its = g.queues[i]
        if not its then return "none", nil, 0, false, false end
        return its.status or "queued", its.name, 0, false, false, "BATTLEGROUND", "", nil, its.together == true
    end
    env.GetBattlefieldTimeWaited = function(i)
        local its = g.queues[i]
        return its and (its.status or "queued") == "queued" and not g.noWaits and math.floor((w.now - its.since) * 1000) or 0
    end
    env.GetBattlefieldEstimatedWaitTime = function(i) return g.queues[i] and g.queues[i].average or 0 end
    -- How long he may still go in: eighty seconds from when he was asked to; and the game's own window for that, which it
    -- shows once everyone has heard of it.
    local TURN = 80
    env.GetBattlefieldPortExpiration = function(i)
        local its = g.queues[i]
        return its and its.status == "confirm" and math.max(0, math.floor(TURN - (w.now - (its.turn or w.now)))) or 0
    end
    local function Dialog()
        local dialog = env.PVPReadyDialog
        if not dialog then
            dialog = env.CreateFrame("Frame", nil, env.UIParent)
            env.PVPReadyDialog = dialog
        end
        dialog:Hide()
        for i = 1, 3 do
            local its = g.queues[i]
            if its and its.status == "confirm" then
                its.turn = its.turn or w.now
                dialog.activeIndex = i
                dialog:Show()
            end
        end
    end
    -- He comes into one, or it takes another turn: "confirm", he may go in; "active", he is inside. The game tells of all
    -- three places each time.
    local function Tell()
        for i = 1, 3 do w.fire("UPDATE_BATTLEFIELD_STATUS", i) end
        Dialog()
    end
    function w.queue(name, status, average, together)
        for i = 1, 3 do
            if g.queues[i] and g.queues[i].name == name then
                g.queues[i].status = status or "queued"
                return Tell()
            end
        end
        for i = 1, 3 do
            if not g.queues[i] then
                g.queues[i] = { name = name, status = status or "queued", since = w.now, average = average or 0,
                    together = together }
                return Tell()
            end
        end
        error("he is in three queues already")
    end
    function w.leaves(name)
        for i = 1, 3 do
            if g.queues[i] and (name == nil or g.queues[i].name == name) then g.queues[i] = false end
        end
        Tell()
    end

    ------------------------------------------------------------------ his group

    local asked = {}
    -- In a battleground he is of another group besides, of those the game puts together there: nine strangers and himself.
    -- "raid1" and the like are then those, and his own group is only counted.
    local function Inside()
        for i = 1, 3 do
            if g.queues[i] and g.queues[i].status == "active" then return true end
        end
        return false
    end
    -- "party1" is the first of the others, "raid1" the first of all, himself the last of them.
    local function One(unit)
        local kind, number = tostring(unit):match("^(%a+)(%d+)$")
        number = tonumber(number)
        if number and Inside() then
            if kind == "raid" and number == 10 then return { name = g.name or "Odoba", me = true } end
            if kind == "raid" and g.beside and g.beside[number] then return g.beside[number] end
            return number < (kind == "raid" and 10 or 5) and { name = "Stranger" .. number .. " Elsewhere", class = "MAGE" } or nil
        end
        if not (g.group and number) then return nil end
        if kind == "raid" and g.group.raid and number == #g.group.members + 1 then return { name = g.name or "Odoba", me = true } end
        if (kind == "raid") ~= (g.group.raid == true) then return nil end
        return g.group.members[number]
    end
    w.unit = One
    local Name, Class = env.UnitName, env.UnitClass
    env.UnitName = function(unit)
        local its = One(unit)
        if not its then return Name(unit) end
        asked[its.name] = (asked[its.name] or 0) + 1
        if asked[its.name] <= (g.slowNames or 0) then return "Unknown", nil end
        if its.me then return Name("player") end
        local name, surname = its.name:match("^(%S+) (.+)$")
        return name or its.name, surname
    end
    env.UnitClass = function(unit)
        local its = One(unit)
        if not its then return Class(unit) end
        if its.me then return Class("player") end
        return CLASSES[its.class or "WARRIOR"], its.class or "WARRIOR", 1
    end
    env.UnitLevel = function(unit) return unit == "player" and g.level or One(unit) and (One(unit).level or 60) or 0 end
    -- Asked without saying which of the two groups: the battleground's, while he is in one.
    local function There(category) return category == INSTANCE or category == nil and Inside() end
    env.IsInGroup = function(category) return There(category) and Inside() or not There(category) and g.group ~= nil end
    env.IsInRaid = function(category)
        if There(category) then return Inside() end
        return g.group ~= nil and g.group.raid == true
    end
    env.GetNumGroupMembers = function(category)
        if There(category) then return Inside() and 10 or 0 end
        return g.group and #g.group.members + 1 or 0
    end
    env.UnitIsGroupLeader = function(unit, category)
        if There(category) then return Inside() and unit == "raid1" end
        if not g.group then return false end
        if unit == "player" then return g.group.lead == true end
        local its = One(unit)
        return its ~= nil and (its.me and g.group.lead == true or its.lead == true)
    end
    env.UnitIsGroupAssistant = function(unit) return unit == "player" and g.group ~= nil and g.group.helps == true end
    -- Those he is in a group with from now on, none for nil: the game tells of it twice.
    function w.joins(members, lead, raid, helps)
        for _, its in ipairs(members or {}) do
            if not its.name:find("^%S+ %S+$") then error("everyone has a surname: " .. its.name) end
        end
        g.group = members and { members = members, lead = lead == true, raid = raid == true, helps = helps } or nil
        w.fire("GROUP_ROSTER_UPDATE")
        w.fire("PARTY_LEADER_CHANGED")
        w.fire("GROUP_ROSTER_UPDATE")
    end

    ------------------------------------------------------------------ inviting, and the chat

    local function Named(name)
        if type(name) ~= "string" or not name:find("^%S+[ %-]%S+$") then error("a player is invited by his whole name") end
        return name
    end
    env.C_PartyInfo = {
        InviteUnit = function(name) w.invited[#w.invited + 1] = Named(name) end,
        RequestInviteFromUnit = function(name) w.requested[#w.requested + 1] = Named(name) end,
    }
    env.C_BattleNet.InviteFriend = function(id)
        if type(id) ~= "number" then error("a game account is a number") end
        w.invited[#w.invited + 1] = id
    end
    env.BNRequestInviteFriend = function(id)
        if type(id) ~= "number" then error("a game account is a number") end
        w.requested[#w.requested + 1] = id
    end
    env.C_ChatInfo.SendChatMessage = function(text, kind, _, to)
        if type(text) ~= "string" or #text > 255 then error("no such line") end
        w.told[#w.told + 1] = { text, kind, to }
    end

    ------------------------------------------------------------------ who else is in a queue, as the game knows it

    env.C_SocialQueue = {
        IsSystemSupported = function() return g.noSocial ~= true end,
        GetAllGroups = function()
            local list = {}
            for i, its in ipairs(g.social or {}) do list[i] = its.guid end
            return list
        end,
        GetGroupMembers = function(guid)
            for _, its in ipairs(g.social or {}) do
                if its.guid == guid then
                    local list = {}
                    for i, number in ipairs(its.members) do list[i] = { guid = number, clubId = nil } end
                    return list
                end
            end
        end,
        GetGroupQueues = function(guid)
            for i, its in ipairs(g.social or {}) do
                if its.guid == guid then
                    -- Listed in the group finder (its.listed): by the listing's number, whose places another call has.
                    return { { clientID = 1, eligible = true, needTank = false, needHealer = false, needDamage = false,
                        queueData = its.listed and { queueType = "lfglist", lfgListID = i }
                            or { queueType = its.kind or "pvp", battlefieldType = "BATTLEGROUND", mapName = its.queue } } }
                end
            end
        end,
    }
end
