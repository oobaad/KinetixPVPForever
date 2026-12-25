local _, ns = ...

-- The news: a new rank, Exalted with those a battleground is fought for, and so many battlegrounds won in a row (Wins.lua);
-- a Legendary step of a challenge (Challenges.lua); a raid cleared for the first time ever, and an attunement, or a key that
-- takes as long (Attunements.lua).
-- Of his own, as it comes: one line in the guild's chat in his name, and a word over the addon's hidden channel to his
-- guild, communities and friends who run it, where he shares that (Share.On); of theirs, a card at the top of the screen
-- (Alerts.lua) with a button that congratulates them. Each kind has a switch for the line ("post:" and its name) and one for
-- the card ("news:" and its name; Switches.lua). For himself a new rank has a screen of its own (NewRankPage.lua).
-- The rank is the one the log has come to believe, from the season's Rank Points it has recorded (Recorder.lua): what the
-- game tells for a moment, too high or too low, is no news. Each is told once, and only what was seen to change: what was
-- told and seen is kept with the character (char.told: the highest rank of each season, the rank seen last, and the level
-- of each battleground's faction). What he has as the addon first looks, and a faction the game tells of for the first
-- time, are taken as told; a season begins from the lower of the rank seen last and the one there is then; a lower rank is
-- no news, nor one that comes back with a season the log took for a new one and was not (Recorder.lua).
-- A line the game holds back waits (char.lines), over a logout too, until the chat is free; where he is in no guild then,
-- or no longer wants it posted, it goes.
-- A message: "E1;r;10" a rank, "E1;x;889" Exalted with a faction, by its number, "E1;s;10" so many won in a row; the 1 is
-- the form's number; "E1;c;12;4" a challenge's fourth step, by the challenge's number: only a Legendary one is told; those
-- before 2.1.0 told of others too, which are left out. "E1;d;838" a raid cleared for the first time, by its number,
-- "E1;k;1" an attunement, by its place in Attunements.LIST. Versions before 0.14.0 take no notice of it, 0.14.0 of one
-- that does not come over the guild's channel, those before 1.1.0 of a challenge's, and those before 2.0.0 of the last
-- two.

local News = {}
ns.News = News
local W, Game, Share = ns.W, ns.Game, ns.Share
local Ask = Game.Ask

local FORM = "1"
local WAIT, APART = 5, 1.5          -- seconds: while the chat is held back, tried again after so long; from line to line
local MOST = 3                      -- so many he congratulates by name
local COUNTED = 3                   -- so long after a raid's last boss the game's own count of it is asked for
local LOOK = 2                      -- and so long after a quest or a new thing whether he has a key now
local FAIR = "2.1.0"                -- the first version whose duels won in a row are those against one's own level alone
-- What a message tells of what he shares (Switches.lua: "tell:" and that), by its first letter.
local PART = { r = "rank", x = "rank", s = "feats", c = "feats", d = "runs", k = "runs" }
local posting = false

-- A rank as the news has it: "Champion (Rank 10)"; "Rank 10" where the game has no title for it. alliance: of that side.
function News.Rank(rank, alliance)
    local name = Game.RankName(rank, alliance)
    if name == W.RANK:format(rank) then return name end
    return W.RANKED:format(name, rank)
end

-- The line for his own, and the key of the switch it goes by: of the last rank as of any Legendary step.
function News.RankLine(rank)
    if rank == Game.LAST and ns.Wants("post:legend") then return W.LEGEND_SAY:format("", News.Rank(rank)), "legend" end
    return W.TELL_RANK:format(News.Rank(rank)), "rank"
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

-- The season as the log knows it (Recorder.lua), by when it began; "-" for the one it found.
local function Season()
    local season = ns.char.season
    return season and season.at and tostring(season.at) or "-"
end

-- The lines that wait, one after the other, as soon as the chat is free.
local function Post()
    local char = ns.char
    if posting or not (char and char.lines) then return end
    for i = #char.lines, 1, -1 do
        if Ask(IsInGuild) ~= true or not ns.Wants("post:" .. char.lines[i][2]) then table.remove(char.lines, i) end
    end
    if not char.lines[1] then
        char.lines = nil
        return
    end
    local held = Ask(C_ChatInfo and C_ChatInfo.InChatMessagingLockdown) == true
    if not held then
        local line = table.remove(char.lines, 1)[1]
        if not char.lines[1] then char.lines = nil end
        ns.GuildChat.Guild(line, function() ns.Wins.Offer(line, line) end)
    end
    if not (held or char.lines) then return end
    posting = true
    ns.After(held and WAIT or APART, function()
        posting = false
        Post()
    end)
end

-- His news: the line for the guild's chat, by its switch (key), and the word for the addon's, to all it reaches. Without
-- the one or the other: that is told elsewhere.
local function Tell(line, key, message)
    if line and ns.Wants("post:" .. key) and Ask(IsInGuild) == true then
        ns.char.lines = ns.char.lines or {}
        table.insert(ns.char.lines, { line, key })
        Post()
    end
    if message then News.Out(message) end
end
function News.Out(message)
    if Share.On(PART[message:sub(1, 1)]) then Share.ToAll("E" .. FORM .. ";" .. message) end
end

-- Whether he has just become Exalted with the last of a battleground's factions: that is a Legendary step, which is told as
-- one a moment later (Feat).
local function Whole()
    local feat, kept, many = ns.Challenges.Get("exalted"), ns.char.feats.exalted, 0
    for _, key in ipairs(Game.FIELDS) do
        local force = Game.Reputation(key)
        many = many + (force and force.level >= Game.BEST and 1 or 0)
    end
    return kept ~= nil and kept.step < feat.legend and many >= feat.steps[feat.legend] and Game.Counted()
end

-- What has changed since it was last seen is told now; nothing before the figures have settled after logging in.
function News.Look()
    local char = ns.char
    if not (char and ns.Recorder.Calm()) then return end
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
        local line, key = News.RankLine(rank)
        Tell(line, key, "r;" .. rank)
        ns.NewRank.Put(rank)
    end
    for id, level in pairs(stand) do
        local was = told.stand[id]
        if not was or level > was then told.stand[id] = level end
        if was and was < Game.BEST and level >= Game.BEST then
            local name, last = Game.ForceName(id), Whole()
            local line = name and not (last and ns.Wants("post:legend"))
                and W.TELL_BEST:format(Game.StandingName(Game.BEST), name) or nil
            if name then Tell(line, "exalted", not last and "x;" .. id or nil) end
        end
    end
end

-- A step he has just reached: of a challenge a card for himself, and of a Legendary one a word to the others and a line in
-- the guild's chat; of a Milestone his own card alone, at its last step. A rank is told by itself; and so are games won in a
-- row (Wins.lua), of all of them and of those with the guild, as the line of a guild win may say them already. What comes of
-- those, or of a reputation, below the Legendary steps has no card of its own: the card after the game, and the news, have
-- it.
function News.Feat(feat, step)
    local key, legend = feat.key, ns.Challenges.Legendary(feat, feat.steps[step])
    if key == "rank" then return end
    if feat.quiet then
        if step == #feat.steps then ns.Alerts.Step(feat, step) end
        return
    end
    if legend and key ~= "run" then
        News.Out(("c;%d;%d"):format(feat.number, step))
        if key ~= "ours" then ns.Wins.Legend(feat, step) end
    end
    if legend or key ~= "run" and key ~= "exalted" then ns.Alerts.Step(feat, step) end
end

-- A raid's last boss is dead: for the first time ever by the game's own count, where it has one, and by the log. In the
-- guild's chat a group of the guild has a line of its own for that (Wins.lua).
ns.Runs.Hear(function(what, run, id)
    local boss = what == "kill" and ns.Dungeons.Boss(id)
    if not (boss and boss.last and boss.of.raid) then return end
    ns.After(COUNTED, function()
        local its = boss.of
        local ever, own = its.count and Game.Counted() and (Game.Statistic(its.count) or 0), ns.RunTotals.Of(its.key)
        if not ever or ever > 1 or not own or own.cleared ~= 1 then return end
        Tell(not run.guild and W.TELL_FIRST:format(ns.Dungeons.Name(its.key)) or nil, "raid", "d;" .. its.number)
    end)
end)

-- An attunement or a key: news once he has it and was without it before, since he logged in (stands: which of them he had as
-- it was looked at last). ns.char.keyed: those he had already, each by its place, which are none again.
local looks, stands = false, nil
local function Held()
    looks = false
    if not (ns.char and ns.Recorder.Calm()) then return end
    local now, kept = {}, ns.char.keyed or {}
    ns.char.keyed = kept
    for place, its in ipairs(ns.Attunements.LIST) do
        now[place] = its.news and ns.Attunements.State(its).had or nil
        if now[place] then
            if stands and not stands[place] and not kept[place] then
                Tell((its.all and W.TELL_KEY or W.TELL_HAS):format(ns.Attunements.Name(its)), "key", "k;" .. place)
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
    ns.Wins.Settled()
    ns.NewRank.Come()
end

-- Once the log has looked at what came (Recorder.lua); and as a reputation changes.
ns.OnChange(function() News.Look() end)
ns.On({ "UPDATE_FACTION" }, function() News.Look() end)

-- What one tells: { rank }, { force } by the faction's number, { run } so many in a row, { feat, step }, { raid } by its
-- key, { got } one of Attunements.LIST; nil for what is none, or no news any more.
local function Read(name, text)
    local what, number, step = text:match("^E" .. FORM .. ";(c);(%d+);(%d+)$")
    if not what then what, number = text:match("^E" .. FORM .. ";([rxsdk]);(%d+)$") end
    number, step = tonumber(number), tonumber(step)
    if not number then return nil end
    if what == "c" then
        local feat = ns.Challenges.Number(number)
        if not (feat and feat.steps[step] and ns.Challenges.Legendary(feat, feat.steps[step])) then return nil end
        if feat.key == "streak" and not ns.GroupUp.Runs(name, FAIR) then return nil end
        return { feat = feat, step = step }
    elseif what == "r" then
        return number >= 1 and number <= Game.LAST and { rank = number } or nil
    elseif what == "d" then
        local its = ns.Dungeons.Get(ns.Dungeons.Key(number))
        return its and its.raid and { raid = its.key } or nil
    elseif what == "k" then
        local its = ns.Attunements.LIST[number]
        return its and its.news and { got = its } or nil
    elseif what == "x" then
        return Game.ForceField(number) and { force = number } or nil
    end
    for _, one in ipairs(ns.Teammates.STEPS) do if one == number then return { run = number } end end
end

-- Whether a piece of news is a Legendary step.
function News.Legend(news)
    local Challenges = ns.Challenges
    if news.feat then return Challenges.Legendary(news.feat, news.feat.steps[news.step]) end
    return news.run ~= nil and Challenges.Legendary(Challenges.Get("run"), news.run)
        or news.rank ~= nil and Challenges.Legendary(Challenges.Get("rank"), news.rank) or false
end
-- Whether he wants a card for it. What falls under two switches comes as long as one of them is on.
function News.Wanted(news)
    local kind = news.rank and "rank" or news.force and "exalted" or news.run and "run" or news.raid and "raid"
        or news.got and "key" or news.feat.key == "exalted" and "exalted" or nil
    return kind ~= nil and ns.Wants("news:" .. kind) or News.Legend(news) and ns.Wants("news:legend")
end

-- Another one's news: a card for it, where he wants that. Only those of his guild, communities and friends are heard.
Share.Hear("E", function(name, text)
    local news = Read(name, text)
    if not news then return end
    ns.Wins.Heard(name, news)
    if News.Wanted(news) then ns.Alerts.News(name, news) end
end)

-- He congratulates them: those of his guild in its chat, up to three by name; each other one who is online with a whisper.
function News.Grats(names)
    local line = News.GratsWords(names)
    for _, name in ipairs(names) do
        if Share.Tie(name) ~= "guild" and Share.There()[name] then ns.GuildChat.Whisper(name, W.GRATS_YOU) end
    end
    if line then ns.GuildChat.Guild(line) end
end
-- What that says there; nil where nobody of them is of his guild.
function News.GratsWords(names)
    local mates = {}
    for _, name in ipairs(names) do
        if Share.Tie(name) == "guild" then mates[#mates + 1] = name end
    end
    if not mates[1] then return nil end
    return W.GRATS_ALL:format(#mates > MOST and W.EVERYONE or ns.Queue.And(ns.GroupText.Firsts(mates)))
end

-- The lines waiting, and whether they are being posted; for the tests.
function News.Parts() return { lines = ns.char and ns.char.lines, posting = posting } end
