local _, ns = ...

-- Sharing with the guild, the communities and friends. Each player who runs this addon tells the others his rank, his Rank
-- Points, his kills and what he wears, over the game's own hidden channel for addons: nothing of it shows in anyone's chat,
-- and only those who run the addon hear it. As he comes into the world he tells his guild, his friends online and his
-- Battle.net friends in this game, and asks them for theirs; after that he tells only what changed, once it has stood for a
-- while. A WoW community has no such channel: each of its members in the game is whispered to, asked once, and told more
-- only once he has answered, as only those who run the addon do. Out of a battleground he tells and asks all of them anew,
-- as nothing goes out there and what was told may not have reached him. What is heard is kept by name (char.people) and
-- shown on the page Guild (GuildPage.lua) as it was told last, whether or not they are online.
-- With whom he shares has a switch each: the guild, his friends, and each community; and so has what of him: "tell:" and a
-- part (Switches.lua). Whoever he does not share with is told nothing and not answered, but asked to forget him: those
-- online, and those who come into the world later, too (Queue.lua). He still hears the others.
-- A message: "H1;race;class;rank;points;kills;items;version;week;sex;runs;runs". H asks for an answer, C does not, F asks
-- to be forgotten and has nothing after the 1; the 1 is the form's number, so that later versions can tell theirs apart and
-- add to its end. The items are those of Share.SLOTS in order, each its number and, where it has one, its random suffix
-- after a colon ("19107:1234"); nothing for a place with nothing in it. The version is the addon's (none before 0.11.0),
-- week the Rank Points gained since the week began (none before 0.12.0), sex 2 for a man and 3 for a woman (none before
-- 1.0.0). The runs are those of battlegrounds won in a row (Teammates.lua; none before 1.1.0), all of them and those with
-- the guild: "11:2:499322:499330", the best, the one now, and when each of the steps was reached first, in hours since
-- 1970. Messages of other kinds are Queue.lua's (Share.Hear).

local Share = {}
ns.Share = Share
local Game, Character = ns.Game, ns.Character
local Ask, Text, Number, Held = Game.Ask, Game.Text, ns.Number, Game.Held

-- What its messages are known by: the game takes 16 letters at most, one less than the addon's name has.
local PREFIX, FORM = "KinetixPVP", "1"
Share.FORGET = "F" .. FORM
-- The places told, in this order: those of the page Gear (GearSlots.lua).
Share.SLOTS = { 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 11, 12, 13, 14, 16, 17, 18 }
local HOME = LE_PARTY_CATEGORY_HOME or 1 -- his own group, not the one a battleground puts him in
local LONGEST = 255                     -- the longest message the game sends
Share.LONGEST = LONGEST
local MOST = 1000                       -- the most people kept: of the others those heard of longest ago go first
local SPACE, RETRY, TRIES = 1.2, 10, 30 -- from one message to the next; where the game refused it, and how often
local SETTLE = 8                        -- in the world so long before the first word, for guild and friends to be known
local QUIET, LATEST = 45, 120           -- so long a change must stand before it is told, but no longer than this
local AGAIN = 60                        -- each one is answered once in so long at most
local RECENT = 600                      -- the interface loaded anew, all are asked again where they were not within so long
local BRIGHT = 0.52                     -- a class's color is no darker than that where it is written in
local HOUR = 3600
local BACK = 900                        -- who asked to be forgotten and tells of himself again within so long is as he was
-- Of two messages of one family waiting for the same one only the newer goes out: what he has done and wears, whether he
-- is in a queue, whether he asks to join. The first letter of the two that ask for an answer, by the one that does not.
-- What is about a queue, and a call for help, goes out before the cards and the news: it is of use only now. How far he is
-- with the challenges (Challenges.lua), and with dungeons and raids (SharePve.lua), goes last; and first of all that
-- somebody is to forget him, as he may be told anew in another way.
local FAMILY = { H = 1, C = 1, F = 1, A = 2, Q = 2 }
local HASTE = { F = 0, A = 1, Q = 1, J = 1, G = 1, M = 1, S = 1, O = 1, I = 1, D = 1, T = 3, R = 3 }
-- What is news goes as it is, never one in the place of another (News.lua), and so do which dungeon was reset (Runs.lua) and
-- what was said in the guild's chat (Wins.lua).
local ALONE = { D = true, E = true, I = true }
-- What is told but once; all else is told anew where a switch was turned meanwhile (Share.Turned).
local ONCE = { D = true, E = true, G = true, I = true, J = true, M = true, O = true, S = true }
local ASKS = { C = "H", Q = "A" }
local RESULT = Enum and Enum.SendAddonMessageResult or ns.EMPTY
-- What the game says when it holds a message back for now: too many at once, or none at all where it is; and when the one it
-- is for is not in the game.
local HELD = { [RESULT.AddonMessageThrottle or 3] = true, [RESULT.ChannelThrottle or 8] = true,
    [RESULT.AddOnMessageLockdown or 11] = true }
local AWAY = RESULT.TargetOffline or 12
local MISSED = 5                        -- a whisper that finds no one is told of in the chat within so long

------------------------------------------------------------------ names

-- A name as the game's lists have it, and as the one a message is from: each has a surname in this game, behind the name
-- after a blank, and the two together are his alone; no realm belongs to it. Of a unit the game tells the two apart, and in
-- a link there is a "-" between them. What has the game's own signs in it is no name.
function Share.Full(name, surname)
    name, surname = Text(name), Text(surname)
    if not name or name:find("[|%c]") then return nil end
    if name:find(" ", 1, true) then return name end
    return surname and name .. " " .. surname or (name:gsub("%-", " ", 1))
end
function Share.Me() return Share.Full(Ask(UnitName, "player")) end

------------------------------------------------------------------ his card

local function Whole(n) return n and ("%d"):format(math.floor(n)) or "" end

-- What he wears in a place, as it is told; bare: without its suffix.
local function Wears(slot, bare)
    local id = Character.Worn(slot)
    if not id then return "" end
    local link = not bare and Text(Ask(GetInventoryItemLink, "player", slot))
    local found = link and link:match("item:%d+:[^:]*:[^:]*:[^:]*:[^:]*:[^:]*:(%-?%d+)")
    local suffix = found and tonumber(found)
    return suffix and suffix ~= 0 and ("%d:%d"):format(id, suffix) or Whole(id)
end

-- One of his runs, as it is told; nothing where he has none.
local function Run(its)
    if its.best == 0 then return "" end
    local list = { its.best, its.now }
    for i, step in ipairs(ns.Teammates.STEPS) do list[i + 2] = Whole(its.steps[step] and its.steps[step] / HOUR) end
    return (table.concat(list, ":"):gsub(":+$", ""))
end

-- What he tells of himself; kind "H" asks for theirs, "C" does not. Where it is too long for one message, it is told without
-- the items' suffixes (bare). A part of it he does not share stays empty; all: as it is for himself.
function Share.Card(kind, bare, all)
    local race, sex = Game.Body()
    local ranked, geared, feats = all or ns.Wants("tell:rank"), all or ns.Wants("tell:gear"), all or ns.Wants("tell:feats")
    local rank, items = ranked and Game.Rank() or nil, {}
    local own, ours = ns.Teammates.Runs()
    for i, slot in ipairs(geared and Share.SLOTS or ns.EMPTY) do items[i] = Wears(slot, bare) end
    local text = table.concat({ kind .. FORM, Whole(race), Character.Class() or "", Whole(rank and rank.rank),
        Whole(rank and rank.total), Whole(ranked and Game.Kills() or nil), table.concat(items, ","), ns.VERSION,
        Whole(ranked and ns.Totals.Week() or nil), Whole(sex), feats and Run(own) or "", feats and Run(ours) or "" },
        ";"):gsub(";+$", "")
    if #text <= LONGEST then return text end
    return not bare and Share.Card(kind, true, all) or nil
end

local function Bounded(text, most)
    local n = text and tonumber(text)
    return n and n >= 0 and n <= most and n % 1 == 0 and n or nil
end

-- A run read: { best, now, steps: when each of them was reached first, by how many it is }; nil for none, and for what can
-- not be one.
local function Told(text)
    local best, now, rest = (text or ""):match("^(%d+):(%d+)(.*)$")
    best, now = Bounded(best, 9999), Bounded(now, 9999)
    if not (best and now) or best == 0 or now > best then return nil end
    local its, n = { best = best, now = now, steps = {} }, 0
    for hour in rest:gmatch(":(%d*)") do
        n = n + 1
        local step, at = ns.Teammates.STEPS[n], Bounded(hour, 9999999)
        if step and step <= best and at and at > 0 then its.steps[step] = at * HOUR end
    end
    return its
end

-- A message read: { kind, race, class, rank, points, kills, items = { [slot] = item }, suffix = { [slot] = number },
-- version, week, sex, runs, ours }; nil for anything else. Figures out of bounds are taken as not told.
function Share.Read(text)
    if type(text) ~= "string" or ns.Hidden(text) or #text > LONGEST then return nil end
    if text == Share.FORGET or text:sub(1, #FORM + 2) == Share.FORGET .. ";" then return { kind = "F" } end
    local kind, race, class, rank, points, kills, items, rest =
        text:match("^([HC])" .. FORM .. ";(%d*);(%u*);(%d*);(%d*);(%d*);([%d:,%-]*)(.*)")
    if not kind or #class < 2 or #class > 16 then return nil end
    local card = { kind = kind, race = Bounded(race, 9999), class = class, rank = Bounded(rank, Game.LAST),
        points = Bounded(points, 99999999), kills = Bounded(kills, 999999999), items = {}, suffix = {},
        version = rest:match("^;(%d%d?%d?%.%d%d?%d?%.%d%d?%d?)%f[^%d]") }
    -- Of this week's points there are no more than of the season's.
    card.week = Bounded(rest:match("^;[^;]*;(%d+)"), math.min(card.points or 0, 99999))
    card.sex = tonumber((rest:match("^;[^;]*;[^;]*;([23])%f[^%d]")))
    local own, ours = rest:match("^;[^;]*;[^;]*;[^;]*;([%d:]*);?([%d:]*)")
    card.runs, card.ours = Told(own), Told(ours)
    local n = 0
    for its in (items .. ","):gmatch("([^,]*),") do
        n = n + 1
        local slot = Share.SLOTS[n]
        if not slot then break end
        local id, suffix = its:match("^(%d+):?(%-?%d*)$")
        id, suffix = Bounded(id, 99999999), tonumber(suffix)
        if id and id > 0 then
            card.items[slot] = id
            if suffix and suffix ~= 0 and math.abs(suffix) < 1000000 then card.suffix[slot] = suffix end
        end
    end
    return card
end

-- Himself as the page shows the others.
function Share.Mine() return Share.Read(Share.Card("C", nil, true)) or { items = {}, suffix = {} } end

------------------------------------------------------------------ who is there

-- The game's word for a class ("WARRIOR"), by its name in the player's own language, as the friends lists have it.
local function Token(name)
    for _, names in ipairs({ LOCALIZED_CLASS_NAMES_MALE or ns.EMPTY, LOCALIZED_CLASS_NAMES_FEMALE or ns.EMPTY }) do
        for token, its in pairs(names) do
            if its == name then return token end
        end
    end
end

-- The guild's members by name; those online with what the game tells of them, { level, class, area, guid }, the others
-- false. known once the game has told them; fresh: when it did so last (GetTime), as it tells an old list too; whole:
-- whether those who are offline are among them, which the player can turn off. voices: who spoke on the guild's channel
-- before the game had told that he is in it.
local roster, known, fresh, whole, voices = {}, false, 0, true, {}
local function Roster()
    roster, whole = {}, Ask(GetGuildRosterShowOffline) ~= false
    if not Ask(IsInGuild) then
        known = true
        return
    end
    local many = Number((Ask(GetNumGuildMembers))) or 0
    for i = 1, many do
        local name, _, _, level, _, area, _, _, online, _, class, _, _, _, _, _, guid = Game.All(GetGuildRosterInfo, i)
        name = Share.Full(name)
        if name then
            roster[name] = online == true
                and { level = Number(level), class = Text(class), area = Text(area), guid = Text(guid) }
        end
    end
    known = many > 0
    if known then voices = {} end
end

-- The friends by name, in the same way.
local function Friends()
    local list, lists = {}, C_FriendList
    for i = 1, Number((Ask(lists and lists.GetNumFriends))) or 0 do
        local info = Ask(lists.GetFriendInfoByIndex, i)
        local name = type(info) == "table" and Share.Full(info.name)
        if name then
            list[name] = info.connected == true
                and { level = Number(info.level), class = Token(info.className), area = Text(info.area),
                    guid = Text(info.guid) }
        end
    end
    return list
end

-- Whether a Battle.net friend's account plays this game now, as another of the player's: the game's own friends list
-- asks the same.
local function Playing(info)
    return type(info) == "table" and info.isOnline == true and info.clientProgram == (BNET_CLIENT_WOW or "WoW")
        and (WOW_PROJECT_ID == nil or info.wowProjectID == WOW_PROJECT_ID) and Number(info.gameAccountID) ~= nil
        and Text(info.characterName) ~= nil and info.playerGuid ~= Ask(UnitGUID, "player")
end

-- Whether a Battle.net friend is one in this game alone, made by his character's name.
local TITLE = Enum and Enum.BattleNetFriendLevel and Enum.BattleNetFriendLevel.Title
local function Here(friend) return type(friend) == "table" and TITLE ~= nil and friend.friendLevel == TITLE end

-- The Battle.net friends in this game now: { id (their game account's), name, and as above; how and to: the way a message
-- reaches him } each. The game itself whispers to one who is a friend in this game alone, by his name ("TITLE"), and so
-- does this; but not across the sides: where a whisper finds no one the game says so in the chat.
local function Accounts()
    local list, battle = {}, C_BattleNet
    for i = 1, Number((Ask(BNGetNumFriends))) or 0 do
        local here = Ask(Here, (Ask(battle and battle.GetFriendAccountInfo, i))) == true
        for j = 1, Number((Ask(battle and battle.GetFriendNumGameAccounts, i))) or 0 do
            local info = Ask(battle.GetFriendGameAccountInfo, i, j)
            if Ask(Playing, info) == true then
                local side = Text(info.factionName)
                local its = { id = info.gameAccountID, name = Share.Full(info.characterName),
                    level = Number(info.characterLevel), class = Token(info.className) or Text(info.classFilename),
                    area = Text(info.areaName), guid = Text(info.playerGuid), alliance = side and side == "Alliance" }
                its.how, its.to = "BN", its.id
                if here and its.alliance == Game.Alliance() then its.how, its.to = "TITLE", its.name end
                list[#list + 1] = its
            end
        end
    end
    return list
end

------------------------------------------------------------------ communities

-- The WoW communities he is in, { id, key (its number as text), name, on, both } each in the game's order; both: open to
-- both sides, as few are; on false for those he left out among the addon's switches ("club:" and the key). And the
-- members of those he did not, by name as the guild's: those in the game with what it tells of them, { level, class, area,
-- guid, at (when it told so: GetTime) }, the others false. A whisper reaches nobody of the other side, and one in the game's
-- app alone is not in the game: those are left out, as is one whose side is not told in a community open to both, and a
-- Battle.net community, whose members have no character's name. where: the names of the communities each is in; inside: the
-- names of each one's members, by its key; mixed: whether it is open to both sides, by its key; joined: whether the game has
-- told of them yet. Asked anew once the game has told something changed (stale), but not while the chat is held back: all it
-- tells of them then is hidden. asked: who of them was asked for his card in this session, or came into the game in it and
-- asks himself; hello: whether all were, after the login.
-- The game has a community's members only once it was asked for them, as its own window does when it is opened (Focus). It
-- may not tell who of them comes and goes after that: whoever is heard is in the game, and one a whisper did not reach is
-- not (sure: { on, at: GetTime } by name), until it tells of him anew (turned: whom it has since, by the community's key
-- and his number there).
local CHARACTER = Enum and Enum.ClubType and Enum.ClubType.Character or 1
local PRESENT = { [1] = true, [4] = true, [5] = true }      -- Online, Away, Busy (Enum.ClubMemberPresence)
local communities, members, where, inside, joined, stale, clubbed = {}, {}, {}, {}, false, true, 0
local asked, hello, mixed, sure, turned = {}, false, {}, {}, {}

-- One member as the game tells of him: his name, and what it tells of him where he is in the game, else false; nothing for
-- one who is nobody to be told anything. His side as the game tells it (Enum.PvPFaction: 1 the Alliance), else as his race
-- has it; both: of a community open to both sides.
local function Member(id, number, both)
    local info = Ask(C_Club and C_Club.GetMemberInfo, id, number)
    if type(info) ~= "table" or info.isSelf == true then return nil end
    local name = Share.Full(info.name)
    local side = Number(info.faction)
    if side == nil then
        local race = Ask(C_CreatureInfo and C_CreatureInfo.GetFactionInfo, Number(info.race))
        local tag = type(race) == "table" and Text(race.groupTag)
        if tag then side = tag == "Alliance" and 1 or 0 end
    end
    if not name or name == Share.Me() or side == nil and both then return nil end
    if side ~= nil and (side == 1) ~= (Game.Alliance() == true) then return nil end
    if not PRESENT[Number(info.presence) or 0] then return name, false end
    local class = Ask(C_CreatureInfo and C_CreatureInfo.GetClassInfo, Number(info.classID))
    return name, { level = Number(info.level), class = type(class) == "table" and Text(class.classFile) or nil,
        area = Text(info.zone), guid = Text(info.guid), at = GetTime() }
end

local function Gather()
    local list = Ask(C_Club and C_Club.GetSubscribedClubs)
    if type(list) ~= "table" then return end
    local found, all, from, by, open = {}, {}, {}, {}, {}
    for _, info in ipairs(list) do
        local id = type(info) == "table" and Number(info.clubType) == CHARACTER and info.clubId or nil
        local name = id ~= nil and not ns.Hidden(id) and Text(info.name)
        if name then
            local key = tostring(id)
            local its = { id = id, key = key, name = name, on = ns.Wants("club:" .. key), both = info.crossFaction == true }
            found[#found + 1], by[key], open[key] = its, its.on and {} or nil, its.both
            local numbers = its.on and Ask(C_Club.GetClubMembers, id)
            for _, number in ipairs(type(numbers) == "table" and numbers or ns.EMPTY) do
                local who, on = Member(id, number, its.both)
                if who then
                    if turned[key .. ":" .. tostring(number)] then sure[who] = nil end
                    if on or all[who] == nil then all[who] = on end
                    from[who] = from[who] or {}
                    from[who][#from[who] + 1] = name
                    by[key][#by[key] + 1] = who
                end
            end
        end
    end
    for who, its in pairs(sure) do
        if all[who] == nil then
            sure[who] = nil
        elseif its.on then
            all[who] = all[who] or { at = its.at }
        else
            all[who] = false
        end
    end
    communities, members, where, inside, mixed, turned = found, all, from, by, open, {}
    stale, joined, clubbed = false, joined or found[1] ~= nil, GetTime()
end
local function Members()
    if stale and not Held() then pcall(Gather) end
    return members
end

-- One of a community he has not left out, as the game tells of him anew: whether he is in the game (comes: it tells of just
-- that), where. One it had not told of, or what it tells while the chat is held back, has the whole of them asked anew.
local function Anew(id, number, comes)
    local open = id ~= nil and not ns.Hidden(id) and not ns.Hidden(number)
    if comes and open then turned[tostring(id) .. ":" .. tostring(number)] = true end
    if stale then return end
    if Held() or not open then
        stale = true
        return
    end
    if not inside[tostring(id)] then return end
    local ok, who, on = pcall(Member, id, number, mixed[tostring(id)])
    if not ok or who and members[who] == nil then
        stale = true
    elseif who then
        if comes then sure[who] = nil elseif sure[who] then on = members[who] and (on or members[who]) end
        if on and not members[who] then asked[who] = true end
        members[who], clubbed = on, GetTime()
    end
end
ns.On({ "CLUB_MEMBER_PRESENCE_UPDATED", "CLUB_MEMBER_UPDATED" }, function(event, id, number)
    Anew(id, number, event == "CLUB_MEMBER_PRESENCE_UPDATED")
end)

-- The members of his communities, of those the game does not have yet: it tells once it has (CLUB_MEMBERS_UPDATED). Where he
-- has come into the world in a dungeon it is asked as he is out of it, and then so are all, as these were not known in
-- there; out of a battleground they are in any case (Queue.lua).
local later = false
local function Focus()
    if Held() then
        if later then return end
        later = true
        return Game.Free(function()
            later = false
            if ns.Queue.Mine().inside then Focus() else Share.Anew() end
        end)
    end
    Members()
    for _, its in ipairs(communities) do
        if its.on and Ask(C_Club.AreMembersReady, its.id) ~= true then Ask(C_Club.FocusMembers, its.id) end
    end
end

-- A member of a community was heard (on), or a whisper to him found no one.
local function Sure(name, on)
    if Members()[name] == nil then return end
    sure[name] = { on = on, at = GetTime() }
    if not on then members[name] = false elseif not members[name] then members[name] = { at = GetTime() } end
end

-- His communities, as above; one of them, by its key.
function Share.Communities()
    Members()
    return communities
end
function Share.Community(key)
    for _, its in ipairs(Share.Communities()) do
        if its.key == key then return its end
    end
end

-- Whether the guild's list has one as gone who is still in the game by what was told of a community's members before it.
local function Left(name)
    return roster[name] == false and (members[name] and members[name].at or 0) <= fresh
end

-- Who is online now, by name.
local function Online()
    local set = {}
    for name, on in pairs(Members()) do set[name] = on and true or nil end
    for name, on in pairs(roster) do set[name] = on and true or not Left(name) and set[name] or nil end
    for name, on in pairs(Friends()) do set[name] = set[name] or on and true or nil end
    for _, its in ipairs(Accounts()) do set[its.name] = true end
    return set
end

-- Everyone online but himself, by name, with what the game tells of them and the way a message reaches them: { level, class,
-- area, guid, how ("WHISPER", "BN" or "TITLE"), to, at (when the game told that: GetTime); of a Battle.net friend besides
-- his game account's number (id) and whether he is of the Alliance (alliance) }.
local listed = 0                        -- when it told the friends
function Share.There()
    if not known then Roster() end
    local there = {}
    for name, its in pairs(Members()) do
        if its and not Left(name) then
            its.how, its.to = "WHISPER", name
            there[name] = its
        end
    end
    for _, its in ipairs(Accounts()) do
        its.at = GetTime()
        there[its.name] = its
    end
    for i, list in ipairs({ Friends(), roster }) do
        for name, its in pairs(list) do
            if its then
                its.how, its.to, its.at = "WHISPER", name, i == 1 and listed or fresh
                there[name] = its
            end
        end
    end
    there[Share.Me() or ""] = nil
    return there
end

-- The names of those online by the game's own numbers for them.
function Share.Guids()
    local names = {}
    for name, its in pairs(Share.There()) do
        if its.guid then names[its.guid] = name end
    end
    return names
end

-- What one is to him as far as the game has told: "friend" for a member of the guild and for a friend, "bnet" for a
-- Battle.net friend who is in this game now, "club" for a member of a community; nil for a stranger.
local function Known(name)
    if roster[name] ~= nil or Friends()[name] ~= nil then return "friend" end
    for _, its in ipairs(Accounts()) do
        if its.name == name then return "bnet" end
    end
    if Members()[name] ~= nil then return "club" end
end

-- What one is to him: "guild" for one of the guild, himself too, "friend" for a friend, "club" for a member of one of his
-- communities; nil for none of these.
function Share.Tie(name)
    if not known then Roster() end
    if name == Share.Me() then return Ask(IsInGuild) == true and "guild" or nil end
    if roster[name] ~= nil then return "guild" end
    local how = Known(name)
    return how == "bnet" and "friend" or how
end

-- The same for all of them at once, by name, for those who look at many; or of one kind all there are, whatever else they
-- are too.
function Share.Ties(kind)
    if not known then Roster() end
    local ties = {}
    local function Add(word, name) if not kind or kind == word then ties[name] = word end end
    for name in pairs(Members()) do Add("club", name) end
    for name in pairs(Friends()) do Add("friend", name) end
    for _, its in ipairs(Accounts()) do Add("friend", its.name) end
    for name in pairs(roster) do Add("guild", name) end
    return ties
end

-- Whom he shares with as they are of his guild, or his friends, by name.
local function Others()
    local set = {}
    for name in pairs(ns.Wants("share:guild") and roster or ns.EMPTY) do set[name] = true end
    if not ns.Wants("share:friends") then return set end
    for name in pairs(Friends()) do set[name] = true end
    for _, its in ipairs(Accounts()) do set[its.name] = true end
    return set
end

-- Whether he shares with anyone at all, and that part of him where one is given: "rank", "gear", "queue", "fight", "feats"
-- or "runs"; and whether with this one.
function Share.On(part)
    if not ns.db or part and not ns.Wants("tell:" .. part) then return false end
    if ns.Wants("share:guild") or ns.Wants("share:friends") then return true end
    for _, its in ipairs(Share.Communities()) do if its.on then return true end end
    return false
end
function Share.With(name, part)
    if not ns.db or part and not ns.Wants("tell:" .. part) then return false end
    if ns.Wants("share:guild") and (roster[name] ~= nil or voices[name]) then return true end
    if ns.Wants("share:friends") then
        if Friends()[name] ~= nil then return true end
        for _, its in ipairs(Accounts()) do if its.name == name then return true end end
    end
    return Members()[name] ~= nil
end

-- Where one is from: the guild, his communities, a friend; nil for none of them.
function Share.From(name)
    local words = {}
    Members()
    if roster[name] ~= nil then words[1] = ns.W.FROM_GUILD end
    for _, club in ipairs(where[name] or ns.EMPTY) do words[#words + 1] = club end
    if Friends()[name] ~= nil or Known(name) == "bnet" then words[#words + 1] = ns.W.FROM_FRIEND end
    return words[1] and table.concat(words, ", ") or nil
end

-- Whether one heard of belongs on the page still: a member of the guild or of a community, or a friend; anyone heard, as
-- long as the game has not told who is in the guild, all of them, or of the communities, those heard through one; one
-- heard through Battle.net stays.
local function Ours(name, its, friends)
    return its.via == "bnet" or roster[name] ~= nil or friends[name] ~= nil or members[name] ~= nil
        or not (known and whole) or its.via == "club" and not joined
end

------------------------------------------------------------------ sending

local queue, resting = {}, false
local spoke = {}                        -- when each was heard last (GetTime)
local sought = {}                       -- and whispered to: { at, line (the chat's, that told he is not there) }
local Pump, Lost

-- Whether one is online no longer, as the game has told since he was heard last: it would say so in the chat for each
-- whisper to him.
local function Gone(name)
    local friend, mate, member = Friends()[name], roster[name], Members()[name]
    if friend or mate or member or friend == nil and mate == nil and member == nil then return false end
    local missed = member == false and (sure[name] and sure[name].at or clubbed) or 0
    return (spoke[name] or 0) < math.max(friend == false and listed or 0, mate == false and fresh or 0, missed)
end

local function Rest(seconds)
    resting = true
    ns.After(seconds, function()
        resting = false
        Pump()
    end)
end

-- One message at a time, a little apart; all of them wait for the chat to be free. Where the game refuses one all the same
-- it is tried again later, so often at most.
function Pump()
    if resting or not queue[1] then return end
    local its = queue[1]
    if Held() then
        resting = true
        return Game.Free(function()
            resting = false
            Pump()
        end)
    end
    if its.how == "WHISPER" and Gone(its.to) or its.how == "TITLE" and not Known(its.to) then
        table.remove(queue, 1)
        return Pump()
    end
    local result
    if its.how == "BN" then
        result = Ask(C_BattleNet and C_BattleNet.SendGameData, its.to, PREFIX, its.text)
    else
        local how = its.how == "TITLE" and "WHISPER" or its.how
        if how == "WHISPER" then sought[its.to] = { at = GetTime() } end
        result = Ask(C_ChatInfo and C_ChatInfo.SendAddonMessage, PREFIX, its.text, how, its.to)
        if result == AWAY then Lost(its.to) end
    end
    if HELD[result] and its.tries < its.most then
        its.tries = its.tries + 1
        return Rest(RETRY)
    end
    table.remove(queue, 1)
    Rest(SPACE)
end

-- A message on its way: how ("GUILD", "WHISPER", "BN", "TITLE", or "PARTY" and "RAID" for his own group), to whom (a name, a
-- game account), what. One of its family waiting for the same one is told the newer instead, and still asks for an answer
-- where it did. tries: how often it is tried again where it is held back; else TRIES. part: of what he shares, where it is
-- to go out only as long as he does.
local function Send(how, to, text, tries, part)
    if not text then return end
    local kind = text:sub(1, 1)
    for _, its in ipairs(ALONE[kind] and ns.EMPTY or queue) do
        local other = its.text:sub(1, 1)
        if its.how == how and its.to == to and (FAMILY[other] or other) == (FAMILY[kind] or kind) then
            -- What asked for an answer still does; of a T that is told behind its first letter.
            if kind == "T" and its.text:find("^T%d+;1") then text = text:gsub("^(T%d+;)0", "%11") end
            its.text = ASKS[kind] == other and other .. text:sub(2) or text
            return
        end
    end
    local at, haste = #queue + 1, HASTE[kind] or 2
    while at > 1 and (HASTE[queue[at - 1].text:sub(1, 1)] or 2) > haste do at = at - 1 end
    table.insert(queue, at, { how = how, to = to, text = text, tries = 0, most = tries or TRIES, part = part })
    Pump()
end
Share.Send = Send

-- All he shares with, each once: { how, to } each: the guild, and of the friends online and the Battle.net friends in this
-- game those it does not reach, and of the communities' members in the game those who are none of them and run the addon,
-- as far as they have told. without: none of those.
local function Everyone(without)
    if not known then Roster() end
    local list, pals, mates = {}, Friends(), ns.Wants("share:guild") and roster or ns.EMPTY
    if Ask(IsInGuild) and ns.Wants("share:guild") then list[1] = { "GUILD" } end
    if ns.Wants("share:friends") then
        for name, on in pairs(pals) do
            if on and mates[name] == nil then list[#list + 1] = { "WHISPER", name } end
        end
        for _, its in ipairs(Accounts()) do
            if mates[its.name] == nil and not pals[its.name] then list[#list + 1] = { its.how, its.to } end
        end
    end
    local people, reach = not without and ns.char and ns.char.people or ns.EMPTY, Others()
    for name, on in pairs(without and ns.EMPTY or Members()) do
        if on and people[name] and not reach[name] then list[#list + 1] = { "WHISPER", name } end
    end
    return list
end
-- And those he does not share with: the guild, or the friends online whom nothing else of the two, nor a community, reaches.
local function Nobody()
    if not known then Roster() end
    local list, pals = {}, Friends()
    if Ask(IsInGuild) and not ns.Wants("share:guild") then list[1] = { "GUILD" } end
    if ns.Wants("share:friends") then return list end
    for name, on in pairs(pals) do
        if on and roster[name] == nil and Members()[name] == nil then list[#list + 1] = { "WHISPER", name } end
    end
    for _, its in ipairs(Accounts()) do
        if roster[its.name] == nil and not pals[its.name] and Members()[its.name] == nil then
            list[#list + 1] = { its.how, its.to }
        end
    end
    return list
end
-- To all of the ones, or of the others (off): how long that takes. part: as for Send.
local function ToAll(text, off, part)
    local all = off and Nobody() or Everyone()
    for _, its in ipairs(all) do Send(its[1], its[2], text, nil, part) end
    return #all * SPACE
end
Share.ToAll = ToAll
-- To those of his own group alone (GROUP), who hear it whoever they are, where he shares with anyone at all.
function Share.ToGroup(text, tries)
    if not Share.On() or Ask(IsInGroup, HOME) ~= true then return end
    Send(Ask(IsInRaid, HOME) == true and "RAID" or "PARTY", nil, text, tries)
end

-- How it stands, for the report of a problem: whom there is to share with, { word, how many, how many of them are in the
-- game } each, and how many messages wait to be sent.
function Share.Stands()
    if not known then Roster() end
    local around = {}
    for _, its in ipairs({ { "guild", roster }, { "friends", Friends() }, { "Battle.net", Accounts() },
        { "communities", Members() } }) do
        local many, on = 0, 0
        for _, there in pairs(its[2]) do many, on = many + 1, on + (there and 1 or 0) end
        around[#around + 1] = { its[1], many, on }
    end
    return around, #queue
end

-- Another file's messages: kinds, their first letters; fn(name, text, how, to, via): from whom, what, the way an answer
-- goes, and the way it came ("guild", "friend", "bnet" or "club").
local hearers = {}
function Share.Hear(kinds, fn)
    for kind in kinds:gmatch("%u") do hearers[kind] = fn end
end

-- The game's line for a whisper that finds no one, "No player named '...' is currently playing.": whom it names.
local line
local function Missing(text)
    if type(text) ~= "string" or ns.Hidden(text) then return nil end
    if line == nil then
        local words = Text(ERR_CHAT_PLAYER_NOT_FOUND_S)
        line = words and "^" .. words:gsub("%p", "%%%0"):gsub("%%%%s", "(.+)") .. "$" or false
    end
    return line and Share.Full(text:match(line)) or nil
end
local function Late(name)
    local its = name and sought[name]
    return its and GetTime() - its.at <= MISSED and its or nil
end
ns.On({ "CHAT_MSG_SYSTEM" }, function(_, text)
    local name = Missing(text)
    if ns.char and Late(name) then Lost(name) end
end)
-- For a whisper of the addon's, which nobody wrote, it is kept out of the chat: one line for each.
Ask(ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter, "CHAT_MSG_SYSTEM", function(_, _, text, ...)
    local its = Late(Missing(text))
    if not its then return false end
    local number = select(10, ...)
    its.line = its.line or number
    return its.line == number
end)

------------------------------------------------------------------ telling

local told                              -- what was told last

-- The members of his communities in the game whom nothing else reaches, and who were not asked yet in this session: each
-- is asked for his card, as all are at the login. Who runs the addon answers, and is told what changes after that
-- (Everyone); who does not, hears nothing more, nor sees anything of it. One who comes into the game later asks himself.
-- Those who have answered before go first, and are asked for their queues too: as all were (Queue.Arrive), the game had not
-- told of them yet. key: of that community alone. Given back: their names.
local function Strangers(key)
    if not (Share.On() and ns.char) then return ns.EMPTY end
    local card = Share.Card("H")
    if not card then return ns.EMPTY end
    local on, people, names, reach = Members(), ns.char.people, {}, Others()
    local list = key and (inside[key] or ns.EMPTY) or nil
    if not list then
        list = {}
        for name in pairs(on) do list[#list + 1] = name end
    end
    for _, name in ipairs(list) do
        if on[name] and not asked[name] and not reach[name] then names[#names + 1] = name end
    end
    table.sort(names, function(a, b)
        if (people[a] ~= nil) ~= (people[b] ~= nil) then return people[a] ~= nil end
        return a < b
    end)
    for _, name in ipairs(names) do
        asked[name] = true
        Send("WHISPER", name, card)
        if people[name] then ns.Queue.Greet("WHISPER", name) end
    end
    return names
end

-- His card to all; ask: asking for theirs as well, of the communities' members too who were not asked yet; again: of those
-- of them, too, who were and run the addon.
function Share.Hello(ask, again)
    if not Share.On() then return end
    local card = Share.Card("C")
    if not card then return end
    told = card
    if not ask then return ToAll(card) end
    hello = true
    -- Held back now it may never go out, as the interface may be loaded anew before.
    if ns.char and not Held() then ns.char.called = Game.Time() end
    for _, its in ipairs(Everyone(not again)) do
        if its[1] == "WHISPER" then asked[its[2]] = true end
        Send(its[1], its[2], "H" .. card:sub(2))
    end
    Strangers()
end

-- Out of a battleground, or of a dungeon he has come into the world in: his card and his queues to all, and theirs asked
-- for. What the game was not asked for in there it is asked now.
function Share.Anew()
    Focus()
    Share.Hello(true, true)
    ns.Queue.Arrive()
end

-- Once something has changed and stood for a while, as long as it differs from what was told: one wait at a time, made
-- longer by each change, but not without end; and none where there is no one to tell.
local due, latest
local function Changed()
    local waiting, now = due ~= nil, GetTime()
    if not (Share.On() and (waiting or Everyone()[1])) then return end
    if not waiting then latest = now + LATEST end
    due = math.min(now + QUIET, latest)
    if waiting then return end
    local function Due()
        local left = due - GetTime()
        if left > 0 then return ns.After(left, Due) end
        due = nil
        if Share.On() and Share.Card("C") ~= told then Share.Hello(false) end
    end
    ns.After(QUIET, Due)
end
ns.OnChange(Changed)
ns.On({ "PLAYER_EQUIPMENT_CHANGED" }, Changed)

-- With whom he shares, or what of him, was turned on or off (Switches.lua): what waits is dropped (Drop), and whoever he
-- does not share with any more is asked at once to forget him; of a community he left out who of it ran the addon and is
-- reached in no other way, and of whose queues nothing holds here any more, either. What is kept of them stays, off the
-- page. A moment later, once for several clicks, all he shares with are told anew how it stands with him, where that is news
-- to them: also where something was dropped, and where those he asks to forget him may be some he does share with, such as
-- a friend who is in the guild. The guild and his friends, where he shares with them again, are asked for theirs, and so
-- are the members of a community, but nobody else then. Whom he had told that he wants to group up (GroupUp.lua) is told no
-- more of it once he shares nothing.
local BREATHE = 1
local whom, more, turning = nil, {}, false      -- with whom he shares, by "guild", "friends" and the communities' keys, as
                                                -- last looked at; of these who has come to it since; whether that is to come
local anew, asks = false, {}                    -- whether all are to be told anew then; and what was dropped that asked for
                                                -- theirs, by its kind
local function Whom()
    local set = { guild = ns.Wants("share:guild") or nil, friends = ns.Wants("share:friends") or nil }
    for _, its in ipairs(communities) do set[its.key] = ns.Wants("club:" .. its.key) or nil end
    return set
end

-- Whether a message may still go out to those it is for, as he shares now.
local function Open(its)
    if not Share.On(its.part) then return false end
    if its.how == "GUILD" then return ns.Wants("share:guild") end
    if its.how == "PARTY" or its.how == "RAID" then return true end
    if its.how == "BN" then return ns.Wants("share:friends") end
    return Share.With(its.to)
end
-- What waits as a switch is turned: what is told but once stays where it may still go out, and so does the wish to be
-- forgotten where it still holds. All else goes, and those it was for are told, and asked, anew.
local function Drop()
    local was = queue
    queue = {}
    for _, its in ipairs(was) do
        local kind = its.text:sub(1, 1)
        if ONCE[kind] and Open(its) or kind == "F" and not Open(its) then
            queue[#queue + 1] = its
        elseif not ONCE[kind] and kind ~= "F" then
            anew, asks[kind] = true, true
            if its.how == "WHISPER" and (kind == "H" or kind == "A") then asked[its.to] = nil end
        end
    end
end
function Share.Turned()
    if not ns.char then return end
    local out, reach, was = {}, Others(), whom or ns.EMPTY
    whom = Whom()
    Drop()
    for key in pairs(whom) do more[key] = more[key] or not was[key] or nil end
    for _, on in ipairs({ false, true }) do
        for _, its in ipairs(communities) do
            for _, name in ipairs((whom[its.key] == true) == on and inside[its.key] or ns.EMPTY) do
                out[name] = not on or nil
            end
        end
    end
    stale = true
    local heard, online = {}, members       -- who hears it as one of the others; who of them was in the game
    for _, its in ipairs(Nobody()) do
        Send(its[1], its[2], Share.FORGET)
        heard[its[2] or ""], anew = true, true
    end
    for name in pairs(out) do
        if ns.char.people[name] and not reach[name] then
            if online[name] and roster[name] == nil and not heard[name] then Send("WHISPER", name, Share.FORGET) end
            ns.Queue.Forget(name)
        end
    end
    if not Share.On() then ns.char.yes = nil end
    Share.Later(true)
    if turning then return end
    turning = true
    ns.After(BREATHE, function()
        Members()
        for key in pairs(more) do
            for _, name in ipairs(inside[key] or ns.EMPTY) do asked[name] = nil end
        end
        local some, wide, all = next(more) ~= nil or anew, (more.guild or more.friends) ~= nil, anew
        local hail, call = wide or asks.H == true, wide or asks.A == true
        turning, more, anew, asks = false, {}, false, {}
        local new = all or Share.Card("C") ~= told
        if hail or new then Share.Hello(hail, new) end
        ns.Queue.Turned(call, all)
        ns.WorldFights.Turned(wide or all)
        ns.SharedFigures.Anew(wide or all)
        for _, name in ipairs(some and not hail and Strangers() or ns.EMPTY) do
            local its = ns.char.people[name]
            if its then ns.SharedFigures.Heard(name, "WHISPER", name, its.version, true) end
        end
        Focus()
    end)
end

-- At the login all are asked. After the interface was loaded anew they are only told, as they were asked before it: unless
-- the addon was not there yet, then all are asked as at a login, or it is long ago, then those known to run it are. Whoever
-- he does not share with is asked to forget him: some were not there as that was turned off, or it was with another of his
-- characters.
ns.On({ "PLAYER_ENTERING_WORLD" }, function(_, login, reload)
    if not (login or reload) then return end
    -- Before 0.12.1 what he told himself was taken for another one's.
    local me = Share.Me()
    if ns.char and me then ns.char.people[me], ns.char.up[me] = nil, nil end
    ns.After(SETTLE, function()
        local called = ns.char and ns.char.called
        local first, since = login == true or called == nil, Game.Time() - (called or 0)
        Ask(C_GuildInfo and C_GuildInfo.GuildRoster)
        Share.Begin(first)
        ToAll(Share.FORGET, true)
        Share.Hello(first or since < 0 or since >= RECENT, not first)
        ns.Queue.Arrive()
        Focus()
    end)
end)
Ask(C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix, PREFIX)

------------------------------------------------------------------ hearing

local there = {}                            -- who was online when it was told last
local function Trim(people)
    local names = {}
    for name in pairs(people) do names[#names + 1] = name end
    if #names <= MOST then return end
    table.sort(names, function(a, b)
        if there[a] ~= there[b] then return there[b] == true end
        return (people[a].heard or 0) < (people[b].heard or 0)
    end)
    for i = 1, #names - MOST do people[names[i]] = nil end
end

-- Whether one version is later than another ("0.11.0", "0.9.2").
function Share.Above(one, other)
    local a, b = { one:match("(%d+)%.(%d+)%.(%d+)") }, { other:match("(%d+)%.(%d+)%.(%d+)") }
    for i = 1, 3 do
        local x, y = tonumber(a[i]) or 0, tonumber(b[i]) or 0
        if x ~= y then return x > y end
    end
    return false
end

-- What was heard of others is drawn a moment later, once for all of it: as many come online they all tell of themselves.
-- groups: it is about who is up for a battleground, which the alert and the minimap's button show too.
local BREATH, drawing, all = 0.5, false, false
function Share.Later(groups)
    all = all or groups == true
    if drawing then return end
    drawing = true
    ns.After(BREATH, function()
        local Draw = all and ns.Queue.Show or ns.Again
        drawing, all = false, false
        Draw()
    end)
end

-- What is kept of one: race, sex, class, rank, points (the season's Rank Points), kills, items, suffix, week, version, runs
-- and ours (his runs of games won, and those with the guild) as told; since: when he told of that version first; heard: when
-- he told all this; seen: when he was last known to be online; via: "guild", "friend" or "bnet", the way he was heard last.
-- Who shares with his friends but not with the guild asks all of the guild to forget him, at each login: a friend in it
-- hears that, and his card right after it.
local gone = {}                             -- who asked for it a moment ago, by name: { its: what was kept, at (GetTime) }
local function Keep(name, card, via)
    local people, now = ns.char.people, Game.Time()
    if card.kind == "F" then
        if people[name] then gone[name] = { its = people[name], at = GetTime() } end
        people[name] = nil
        ns.KnownPlayers.Out(name)
        ns.Queue.Forget(name)
        return Share.Later()
    end
    local back = gone[name] and GetTime() - gone[name].at < BACK and gone[name].its or nil
    local its = people[name] or back or {}
    gone[name] = nil
    its.race, its.class, its.rank, its.points, its.kills = card.race, card.class, card.rank, card.points, card.kills
    its.items, its.suffix, its.week, its.sex, its.heard, its.seen, its.via = card.items, card.suffix, card.week, card.sex,
        now, now, via
    its.since = its.version == card.version and its.since or now
    its.version, its.runs, its.ours = card.version, card.runs, card.ours
    people[name] = its
    ns.NewVersion.Heard()
    ns.KnownPlayers.Out(name, true)
    Trim(people)
    Share.Later()
end

local answered = {}
local function Answer(name, how, to)
    if not Share.With(name) then return end
    local now = GetTime()
    if answered[name] and now - answered[name] < AGAIN then return end
    answered[name] = now
    Send(how, to, Share.Card("C"))
end

-- What is not a card: whether another file hears that kind.
local function Heard(name, text, how, to, via)
    if type(text) ~= "string" or ns.Hidden(text) or #text > LONGEST then return true end
    local fn = hearers[text:sub(1, 1)]
    if fn then fn(name, text, how, to, via) end
    return fn ~= nil
end

local function Take(name, text, via)
    local how = via == "bnet" and "TITLE" or "WHISPER"
    spoke[name] = GetTime()
    if via == "club" then Sure(name, true) end
    if Heard(name, text, how, name, via) then return end
    local card = Share.Read(text)
    if not card then return end
    -- A community's member heard of for the first time has heard nothing of his queues either, as their word goes to those
    -- known (Queue.Arrive): his card is answered with that, which asks for his.
    local new = via == "club" and card.kind ~= "F" and ns.char.people[name] == nil
    Keep(name, card, via)
    if card.kind == "H" then Answer(name, how, name) end
    if card.kind ~= "F" then ns.SharedFigures.Heard(name, how, name, card.version, card.kind == "H" or new) end
    if new and Share.With(name) then ns.Queue.Greet(how, name) end
end

-- From the guild, and in a whisper from a member or a friend; nobody else is heard, nor answered, but his own group in what
-- is for it alone (GROUP: GroupUp.lua, Runs.lua, Wins.lua). A whisper may come before the game has told that somebody is
-- one: it waits for the next time it tells of them. Of a member it has not told of it is asked.
local ROOM = 200                            -- the most that wait
local GROUP = { D = true, I = true, M = true }
local unsure, begged = {}, nil              -- { name, text } each; when it was asked of one it had not told of
ns.On({ "CHAT_MSG_ADDON" }, function(_, prefix, text, channel, sender)
    if ns.Hidden(prefix) or prefix ~= PREFIX or not ns.char or ns.Hidden(channel) then return end
    local name = Share.Full(sender)
    if not name or name == Share.Me() then return end
    if channel == "GUILD" then
        voices[name] = roster[name] == nil or nil
        if known and roster[name] == nil and not (begged and GetTime() - begged < AGAIN) then
            begged = GetTime()
            Share.Ask()
        end
        Take(name, text, "guild")
    elseif channel == "WHISPER" then
        local via = Known(name)
        if via then return Take(name, text, via) end
        if #unsure < ROOM then unsure[#unsure + 1] = { name, text } end
    elseif (channel == "PARTY" or channel == "RAID") and not ns.Hidden(text) and GROUP[tostring(text):sub(1, 1)] then
        Heard(name, text, "GROUP", nil, "group")
    end
end)

ns.On({ "BN_CHAT_MSG_ADDON" }, function(_, prefix, text, _, id)
    if ns.Hidden(prefix) or prefix ~= PREFIX or not ns.char then return end
    local info = Ask(C_BattleNet and C_BattleNet.GetGameAccountInfoByID, id)
    if Ask(Playing, info) ~= true then return end
    local name = Share.Full(info.characterName)
    if not name or name == Share.Me() then return end
    spoke[name] = GetTime()
    if Heard(name, text, "BN", id, "bnet") then return end
    local card = Share.Read(text)
    if not card then return end
    Keep(name, card, "bnet")
    if card.kind == "H" then Answer(name, "BN", id) end
    if card.kind ~= "F" then ns.SharedFigures.Heard(name, "BN", id, card.version, card.kind == "H") end
end)

-- Who is new is greeted as all were at the login: the whole guild, once he is in one; a friend he has just made, if online.
local member, friends, accounts             -- whether he was in a guild; his friends' names; the Battle.net friends' numbers
local function Greet(how, to)
    if not ns.Wants("share:friends") then return end
    Send(how, to, Share.Card("H"))
    ns.Queue.Greet(how, to)
end
local function Mate(name) return roster[name] ~= nil and ns.Wants("share:guild") end
local function Newcomers(event)
    if member == nil then return end
    local was = member
    member = Ask(IsInGuild) == true
    if member and not was then
        ns.After(SETTLE, function()
            Share.Hello(true)
            ns.Queue.Arrive()
        end)
    end
    for name, on in pairs(Friends()) do
        if friends[name] == nil and on and not Mate(name) then Greet("WHISPER", name) end
        friends[name] = true
    end
    for _, its in ipairs(Accounts()) do
        -- One who has just come online says it himself; only a list that has grown has somebody new.
        if event == "BN_FRIEND_LIST_SIZE_CHANGED" and not accounts[its.id] and not Mate(its.name) then
            Greet(its.how, its.to)
        end
        accounts[its.id] = true
    end
end
-- first: false after the interface was loaded anew, when the communities' members in the game were asked before it. In a
-- battleground the game tells of none of them, and they are asked once more after it: who came meanwhile was not heard.
function Share.Begin(first)
    joined, hello = true, true
    Members()
    whom = Whom()
    if not first then
        for name, on in pairs(Members()) do asked[name] = asked[name] or on and true or nil end
    end
    member, friends, accounts = Ask(IsInGuild) == true, {}, {}
    for name in pairs(Friends()) do friends[name] = true end
    for _, its in ipairs(Accounts()) do accounts[its.id] = true end
end

-- One a whisper did not reach is not in the game: of whose queues nothing holds any more.
function Lost(name)
    Sure(name, false)
    if not Gone(name) then return end
    there[name] = nil
    ns.Queue.Gone(name)
    Share.Later(true)
end

-- Who is online is told anew: those kept who are have been seen now, and so has one who has just gone, of whose queues
-- nothing holds any more. Of the guild the game may only tell that its list is an old one (true): then it is asked for the
-- new one, which comes with the same event.
local function Watch(event, old)
    if not ns.char then return end
    if event == "GUILD_ROSTER_UPDATE" then
        if old == true then Share.Ask() else fresh = GetTime() end
    elseif event == "FRIENDLIST_UPDATE" then
        listed = GetTime()
    end
    Roster()
    local online, now = Online(), Game.Time()
    for name, its in pairs(ns.char.people) do
        if online[name] or there[name] then its.seen = now end
    end
    for name in pairs(there) do
        if not online[name] then
            -- Heard since the game told that he is not there: he is looked at again the next time.
            if Gone(name) or not Known(name) then ns.Queue.Gone(name) else online[name] = true end
        end
    end
    there = online
    if known and unsure[1] then
        local list = unsure
        unsure = {}
        for _, its in ipairs(list) do
            local via = Known(its[1])
            if via then Take(its[1], its[2], via) end
        end
    end
    Newcomers(event)
    Share.Later(true)
end
ns.On({ "GUILD_ROSTER_UPDATE", "PLAYER_GUILD_UPDATE", "FRIENDLIST_UPDATE", "BN_FRIEND_INFO_CHANGED",
    "BN_FRIEND_ACCOUNT_ONLINE", "BN_FRIEND_ACCOUNT_OFFLINE", "BN_FRIEND_LIST_SIZE_CHANGED" }, Watch)
-- A community's members it tells of one by one, of hundreds at once as it gets them: those are looked at together.
local function Together() Watch("CLUB_MEMBER_UPDATED") end
ns.On({ "CLUB_MEMBER_PRESENCE_UPDATED", "CLUB_MEMBER_UPDATED" }, function() ns.Soon(Together) end)

-- The communities: what the game tells of them is asked anew. Once all were asked after the login, so are those the game
-- tells of later: of all of them, as it first tells of them; of one he has just joined, of one whose members it has told
-- of, and one who has just joined one of his. Each is asked once in a session.
local ASKING = { INITIAL_CLUBS_LOADED = true, CLUB_ADDED = true, CLUB_MEMBERS_UPDATED = true }
ns.On({ "INITIAL_CLUBS_LOADED", "CLUB_ADDED", "CLUB_REMOVED", "CLUB_UPDATED", "CLUB_MEMBERS_UPDATED" }, function(event, id)
    stale = true
    if event == "INITIAL_CLUBS_LOADED" then joined = true end
    if not ns.char then return end
    Watch(event)
    if not (hello and ASKING[event]) then return end
    if event == "INITIAL_CLUBS_LOADED" or event == "CLUB_ADDED" then Focus() end
    local one = event ~= "INITIAL_CLUBS_LOADED" and id ~= nil and not ns.Hidden(id)
    Strangers(one and tostring(id) or nil)
end)
-- Who joins one of them, or leaves it, it tells of one by one too: together, by the community.
local grown = {}
local function Grown()
    local keys = grown
    grown = {}
    Watch("CLUB_MEMBER_ADDED")
    for key in pairs(hello and keys or ns.EMPTY) do Strangers(key) end
end
ns.On({ "CLUB_MEMBER_ADDED", "CLUB_MEMBER_REMOVED" }, function(event, id)
    stale = true
    if not ns.char then return end
    if event == "CLUB_MEMBER_ADDED" and id ~= nil and not ns.Hidden(id) then grown[tostring(id)] = true end
    ns.Soon(Grown)
end)

------------------------------------------------------------------ the page's

-- The game is asked for the guild's members again (it answers in its own time).
function Share.Ask() Ask(C_GuildInfo and C_GuildInfo.GuildRoster) end

-- Those the page shows, the player among them where there is anyone else: { name, its, online, me, met } each, the highest
-- rank first, within a rank the most Rank Points. others: those of the player's who do not run the addon
-- (KnownPlayers.Others), met.
function Share.List(others)
    if not known then Roster() end
    local online, pals, list = Online(), Friends(), {}
    for name, its in pairs(ns.char.people) do
        if Ours(name, its, pals) then list[#list + 1] = { name = name, its = its, online = online[name] == true } end
    end
    for _, one in ipairs(others or ns.EMPTY) do
        list[#list + 1] = { name = one.name, its = one, online = online[one.name] == true, met = true }
    end
    if list[1] then list[#list + 1] = { name = Share.Me() or "", its = Share.Mine(), online = true, me = true } end
    table.sort(list, function(a, b)
        local x, y = a.its, b.its
        if (x.rank or 0) ~= (y.rank or 0) then return (x.rank or 0) > (y.rank or 0) end
        if (x.points or 0) ~= (y.points or 0) then return (x.points or 0) > (y.points or 0) end
        return a.name < b.name
    end)
    return list
end

-- The Rank Points one has gained since this week began: none, where he told it last before that; nil where he told
-- nothing of it.
function Share.Week(its)
    return its.week and its.heard and its.heard < Game.Week() and 0 or its.week
end

-- Of what is kept of one: whether he is of the Alliance; "Orc Warrior"; his class's color, lighter where it is too dark to
-- be read on the window's ground, as the shaman's is; the points into his rank and those it takes to the next, nil at the
-- highest and where it is not known.
function Share.Alliance(its)
    local info = its.race and Ask(C_CreatureInfo and C_CreatureInfo.GetFactionInfo, its.race)
    local tag = type(info) == "table" and Text(info.groupTag)
    if tag then return tag == "Alliance" end
    return Game.Alliance()
end
function Share.Who(its)
    local race = its.race and Ask(C_CreatureInfo and C_CreatureInfo.GetRaceInfo, its.race)
    race = type(race) == "table" and Text(race.raceName)
    local names = type(LOCALIZED_CLASS_NAMES_MALE) == "table" and LOCALIZED_CLASS_NAMES_MALE or ns.EMPTY
    local class = Text(names[its.class]) or (its.class or ""):sub(1, 1) .. (its.class or ""):sub(2):lower()
    return race and race .. " " .. class or class
end
function Share.Tone(its)
    local colors = type(RAID_CLASS_COLORS) == "table" and RAID_CLASS_COLORS[its.class]
    if type(colors) ~= "table" or not (Number(colors.r) and Number(colors.g) and Number(colors.b)) then
        return ns.Look.CREAM
    end
    local bright = 0.3 * colors.r + 0.59 * colors.g + 0.11 * colors.b
    local white = math.max(0, (BRIGHT - bright) / (1 - bright))
    local function Lighter(part) return part + (1 - part) * white end
    return { Lighter(colors.r), Lighter(colors.g), Lighter(colors.b) }
end
function Share.Progress(its)
    if not (its.rank and its.points) or its.rank >= Game.LAST then return nil end
    local from, to = its.rank > 0 and Game.RankTotal(its.rank) or 0, Game.RankTotal(its.rank + 1)
    if not (from and to and to > from) then return nil end
    return math.max(0, math.min(to - from, its.points - from)), to - from
end

-- The link of what one wears in a place, for the game's tooltip.
function Share.Link(its, slot)
    local id = its.items and its.items[slot]
    if not id then return nil end
    return ("item:%d::::::%d"):format(id, its.suffix and its.suffix[slot] or 0)
end
