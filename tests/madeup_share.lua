-- What the made-up game (madeup_game.lua) has of the guild, the communities, the friends and the game's hidden channel for
-- addons: the guild's members, the communities and their members, the friends lists, the Battle.net friends' game
-- accounts, and what an addon sends. Names, and what each is given and hands back, are the client's own description's
-- (Blizzard_APIDocumentationGenerated: ChatInfoDocumentation, ClubDocumentation, ClubSharedDocumentation,
-- BattleNetDocumentation, FriendListDocumentation, CreatureInfoDocumentation); what is sent goes no further than w.sent,
-- from where the tests carry it to the other players' made-up games (people_test.lua, clubs_test.lua).
-- In the made-up game's figures (w.game): surname: his own ("Madeup" by default: madeup_game.lua); guild: the guild's name,
-- nil for none; members: { { name ("Name Surname"), online, class, level (60), area ("Orgrimmar"): the zone he is
-- in } }, him among them; rosterLate: the game knows
-- the members only once it was asked for them (C_GuildInfo.GuildRoster) and has told so (GUILD_ROSTER_UPDATE), a moment later;
-- of one who comes or goes after that it tells only that its list is an old one (the same event with true), until it is asked
-- again (w.comes); of one who has just become a member it knows nothing until then (w.unlisted: { [name] = true });
-- friends: { { name ("Name Surname"), connected, class, level (60), area ("") } }; bnet: { { title: whether he is a friend in
-- this game alone, whom the game whispers to by his name and no game account is told anything of; the game accounts of one
-- Battle.net friend, each as the game tells it: characterName, realmName, isOnline, clientProgram, wowProjectID,
-- gameAccountID, playerGuid, ... } }; clubs: { { id, name, type (Enum.ClubType: 1 a WoW community, the default; 0 one of
-- Battle.net, 2 the guild), members: { { name: as the game writes it, presence (Enum.ClubMemberPresence: 1 in the game, 2 in
-- the app alone, 3 offline, 4 away, 5 busy), faction (0 Horde, the default, 1 Alliance; false: not told), race (2 an orc, the
-- default; false: not told), class, level, area, guid, removed: no longer in it, missing: the game tells nothing of him,
-- noname: nothing of his name } }, each one's number its place there; both: open to both sides } }, the same tables in the
-- games of all who are in one (network.lua); clubsLate: the game knows of none until it has told so (w.clubsLoaded:
-- INITIAL_CLUBS_LOADED). Who is in one it has only once it was asked for its members (C_Club.FocusMembers), a moment later
-- (CLUB_MEMBERS_UPDATED); nobodyComes: of who comes and goes after that it tells nothing, and says of each what it said then.
-- What it tells while the chat is held back is hidden in the real game: w.clubHeld counts the calls then, which the addon
-- makes none of.
-- lockdown: the game sends no addon's messages now, and what is said in the chat is hidden from addons (w.locked()); by itself
-- it is so in a dungeon, in a raid and as long as a match goes on, where this is not false; throttle: so many messages more
-- are refused as too many at once;
-- tellsAway: a whisper to one who is not in the game is refused (else, as in the network, a line in the chat says so).
-- w.system(text): a line of the game's own in his two chat windows: heard as an event, and shown (w.chat) where no addon's
-- filter keeps it out.
-- It notes: w.sent: { { how ("GUILD", "WHISPER", "BN"), to, prefix, text, at (w.now) } }, each message the game took;
-- w.refused: { the same, with why: the game's result } of those it did not; w.prefixes: { [prefix] = true }, those
-- registered, the only ones whose messages reach the addon.
local CLASSES = { WARRIOR = "Warrior", PALADIN = "Paladin", HUNTER = "Hunter", ROGUE = "Rogue", PRIEST = "Priest",
    SHAMAN = "Shaman", MAGE = "Mage", WARLOCK = "Warlock", DRUID = "Druid" }
-- The game's own class colors (Blizzard_SharedXML ClassColors.lua): figures, as the game has them.
local COLORS = { WARRIOR = { 0.78, 0.61, 0.43 }, PALADIN = { 0.96, 0.55, 0.73 }, HUNTER = { 0.67, 0.83, 0.45 },
    ROGUE = { 1, 0.96, 0.41 }, PRIEST = { 1, 1, 1 }, SHAMAN = { 0, 0.44, 0.87 }, MAGE = { 0.25, 0.78, 0.92 },
    WARLOCK = { 0.53, 0.53, 0.93 }, DRUID = { 1, 0.49, 0.04 } }
local RACES = { [1] = { "Human", "Alliance" }, [2] = { "Orc", "Horde" }, [3] = { "Dwarf", "Alliance" },
    [4] = { "Night Elf", "Alliance" }, [5] = { "Undead", "Horde" }, [6] = { "Tauren", "Horde" },
    [7] = { "Gnome", "Alliance" }, [8] = { "Troll", "Horde" } }
local RESULT = { Success = 0, InvalidPrefix = 1, InvalidMessage = 2, AddonMessageThrottle = 3, InvalidChatType = 4,
    NotInGroup = 5, TargetRequired = 6, InvalidChannel = 7, ChannelThrottle = 8, GeneralError = 9, NotInGuild = 10,
    AddOnMessageLockdown = 11, TargetOffline = 12 }
local PROJECT = 5
local TYPES = { BattleNet = 0, Character = 1, Guild = 2, Other = 3 }
local PRESENCE = { Unknown = 0, Online = 1, OnlineMobile = 2, Offline = 3, Away = 4, Busy = 5 }
local CLASS_IDS = { WARRIOR = 1, PALADIN = 2, HUNTER = 3, ROGUE = 4, PRIEST = 5, SHAMAN = 7, MAGE = 8, WARLOCK = 9,
    DRUID = 11 }

return function(w, env, g)
    g.members, g.friends, g.bnet = g.members or {}, g.friends or {}, g.bnet or {}
    w.sent, w.refused, w.prefixes = {}, {}, {}
    local listed = not g.rosterLate             -- whether the game knows the guild's members yet
    w.old = {}                                  -- by a member's name: whether he was online when it was asked for them last
    w.unlisted = {}
    local function Members()
        if not next(w.unlisted) then return g.members end
        local list = {}
        for _, its in ipairs(g.members) do
            if not w.unlisted[its.name] and (its.online or not g.onlineOnly) then list[#list + 1] = its end
        end
        return list
    end

    env.Enum.SendAddonMessageResult = RESULT
    env.Enum.BattleNetFriendLevel = { BattleTag = 1, RealID = 2, Title = 3 }
    env.WOW_PROJECT_ID, env.BNET_CLIENT_WOW = PROJECT, "WoW"
    env.LOCALIZED_CLASS_NAMES_MALE = {}
    env.RAID_CLASS_COLORS = {}
    for token, name in pairs(CLASSES) do
        env.LOCALIZED_CLASS_NAMES_MALE[token] = name
        local c = COLORS[token]
        env.RAID_CLASS_COLORS[token] = { r = c[1], g = c[2], b = c[3], colorStr = "ff000000" }
    end
    env.C_CreatureInfo = {
        GetFactionInfo = function(race)
            local its = RACES[race]
            return its and { name = its[2], groupTag = its[2] } or nil
        end,
        GetRaceInfo = function(race)
            local its = RACES[race]
            return its and { raceName = its[1], clientFileString = its[1]:gsub(" ", ""), raceID = race } or nil
        end,
        GetClassInfo = function(id)
            for token, number in pairs(CLASS_IDS) do
                if number == id then return { className = CLASSES[token], classFile = token, classID = id } end
            end
        end,
    }

    -- The guild.
    env.IsInGuild = function() return g.guild ~= nil end
    -- Whether those who are offline are in the list, as the player has it: game.onlineOnly where they are not.
    env.GetGuildRosterShowOffline = function() return g.onlineOnly ~= true end
    env.GetNumGuildMembers = function()
        if not (g.guild and listed) then return 0, 0, 0 end
        local on, list = 0, Members()
        for _, its in ipairs(list) do on = on + (its.online and 1 or 0) end
        return #list, on, on
    end
    env.GetGuildRosterInfo = function(i)
        local its = g.guild and listed and Members()[i]
        if not its then return nil end
        local class = its.class or "WARRIOR"
        local online = its.online == true
        if w.old[its.name] ~= nil then online = w.old[its.name] end
        return its.name, "Member", 1, its.level or 60, CLASSES[class], its.area or "Orgrimmar", "", "", online, 0, class, 0, 0, false,
            false, 4, its.guid or "Player-1-" .. i
    end
    env.C_GuildInfo = {
        GuildRoster = function()
            w.rosterAsked = (w.rosterAsked or 0) + 1
            if g.guild then
                env.C_Timer.After(1.5, function()
                    listed, w.old, w.unlisted = true, {}, {}
                    w.fire("GUILD_ROSTER_UPDATE", false)
                end)
            end
        end,
    }

    -- One of the guild has come or gone (its entry in g.members is changed already): the list the game has is an old one.
    function w.comes(name, before)
        if w.old[name] == nil then w.old[name] = before end
        w.fire("GUILD_ROSTER_UPDATE", true)
    end

    -- The friends: those of his own, and those of Battle.net.
    -- w.befriended: whom he asked the game to add to his friends.
    w.befriended = {}
    env.C_FriendList = {
        AddFriend = function(name)
            if type(name) ~= "string" then error("whom?") end
            if g.noFriends then
                w.blocked[#w.blocked + 1] = "AddFriend"
                return w.fire("ADDON_ACTION_BLOCKED", "KinetixPVPForever", "AddFriend")
            end
            w.befriended[#w.befriended + 1] = name
        end,
        GetNumFriends = function() return #g.friends end,
        GetNumOnlineFriends = function()
            local on = 0
            for _, its in ipairs(g.friends) do on = on + (its.connected and 1 or 0) end
            return on
        end,
        GetFriendInfoByIndex = function(i)
            local its = g.friends[i]
            if not its then return nil end
            return { name = its.name, connected = its.connected == true, className = CLASSES[its.class or "WARRIOR"],
                level = its.level or 60, area = its.area or "", notes = "", guid = its.guid or "Player-2-" .. i, dnd = false, afk = false,
                rafLinkType = 0 }
        end,
    }
    local function Account(its)
        local copy = {}
        for key, value in pairs(its) do copy[key] = value end
        return copy
    end
    env.BNGetNumFriends = function()
        local on = 0
        for _, accounts in ipairs(g.bnet) do
            for _, its in ipairs(accounts) do
                if its.isOnline then
                    on = on + 1
                    break
                end
            end
        end
        return #g.bnet, on
    end
    env.C_BattleNet = {
        GetFriendAccountInfo = function(i)
            local its = g.bnet[i]
            return its and { friendLevel = its.title and 3 or 1, isFriend = true, gameAccountInfo = Account(its[1] or {}) } or nil
        end,
        GetFriendNumGameAccounts = function(i) return g.bnet[i] and #g.bnet[i] or 0 end,
        GetFriendGameAccountInfo = function(i, j)
            local its = g.bnet[i] and g.bnet[i][j]
            return its and Account(its) or nil
        end,
        GetGameAccountInfoByID = function(id)
            for _, accounts in ipairs(g.bnet) do
                for _, its in ipairs(accounts) do
                    if its.gameAccountID == id then return Account(its) end
                end
            end
        end,
    }

    -- The communities.
    g.clubs = g.clubs or {}
    local clubsKnown = not g.clubsLate
    env.Enum.ClubType, env.Enum.ClubMemberPresence = TYPES, PRESENCE
    local function Club(id)
        if not clubsKnown then return nil end
        for _, club in ipairs(g.clubs) do
            if club.id == id then return club end
        end
    end
    function w.locked()
        if g.lockdown ~= nil then return g.lockdown end
        return g.field ~= nil and not g.over or type(g.inside) == "table" and (g.inside.kind == "party" or g.inside.kind == "raid")
    end
    -- As it may have changed (was: how it stood before), the game tells so; not where untold is set.
    function w.relocked(was)
        if w.locked() ~= was and not g.untold then w.fire("ADDON_RESTRICTION_STATE_CHANGED", 5, was and 0 or 2) end
    end
    -- What the chat says, as an addon gets it: hidden then, each time something of its own.
    local hidden = 0
    function w.heard(value)
        if not value or not w.locked() then return value end
        hidden = hidden + 1
        return w.secret(("%s (hidden %d)"):format(value, hidden))
    end
    local function Held()
        if w.locked() then w.clubHeld = (w.clubHeld or 0) + 1 end
    end
    -- By a community's number: where each of its members was as the game got them; nil until it has. It keeps them as the
    -- interface is loaded anew (g.clubsHad), not as the game is left (madeup_game.lua, w.again).
    local had = g.clubsHad or {}
    g.clubsHad = had
    w.focused = {}
    local function Get(club)
        had[club.id] = {}
        for i, its in ipairs(club.members) do had[club.id][i] = its.presence or PRESENCE.Offline end
        w.fire("CLUB_MEMBERS_UPDATED", club.id)
    end
    -- What the network tells of a community: nothing of its members before the game has them.
    function w.clubTells(event, id, number, ...)
        if event:find("^CLUB_MEMBER") and not had[id] then return end
        if event == "CLUB_MEMBER_PRESENCE_UPDATED" and g.nobodyComes then return end
        w.fire(event, id, number, ...)
    end
    env.C_Club = {
        GetSubscribedClubs = function()
            Held()
            local list = {}
            for _, club in ipairs(clubsKnown and g.clubs or {}) do
                local count = 0
                for _, its in ipairs(club.members) do count = count + (its.removed and 0 or 1) end
                list[#list + 1] = { clubId = club.id, name = club.name, shortName = club.name, description = "",
                    broadcast = "", clubType = club.type or TYPES.Character, avatarId = 0, memberCount = count, joinTime = 0,
                    socialQueueingEnabled = false, crossFaction = club.both == true }
            end
            return list
        end,
        AreMembersReady = function(id) return had[id] ~= nil end,
        FocusMembers = function(id)
            local club = Club(id)
            if not club then error("no community of his has the number " .. tostring(id)) end
            w.focused[#w.focused + 1] = club.name
            env.C_Timer.After(1, function() if not had[id] then Get(club) end end)
        end,
        GetClubMembers = function(id)
            Held()
            local list, club = {}, had[id] and Club(id)
            for i, its in ipairs(club and club.members or {}) do
                if not its.removed then list[#list + 1] = i end
            end
            return list
        end,
        GetMemberInfo = function(id, number)
            Held()
            local club = Club(id)
            local its = club and had[id] and club.members[number]
            if not its or its.removed or its.missing then return nil end
            local presence, faction, race, name = its.presence or PRESENCE.Offline, its.faction, its.race, its.name
            had[id][number] = had[id][number] or presence
            if g.nobodyComes then presence = had[id][number] end
            if its.noname then name = nil end
            if faction == false then faction = nil else faction = faction or 0 end
            if race == false then race = nil else race = race or 2 end
            return { isSelf = its.name:gsub("%-", " ", 1) == g.name .. " " .. (g.surname or "Madeup"), memberId = number,
                name = name, role = 4, presence = presence, clubType = club.type or TYPES.Character, guid = its.guid,
                classID = CLASS_IDS[its.class or "WARRIOR"], race = race, level = its.level or 60,
                zone = its.area or "Orgrimmar", achievementPoints = 0, faction = faction,
                isRemoteChat = presence == PRESENCE.OnlineMobile }
        end,
    }
    env.ERR_CHAT_PLAYER_NOT_FOUND_S = "No player named '%s' is currently playing."
    w.filters, w.chat = {}, {}
    env.ChatFrameUtil = env.ChatFrameUtil or {}
    env.ChatFrameUtil.AddMessageEventFilter = function(event, fn) w.filters[#w.filters + 1] = { event, fn } end
    local lines = 0
    function w.system(text)
        lines = lines + 1
        local out = false
        for _ = 1, 2 do
            for _, its in ipairs(w.filters) do
                if its[1] == "CHAT_MSG_SYSTEM"
                    and its[2]({}, its[1], text, "", "", "", "", "", 0, 0, "", 0, lines, "") then out = true end
            end
        end
        w.fire("CHAT_MSG_SYSTEM", w.heard(text), "", "", "", "", "", 0, 0, "", 0, lines, "")
        if not out then w.chat[#w.chat + 1] = text end
    end
    -- The game has the communities now, and tells so.
    function w.clubsLoaded()
        clubsKnown = true
        w.fire("INITIAL_CLUBS_LOADED")
    end

    -- The messages. Who sends too many at once, or where the game locks them, is refused; one too long is never sent.
    local function Take(how, to, prefix, text)
        local why
        if type(text) ~= "string" or #text > 255 then why = RESULT.InvalidMessage
        elseif type(prefix) ~= "string" or #prefix > 16 or prefix == "" then why = RESULT.InvalidPrefix
        elseif w.locked() then why = RESULT.AddOnMessageLockdown
        elseif how == "GUILD" and not g.guild then why = RESULT.NotInGuild
        elseif how == "WHISPER" and not to then why = RESULT.TargetRequired
        elseif (how == "PARTY" or how == "RAID") and not g.group then why = RESULT.NotInGroup
        elseif how == "RAID" and not g.group.raid then why = RESULT.NotInGroup
        elseif how ~= "GUILD" and how ~= "WHISPER" and how ~= "BN" and how ~= "PARTY" and how ~= "RAID" then
            why = RESULT.InvalidChatType
        elseif (g.throttle or 0) > 0 then
            g.throttle = g.throttle - 1
            why = RESULT.AddonMessageThrottle
        elseif how == "WHISPER" and g.tellsAway and w.absent and w.absent(to) then why = RESULT.TargetOffline
        end
        local its = { how = how, to = to, prefix = prefix, text = text, at = w.now, why = why }
        table.insert(why and w.refused or w.sent, its)
        return why or RESULT.Success
    end
    env.C_ChatInfo = {
        RegisterAddonMessagePrefix = function(prefix)
            if type(prefix) ~= "string" or #prefix > 16 then return 1 end
            w.prefixes[prefix] = true
            return 0
        end,
        IsAddonMessagePrefixRegistered = function(prefix) return w.prefixes[prefix] == true end,
        InChatMessagingLockdown = function() return w.locked() end,
        SendAddonMessage = function(prefix, text, how, to) return Take(how, to, prefix, text) end,
    }
    env.C_BattleNet.SendGameData = function(id, prefix, text)
        for _, accounts in ipairs(g.bnet) do
            for _, its in ipairs(accounts) do
                if its.gameAccountID == id and accounts.title then return RESULT.GeneralError end
            end
        end
        return Take("BN", id, prefix, text)
    end

    -- The tooltip of an item's link, as another player wears it.
    local tip = env.GameTooltip
    function tip.SetHyperlink(self, link)
        local id = tonumber(tostring(link):match("item:(%d+)"))
        if not id then error("not a link the game knows: " .. tostring(link)) end
        self:SetItemByID(id)
        self.link = link
    end
end
