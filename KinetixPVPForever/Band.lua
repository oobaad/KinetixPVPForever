local _, ns = ...

-- What is written on the stage of the page Groups (Groups.lua), about whoever stands there: one by himself, with what gets
-- the player hold of him (Contact.lua), or several together (Party.lua), each with the emblem and the number of his rank,
-- his name, the sign of one who heals, and under that the games won and lost with the player: at the feet of those in
-- front, over the heads of those behind them. Under them how they stand to a battleground now, their record together at the
-- end of that line; or, of a group or a player from before, that record itself: in all, how many in a row were won, by
-- battleground, and what one does in a game. Of more than five the first five stand there, and all of them are listed under
-- that. In the minimal view nobody stands there: one by himself has his name and his rank at the top, several are listed.
-- For dungeons and raids (its.pve) it is the same, but that the sign of what one plays there is in the emblem's place, his
-- class and item level in that of his rank, and what they cleared together in that of the record (ns.Allies).

local Band = {}
ns.Band = Band
local W, Game, Look, Art, Share, Queue = ns.W, ns.Game, ns.Look, ns.Art, ns.Share, ns.Queue
local Met, Mates, Party, Figure, Totals = ns.Met, ns.Mates, ns.Party, ns.Figure, ns.Totals
local Roles, Dungeons = ns.Roles, ns.Dungeons

local X = 246                                       -- the middle of those who stand there
-- Where their feet are, how high one by himself is, and the middles of the word, of the first line under it, and of the
-- figures: in all, by battleground, in a game. The player alone, waiting, where he stands on the Summary too; somebody
-- else, of whom there is more to say, or nothing; up to five; and more, of whom only the list has the names.
local OWN = { x = 234, y = 426, high = 296, word = 470, field = 505 }
local ONE = { y = 304, high = 240, word = 404, field = 440, all = 396, each = 454, game = 508, named = true }
local SOLE = { y = 446, high = 316, named = true }
local SOME = { y = 354, word = 440, field = 475, all = 440, each = 498, named = true }
local MANY = { y = 372, word = 414, field = 449, all = 408, each = 464 }
-- In the minimal view: the first line, and the first of the lines under a word; from the record in all to what is under it,
-- from any other line of figures, and from there to the buttons for one by himself; from his name to his rank, and from
-- that, or from the name of one who has none, to what is under it.
local BARE, UNDER_WORD, PARTS, ALONE = 92, 35, { 60, 52, 10 }, { 25, 37 }
local LINES = 23                                    -- from one battleground's line to the next
-- Of several: the middles of the line with the name and of that with the record, under the feet of those in front; over the
-- heads of those behind the lower of the two, and from there to the other; how far down over a figure the pointer finds
-- who it is, by its height, in front and behind. Of one by himself, whose name is larger: those of the name, of the rank,
-- and of how many more there are. Half an emblem's size, half that of the sign of one who heals, what is between.
local NAME, WITH, OVER, LINE, REACH, HEAD = 22, 43, 10, 21, 0.9, 0.45
local FIRST, SECOND, THIRD = 26, 51, 71
local HALF, SIGN, BESIDE = 10, 7.5, 4
-- The list of more than five: from the last line above it, and so much more from the large words themselves (CLOSE), down to
-- there, from one to the next, where the second column begins, how wide one is, and one where there is no second, half an
-- emblem's size; both smaller where there are too many.
-- In a line the rank's number and the name. Of a group from before the first names alone, so many to a line, higher up where
-- it was in one battleground only.
local UNDER, CLOSE, LAST, ACROSS, ROOM, ALL = 30, 10, 574, 222, 210, 290
local APART, WIDE, TIGHT, SMALL, RANK, NAMED = 26, 12, 22, 10, 28, 48
local NAMES, SOON, STEP, EACH = 512, 464, 17, 4

local view, word, record, more, all, each, game, contact
local labels, crests, lines, list = {}, {}, {}, {}
local shown, at                                     -- what it is about (Put), and where that stands

------------------------------------------------------------------ who they are

-- Those of a list of names, as they can stand there: { name, its (what is known of him), race, sex, me, unit (his place in
-- the player's group, where the game has him in view), extra (who stands there for him, where that is someone else), bare
-- (nobody can be shown), heals, with (his record with the player) } each. Of more than can stand there those come first who
-- can be shown, behind the first of all. there: those online, where it was looked up already. pve: for dungeons and raids,
-- each with plays: the roles the game has him down for in the player's group, or those he says he plays.
function Band.Cast(names, there, pve)
    local cast, units, classes, me = {}, {}, {}, Share.Me()
    local fellows, _, inside = Met.Fellows()
    there = there or Share.There()
    for _, one in ipairs(inside and ns.EMPTY or fellows) do units[one.name] = one.unit end
    for _, one in ipairs(Queue.Mine().names) do classes[one.name] = one.class end
    for i, name in ipairs(names) do
        local one, unit = { name = name, at = i, me = name == me or nil }, units[name]
        one.its = one.me and Share.Mine() or Met.Facts(name, there)
        if not one.its.class and classes[name] then one.its = { class = classes[name] } end
        one.unit = unit and #names > 1 and Game.Ask(UnitIsVisible, unit) == true and not Party.Missing(name) and unit or nil
        if not one.me then
            local known, class
            one.race, one.sex, class, one.extra, known = Figure.Of(name, one.its, there)
            if class and not one.its.class then one.its = { class = class } end
            if one.unit then one.extra = nil end
            one.bare = not (one.unit or known) or nil
        end
        one.heals = not pve and Met.Heals(name, one.me and "player" or unit)
        one.with = not one.me and Mates.Of(pve).With(name) or nil
        if pve then
            local told = one.me and ns.Delve.Mine() or (ns.char.people[name] or ns.EMPTY).pve or ns.EMPTY
            local role = (one.me or unit) and Roles.Of(Game.Text((Game.Ask(UnitGroupRolesAssigned, one.me and "player"
                or unit))) or "")
            one.pve, one.plays = true, role or told.plays or ""
            one.worth = ns.Crews.Worth(name, one.its, (there[name] or ns.EMPTY).level)
        end
        cast[i] = one
    end
    if #cast > Party.MOST then
        table.sort(cast, function(a, b)
            if (a.at == 1) ~= (b.at == 1) then return a.at == 1 end
            if a.bare ~= b.bare then return b.bare == true end
            return a.at < b.at
        end)
    end
    return cast
end

-- "7–2", for a tooltip; "4 clears" for dungeons and raids.
local function Clears(many) return (many == 1 and W.CLEARS_SO[1] or W.CLEARS_SO[2]):format(ns.Thousands(many)) end
function Band.Record(sum, pve)
    if pve then return Clears(sum.won) end
    return Totals.Score(sum.won, sum.lost)
end

-- The same as a line on the stage or in a list (Look.Record): nothing where there is none. How wide it is.
function Band.PutRecord(its, sum, pve, side, x, y, scale)
    if pve then return its.Say(sum and sum.won > 0 and Clears(sum.won) or nil, side, x, y, scale) end
    return its.Put(sum and sum.won or 0, sum and sum.lost or 0, side, x, y, scale)
end

-- Who one is, his rank, that he heals, and how they did together.
function Band.Tell(one)
    if not one then return nil end
    local its, tells = one.its, { one.name, long = true }
    if its.class then tells[2] = Share.Who(its) end
    local rank = not one.pve and (its.rank or 0) > 0 and Game.RankName(its.rank, Share.Alliance(its))
    if rank then tells[#tells + 1] = { W.A_RANK, W.RANK_TITLE:format(its.rank, rank) } end
    if one.pve then
        local worth = ((ns.char.people[one.name] or ns.EMPTY).pve or ns.EMPTY).level
        if worth and worth > 0 then tells[#tells + 1] = { W.ITEM_LEVEL_TIP[1], tostring(worth) } end
        if one.plays ~= "" then tells[#tells + 1] = { W.PLAYS, Roles.Words(one.plays, W.ROLES, W.OR) } end
    end
    if one.heals then tells[#tells + 1] = { W.ROLE, W.HEALER } end
    if one.with then
        if one.with.won + one.with.lost > 0 then tells[#tells + 1] = { W.WITH_YOU, Band.Record(one.with, one.pve) } end
        tells[#tells + 1] = { (one.pve and W.RUNS_HEADS or W.TIMES_HEADS).last, Totals.When(one.with.last) }
    end
    if one.stands and one.extra then tells[#tells + 1] = Figure.Why(its) end
    return tells
end

-- The battlegrounds they are inside, in the queue for or up for: { name, note } each, for how long, and of the player's own
-- how long he waits as a rule by his own log, once that tells; those one is only up for in one line.
function Band.Lines(state, fields, own)
    if state == "look" then
        local names = fields[2] and Queue.Brief(fields) or Queue.Names(fields)
        return { { names, Totals.Span(Game.Time() - fields[1].at, true) } }
    end
    local told = {}
    for i, its in ipairs(fields) do
        local note = its.at and Totals.Span(Game.Time() - its.at, true) or nil
        local usual = own and state == "queue" and Totals.Queued(its.key).wait
        local minutes = usual and math.floor(usual / 60 + 0.5) or 0
        if minutes > 0 then note = W.USUALLY:format(note, minutes) end
        told[i] = { Game.FieldName(its.key) or "", note }
    end
    return told
end

-- Under the lines of who is up for a dungeon or raid: what one alone goes as, or whom a group still needs.
function Band.Needs(told, roles, many)
    roles = many > 1 and Roles.Needed(roles) or many == 1 and roles or ""
    if roles == "" then return end
    told[#told + 1] = { many > 1 and W.NEEDS:format(Roles.Words(roles, W.ROLES))
        or W.PLAYS_AS:format(Roles.Words(roles, W.ROLES, W.OR)) }
end

------------------------------------------------------------------ what is drawn

-- One's emblem and number, some words and the sign of one who heals, side by side in one line, their middle there: the words
-- are his name, or, of one by himself, whose name has a line of its own, his rank's title behind its number. first: the line
-- begins there. For dungeons and raids the emblem is the sign of the one role he has, and there is no number; what stands in
-- the rank's line is who he is.
local function PutLine(label, one, words, x, y, wide, first)
    local rank, text = one.its.rank or 0, words and label.name or label.number
    local emblem = rank > 0 and Art.Emblem(rank) or nil
    local number = rank > 0 and (words and tostring(rank)
        or W.RANK_TITLE:format(rank, Game.RankName(rank, Share.Alliance(one.its)) or "")) or nil
    if one.pve then emblem, number = Roles.ART[one.plays], not words and one.worth or nil end
    label.emblem:SetShown(emblem ~= nil)
    label.number:SetShown(number ~= nil)
    label.sign:SetShown(one.heals)
    local head = emblem and 2 * HALF + BESIDE or 0
    local before = head + (number and Look.Say(label.number, number, "LEFT", 0, 0) + (words and 2 * BESIDE or 0) or 0)
    local after = one.heals and 2 * SIGN + (before > 0 and BESIDE + 1 or 0) or 0
    local long = words and Look.Say(text, words, "LEFT", 0, 0, wide - before - after, 10) or 0
    local from = first and x or x - (before + long + after) / 2
    if emblem then
        Look.Cut(label.emblem, emblem)
        Look.Around(label.emblem, from + HALF, y, HALF)
    end
    if number then Look.Say(label.number, number, "LEFT", from + head, y) end
    if words then Look.Say(label.name, words, "LEFT", from + before, y, wide - before - after, 10) end
    if one.heals then Look.Around(label.sign, from + before + long + after - SIGN, y, SIGN) end
end

local function Label(i, one)
    local label = labels[i] or { over = Look.Over(view, function() return Band.Tell(labels[i].one) end),
        name = Look.Write(view, Look.PLAIN, Look.CREAM), emblem = Look.Picture(view, nil, "ARTWORK"),
        number = Look.Write(view, Look.PLAIN, Look.CREAM), sign = Look.Piece(view, Art.HEALER, "ARTWORK", 0),
        record = Look.Record(view, Look.PLAIN) }
    labels[i], label.one = label, one
    Look.Tone(label.name, Share.Tone(one.its))
    return label
end
-- Whether one by himself has a line under his name: his rank, or who he is.
local function Under(one)
    if one.pve then return one.worth ~= nil end
    return (one.its.rank or 0) > 0
end
-- One by himself in the minimal view: his name, his rank under it.
local function PutAlone(one)
    local label = Label(1, one)
    label.name.size = Look.LARGE
    label.record.Hide()                 -- it stands with the words over the list (DrawWord)
    local long = Look.Say(label.name, one.me and shown.firsts[1] or one.name, "LEFT", Look.SIDE, BARE, Look.END - Look.SIDE,
        10)
    PutLine(label, one, nil, Look.SIDE, BARE + ALONE[1], nil, true)
    label.over.Put(Look.SIDE - 4, BARE - 12, math.max(long, 180) + 8, Under(one) and 50 or 24)
end
local function PutLabel(i, one, x, high)
    local label = Label(i, one)
    one.stands = true
    if #shown.cast == 1 then
        label.name.size = Look.LARGE
        Look.Say(label.name, one.me and shown.firsts[i] or one.name, "CENTER", x, at.y + FIRST, Look.END - Look.SIDE, 10)
        PutLine(label, one, nil, x, at.y + SECOND)
        label.record.Put(0, 0, "MIDDLE", x, at.y)
        return label.over.Put(x - 110, at.y + FIRST - 11, 220, SECOND - FIRST + 22)
    end
    local wide, with = Party.Room(shown.stand), one.with
    local played = with ~= nil and with.won + (one.pve and 0 or with.lost) > 0
    local _, up = Party.Place(i, shown.stand)
    local first = up > 0 and at.y - up - high - OVER - (played and LINE or 0) or at.y + NAME
    label.name.size = Look.PLAIN
    PutLine(label, one, shown.firsts[i], x, first, wide)
    Band.PutRecord(label.record, with, one.pve, "MIDDLE", x, up > 0 and first + LINE or at.y + WITH)
    local top = up > 0 and first - 11 or at.y - REACH * high
    label.over.Put(x - wide / 2, top, wide, (up > 0 and at.y - up - (1 - HEAD) * high or at.y + (played and WITH
        or NAME) + 11)
        - top)
end

-- In the place of one who can not be shown: the emblem of his class, in its light; smaller where they stand in two rows.
local function PutCrest(i, one, x, high)
    local crest = crests[i] or { light = Look.Glow(view, "BACKGROUND", -i, Look.WHITE, 0.32),
        ring = Look.Picture(view, nil, "BACKGROUND", 1) }
    crests[i] = crest
    local half = high * (#shown.cast == 1 and 0.39 or shown.stand > 3 and 0.2 or 0.27)
    local y = at.y - high * 0.48 - select(2, Party.Place(i, shown.stand))
    crest.ring:SetShown(one.its.class ~= nil)
    if one.its.class then Look.Cut(crest.ring, Art.Class(one.its.class)) end
    Look.Around(crest.ring, x, y, half)
    Look.Tint(crest.light, Share.Tone(one.its), 0.32)
    Look.Around(crest.light, x, y, half * 1.7)
    crest.light:Show()
end

local function DrawPeople()
    local cast, high = shown.cast, at.high or Party.High(shown.stand)
    for i = 1, shown.stand do
        local x = X + Party.Place(i, shown.stand)
        if at.named then PutLabel(i, cast[i], x, high) end
        local crest = crests[i]
        if cast[i].bare then PutCrest(i, cast[i], x, high) elseif crest then
            crest.ring:Hide()
            crest.light:Hide()
        end
    end
    for i = shown.stand + 1, Party.MOST do
        if crests[i] then
            crests[i].ring:Hide()
            crests[i].light:Hide()
        end
    end
    for i = at.named and shown.stand + 1 or 1, #labels do
        for _, piece in ipairs({ "name", "emblem", "number", "sign", "over", "record" }) do labels[i][piece]:Hide() end
    end
    -- Those of whom nothing but their number is known.
    local others = at.named and shown.many - #cast or 0
    more:SetShown(others > 0)
    if others > 0 then
        local sole = #cast == 1
        local y = sole and (Under(cast[1]) and THIRD or SECOND) or WITH + 2
        Look.Say(more, W.MORE_OF:format(others), sole and "CENTER" or "RIGHT", sole and X or Look.END, at.y + y)
    end
end

-- The word, the record at the end of its line, and the lines under it. Where the last of them stands.
local function DrawWord()
    local words, sum = shown.word, shown.sum
    word:SetShown(words ~= nil)
    local long = Band.PutRecord(record, words and sum or nil, shown.pve, "RIGHT", Look.END, (at.word or 0) + 3)
    record.over:SetShown(long > 0)
    if long > 0 then record.over.Put(Look.END - long - 4, at.word - 16, long + 8, 36) end
    if words then
        Look.Say(word, words, "LEFT", Look.SIDE, at.word, Look.END - Look.SIDE - (long > 0 and long + 14 or 0), 24)
    end
    local told = shown.lines or ns.EMPTY
    for i, its in ipairs(told) do
        lines[i] = lines[i] or { name = Look.Write(view, Look.LARGE, Look.CREAM),
            note = Look.Write(view, Look.SMALL, Look.COLD) }
        local y, room = at.field + (i - 1) * LINES, Look.END - Look.SIDE
        lines[i].note:SetShown(its[2] ~= nil)
        -- Where both are long it is the name that is written smaller first, as that of several battlegrounds.
        local after = its[2] and math.min(160, (Look.Say(lines[i].note, its[2], "LEFT", Look.SIDE, y + 1))) + 12 or 0
        local wide = Look.Say(lines[i].name, its[1], "LEFT", Look.SIDE, y, room - after, 12)
        if its[2] then Look.Say(lines[i].note, its[2], "LEFT", Look.SIDE + wide + 12, y + 1, room - wide - 12, 9) end
    end
    for i = #told + 1, #lines do
        lines[i].name:Hide()
        lines[i].note:Hide()
    end
    return told[1] and at.field + (#told - 1) * LINES or at.word or 0
end

-- So many a game, over a few games: whole from ten on; nil for next to none.
local function PerGame(sum, games)
    local one = (sum or 0) / games
    if one < 0.05 then return nil end
    return one >= 10 and ns.Thousands(math.floor(one + 0.5)) or ("%.1f"):format(one)
end

-- What they cleared together, in all, of how many runs, and by dungeon and raid, those cleared most.
local function Cleared(sum, by, large)
    for _, its in ipairs(Dungeons.LIST) do
        local one = sum.fields[its.key]
        if one and one.won > 0 then
            by[#by + 1] = { figure = one.won, word = Dungeons.Name(its.key, true), at = #by, Tell = function()
                return { Dungeons.Name(its.key), { W.RUNS, ns.Thousands(one.games) },
                    { W.RUNS_HEADS.last, Totals.When(one.last) } }
            end }
        end
    end
    table.sort(by, function(a, b)
        if a.figure ~= b.figure then return a.figure > b.figure end
        return a.at < b.at
    end)
    for i = #by, 5, -1 do by[i] = nil end
    local alone = #shown.cast == 1 and shown.cast[1].me
    large[1] = { figure = sum.won, word = W.CLEARED, Tell = function()
        return { alone and W.ALONE_RUNS_TIP or W.TOGETHER_TIP, { W.RUNS_HEADS.last, Totals.When(sum.last) }, long = true }
    end }
    if sum.games > sum.won then
        large[2] = { figure = sum.games, word = W.RUNS, Tell = function() return { W.RUNS } end }
    end
end

-- The record together where no word stands: in all, how many of the last were won in a row, and by battleground, where
-- there were several. And of one what he does in a game.
local function DrawTimes()
    local sum, by, large, own = not shown.word and shown.sum or nil, {}, {}, {}
    if shown.pve and sum and sum.games > 0 then Cleared(sum, by, large) end
    for _, key in ipairs(shown.pve and ns.EMPTY or Game.FIELDS) do
        local its = sum and sum.fields and sum.fields[key]
        if its and its.won + its.lost > 0 then
            by[#by + 1] = { record = its, word = Totals.Short(Game.FieldName(key) or "", key), Tell = function()
                return { Game.FieldName(key) or "", { W.TIMES_HEADS.last, Totals.When(its.last) } }
            end }
        end
    end
    if sum and sum.won + sum.lost > 0 and not shown.pve then
        local alone = #shown.cast == 1 and shown.cast[1].me
        local words = by[2] and (alone and W.ALONE or W.WITH_YOU)
            or by[1] and (alone and W.ALONE_IN or W.WITH_YOU_IN):format(by[1].word) or W.WITH_YOU
        large[1] = { record = sum, word = words, Tell = function()
            local last = { W.TIMES_HEADS.last, Totals.When(sum.last) }
            return { alone and W.ALONE_TIP or W.WITH_YOU_TIP, last, long = true }
        end }
        if (sum.run or 0) > 1 then
            large[2] = { figure = sum.run, word = W.WIN_STREAK, Tell = function() return { W.WIN_STREAK } end }
        end
    end
    local its = shown.does
    if its and (its.of or 0) > 0 and not shown.pve then
        for _, key in ipairs({ "blows", "damage", "healing" }) do
            local figure = PerGame(its[key], its.of)
            if figure then
                own[#own + 1] = { figure = figure, word = W.A_GAMES[key], Tell = function()
                    return { W.A_GAMES[key], { W.GAMES, ns.Thousands(its.of) } }
                end }
            end
        end
    end
    local first, second, third = at.all or 0, at.each or 0, by[2] and at.game or at.each or 0
    if at.bare then
        second = first + (large[1] and PARTS[1] or 0)
        third = second + (by[2] and PARTS[2] or 0)
    end
    all.Put(large, Look.SIDE, first, { each = 2, wide = 218, high = 0, size = Look.BIG })
    each.Put(by[2] and by or ns.EMPTY, Look.SIDE, second, { each = 4, wide = 109, high = 0 })
    game.Put(own, Look.SIDE, third, { each = 3, wide = 146, high = 0 })
    if at.bare then return third + (own[1] and PARTS[2] or 0) - UNDER end
    return by[2] and NAMES or SOON
end

------------------------------------------------------------------ the list of more than five

local function Line(i)
    list[i] = list[i] or { over = Look.Over(view, function() return Band.Tell(list[i].one) end),
        emblem = Look.Picture(view, nil, "ARTWORK"), number = Look.Write(view, Look.SMALL, Look.COLD),
        name = Look.Write(view, Look.PLAIN, Look.CREAM), record = Look.Record(view, Look.SMALL) }
    return list[i]
end

-- Each by the emblem and the number of his rank, his whole name and the record with him, in two columns where there are
-- many; how many more there are.
local function DrawList(y)
    local cast, apart, half = shown.cast, APART, WIDE
    local top = y + UNDER
    local function Each() return math.max(1, math.floor((LAST - top) / apart) + 1) end
    if shown.many > 2 * Each() then apart, half = TIGHT, SMALL end
    local rows = Each()
    local many, rest = math.min(#cast, 2 * rows), shown.many - #cast
    if shown.many > 2 * rows then many, rest = 2 * rows - 1, shown.many - 2 * rows + 1 end
    local room = many + (rest > 0 and 1 or 0) > rows and ROOM or ALL
    for i = 1, many + (rest > 0 and 1 or 0) do
        local its, one = Line(i), i <= many and cast[i] or nil
        local rank = one and not one.pve and one.its.rank or 0
        local x, middle = Look.SIDE + math.floor((i - 1) / rows) * ACROSS, top + (i - 1) % rows * apart
        local emblem = one and (not one.pve and Art.Emblem(one.its.rank) or Roles.ART[one.plays]
            or one.its.class and Art.Class(one.its.class)) or nil
        its.one = one
        its.emblem:SetShown(emblem ~= nil)
        if emblem then
            Look.Cut(its.emblem, emblem)
            Look.Around(its.emblem, x + WIDE, middle, half)
        end
        local long = Band.PutRecord(its.record, one and one.with, shown.pve, "RIGHT", x + room, middle)
        its.number:SetShown(rank > 0)
        if rank > 0 then Look.Say(its.number, tostring(rank), "LEFT", x + RANK, middle) end
        its.name.size = Look.PLAIN
        local named = shown.pve and RANK or NAMED
        Look.Say(its.name, one and one.name or W.MORE_OF:format(rest), "LEFT", x + named, middle, room - named - long - 8,
            10)
        Look.Tone(its.name, one and Share.Tone(one.its) or Look.COLD)
        its.over.Put(x, middle - apart / 2, room, apart)
    end
    return many + (rest > 0 and 1 or 0)
end

-- Those of a group from before by their first names, from there down.
local function DrawNames(from)
    for i, one in ipairs(shown.cast) do
        local its = Line(i)
        local x, middle = Look.SIDE + (i - 1) % EACH * 109, from + math.floor((i - 1) / EACH) * STEP
        its.one = one
        its.emblem:Hide()
        its.number:Hide()
        its.record.Hide()
        its.name.size = Look.SMALL
        Look.Say(its.name, shown.firsts[i], "LEFT", x, middle, 104, 9)
        Look.Tone(its.name, Share.Tone(one.its))
        its.over.Put(x, middle - STEP / 2, 104, STEP)
    end
    return #shown.cast
end

------------------------------------------------------------------ for the page

-- its: { names: whom it is about, the first of them in the middle; many: how many they are, where not all of them are known;
-- word, lines (Band.Lines): how they stand to a battleground now; sum: their record with the player (Mates.lua), at the end
-- of the word's line, or by itself; does: what one did in his games with him (Met.lua); place: the battleground behind
-- them, where not the one they were in most; talk: his row has no button to write to him; pve: it is about dungeons and
-- raids }; nil: nothing is written.
function Band.Put(its)
    shown = its
    view:SetShown(its ~= nil)
    if not its then return end
    its.cast, its.many = Band.Cast(its.names, nil, its.pve), math.max(its.many or 0, #its.names)
    its.stand = math.min(#its.cast, Party.MOST)
    local names = {}
    for i, one in ipairs(its.cast) do names[i] = one.name end
    its.firsts = ns.Crews.Firsts(names)
    local one = its.cast[1]
    if its.many > Party.MOST then
        at = MANY
    elseif #its.cast > 1 then
        at = SOME
    elseif its.word then
        at = one.me and its.many == 1 and OWN or ONE
    else
        at = its.sum and ONE or SOLE
    end
    local sole = false
    if ns.Minimal() then
        sole = at.named and #its.cast == 1 and its.many == 1
        local top = BARE + (sole and (Under(one) and ALONE[1] or 0) + ALONE[2] or 0)
        at, its.stand = { bare = true, word = top, field = top + UNDER_WORD, all = top }, 0
    end
    if not its.place and its.sum then
        local most = 0
        for _, one_ in ipairs(its.pve and Dungeons.LIST or Game.FIELDS) do
            local key = its.pve and one_.key or one_
            local sum = its.sum.fields and its.sum.fields[key]
            if sum and sum.games > most then most, its.place = sum.games, key end
        end
    end
    DrawPeople()
    if sole then PutAlone(one) end
    local last, many = DrawWord(), 0
    local from = DrawTimes()
    if at == MANY then
        many = its.word and DrawList(last) or DrawNames(from)
    elseif at.bare then
        last = its.word and last or from
        -- With no line between them the first name would stand in the large words over it.
        if its.word and not (its.lines and its.lines[1]) then last = last + CLOSE end
        if its.many > 1 then many = DrawList(last) end
    end
    -- Over one who stands there alone, what gets him hold of that one beside the button of his row.
    if its.talk and #its.cast == 1 and its.many == 1 and not one.me then
        contact.Put(one.name, Queue.Reach(), Look.SIDE, at.bare and last + UNDER + PARTS[3] or Look.FIRST, false, true)
    else
        contact.Hide()
    end
    for i = many + 1, #list do
        for _, piece in ipairs({ "over", "emblem", "number", "name", "record" }) do list[i][piece]:Hide() end
    end
end

-- The stage for it (Stage.lua).
function Band.Stage()
    local cast, stage = shown.cast, { place = shown.place, x = at.x or X, y = at.y or 0, high = at.high or Party.High(1) }
    if at.bare then return stage end
    if #cast > 1 then
        local people = {}
        for i = 1, shown.stand do people[i] = cast[i] end
        stage.high, stage.none = Party.High(shown.stand), true
        stage.party = { people = people, x = X, y = at.y, high = stage.high }
        return stage
    end
    local one = cast[1]
    if one.me then
        stage.pose = shown.word and "ready" or nil
    else
        stage.none = one.bare
        stage.who = { name = one.name, race = one.race, sex = one.sex, extra = one.extra }
        stage.wear = not one.extra and ns.Worn(one.its.items) or nil
    end
    return stage
end

function Band.Make(caption)
    view = Look.Room(caption, 0)
    word, record = Look.Write(view, Look.GREAT, Look.GOLD), Look.Record(view, Look.BIG)
    record.over = Look.Over(view, function()
        local sum, heads = shown and shown.sum, shown and shown.pve and W.RUNS_HEADS or W.TIMES_HEADS
        return sum and { W.WITH_YOU, { heads.record, Band.Record(sum, shown.pve) }, { heads.last, Totals.When(sum.last) } }
    end)
    more, contact = Look.Write(view, Look.SMALL, Look.COLD), ns.Contact(view)
    all, each, game = ns.Facts(view), ns.Facts(view), ns.Facts(view)
end

-- Its pieces, for the tests.
function Band.Parts()
    return { view = view, word = word, record = record, more = more, labels = labels, crests = crests, lines = lines,
        list = list, all = all, each = each, game = game, contact = contact, shown = shown }
end
