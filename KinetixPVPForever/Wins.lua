local _, ns = ...

-- What a battleground won says in the guild's chat, for those too who do not run this addon, and a dungeon or raid cleared;
-- and what the game lets no addon write there.
-- A guild win, in a group with enough of the guild (Met.IsGuild): "Won Arathi Basin 2,000-1,450 with Grimtusk, Zulgar and
-- Mortis, 3 in a row!", the last being how many that group has won now (Mates.Row). One line for all of the group: the
-- addon of the first of them by name who runs a version that does says it, else that of the next one, each a while after the
-- one before him, and only where nobody of the group has said it by then. Not of whoever leads it: that may change in the
-- game, and the game does not tell all of them who does. Whether his own says it is an option of its own
-- ("Post guild wins": db.wins); as long as he has touched neither box, it goes by whether anything is posted for him
-- (db.post): who had that turned off before does not begin to post.
-- A guild clear, in such a group as well, once the last boss is dead: "Cleared Scholomance in 48 minutes with Grimtusk,
-- Zulgar and Mortis!", by the same rules, where the dungeon is one for his level; the time where he was in it from its
-- beginning, as far as its bosses tell, and never of a raid, which may take several evenings.
-- A challenge: as many battlegrounds in a row as one of those takes (Mates.STEPS), "Won 10 battlegrounds in a row!"; not
-- where the line of the guild win says that number already. Those who run the addon have it as news, too (News.lua).
-- Both are told once, right after the game, as soon as the chat is free, and of games won alone: of one lost nobody hears.
-- Where a guild has linked its chat with Discord's, the game lets no addon write in it by itself (Speak.lua). There the line
-- is offered at the foot of the card after the game, with a button that puts it into the chat's field; where another one of
-- the group has said it, no longer. A new rank's line is offered in the same way, and on that rank's screen (Rise.lua).

local Wins = {}
ns.Wins = Wins
local W, Game, History, Share, Mates, Dungeons = ns.W, ns.Game, ns.History, ns.Share, ns.Mates, ns.Dungeons
local Ask, Text = Game.Ask, Game.Text

local FIRST, EACH, APART = 2, 5, 1.5    -- seconds: after the end the first one says it; each after him so much later; and
                                        -- from that line to one of his own
local HEARS, TIE = 2, 0.3               -- so much later where the chat was not free first, for a loading screen above all:
                                        -- what was said meanwhile is heard before; and for each place, as two may be free
                                        -- at once
local LOOK, OVER = 1, 180               -- as long as it can not be said it is looked again after so long; and no more after
local LASTS = 600                       -- so long a line is offered
local CLEARS = "2.0.0"                  -- from this version on a clear is said as well

local game                              -- the game won last that is told of: { with: the names of his group, at: when it
                                        -- ended (GetTime), sign: by what its line is known, heard: whether one of it has
                                        -- said it }; or the run
local offers = {}                       -- the lines the game has let no addon write: { line, words: what is said of it, at,
                                        -- win: whether it is a guild win's } each

function Wins.Wants()
    if ns.db.wins == nil then return ns.db.post ~= false end
    return ns.db.wins
end

------------------------------------------------------------------ the lines

-- The guild win's line, by the game's number in the log.
function Wins.Words(number)
    local entry, row = History.Get(number), Mates.Row(number)
    local names, score = ns.Met.Named(entry), entry.score
    local ended = score and W.WON_BY:format(ns.Thousands(score[1]), ns.Thousands(score[2])) or ""
    local words = W.WON_FIELD:format(ns.char.names[entry.key] or Game.FieldName(entry.key) or "")
    return words .. ended .. ns.Queue.With(names, #names + 1) .. (row > 1 and W.WON_ROW:format(row) or "") .. "!"
end
-- The guild clear's, by the run's number and the key of what was cleared in it.
function Wins.Cleared(number, key)
    local its = ns.Count.Run(number)
    local part, names = its.parts[key], ns.Met.Named(its.run)
    local took = not Dungeons.Get(key).raid and ns.Count.Timed(part) and W.CLEARED_IN:format(ns.Totals.Span(part.took, true))
        or ""
    return W.CLEARED_RUN:format(Dungeons.Name(key)) .. took .. ns.Queue.With(names, #names + 1) .. "!"
end

------------------------------------------------------------------ who says it, and when

-- His place among those of the group who can, by name; since: from which version on one does. Whoever does not share comes
-- after all who do, as those do not know of him; nor does he know who else does not: any other one of the guild may.
local function Place(names, since)
    local me, on, place, ties = Share.Me() or "", Share.On(), 1, Share.Ties()
    for _, name in ipairs(names) do
        local runs, first = ns.Join.Runs(name, since), name < me
        if ties[name] == "guild" and (runs and first or not on and (runs or first)) then place = place + 1 end
    end
    return place
end

-- What shows the offers is drawn anew.
local function Show()
    ns.Card.Again()
    if ns.Rise.Picked() then ns.Redraw() end
end
function Wins.Offer(line, words, win)
    offers[#offers + 1] = { line = line, words = words, win = win, at = GetTime() }
    Show()
end

-- A line's turn: once the chat has been free for so long. its: { line, words, after: how long that is, place, at: when the
-- game ended, win: the guild's win it is about }.
local function Turn(its)
    local now, rest = GetTime(), LOOK
    if its.win and its.win.heard or now - its.at > OVER then return end
    if ns.Loading() or Ask(C_ChatInfo and C_ChatInfo.InChatMessagingLockdown) == true then
        its.free, its.held = nil, HEARS + its.place * TIE
    else
        its.free = its.free or now
        rest = its.free + its.after + (its.held or 0) - now
        if rest <= 0.01 then
            return ns.Speak.Guild(its.line, function()
                if not (its.win and its.win.heard) then Wins.Offer(its.line, its.words, its.win ~= nil) end
            end)
        end
    end
    ns.After(math.min(rest, LOOK), function() Turn(its) end)
end

-- What the group of a guild's win or clear is to say, once: line, words: what is said of it, place: his among them.
local function Say(names, line, words, place, at, sign)
    game = { with = {}, at = at, sign = sign }
    for _, name in ipairs(names) do game.with[name] = true end
    Turn({ line = line, words = words, after = (place - 1) * EACH, place = place, at = at, win = game })
end

-- A game is over, with him in it: by its number in the log.
function Wins.Ended(number)
    local entry, at = History.Get(number), GetTime()
    game = nil
    if entry.result ~= "won" then return end
    -- A moment later the scoreboard has told who was there to the end.
    ns.After(FIRST, function()
        local names, run, ours, step = ns.Met.Named(entry), Mates.Streak(number), entry.guild and Wins.Wants(), false
        local place = Place(names)
        for _, its in ipairs(Mates.STEPS) do step = step or its == run end
        if step then ns.News.Out("s;" .. run) end
        if ours then Say(names, Wins.Words(number), W.GUILD_WIN, place, at, W.WON_SIGN) end
        if step and ns.db.post ~= false and not (ours and Mates.Row(number) == run) then
            local line = W.WON_RUN:format(run)
            Turn({ line = line, words = line, after = ours and APART or 0, place = place, at = at })
        end
    end)
end

-- The last boss of a dungeon or raid is dead, or of a part of one.
ns.Runs.Hear(function(what, run, id)
    local boss = what == "kill" and Dungeons.Boss(id)
    if not (boss and boss.last) then return end
    local at, number = GetTime(), select(2, ns.Runs.Now())
    game = nil
    ns.After(FIRST, function()
        if not (run.guild and Wins.Wants() and Dungeons.Fits(boss.of, ns.Kit.Level())) then return end
        local names = ns.Met.Named(run)
        Say(names, Wins.Cleared(number, boss.of.key), W.GUILD_RUN, Place(names, CLEARS), at, W.CLEARED_SIGN)
    end)
end)

-- One of the group has said it: nobody else has to. The line of a challenge has a number where that has the battleground.
ns.On({ "CHAT_MSG_GUILD" }, function(_, text, name)
    text, name = Text(text), Share.Full(name)
    if not (game and text and name) or not (game.with[name] or name == Share.Me()) then return end
    if not text:find(game.sign) or text:find(W.WON_NUMBER) or GetTime() - game.at > OVER + LASTS then return end
    game.heard = true
    for i = #offers, 1, -1 do
        if offers[i].win then table.remove(offers, i) end
    end
    Show()
end)

------------------------------------------------------------------ what is offered

-- The first of those, as the line at the foot of the card after a game has it; line: that one, where it is among them. nil
-- where there is none.
function Wins.After(line)
    while offers[1] and GetTime() - offers[1].at > LASTS do table.remove(offers, 1) end
    local place = 1
    while line and offers[place] and offers[place].line ~= line do place = place + 1 end
    local its = offers[place]
    if not its then return nil end
    return { words = its.words, button = W.TELL, Press = function()
        for i, other in ipairs(offers) do
            if other == its then table.remove(offers, i) end
        end
        ns.Speak.Guild(its.line)
        Show()
    end, Tell = function()
        return { W.TELL, { ("\"%s\""):format(its.line), tone = ns.Look.WHITE }, W.TELL_FIELD_TIP, long = true }
    end }
end

-- What is offered, and the game it goes by; for the tests.
function Wins.Parts() return { offers = offers, game = game } end
