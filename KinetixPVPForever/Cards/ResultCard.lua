local _, ns = ...

-- The card after a game. Once the player has left a battleground whose match was over, and is back in the world, it stands
-- at the top of the screen for a while, over the battleground's painting: how the game ended, with the final score, his
-- kills and deaths, the honor, the Rank Points and the reputation it gave, and the rank's bar, which moves up; how many he
-- has won in a row, from two on. What he had more of than in any game before is in gold; for the killing blows, the damage
-- and the healing there is a line then. Where it gave no Rank Points, why, where that can be known. A click on it opens the
-- game in the window. After a game that brought a new rank the screen for that comes in its place (NewRank.lua). /kpp
-- card turns it off, and on again. At its foot are up to three lines, each with a button (GroupUp.After): one more with
-- the group he is in, who else he knows was in the game, to group up with, and a line for the guild's chat. With one of
-- those it stays longer.
-- The same card comes after a run through a dungeon or raid (Runs.lua), as he is out of it alive, where a boss has died in
-- it since there was one: how far he came, how often he has cleared it by now, what the History has of the run, its best
-- time in gold, and the rare pieces he got; at its foot the line for the guild's chat, and where he can reset a dungeon, as
-- he is alone or leads, a button that does: the game asks him first.

local ResultCard = {}
ns.ResultCard = ResultCard
local W, Game, Look, History, Totals, Character = ns.W, ns.Game, ns.Look, ns.History, ns.Totals, ns.Character

local WIDE = 440                                    -- how wide it is
local LEFT, RIGHT = 18, WIDE - 18                 -- where its writing begins and ends
local TITLE, APART = 28, 12                       -- the middle of its first line; from how it ended to the score
local FIGURES, WORD, EACH, MORE = 67, 17, 102, 40 -- the middle of the figures, from there to their words, from one to the
                                                  -- next at the most, and from their line to the next one
local ROW = 20                                    -- from its first line to how many he has won in a row now, under it
local BAR, TALL, WORDS = 101, 19, 34              -- the bar's top under one line of them, how high it is, from there to the
                                                  -- middle of the words under it
local FOOT, SHORT = 49, 32                        -- how much of it is under the bar's top; and where that is a line of words
local LINE, TAIL = 38, 8                          -- how high a line at its foot is, and what is left under the last one
local WAIT = 15                                   -- seconds after the match's end it waits at most for what that gave
local COME, STAY, GO = 0.3, 10, 1                 -- seconds: coming into view, there in all, fading away
local LONGER, READ = 20, 4                        -- there in all with a button on it; and still, once a line at its foot
                                                  -- says something new
local HOLD = 2                                    -- those it still stays after the pointer was on it
local NAMED = 110                                 -- so much is left for a dungeon's name at least
-- after a run: how large the pieces he got are, from one to the next, so many
local PIECE, STEP, MOST, UNDER = 28, 34, 12, 14
                                                  -- at most, and what is left under them
local OUT, LATE = 1.5, 600                        -- so long after he is out of it the card comes, and not at all after this
local START, RUN = 0.9, 1.6                       -- when the bar begins to move, and how long it does
local ALWAYS, BESTS = { "kills", "deaths", "honor", "points", "rep" }, { "blows", "damage", "healing" }
local NAMES = setmetatable({ honor = W.HONOR, points = W.POINTS, rep = W.REPUTATION }, { __index = W.CAREER })

local frame
local figures = {}                                -- each with its word
local lines = {}                                  -- those at its foot, each with its button
local pieces = {}                                 -- what he got in a run
local asks, said = false, nil                     -- whether there is a button on it; what its lines said last
local under = BAR                                 -- the bar's top now
local awaited                                     -- the game whose card is still to come (Recorder.lua's left)
local last                                        -- the game left last: whatever its card, it is not shown twice
local game                                        -- the one whose card is shown; after a run { run: its number }
local time, moved = 0, nil                        -- how long it has been there; how far its bar has moved

-- The season's Rank Points just before the game's end and after it: what came later is not the game's.
local function Span()
    local entry, after = History.Get(game.entry), ns.char.total
    if not after then return nil end
    for _, its in ipairs(ns.char.log) do
        if its ~= entry and History.When(its) > History.When(entry) then after = after - (its.points or 0) end
    end
    after = math.max(0, after)
    return math.max(0, after - (entry.points or 0)), after
end

-- The bar as far as it has moved (moved, from 0 to 1), and how many wins there are on the way to the next rank. Where the
-- game could give no Rank Points, the reason stands in its place.
local function Move()
    if game.run then return end
    local from, to = Span()
    local at = from and math.floor(from + (to - from) * moved + 0.5)
    local rank, points, need = nil, nil, nil
    if at then rank, points, need = Game.RankAt(at) end
    local shown = rank ~= nil and not frame.none:IsShown()
    frame.bar:SetShown(shown)
    frame.words:SetShown(shown)
    if not shown then return end
    local whole = need > 0 and need or 1
    frame.bar.Put(need > 0 and points / whole or 1, (points - (at - from)) / whole,
        need > 0 and W.PART:format(ns.Thousands(points), ns.Thousands(need)) or nil)
    local next, left = need > 0 and Game.RankName(rank + 1), math.max(0, need - points)
    local rest = next and W.LEFT_TO:format(Totals.Fewest(left, rank + 1) or ns.Thousands(left), next) or W.TOP
    Look.Say(frame.words, rest, "LEFT", LEFT, under + WORDS, RIGHT - LEFT, 10)
end

-- A figure over its word, or a word in its place; in gold what is the most he ever had. Its place: how many are before it in
-- its line, and how far one is from the next there.
local function Put(i, words, word, best, place, each, y)
    local its = figures[i]
        or { figure = Look.Write(frame, Look.LARGE, Look.CREAM), word = Look.Write(frame, Look.SMALL, Look.COLD) }
    figures[i] = its
    local x = LEFT + place * each
    Look.Tone(its.figure, best and Look.GOLD or Look.CREAM)
    Look.Tone(its.word, best and Look.GOLD or Look.COLD)
    Look.Say(its.figure, words, "LEFT", x, y, each - 8, 12)
    Look.Say(its.word, word, "LEFT", x, y + WORD, each - 6, 9)
end
local function Only(many)
    for i, its in ipairs(figures) do
        its.figure:SetShown(i <= many)
        its.word:SetShown(i <= many)
    end
end

-- A line at its foot, from y down: words, and a button.
local function NewLine()
    local line = { rule = Look.Flat(frame, "ARTWORK", 0, Look.WHITE, 0.1) }
    line.words = Look.Write(frame, Look.PLAIN, Look.CREAM)
    line.chip = Look.Chip(frame, function()
        if not line.its or line.its.pressed then return end
        Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
        line.its.Press()
        ns.Soon(ResultCard.Again)
    end, function() return line.its and line.its.Tell() end)
    line.over = Look.Over(frame, function() return line.its and line.its.Tell() end)
    return line
end
-- The game's own way to begin a dungeon anew, as on his own portrait: for those he has been in, all of them. Not a raid's.
local HOUR = 3600
local function Reset(number)
    local char, open = ns.char, ns.char.run
    if not ns.Wants("reset") or not open or open.n ~= number or open.since then return nil end
    if ns.RunTotals.IsRaid(ns.RunTotals.Run(number)) then return nil end
    local function Tell()
        local many = 0
        for i = #char.runs, 1, -1 do
            if Game.Time() - char.runs[i].at > HOUR then break end
            many = many + 1
        end
        return { open.over and W.RESET_DONE or W.RESET_TIPS[1], { W.RUNS_HOUR, many },
            not open.over and { W.RESET_TIPS[2], tone = Look.GRAY } or nil }
    end
    if open.over then return { words = W.RESET_DONE, Tell = Tell } end
    if not Game.Leads() or Game.Ask(CanShowResetInstances) == false then return nil end
    return { words = Game.Text(RESET_INSTANCES) or W.RESET_ALL, button = W.RESET, Tell = Tell, Press = function()
        Game.Ask(StaticPopup_Show, "CONFIRM_RESET_INSTANCES")
    end }
end
local function Lines(y)
    local list = game.run and { ns.Wins.After() } or ns.GroupUp.After()
    if game.run then list[#list + 1] = Reset(game.run) end
    asks = false
    for i, its in ipairs(list) do
        lines[i] = lines[i] or NewLine()
        local line, room, middle = lines[i], RIGHT - LEFT, y + LINE / 2
        line.its, asks = its, asks or its.button ~= nil and not its.pressed
        if its.names then ns.GroupUp.Shown(its.names) end
        line.rule:Show()
        Look.Place(line.rule, LEFT, y, RIGHT - LEFT, 1)
        line.chip:SetShown(its.button ~= nil)
        if its.button then
            line.chip.Put(its.button, "RIGHT", RIGHT, middle, { least = ns.GroupText.BUTTON, pad = 10,
                lit = not its.pressed })
            Look.Dim(line.chip, its.pressed == true)
            room = room - line.chip.wide - 12
        end
        line.over.Put(LEFT, middle - 10, Look.Say(line.words, its.words, "LEFT", LEFT, middle, room, 11), 20)
        line.words:Show()
        y = y + LINE
    end
    for i = #list + 1, #lines do
        for _, piece in ipairs({ lines[i].rule, lines[i].words, lines[i].chip, lines[i].over }) do piece:Hide() end
        lines[i].its = nil
    end
    local now = {}
    for i, its in ipairs(list) do now[i] = its.words .. tostring(its.button) end
    now = table.concat(now, ";")
    if said and now ~= said then time = math.min(time, (asks and LONGER or STAY) - READ) end
    said = now
    return y + (list[1] and TAIL or 0)
end

-- It is so high, over the painting of where the game was, or paler.
local function Cover(key, high, strength)
    frame:SetSize(WIDE, high)
    for _, piece in ipairs({ frame.ground, frame.dark }) do Look.Place(piece, 0, 0, WIDE, high) end
    Look.Place(frame.foot, 0, high / 3, WIDE, high * 2 / 3)
    frame.painting.Put(key, "wide", 0, 0, WIDE, high, strength)
    frame.rim.Put(WIDE, high, 0.95)
end

-- The pieces he got in a run, in a line from y down; one alone with its name.
local function Pieces(loot, y)
    for i = 1, math.min(MOST, #loot) do
        local id = loot[i]
        local piece = pieces[i]
        if not piece then
            piece = ns.ItemPicture.New(frame, function() return { item = piece.id } end, function() end)
            pieces[i] = piece
        end
        piece.id = id
        piece.Put(Character.ItemIcon(id), LEFT + (i - 1) * STEP, y, PIECE, { tone = ns.ItemPicture.Tone(id), dead = true })
    end
    for i = #loot + 1, #pieces do pieces[i]:Hide() end
    local name = #loot == 1 and Character.ItemName(loot[1]) or nil
    frame.got:SetShown(name ~= nil)
    if not name then return end
    Look.Tone(frame.got, ns.ItemPicture.Tone(loot[1]))
    Look.Say(frame.got, name, "LEFT", LEFT + STEP + 6, y + PIECE / 2, RIGHT - LEFT - STEP - 6, 11)
end

-- All of it after a run, as its record has it now.
local function DrawRun()
    local its = ns.RunTotals.Run(game.run)
    local words, tone = ns.RunText.Far(its)
    Look.Tone(frame.title, tone)
    local long = Look.Say(frame.title, words, "LEFT", LEFT, TITLE, RIGHT - LEFT - NAMED, 16)
    Look.Say(frame.name, ns.RunText.Name(its), "RIGHT", RIGHT, TITLE + 2, RIGHT - LEFT - long - 2 * APART, 11)
    local often = its.cleared and ns.RunTotals.Cleared(its.key) or 0
    frame.row:SetShown(often > 1)
    if often > 1 then
        Look.Tone(frame.row, Look.PALE)
        Look.Say(frame.row, W.CLEARED_TIMES:format(ns.Thousands(often)), "RIGHT", RIGHT, TITLE + ROW)
    end
    for _, piece in ipairs({ frame.score, frame.none, frame.bar, frame.words }) do piece:Hide() end
    local list = ns.RunText.Facts(its)
    local each = math.min(EACH, (RIGHT - LEFT + 8) / math.max(1, #list))
    for place, one in ipairs(list) do
        local figure = type(one.figure) == "number" and ns.Thousands(one.figure) or one.figure
        Put(place, figure, one.word, one.best, place - 1, each, FIGURES)
    end
    Only(#list)
    local loot = its.run.loot or ns.EMPTY
    Pieces(loot, BAR)
    Cover(its.key or "world", Lines(loot[1] and BAR + PIECE + UNDER or BAR), 1)
end

-- All of it but the bar, as the log has the game now.
local function Draw()
    if game.run then return DrawRun() end
    Pieces(ns.EMPTY)
    local entry = History.Get(game.entry)
    local name, won, lost = ns.char.names[entry.key] or W.UNKNOWN, entry.result == "won", entry.result == "lost"
    Look.Tone(frame.title, won and Look.GREEN or lost and Look.RED or Look.CREAM)
    local long = Look.Say(frame.title, W.TITLES[entry.result] or W.OVER, "LEFT", LEFT, TITLE, 180, 16)
    frame.score:SetShown(entry.score ~= nil)
    if entry.score then
        long = long + APART
        long = long + Look.Say(frame.score, Totals.Score(entry.score[1], entry.score[2]), "LEFT", LEFT + long, TITLE + 3)
    end
    Look.Say(frame.name, name, "RIGHT", RIGHT, TITLE + 2, RIGHT - LEFT - long - 2 * APART, 11)
    local run = won and ns.Teammates.Streak(game.entry) or 0
    frame.row:SetShown(run > 1)
    if run > 1 then
        Look.Tone(frame.row, run >= (ns.Teammates.Runs()).best and Look.GOLD or Look.PALE)
        Look.Say(frame.row, W.RUN_OF:format(run), "RIGHT", RIGHT, TITLE + ROW)
    end

    local best, points, honor = Totals.Beaten(game.entry), Totals.Why(entry, name)
    local many, y = 0, FIGURES
    local function Row(keys, Words)
        local list = {}
        for _, key in ipairs(keys) do
            local words = Words(key, entry[key])
            if words then list[#list + 1] = { key, words } end
        end
        local each = math.min(EACH, (RIGHT - LEFT + 8) / math.max(1, #list))
        for place, its in ipairs(list) do
            local key = its[1]
            many = many + 1
            Put(many, its[2], best[key] and W.BEST[key] or NAMES[key], best[key] ~= nil, place - 1, each, y)
        end
    end
    Row(ALWAYS, function(key, figure)
        local some = (figure or 0) > 0 or key == "deaths" and figure or key == "kills"
        return some and ns.Thousands(figure or 0) or key == "honor" and honor and W.NO_ROOM or nil
    end)
    if best.blows or best.damage or best.healing then
        y = y + MORE
        Row(BESTS, function(key, figure) return best[key] and ns.Thousands(figure) end)
    end
    Only(many)

    under = BAR + y - FIGURES
    frame.none:SetShown(points ~= nil)
    if points then Look.Say(frame.none, points, "LEFT", LEFT, under + 9, RIGHT - LEFT, 10) end
    Look.Place(frame.bar, 0, under, WIDE, TALL)
    Cover(entry.key, Lines(under + (points and SHORT or Span() and FOOT or 0)), lost and 0.66 or 1)
end

------------------------------------------------------------------ its time

-- A step of its time, which stands still behind a loading screen. One that took long, as the first after it, counts as a
-- short one.
local function Step(_, passed)
    if ns.Loading() then return end
    local stay = asks and LONGER or STAY
    time = time + math.min(passed, 0.1)
    if frame:IsMouseOver() then time = math.min(time, stay - HOLD) end
    if time >= stay + GO then return frame:Hide() end
    frame:SetAlpha(time < COME and time / COME or time > stay and 1 - (time - stay) / GO or 1)
    local way = math.max(0, math.min(1, (time - START) / RUN))
    way = 1 - (1 - way) ^ 2
    if way ~= moved then
        moved = way
        Move()
    end
end

local function Make()
    frame = CreateFrame("Button", nil, UIParent)
    ns.CardSpot.Hang(frame)
    frame:SetFrameStrata("HIGH")
    frame.ground = Look.Flat(frame, "BACKGROUND", -8, Look.NIGHT)
    frame.painting = Look.Painting(frame, "BACKGROUND", -7)
    -- The night over it, more of it at its left and at its foot, where the words are.
    frame.dark = Look.Shade(frame, "BACKGROUND", -4, "HORIZONTAL", Look.NIGHT, 0.9, Look.NIGHT, 0.6)
    frame.foot = Look.Shade(frame, "BACKGROUND", -3, "VERTICAL", Look.NIGHT, 0.85, Look.NIGHT, 0)
    frame.rim = Look.Rim(frame, "BORDER", Look.BRONZE)
    frame.title, frame.score = Look.Write(frame, Look.BIG, Look.CREAM), Look.Write(frame, Look.LARGE, Look.CREAM)
    frame.name, frame.row = Look.Write(frame, Look.PLAIN, Look.CREAM), Look.Write(frame, Look.SMALL, Look.PALE)
    frame.none, frame.words = Look.Write(frame, Look.SMALL, Look.COLD), Look.Write(frame, Look.SMALL, Look.PALE)
    frame.got = Look.Write(frame, Look.PLAIN, Look.CREAM)
    frame.bar = ns.RankBar.New(frame, LEFT, 0, RIGHT - LEFT, TALL)
    frame:RegisterForClicks("LeftButtonUp")
    Look.Tip(frame, function()
        local run = game.run and ns.RunTotals.Run(game.run)
        local name = run and ns.RunText.Name(run) or not run and ns.char.names[History.Get(game.entry).key]
        -- Of a run what its gold is made of as well.
        local told = ns.RunText.GoldParts({ name or W.UNKNOWN }, run or { coins = 0, worth = 0 })
        told[#told + 1] = { W.SHOW_IT, tone = Look.GRAY }
        return told
    end)
    ns.Script(frame, "OnUpdate", Step)
    ns.Script(frame, "OnClick", function()
        local number, run = game.entry, game.run
        frame:Hide()
        Look.Retell()
        if run then ns.OpenRun(run) else ns.OpenGame(number) end
    end)
end

-- The card of a game (as Recorder.lua keeps the one left last), or of a run, from its beginning.
local function Show(match)
    if not frame then Make() end
    awaited, game, time, moved, said = nil, match, 0, 0, nil
    Draw()
    Move()
    frame:SetAlpha(0)
    frame:Show()
end

------------------------------------------------------------------ when it comes

-- The card still to come, once the match's Rank Points are there, its honor with them or before, or where it gives none;
-- late: whether or not they are. None in the next battleground.
local function Due(late)
    if ns.char.match then return end
    if late or awaited.got.points or Totals.Why(History.Get(awaited.entry), "") then Show(awaited) end
end

-- Back in the world, out of a match that was over: its card is due, but where a new rank has its own screen. Its reward may
-- come only now; it is waited for.
ns.On({ "PLAYER_ENTERING_WORLD" }, function(_, login, reload)
    local char = ns.char
    if not char then return end
    local left = char.left
    local new = left ~= last and not (login or reload)
    last, awaited = left, nil
    if frame then frame:Hide() end
    if not new or not left.over or not ns.Wants("card:bg") or ns.NewRank.Waits() then return end
    awaited = left
    Due()
    local wait = History.When(History.Get(left.entry)) + WAIT - Game.Time()
    if awaited then ns.After(math.max(0, wait), function() if awaited == left then Due(true) end end) end
end)

-- Out of a dungeon or raid: its card, once he is alive, and has not gone back in; none in a battleground, nor so long after.
local function Out()
    local char = ns.char
    local open = char and char.run
    if not open or open.since or char.match or not ns.Wants("card:run") then return end
    local run = char.runs[open.n]
    local dead = #(run.kills or ns.EMPTY)
    if dead == (open.told or 0) or Game.Time() - (run.till or run.at) > LATE then return end
    if Game.Ask(UnitIsDeadOrGhost, "player") == true then return end
    open.told = dead
    Show({ run = open.n })
end
local function Soon() ns.After(OUT, Out) end
ns.Runs.Hear(function(what) if what == "out" then Soon() end end)
ns.On({ "PLAYER_ALIVE", "PLAYER_UNGHOST" }, Soon)

-- Something has come: what the card waits for, or more of the game whose card is shown.
ns.OnChange(function()
    if awaited then
        Due()
    elseif frame and frame:IsShown() then
        Draw()
        Move()
    end
end)

-- What its lines at the foot tell may have changed.
function ResultCard.Again()
    if frame and frame:IsShown() then
        Draw()
        Move()
    end
end
-- Whether it is in view, or about to be.
function ResultCard.Shows() return awaited ~= nil or frame ~= nil and frame:IsShown() end

-- Off, or in the way of a new rank's screen: the one in view goes, and none is still to come.
function ResultCard.Off()
    awaited = nil
    if frame then frame:Hide() end
end

-- Both of them turned off by the typed command, or on again: then the last game's card is shown, as it will be.
local BOTH = { "card:bg", "card:run" }
function ResultCard.Switch()
    local char = ns.char
    if not char then return end
    local on = not (ns.Wants(BOTH[1]) or ns.Wants(BOTH[2]))
    ns.Switches.Set(BOTH, on)
    DEFAULT_CHAT_FRAME:AddMessage(ns.NAME .. ": " .. (on and W.CARD_ON or W.CARD_OFF))
    ResultCard.Off()
    if not on then return end
    -- Of the last game and the last run the later one.
    local left, number = char.left and char.left.over and char.left or nil, #char.runs
    local run = char.runs[number]
    if run and run.kills and not (left and History.When(History.Get(left.entry)) > (run.till or run.at)) then
        left = { run = number }
    end
    if left then Show(left) end
end

-- The card, nil before its first game; for the tests.
function ResultCard.Frame() return frame, figures, lines, pieces end
