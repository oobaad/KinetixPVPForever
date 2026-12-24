local _, ns = ...

-- The news: a new rank, Exalted with those a battleground is fought for, and so many battlegrounds won in a row (Wins.lua);
-- a raid cleared for the first time ever, and an attunement, or a key that takes as long (Keys.lua).
-- Of his own, as it comes: one line in the guild's chat in his name, where he wants that (the option "Post in guild chat":
-- db.post), and a word over the addon's hidden channel to his guild, communities and friends who run it, where he shares
-- (Share.On); of theirs, a card at the top of the screen (Call.lua), where he wants those ("Guild alerts": db.news), with a
-- button that congratulates them. For himself a new rank has a screen of its own (Rise.lua).
-- The rank is the one the log has come to believe, from the season's Rank Points it has recorded (Record.lua): what the
-- game tells for a moment, too high or too low, is no news. Each is told once, and only what was seen to change: what was
-- told and seen is kept with the character (char.told: the highest rank of each season, the rank seen last, and the level
-- of each battleground's faction). What he has as the addon first looks, and a faction the game tells of for the first
-- time, are taken as told; a season begins from the lower of the rank seen last and the one there is then; a lower rank is
-- no news, nor one that comes back with a season the log took for a new one and was not (Record.lua).
-- A line the game holds back waits (char.tell), over a logout too, until the chat is free; where he is in no guild then, or
-- no longer wants it posted, it goes.
-- A message: "E1;r;10" a rank, "E1;x;889" Exalted with a faction, by its number, "E1;s;10" so many won in a row; the 1 is
-- the form's number; "E1;c;12;3" a challenge's third step (Feats.lua), of which only the last of all stands in the guild's
-- chat; "E1;d;838" a raid cleared for the first time, by its number, "E1;k;1" an attunement, by its place in Keys.LIST.
-- Versions before 0.14.0 take no notice of it, 0.14.0 of one that does not come over the guild's channel, those before 1.1.0
-- of a challenge's, and those before 2.0.0 of the last two.

local News = {}
ns.News = News
local W, Game, Share = ns.W, ns.Game, ns.Share
local Ask = Game.Ask

local FORM = "1"
local WAIT, APART = 5, 1.5          -- seconds: while the chat is held back, tried again after so long; from line to line
local MOST = 3                      -- so many he congratulates by name
local COUNTED = 3                   -- so long after a raid's last boss the game's own count of it is asked for
local LOOK = 2                      -- and so long after a quest or a new thing whether he has a key now
local posting = false

-- A rank as the news has it: "Champion (Rank 10)"; "Rank 10" where the game has no title for it. alliance: of that side.
function News.Rank(rank, alliance)
    local name = Game.RankName(rank, alliance)
    if name == W.RANK:format(rank) then return name end
    return W.RANKED:format(name, rank)
end

-- What there is now: the rank, and the level of each battleground's faction the game tells of, by the faction's number;
-- nil where no rank is known.
local function Now()
    local total = ns.char.total
    local rank = type(total) == "number" and Game.RankAt(total)
    if not rank then return nil end
    local stand = {}
    for _, key in ipairs(Game.FIELDS) do
        local force = Game.Reputation(key)
        if force and force.id then stand[force.id] = force.level end
    end
    return rank, stand
end

-- The season as the log knows it (Record.lua), by when it began; "-" for the one it found.
local function Season()
    local season = ns.char.season
    return season and season.at and tostring(season.at) or "-"
end

-- The lines that wait, one after the other, as soon as the chat is free.
local function Post()
    local char = ns.char
    if posting or not (char and char.tell) then return end
    if ns.db.post == false or Ask(IsInGuild) ~= true or not char.tell[1] then
        char.tell = nil
        return
    end
    local held = Ask(C_ChatInfo and C_ChatInfo.InChatMessagingLockdown) == true
    if not held then
        local line = table.remove(char.tell, 1)
        if not char.tell[1] then char.tell = nil end
        ns.Speak.Guild(line, function() ns.Wins.Offer(line, line) end)
    end
    if not (held or char.tell) then return end
    posting = true
    ns.After(held and WAIT or APART, function()
        posting = false
        Post()
    end)
end

-- His news: the line for the guild's chat, and the word for the addon's, to all it reaches.
local function Tell(line, message)
    if line and ns.db.post ~= false and Ask(IsInGuild) == true then
        ns.char.tell = ns.char.tell or {}
        table.insert(ns.char.tell, line)
        Post()
    end
    News.Out(message)
end
function News.Out(message)
    if Share.On() then Share.ToAll("E" .. FORM .. ";" .. message) end
end

-- What has changed since it was last seen is told now; nothing before the figures have settled after logging in.
function News.Look()
    local char = ns.char
    if not (char and ns.Record.Calm()) then return end
    local rank, stand = Now()
    if not rank then return end
    local season, told = Season(), char.told
    if not told then
        told = { ranks = {}, seen = rank, stand = {} }
        char.told = told
    end
    local ranks = told.ranks
    if not ranks[season] then ranks[season] = math.min(told.seen, rank) end
    told.seen = rank
    if rank > ranks[season] then
        ranks[season] = rank
        Tell(W.TELL_RANK:format(News.Rank(rank)), "r;" .. rank)
        ns.Rise.Put(rank)
    end
    for id, level in pairs(stand) do
        local was = told.stand[id]
        if not was or level > was then told.stand[id] = level end
        if was and was < Game.BEST and level >= Game.BEST then
            local name = Game.ForceName(id)
            if name then Tell(W.TELL_BEST:format(Game.StandingName(Game.BEST), name), "x;" .. id) end
        end
    end
end

-- A step of a challenge he has just reached: a card for himself; from the third one on, as the first two come soon, one for
-- the others; and for the last one of all a line in the guild's chat. Of games won in a row, a rank and a reputation there
-- is other news already.
local KNOWN, THIRD = { run = true, rank = true, exalted = true }, 3
function News.Feat(feat, step)
    if KNOWN[feat.key] then return end
    local last = step == #feat.steps and W.FEAT_SAY:format(ns.Feats.Did(feat, feat.steps[step])) or nil
    if step >= THIRD then Tell(last, ("c;%d;%d"):format(feat.number, step)) end
    ns.Call.Step(feat, step)
end

-- A raid's last boss is dead: for the first time ever by the game's own count, where it has one, and by the log. In the
-- guild's chat a group of the guild has a line of its own for that (Wins.lua).
ns.Runs.Hear(function(what, run, id)
    local boss = what == "kill" and ns.Dungeons.Boss(id)
    if not (boss and boss.last and boss.of.raid) then return end
    ns.After(COUNTED, function()
        local its = boss.of
        local ever, own = its.count and Game.Counted() and (Game.Statistic(its.count) or 0), ns.Count.Of(its.key)
        if not ever or ever > 1 or not own or own.cleared ~= 1 then return end
        Tell(not run.guild and W.TELL_FIRST:format(ns.Dungeons.Name(its.key)) or nil, "d;" .. its.number)
    end)
end)

-- An attunement or a key: news once he has it and was without it before, since he logged in (stands: which of them he had as
-- it was looked at last). ns.char.keyed: those he had already, each by its place, which are none again.
local looks, stands = false, nil
local function Held()
    looks = false
    if not (ns.char and ns.Record.Calm()) then return end
    local now, kept = {}, ns.char.keyed or {}
    ns.char.keyed = kept
    for place, its in ipairs(ns.Keys.LIST) do
        now[place] = its.news and ns.Keys.State(its).had or nil
        if now[place] then
            if stands and not stands[place] and not kept[place] then
                Tell((its.all and W.TELL_KEY or W.TELL_HAS):format(ns.Keys.Name(its)), "k;" .. place)
            end
            kept[place] = true
        end
    end
    stands = now
end
ns.On({ "QUEST_TURNED_IN", "BAG_UPDATE_DELAYED" }, function()
    if looks or not ns.char then return end
    looks = true
    ns.After(LOOK, Held)
end)

-- The figures have settled after logging in: what came meanwhile is looked at, and what waits to be posted or shown goes.
function News.Settled()
    News.Look()
    Held()
    Post()
    ns.Rise.Come()
end

-- Once the log has looked at what came (Record.lua); and as a reputation changes.
ns.OnChange(function() News.Look() end)
ns.On({ "UPDATE_FACTION" }, function() News.Look() end)

-- Another one's news: a card for it, where he wants those. Only those of his guild, communities and friends are heard.
Share.Hear("E", function(name, text)
    if ns.db.news == false then return end
    local feat, reached = text:match("^E" .. FORM .. ";c;(%d+);(%d)$")
    feat, reached = ns.Feats.Number(tonumber(feat)), tonumber(reached)
    if feat and feat.steps[reached] then return ns.Call.News(name, { feat = feat, step = reached }) end
    local what, number = text:match("^E" .. FORM .. ";([rxsdk]);(%d+)$")
    number = tonumber(number)
    if not number then return end
    if what == "r" and number >= 1 and number <= Game.LAST then
        ns.Call.News(name, { rank = number })
    elseif what == "d" then
        local its = ns.Dungeons.Get(ns.Dungeons.Key(number))
        if its and its.raid then ns.Call.News(name, { raid = its.key }) end
    elseif what == "k" then
        local its = ns.Keys.LIST[number]
        if its and its.news then ns.Call.News(name, { got = its }) end
    elseif what == "x" and Game.ForceField(number) then
        ns.Call.News(name, { force = number })
    elseif what == "s" then
        for _, step in ipairs(ns.Mates.STEPS) do
            if step == number then ns.Call.News(name, { run = number }) end
        end
    end
end)

-- He congratulates them: those of his guild in its chat, up to three by name; each other one who is online with a whisper.
function News.Grats(names)
    local line = News.GratsWords(names)
    for _, name in ipairs(names) do
        if Share.Tie(name) ~= "guild" and Share.There()[name] then ns.Speak.Whisper(name, W.GRATS_YOU) end
    end
    if line then ns.Speak.Guild(line) end
end
-- What that says there; nil where nobody of them is of his guild.
function News.GratsWords(names)
    local mates = {}
    for _, name in ipairs(names) do
        if Share.Tie(name) == "guild" then mates[#mates + 1] = name end
    end
    if not mates[1] then return nil end
    return W.GRATS_ALL:format(#mates > MOST and W.EVERYONE or ns.Queue.And(ns.Crews.Firsts(mates)))
end

-- The lines waiting, and whether they are being posted; for the tests.
function News.Parts() return { tell = ns.char and ns.char.tell, posting = posting } end
