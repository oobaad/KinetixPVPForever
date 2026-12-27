local _, ns = ...

-- What a battleground won says in the guild's chat, for those too who do not run this addon, and a dungeon or raid cleared;
-- a Legendary step of a challenge; and what the game lets no addon write there. Each has a switch of its own ("post:" and
-- its name; Switches.lua).
-- A guild win, in a group with enough of the guild (KnownPlayers.IsGuild): "Won Arathi Basin 2,000-1,450 with Grimtusk,
-- Zulgar and Mortis, 3 in a row!", the last being how many that group has won now (Teammates.Row). One line for all of
-- the group: the addon of the first of them by name who runs a version that does says it, else that of the next one, each
-- a while after the one before him, and only where nobody of the group has said it by then. Not of whoever leads it: that
-- may change in the game, and the game does not tell all of them who does.
-- A guild clear, in such a group as well, once the last boss is dead: "Cleared Scholomance in 48 minutes with Grimtusk,
-- Zulgar and Mortis!", by the same rules, where none of them has outgrown the dungeon; the time where he was in it from its
-- beginning, as far as its bosses tell, and never of a raid, which may take several evenings.
-- A win streak: as many battlegrounds in a row as a step of that challenge takes (Teammates.STEPS), "Won 10 battlegrounds
-- in a row!"; not where the line of the guild win says that number already.
-- Those are told once, right after the game, as soon as the chat is free, and of games won alone: of one lost nobody hears.
-- In a dungeon or raid it is not free, and who is in there still can not read what is said in it either: the first one who
-- comes out says the line, and tells the others' addons that it was said, by a hidden message: "D1;c;797" a clear, by the
-- dungeon's number, "D1;w;529" a win, by the battleground's (and ";1" where the line calls it a Legendary one), and
-- "D1;l;12;3;Zulgar Madeup" a Legendary step, by the challenge's number and its own, with those who are on the line.
-- A Legendary step: "Legendary challenge done: 30 killing blows in one game!". Where several of his group come to the same
-- one together, one line has all of them, "Legendary challenge done with Zulgar and Mortis: 10 wins in a full group!": each
-- addon tells the others of it at once (News.lua), and a moment later the first of them by name says it. It waits as long as
-- it takes for the chat to be free, over a logout too (char.due). Of games won in a row the guild win's line may say it:
-- "..., a Legendary 25 in a row!".
-- Those who run the addon have the streaks and the Legendary steps as news, too (News.lua).
-- Where a guild has linked its chat with Discord's, the game lets no addon write in it by itself (GuildChat.lua). There
-- the line is offered at the foot of the card after the game, with a button that puts it into the chat's field; where
-- another one of the group has said it, no longer. A new rank's line is offered in the same way, and on that rank's
-- screen (NewRankPage.lua), and a Legendary step's on the card he has for it himself (WorldFightCards.lua).

local Wins = {}
ns.Wins = Wins
local W, Game, History, Share, Teammates, Dungeons = ns.W, ns.Game, ns.History, ns.Share, ns.Teammates, ns.Dungeons
local Ask, Text = Game.Ask, Game.Text

local FIRST, EACH, APART = 2, 5, 1.5    -- seconds: after the end the first one says it; each after him so much later; and
                                        -- from that line to one of his own
local HEARS, TIE = 2, 0.3               -- so much later where the chat was not free first, for a loading screen above all:
                                        -- what was said meanwhile is heard before; and for each place, as two may be free
                                        -- at once
local TOGETHER, LATER = 6, 12           -- so long he listens who of his group has come to a Legendary step with him; and
                                        -- where the chat was not free, as those words come later then (Share.lua)
local LOOK, OVER = 1, 180               -- behind a loading screen it is looked again after so long; and no more after
local INSIDE = 3600                     -- where he is in a dungeon or raid still: after so long
local LASTS = 600                       -- so long a line is offered
local CLEARS, HARD = "2.0.0", "2.1.0"   -- from these versions on a clear is said as well, and a Legendary step

local FORM = "1"

local slots = {}                        -- what a group says once, or he alone: { with: the names of his group, Is(text):
                                        -- whether a line of the chat is that, code: what a hidden message calls it, at: when
                                        -- it was begun (GetTime), over: when he said it, heard: whether one of the group
                                        -- has, Heard(legend), step: of a Legendary one the challenge's number and the
                                        -- step's, On(): the others who are on his line } each
local offers = {}                       -- the lines the game has let no addon write: { line, words: what is said of it, at,
                                        -- slot: what it is of those } each
local steps = {}                        -- who has come to which Legendary step, by that and the name: when (GetTime); false
                                        -- once he has said it for himself alone

local function Step(feat, step) return ("%d;%d"):format(feat.number, step) end
local function Did(feat, step)
    if feat.key == "rank" then return ns.News.Rank(feat.steps[step]) end
    return ns.Challenges.Did(feat, feat.steps[step])
end

------------------------------------------------------------------ the lines

-- The guild win's line: the battleground's name, its score (nil: not known), with whom, how many in a row that is, and
-- whether so many are a Legendary step. The guild clear's: the dungeon's name, how long it took (nil: not told), with whom.
function Wins.Field(name, score, names, row, legend)
    local ended = score and W.WON_BY:format(ns.Thousands(score[1]), ns.Thousands(score[2])) or ""
    local many = row > 1 and (legend and W.WON_ROW_LEGEND or W.WON_ROW):format(row) or ""
    return W.WON_FIELD:format(name) .. ended .. ns.Queue.With(names, #names + 1) .. many .. "!"
end
function Wins.Run(name, took, names)
    local time = took and W.CLEARED_IN:format(ns.Totals.Span(took, true)) or ""
    return W.CLEARED_RUN:format(name) .. time .. ns.Queue.With(names, #names + 1) .. "!"
end
-- The same by the game's number in the log; and by the run's, and the key of what was cleared in it.
function Wins.Words(number, legend)
    local entry = History.Get(number)
    return Wins.Field(ns.char.names[entry.key] or Game.FieldName(entry.key) or "", entry.score, ns.KnownPlayers.Named(entry),
        Teammates.Row(number), legend)
end
function Wins.Cleared(number, key)
    local its = ns.RunTotals.Run(number)
    local part = its.parts[key]
    local took = not Dungeons.Get(key).raid and ns.RunTotals.Timed(part) and part.took or nil
    return Wins.Run(Dungeons.Name(key), took, ns.KnownPlayers.Named(its.run))
end
-- By what each is known.
local function IsWin(text) return text:find(W.WON_SIGN) ~= nil and not text:find(W.WON_NUMBER) end
local function IsClear(text) return text:find(W.CLEARED_SIGN) ~= nil end

------------------------------------------------------------------ who says it, and when

-- His place among those of the group who can, by name; since: from which version on one does. Whoever does not share comes
-- after all who do, as those do not know of him; nor does he know who else does not: any other one of the guild may.
local function Place(names, since)
    local me, on, place, ties = Share.Me() or "", Share.On(), 1, Share.Ties()
    for _, name in ipairs(names) do
        local runs, first = ns.GroupUp.Runs(name, since), name < me
        if ties[name] == "guild" and (runs and first or not on and (runs or first)) then place = place + 1 end
    end
    return place
end

-- What shows the offers is drawn anew: the card after the game, his own for a step, and the screen of a rank.
local function Show()
    ns.ResultCard.Again()
    ns.Alerts.Again()
    if ns.InView() == "rise" then ns.Redraw() end
end
function Wins.Offer(line, words, slot)
    offers[#offers + 1] = { line = line, words = words, slot = slot, at = GetTime() }
    Show()
end

-- A Legendary step is said, offered or heard: it no longer waits.
local function Done(slot)
    local due = ns.char.due
    for i = #(due or ns.EMPTY), 1, -1 do
        if due[i][1] .. ";" .. due[i][2] == slot.step then table.remove(due, i) end
    end
    if due and not due[1] then ns.char.due = nil end
end

local function Speak(line, words, slot)
    if slot then slot.over = GetTime() end
    if slot and slot.step then Done(slot) end
    ns.GuildChat.Guild(line, function()
        if not (slot and slot.heard) then Wins.Offer(line, words, slot) end
    end)
end

-- A line's turn: Do() once the chat has been free for so long. its: { after: how long that is, place, hears: how much
-- longer where it was not free, at: when the game ended; nil: that is no matter, over: so long after it no more, slot }.
local function Turn(its, Do)
    local now, rest = GetTime(), LOOK
    if its.slot and its.slot.heard or its.at and now - its.at > (its.over or OVER) then return end
    if ns.Loading() or Game.Held() then
        its.free, its.held = nil, (its.hears or HEARS) + its.place * TIE
        if not ns.Loading() then return Game.Free(function() Turn(its, Do) end) end
    else
        its.free = its.free or now
        rest = its.free + its.after + (its.held or 0) - now
        if rest <= 0.01 then return Do() end
    end
    ns.After(math.min(rest, LOOK), function() Turn(its, Do) end)
end

local function Slot(names, Is, code)
    local slot = { with = {}, Is = Is, code = code, at = GetTime() }
    for _, name in ipairs(names) do slot.with[name] = true end
    slots[#slots + 1] = slot
    return slot
end
-- Another game, or run: what a group says of the one before is over. A Legendary step waits still.
local function Fresh()
    for i = #slots, 1, -1 do if not slots[i].step then table.remove(slots, i) end end
end

-- What the group of a guild's win or clear is to say, once: line, words: what is said of it, place: his among them; code: as
-- of a slot; over: as for Turn.
local function Say(names, line, words, place, at, Is, code, over)
    local slot = Slot(names, Is, code)
    slot.at, slot.long = at, over
    Turn({ after = (place - 1) * EACH, place = place, at = at, over = over, slot = slot }, function()
        Speak(line, words, slot)
    end)
    return slot
end

------------------------------------------------------------------ Legendary steps

-- One of his guild, communities or friends has come to one (News.lua).
function Wins.Heard(name, news)
    local feat, step = news.feat, news.step
    if not ns.News.Legend(news) then return end
    if news.run then
        feat = ns.Challenges.Get("run")
        for i, one in ipairs(feat.steps) do if one == news.run then step = i end end
    end
    if not feat then return end
    local code = Step(feat, step)
    steps[code] = steps[code] or {}
    if steps[code][name] == nil then steps[code][name] = GetTime() end
end
-- One of the guild has said it for himself alone: he is on nobody's line after that.
local function Alone(text, name)
    if not text:find(W.LEGEND_SIGN) then return end
    for _, list in ipairs({ ns.Challenges.LIST, ns.Challenges.Trials() }) do
        for _, feat in ipairs(list) do
            for step, figure in ipairs(feat.steps) do
                if ns.Challenges.Legendary(feat, figure) and text == W.LEGEND_SAY:format("", Did(feat, step)) then
                    local code = Step(feat, step)
                    steps[code] = steps[code] or {}
                    steps[code][name] = false
                end
            end
        end
    end
end

-- One of his is told: with those of his group who came to it with him; who has said it for himself alone is not on it.
local function Legend(feat, step)
    local did, code, mates = Did(feat, step), Step(feat, step), {}
    for _, one in ipairs(ns.Queue.Mine().names) do mates[#mates + 1] = one.name ~= Share.Me() and one.name or nil end
    local alone, ends = W.LEGEND_SAY:format("", did), (": %s!"):format(did)
    local slot = Slot(mates, function(text, name)
        return text:find(W.LEGEND_SIGN) ~= nil and text:sub(-#ends) == ends and (text ~= alone or name == Share.Me())
    end, "l;" .. code)
    slot.step = code
    local function With()
        local names = {}
        for _, name in ipairs(mates) do
            local at = (steps[code] or ns.EMPTY)[name]
            if at and GetTime() - at < OVER then names[#names + 1] = name end
        end
        table.sort(names)
        return names
    end
    slot.On = With
    Turn({ after = mates[1] and TOGETHER or 0, place = 1, hears = mates[1] and LATER, slot = slot }, function()
        local place = Place(With(), HARD)
        Turn({ after = (place - 1) * EACH, place = place, slot = slot }, function()
            local names = With()
            Speak(W.LEGEND_SAY:format(names[1] and ns.Queue.With(names, #names + 1) or "", did), did, slot)
        end)
    end)
end
function Wins.Legend(feat, step)
    if not ns.Wants("post:legend") or Ask(IsInGuild) ~= true then return end
    ns.char.due = ns.char.due or {}
    table.insert(ns.char.due, { feat.number, step })
    Legend(feat, step)
end
-- The figures have settled after logging in: what was still to be told then is told now.
function Wins.Settled()
    local due = ns.char.due
    if not due then return end
    if not ns.Wants("post:legend") or Ask(IsInGuild) ~= true then
        ns.char.due = nil
        return
    end
    local on = {}
    for _, its in ipairs(slots) do if its.step then on[its.step] = true end end
    for i = #due, 1, -1 do
        local feat, step = ns.Challenges.Number(due[i][1]), due[i][2]
        -- One that an older version counted in another way he may not have any more.
        if not (feat and feat.steps[step]) or feat.fair and ns.Challenges.Figure(feat.key) < feat.steps[step] then
            table.remove(due, i)
        elseif not on[Step(feat, step)] then
            Legend(feat, step)
        end
    end
end

------------------------------------------------------------------ what is told

-- The step of a streak that is as long as this; nil for none.
local function At(key, figure)
    local feat = ns.Challenges.Get(key)
    for i, step in ipairs(feat.steps) do
        if step == figure then
            return { feat = feat, step = i, figure = figure,
                hard = ns.Challenges.Legendary(feat, figure) and ns.Wants("post:legend") }
        end
    end
end

-- A game is over, with him in it: by its number in the log.
function Wins.Ended(number)
    local entry, at = History.Get(number), GetTime()
    Fresh()
    if entry.result ~= "won" then return end
    -- A moment later the scoreboard has told who was there to the end.
    ns.After(FIRST, function()
        local names, row, wins = ns.KnownPlayers.Named(entry), Teammates.Row(number), entry.guild and ns.Wants("post:wins")
        local place, some, hard = Place(names), {}, false
        -- His streaks that have come to a step: with the guild, where that is a Legendary one, and all of them, where that
        -- is not the same.
        local ours, run = entry.guild and At("ours", (select(2, Teammates.Runs())).now) or nil, At("run",
            Teammates.Streak(number))
        if run then ns.News.Out("s;" .. run.figure) end
        if ours and ours.hard then some[1] = ours end
        if run and not (some[1] and some[1].figure == run.figure) then some[#some + 1] = run end
        for _, its in ipairs(some) do hard = hard or its.hard and its.figure == row end
        if wins then
            local slot = Say(names, Wins.Words(number, hard), W.GUILD_WIN, place, at, IsWin,
                "w;" .. (entry.key:match("%d+") or "0"))
            -- Another one's line may not know that it is one for him.
            function slot.Heard(legend)
                for _, its in ipairs(some) do
                    if its.hard and its.figure == row and not legend then
                        Wins.Legend(its.feat, its.step)
                    end
                end
            end
        end
        for _, its in ipairs(some) do
            local said = wins and its.figure == row
            if its.hard and not said then
                Wins.Legend(its.feat, its.step)
            elseif not said and ns.Wants("post:run") and Ask(IsInGuild) == true then
                local line = W.WON_RUN:format(its.figure)
                Turn({ after = wins and APART or 0, place = place, at = at }, function() Speak(line, line) end)
            end
        end
    end)
end

-- The last boss of a dungeon or raid is dead, or of a part of one.
ns.Runs.Hear(function(what, run, id)
    local boss = what == "kill" and Dungeons.Boss(id)
    if not (boss and boss.last) then return end
    local at, number = GetTime(), select(2, ns.Runs.Now())
    Fresh()
    ns.After(FIRST, function()
        if not (run.guild and ns.Wants("post:clears")) or ns.RunTotals.Trivial(run, boss.of.key) then return end
        local names = ns.KnownPlayers.Named(run)
        Say(names, Wins.Cleared(number, boss.of.key), W.GUILD_RUN, Place(names, CLEARS), at, IsClear,
            "c;" .. boss.of.number, INSIDE)
    end)
end)

-- One of the group has said it, legend: as a Legendary one: nobody else has to. Is(its): whether it is one of these. Given
-- back: those it was.
local function Heard(name, legend, Is)
    local found = {}
    for i = #slots, 1, -1 do
        local its = slots[i]
        local at = its.over or not its.step and its.at
        if at and GetTime() - at > (its.long or OVER) + LASTS then
            table.remove(slots, i)
        elseif not its.heard and (its.with[name] or name == Share.Me()) and Is(its) then
            its.heard, found[#found + 1] = true, its
            if its.step then Done(its) end
            for k = #offers, 1, -1 do if offers[k].slot == its then table.remove(offers, k) end end
            if its.Heard then its.Heard(legend) end
        end
    end
    if found[1] then Show() end
    return found
end

-- In the guild's chat: another one's line, or his own, of which the others of his group are told besides.
local function Tell(its, legend)
    local words = "D" .. FORM .. ";" .. its.code .. (legend and not its.step and ";1" or "")
    for _, name in ipairs(its.On and its.On() or ns.EMPTY) do
        if #words + #name < Share.LONGEST then words = words .. ";" .. name end
    end
    if ns.Wants("share:guild") then Share.Send("GUILD", nil, words) else Share.ToGroup(words) end
end
ns.On({ "CHAT_MSG_GUILD" }, function(_, text, name)
    text, name = Text(text), Share.Full(name)
    if not (text and name) then return end
    Alone(text, name)
    local legend = text:find(W.LEGENDARY, 1, true) ~= nil
    local found = Heard(name, legend, function(its) return its.Is(text, name) end)
    for _, its in ipairs(name == Share.Me() and found or ns.EMPTY) do
        if next(its.with) then Tell(its, legend) end
    end
end)

-- The same by a hidden message. Of a Legendary step it is about those alone who are on the line; and none of them is on
-- another one after it.
Share.Hear("D", function(name, text)
    local code, rest = text:match("^D" .. FORM .. ";(%l;%d+)(.*)$")
    if not (code and ns.char) then return end
    local step = code:match("^l;(%d+)")
    if not step then
        Heard(name, rest == ";1", function(its) return its.code == code end)
        return
    end
    local nth, names = rest:match("^;(%d+)(.*)$")
    if not nth then return end
    local key, on = step .. ";" .. nth, { [name] = true }
    for one in names:gmatch("[^;]+") do on[one] = true end
    steps[key] = steps[key] or {}
    for one in pairs(on) do steps[key][one] = false end
    if on[Share.Me() or ""] then Heard(name, true, function(its) return its.step == key end) end
end)

------------------------------------------------------------------ what is offered

-- One of those as the line at the foot of the card after a game has it, and other cards.
local function Shape(its)
    return { words = its.words, button = W.TELL, Press = function()
        for i, other in ipairs(offers) do
            if other == its then table.remove(offers, i) end
        end
        ns.GuildChat.Guild(its.line)
        Show()
    end, Tell = function()
        return { W.TELL, { ("\"%s\""):format(its.line), tone = ns.Look.WHITE }, W.TELL_FIELD_TIP, long = true }
    end }
end
-- The first of those; line: that one, where it is among them. nil where there is none.
function Wins.After(line)
    while offers[1] and GetTime() - offers[1].at > LASTS do table.remove(offers, 1) end
    local place = 1
    while line and offers[place] and offers[place].line ~= line do place = place + 1 end
    return offers[place] and Shape(offers[place]) or nil
end
-- That of a Legendary step.
function Wins.Offered(feat, step)
    for _, its in ipairs(offers) do
        if its.slot and its.slot.step == Step(feat, step) then return Shape(its) end
    end
end

-- What is offered, and what is being said; for the tests.
function Wins.Parts() return { offers = offers, slots = slots } end
