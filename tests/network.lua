-- Several made-up players at once, each with a made-up game of his own that runs the addon (madeup_game.lua), and what goes
-- between them: who is online, the addon's messages, groups, communities. For the tests of what players share
-- (people_test.lua, clubs_test.lua) and of how they get together (groups_test.lua).
-- usage: local Network = dofile("tests/network.lua")(World, addonDir); local net = Network()
local SURNAME, GUILD = "Madeup", "The Made Up"

return function(World, addonDir)

-- A network of made-up games: each a player with the addon; the guild's members and the friends are told who is online as
-- players come and go, and each message one game took is carried to those it was for, as the real game does.
local function Network()
    local net = { worlds = {}, carried = {}, links = {}, guild = GUILD, clubs = {}, strangers = {}, bids = {}, lines = {} }
    local members = {}
    -- A player: name, and his figures; guild: whether he is in the guild; dir: another build's folder than the tests' own.
    function net.add(name, game, inGuild, dir)
        game = game or {}
        game.name, game.surname = name, game.surname or SURNAME
        game.guid = "Player-1-" .. name .. (game.surname ~= SURNAME and game.surname or "")
        if inGuild ~= false then
            game.guild, game.members = GUILD, members
            members[#members + 1] = { name = name .. " " .. game.surname, online = false, class = game.class, level = game.level,
                guid = game.guid }
        end
        game.friends, game.bnet = game.friends or {}, game.bnet or {}
        local w = World(dir or addonDir, { game = game }).load()
        w.full, w.online, w.short = name .. " " .. game.surname, false, name
        w.absent = function(full) return not net.present(w, full) end
        net.worlds[#net.worlds + 1], net.carried[w] = w, 0
        net.links[w] = {}
        return w
    end
    local function Find(full)
        for _, w in ipairs(net.worlds) do
            if w.full == full then return w end
        end
    end
    -- The communities one is in, and the events that tell of them: to all of a community in the game, but the one it is of.
    local function In(w, club)
        for _, its in ipairs(w.game.clubs or {}) do
            if its == club then return true end
        end
    end
    local function Tell(club, but, ...)
        for _, w in ipairs(net.worlds) do
            if w.online and w ~= but and In(w, club) then w.clubTells(...) end
        end
    end
    local function Entry(club, full)
        for i, its in ipairs(club.members) do
            if its.full == full and not its.removed then return its, i end
        end
    end
    -- Who is online, as each game knows it, and the events that tell so.
    local function Sync(changed)
        for _, club in ipairs(net.clubs) do
            local its, i = Entry(club, changed.full)
            if its and its.world then
                its.presence = changed.online and 1 or 3
                Tell(club, changed, "CLUB_MEMBER_PRESENCE_UPDATED", club.id, i, its.presence)
            end
        end
        for _, entry in ipairs(members) do
            local w = Find(entry.name)
            if w then entry.online = w.online end
        end
        for _, w in ipairs(net.worlds) do
            for _, friend in ipairs(w.game.friends) do
                local other = Find(friend.name)
                friend.connected = other ~= nil and other.online
            end
            for _, accounts in ipairs(w.game.bnet) do
                for _, its in ipairs(accounts) do
                    local other = net.links[w][its.gameAccountID]
                    if other then its.isOnline = other.online end
                end
            end
            if w.online and w ~= changed then
                if w.game.guild and w.game.guild == changed.game.guild then w.comes(changed.full, not changed.online) end
                w.fire("FRIENDLIST_UPDATE")
                w.fire("BN_FRIEND_INFO_CHANGED", 1)
            end
        end
    end
    -- One who was in no guild becomes a member; the others' games know of him once they ask for the list anew.
    function net.enlist(w)
        w.game.guild, w.game.members = GUILD, members
        members[#members + 1] = { name = w.full, online = w.online, class = w.game.class, level = w.game.level,
            guid = w.game.guid }
        for _, other in ipairs(net.worlds) do
            if other ~= w and other.game.guild == GUILD then other.unlisted[w.full] = true end
        end
        w.fire("PLAYER_GUILD_UPDATE", "player")
    end
    -- A character friend, both ways.
    function net.friends(a, b)
        a.game.friends[#a.game.friends + 1] = { name = b.full, connected = b.online, guid = b.game.guid }
        b.game.friends[#b.game.friends + 1] = { name = a.full, connected = a.online, guid = a.game.guid }
    end
    -- Battle.net friends, both ways: each knows the other's game account by a number of his own. title: friends in this game
    -- alone.
    function net.bnet(a, b, project, client, title)
        local function Account(of, id)
            return { characterName = of.full, realmName = "Nowhere", isOnline = of.online,
                clientProgram = client or "WoW", wowProjectID = project or 5, gameAccountID = id, playerGuid = of.game.guid,
                factionName = "Horde", classFilename = of.game.class or "WARRIOR", characterLevel = 60,
                className = of.env.LOCALIZED_CLASS_NAMES_MALE[of.game.class or "WARRIOR"] }
        end
        local ab, ba = 100 + #net.worlds * 10 + #a.game.bnet, 200 + #net.worlds * 10 + #b.game.bnet
        a.game.bnet[#a.game.bnet + 1] = { Account(b, ab), title = title }
        b.game.bnet[#b.game.bnet + 1] = { Account(a, ba), title = title }
        net.links[a][ab], net.links[b][ba] = b, a
        net.back = net.back or {}
        net.back[a] = net.back[a] or {}
        net.back[b] = net.back[b] or {}
        net.back[b][a], net.back[a][b] = ba, ab      -- the number the receiver knows the sender by
    end
    function net.login(w, reload)
        w.online, w.old = true, {}
        Sync(w)
        w.enter(w, reload)
    end
    function net.logout(w)
        w.online = false
        Sync(w)
    end
    -- Those in one group from now on, the first of them leading it; one by himself: in none any more. raid: it is one.
    function net.group(list, raid)
        for i, w in ipairs(list) do
            local others = {}
            for j, other in ipairs(list) do
                if j ~= i then
                    others[#others + 1] = { name = other.full, class = other.game.class, lead = j == 1, guid = other.game.guid }
                end
            end
            w.joins(others[1] and others or nil, i == 1, raid)
        end
    end
    -- What a group is listed for in the game's group finder from now on (nothing: no longer), by who leads it or is alone:
    -- all of it have it there.
    local function Lists(w, ids)
        local all = { w }
        for _, its in ipairs(w.game.group and w.game.group.members or {}) do all[#all + 1] = Find(its.name) end
        for _, one in ipairs(all) do one.lists(table.unpack(ids or {})) end
    end
    function net.lists(w, ...) Lists(w, { ... }) end
    -- The group one leads, or is alone in, with another in it from now on; he leaves all queues he stands in by himself, and
    -- what he has listed himself for is over: he is in a group that has its own.
    function net.unite(from, to)
        local list = { from }
        for _, its in ipairs(from.game.group and from.game.group.members or {}) do
            for _, w in ipairs(net.worlds) do
                if w.full == its.name then list[#list + 1] = w end
            end
        end
        list[#list + 1] = to
        to.leaves()
        local ids, own = from.game.finder, to.game.finder
        to.game.finder = nil
        net.group(list, #list > 5)
        if ids or own then Lists(from, ids) end
    end
    -- What one has invited to is asked of who is in the game and in no group; what he has not taken himself (auto: his addon
    -- does not), the test does (w.pending). Who does not lead his group only suggests it, and who leads it says yes to that:
    -- the invitation is his then (net.hints: { who, whom } each).
    net.hints = {}
    local function Bid(from, at)
        local to = type(at) == "number" and net.links[from][at] or type(at) == "string" and Find((at:gsub("%-", " ", 1)))
        if not (to and to.online) then return end
        local group = from.game.group
        if group and not group.lead and not group.helps then
            net.hints[#net.hints + 1] = { from.short, to.short }
            for _, its in ipairs(group.members) do
                if its.lead then from = Find(its.name) or from end
            end
        end
        to.invites(from.full, from.game.guid, function(accepted)
            if accepted then net.unite(from, to) end
        end)
    end
    -- The zone one is in, as the guild's list has it, and the communities'; nil for Orgrimmar.
    function net.zone(w, area)
        for _, entry in ipairs(members) do
            if entry.name == w.full then entry.area = area end
        end
        for _, club in ipairs(net.clubs) do
            local its, i = Entry(club, w.full)
            if its then
                its.area = area
                Tell(club, w, "CLUB_MEMBER_UPDATED", club.id, i)
            end
        end
    end

    -- A WoW community: its name; those of the players here who are in it; others, who play without the addon: { name
    -- ("Name Surname"), presence (1 in the game, the default; 2 in the app alone, 3 offline, 4 away, 5 busy), faction (0
    -- Horde, the default; 1 Alliance; false: the game does not tell it), race (2 an orc, the default; false: not told),
    -- class, level, area, missing (the game tells nothing of him), noname (nothing of his name) } each. kind: another
    -- Enum.ClubType; dash: the game writes its members' names with a "-" between name and surname. club.both: open to both
    -- sides.
    function net.club(name, list, others, kind, dash)
        local club = { id = 9000 + #net.clubs + 1, name = name, type = kind or 1, members = {}, dash = dash }
        net.clubs[#net.clubs + 1] = club
        for _, w in ipairs(list or {}) do net.join(club, w, true) end
        for _, its in ipairs(others or {}) do net.member(club, its, true) end
        return club
    end
    local function Written(club, full) return club.dash and (full:gsub(" ", "-", 1)) or full end
    -- One of the players here joins it: his game tells him of it, the others' of him. quiet: as it was before all began.
    function net.join(club, w, quiet)
        local its, i = Entry(club, w.full)
        if not its then
            its = { full = w.full, name = Written(club, w.full), presence = w.online and 1 or 3, world = true,
                faction = w.game.faction == "Alliance" and 1 or 0, class = w.game.class, level = w.game.level,
                guid = w.game.guid }
            club.members[#club.members + 1] = its
            i = #club.members
        end
        w.game.clubs = w.game.clubs or {}
        if not In(w, club) then table.insert(w.game.clubs, club) end
        if quiet then return its end
        if w.online then w.fire("CLUB_ADDED", club.id) end
        Tell(club, w, "CLUB_MEMBER_ADDED", club.id, i)
        return its
    end
    -- One who plays without the addon joins it, as above.
    function net.member(club, its, quiet)
        local entry = { full = its.name, name = Written(club, its.name), presence = its.presence or 1,
            faction = its.faction, race = its.race, class = its.class or "WARRIOR", level = its.level or 60, area = its.area,
            guid = "Player-3-" .. its.name:gsub(" ", ""), missing = its.missing, noname = its.noname }
        club.members[#club.members + 1] = entry
        if not quiet then Tell(club, nil, "CLUB_MEMBER_ADDED", club.id, #club.members) end
        return entry
    end
    -- One of them leaves it, a player here or not; his game tells him he is out of it.
    function net.leave(club, full)
        local its, i = Entry(club, full)
        if not its then return end
        its.removed = true
        local w = Find(full)
        if w and w.game.clubs then
            for j, other in ipairs(w.game.clubs) do
                if other == club then table.remove(w.game.clubs, j) break end
            end
            if w.online then w.fire("CLUB_REMOVED", club.id) end
        end
        Tell(club, w, "CLUB_MEMBER_REMOVED", club.id, i)
    end
    -- One who plays without the addon comes, goes, is away.
    function net.presence(club, full, presence)
        local its, i = Entry(club, full)
        its.presence = presence
        Tell(club, nil, "CLUB_MEMBER_PRESENCE_UPDATED", club.id, i, presence)
    end
    -- One of them who is no player here goes elsewhere: area, the zone the game tells of him.
    function net.where(club, full, area)
        local its, i = Entry(club, full)
        its.area = area
        Tell(club, nil, "CLUB_MEMBER_UPDATED", club.id, i)
    end
    -- One's side as the game has it: 0 Horde, 1 Alliance; nil where neither his faction nor his race tells it, who in a
    -- community of one side is of that one.
    local HORDE = { [2] = true, [5] = true, [6] = true, [8] = true }
    local function Side(entry)
        if entry.faction == nil then return 0 end
        if entry.faction ~= false then return entry.faction end
        if entry.race == false then return nil end
        return HORDE[entry.race or 2] and 0 or 1
    end
    -- Whether a whisper finds one: a player here who is in the game, or one in a community who plays without the addon (his
    -- name, second), in the game too and of the same side.
    function net.present(from, to)
        local full = to:gsub("%-", " ")
        local w = Find(full)
        if w then return w.online end
        for _, club in ipairs(net.clubs) do
            local entry = Entry(club, full)
            local side = entry and Side(entry)
            if side == nil and not club.both then side = from.game.faction == "Alliance" and 1 or 0 end
            if entry and (entry.presence == 1 or entry.presence == 4 or entry.presence == 5)
                and side == (from.game.faction == "Alliance" and 1 or 0) then
                return true, full
            end
        end
        return false
    end
    -- What was taken by the game is carried: to the guild's members online, himself too, to the one whispered, to the
    -- account. A whisper finds nobody by the first name alone; the game says in the chat where it found no one. One who has
    -- left says nothing any more, though his addon goes on here.
    local function Carry(from, its)
        if not from.online then return end
        local function To(w, ...)
            if w and w.online and w.prefixes[its.prefix] then w.fire(...) end
        end
        if its.how == "GUILD" then
            for _, w in ipairs(net.worlds) do
                if w.game.guild == from.game.guild then
                    To(w, "CHAT_MSG_ADDON", its.prefix, its.text, "GUILD", from.full, w.full, 0, 0, "", 0)
                end
            end
        elseif its.how == "PARTY" or its.how == "RAID" then
            for _, one in ipairs(from.game.group and from.game.group.members or {}) do
                To(Find(one.name), "CHAT_MSG_ADDON", its.prefix, its.text, its.how, from.full, from.full, 0, 0, "", 0)
            end
            To(from, "CHAT_MSG_ADDON", its.prefix, its.text, its.how, from.full, from.full, 0, 0, "", 0)
        elseif its.how == "WHISPER" then
            local found, stranger = net.present(from, its.to)
            local w = Find((its.to:gsub("%-", " ")))
            if stranger then net.strangers[stranger] = (net.strangers[stranger] or 0) + 1 end
            if not found then
                net.offline = net.offline + 1
                from.env.C_Timer.After(0.2, function()
                    from.system(from.env.ERR_CHAT_PLAYER_NOT_FOUND_S:format(its.to))
                end)
            end
            if w then To(w, "CHAT_MSG_ADDON", its.prefix, its.text, "WHISPER", from.full, w.full, 0, 0, "", 0) end
        elseif its.how == "BN" then
            local w = net.links[from][its.to]
            if w then To(w, "BN_CHAT_MSG_ADDON", its.prefix, its.text, "WHISPER", net.back[w][from]) end
        end
    end
    net.offline = 0
    function net.carry()
        local more = true
        while more do
            more = false
            for _, w in ipairs(net.worlds) do
                while w.sent[net.carried[w] + 1] do
                    net.carried[w] = net.carried[w] + 1
                    Carry(w, w.sent[net.carried[w]])
                    more = true
                end
                -- Whom he invites is asked; what he says in the guild's chat, and whispers, is heard.
                net.bids[w], net.lines[w] = net.bids[w] or 0, net.lines[w] or 0
                while w.invited[net.bids[w] + 1] do
                    net.bids[w] = net.bids[w] + 1
                    Bid(w, w.invited[net.bids[w]])
                    more = true
                end
                while w.told[net.lines[w] + 1] do
                    net.lines[w] = net.lines[w] + 1
                    local its = w.told[net.lines[w]]
                    for _, other in ipairs(net.worlds) do
                        if its[2] == "GUILD" and other.online and other.game.guild and other.game.guild == w.game.guild then
                            other.guildSays(its[1], w.full, w.game.guid)
                        elseif its[2] == "WHISPER" and other.full == its[3] and other.online then
                            other.whispers(its[1], w.full, w.game.guid)
                        end
                    end
                    more = true
                end
            end
        end
    end
    -- So many seconds for all, side by side.
    function net.pass(seconds)
        local step = 0.1
        for _ = 1, math.floor(seconds / step + 0.5) do
            for _, w in ipairs(net.worlds) do w.pass(step) end
            net.carry()
        end
    end
    -- A player's game left and come back: the next session with what this one saved.
    function net.again(w, gap, change, stays)
        if not stays then net.logout(w) end
        local next = w.again(change, gap or 100)
        for _, other in ipairs(net.worlds) do
            if other ~= w then other.pass(gap or 100) end
        end
        next.full, next.short, next.online = w.full, w.short, stays == true
        next.absent = function(full) return not net.present(next, full) end
        for i, its in ipairs(net.worlds) do
            if its == w then net.worlds[i] = next end
        end
        net.carried[next], net.links[next] = 0, net.links[w]
        if net.back then
            net.back[next] = net.back[w]
            for _, other in pairs(net.back) do
                if other[w] then other[next] = other[w] end
            end
        end
        for _, links in pairs(net.links) do
            for id, other in pairs(links) do
                if other == w then links[id] = next end
            end
        end
        return next
    end
    -- The interface loaded anew: a moment, in which the others see him in the game all the same.
    function net.reload(w)
        local next = net.again(w, 5, nil, true)
        next.old = {}
        next.enter(next, true)
        return next
    end
    -- All messages one sent: "how to text" each, from the index on.
    function net.said(w, from)
        local list = {}
        for i = from or 1, #w.sent do
            local its = w.sent[i]
            list[#list + 1] = its.how .. (its.to and " " .. tostring(its.to) or "") .. " " .. its.text:sub(1, 1)
        end
        return table.concat(list, ", ")
    end
    return net
end
return Network

end
