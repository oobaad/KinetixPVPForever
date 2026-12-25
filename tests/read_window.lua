-- KinetixPVPForever's window read back from its pieces, in words: what the tests compare. Every function takes the made-up
-- game first, but for those of a piece alone (Block, Record, Facts, Price, Gains, Choice, Button, Plain). What is wrong
-- with the pieces themselves is told in the same words: "half a picture", "in the wrong color".
-- usage (from the project's folder): local Read = dofile("tests/read_window.lua"); Read.List(w)
--
-- by page: Summary: Person, Filled, Fields, Others, of all games together: All, in the minimal view: Latest; History: Kinds,
-- Heads, Sum, List, Whole, Wanted, Piece, Match; a page over the Summary: Field, of the battlegrounds: Rewards, World:
-- Places, Quests: Weeks, all three: Crews; Challenges: Challenges, Challenge; Ranks: Ranks, Signs, RankStage; Rise; Career:
-- Career, Climb; Guild: People, PeopleStage; Groups: Groups, Fellows, GroupsStage; Gear: Gear, Feet, Doll, Slot, Goal;
-- Macros: Macros, Over, Picked; Settings: Settings, Told, Profiles; the menu: Tabs, Menu; the question:
-- Asked; the card after a game: Card; the alert: Alert.

local ATLAS, Places = dofile("tests/atlas.lua"), dofile("tests/places.lua")
-- To the nearest whole number; a half, which may come out a hair less, up.
local function Round(x) return math.floor(x + 0.500001) end
local function Color(r) return table.concat(r.color, " ") end
-- The same as the six digits one writes a color with.
local function Tone(r) return ("%02x%02x%02x"):format(Round(r.color[1] * 255), Round(r.color[2] * 255), Round(r.color[3] * 255)) end
local function Last(file) return tostring(file):match("[^\\]+$") end
-- The window's colors by their names (Look.lua).
local GOLD, BRIGHT, CREAM, PALE, COLD, GRAY = "ffd27d", "ffdf9a", "f6ecd9", "cfc6d8", "b0a8bd", "8f879b"
local GREEN, RED, WHITE, RARE, EPIC = "73e073", "ff7361", "ffffff", "4a9dff", "c07bff"
local LEGENDARY, BRONZE = "ff8000", "8a6a43"

-- Which piece of the game's newer art a picture shows: its name, without what all of them begin with; nil for none.
local function Art(picture)
    for name, art in pairs(ATLAS) do
        for _, its in pairs(art) do
            local c = picture.coords
            if picture.file == its[1] and c and math.abs(c[1] - its[2] / its[6]) < 0.0001 and math.abs(c[2] - its[4] / its[6]) < 0.0001
                and math.abs(c[3] - its[3] / its[7]) < 0.0001 and math.abs(c[4] - its[5] / its[7]) < 0.0001 then
                return (name:gsub("^UI%-Character%-Info%-Honor%-", ""))
            end
        end
    end
    return nil
end

-- What a line says without the game's signs for colors in it, a coin of the game's as the letter that stands for it.
local COINS = { UI_GoldIcon = "g", UI_SilverIcon = "s", UI_CopperIcon = "c" }
local function Plain(text)
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    return (text:gsub("|TInterface\\MoneyFrame\\([^:|]+):0:0:2:0|t", function(name) return COINS[name:gsub("%-", "_")] end))
end

-- Won and lost as they stand beside a name: " 4–8"; "" for neither. The wins are green and the losses red.
local function Record(its)
    local words = ""
    for i = 1, 3 do
        if its[i].shown then words = words .. (i == 1 and " " or "") .. its[i].text end
    end
    if its[1].shown and (Tone(its[1]) ~= GREEN or Tone(its[3]) ~= RED) then words = words .. " in other colors" end
    return words
end

-- What an icon beside a figure says it is.
local function Meaning(w, picture)
    if not picture.shown then return "nothing" end
    if Art(picture) == "Icon-Horde" or Art(picture) == "Icon-Alliance" then return "honor" end
    if picture.file == w.ns.Art.POINTS then return "points" end
    for _, its in ipairs({ { 134420, "Warsong" }, { 133282, "Arathi" }, { 133308, "Alterac" }, { 237427, "Darkspear" } }) do
        if picture.file == its[1] then return "marks of " .. its[2] end
    end
    return tostring(picture.file)
end

------------------------------------------------------------------ the rank at his feet

-- A rank's block (RankCaption.lua): "Legionnaire Odoba | 125 / 1,950 | 1,825 to Centurion, 19 wins | 3,233 honor at cap |
-- 3,028 kills | Icon-8": the figures on its bar, what is left under it, each fact with its note, the games won and lost with
-- him ("7–2 with you"); the last is the emblem in the medal, "no emblem" for none. What stands at the end of a line comes
-- after what is left: "1 Legendary!", "!" for orange.
local function Block(block)
    local words = { (block.title.shown and block.title.text .. " " or "") .. block.name.text }
    if block.bar.shown and block.bar.text.shown then words[#words + 1] = block.bar.text.text end
    if block.rest.shown then words[#words + 1] = block.rest.text end
    if block.right and block.right.shown then       -- a build before 2.2.0 has none
        words[#words + 1] = block.right.text .. (Tone(block.right) == LEGENDARY and "!" or "")
    end
    if block.right and block.right.shown ~= block.right.over.shown then words[#words + 1] = "half an end" end
    for _, fact in ipairs(block.facts) do
        if fact.words.shown then
            words[#words + 1] = fact.words.text .. (fact.note.shown and " " .. fact.note.text or "")
        end
        if fact.words.shown ~= fact.over.shown or fact.note.shown and not fact.words.shown then
            words[#words + 1] = "half a fact"
        end
    end
    local with = Record(block.record)
    if with ~= "" or block.with.shown then words[#words + 1] = with:sub(2) .. " " .. (block.with.shown and block.with.text or "?") end
    if block.record.over.shown ~= (with ~= "") then words[#words + 1] = "half a record" end
    local medal = block.medal
    local sign = Art(medal.sign)
    words[#words + 1] = medal.sign.shown and sign or "no emblem"
    if medal.number.shown and sign ~= "Icon-" .. medal.number.text then
        words[#words + 1] = "with the number " .. medal.number.text
    end
    if medal.number.shown ~= medal.disc.shown or medal.number.shown ~= medal.rim.shown then words[#words + 1] = "half a number" end
    if block.bar.shown ~= block.rest.shown or block.points.shown ~= block.rest.shown then words[#words + 1] = "half a rank" end
    return table.concat(words, " | ")
end
-- The player's, on the Summary.
local function Person(w)
    local parts = w.ns.RankCaption.Parts()
    if not parts.room.shown then return "nobody" end
    return Block(parts.block)
end

-- A rank's bar, from where to where it is filled, and its brighter part, in the rank's points: the one under him, or the
-- card's (card).
local function Filled(w, need, card)
    local bar = card and w.ns.ResultCard.Frame().bar or w.ns.RankCaption.Parts().block.bar
    local left, long = card and 19 or 153, card and 402 or 314
    local function Span(fill)
        if not fill.shown then return "none" end
        local from = (fill.points[1][4] - left) / long * need
        return ("%d-%d"):format(Round(from), Round(from + fill.width / long * need))
    end
    return Span(bar.fill) .. ", " .. Span(bar.part)
end

------------------------------------------------------------------ the menu

-- The menu's word that is lit: "History"; "none", or all of them, where it is not one.
local function Tabs(w)
    local lit = {}
    for _, word in ipairs(w.ns.Tabs.Parts().words) do
        local on = word.lit == true
        if on then lit[#lit + 1] = word.text.text end
        if on ~= word.line[1].shown or on ~= word.line[2].shown then lit[#lit + 1] = word.text.text .. " half lit" end
    end
    return lit[1] and table.concat(lit, ", ") or "none"
end
-- The plate at its end where a later version is out: "1.3.0 is out"; "none" where there is none.
local function Newer(w)
    local chip = w.ns.Tabs.Parts().newer
    return chip:IsVisible() and chip.text.text or "none"
end
-- All of it, with how many groups there are: "Summary, History, Ranks, Career, Guild, Groups 3, Gear, Macros, Settings".
local function Menu(w)
    local words = {}
    for i, word in ipairs(w.ns.Tabs.Parts().words) do
        words[i] = word.text.text .. (word.many and word.many.shown and " " .. word.many.many.text or "")
    end
    return table.concat(words, ", ")
end

------------------------------------------------------------------ what is on several pages

-- One of some words side by side of which one is in use, in brackets; it alone is bright, over a line of light.
local function Choice(choice)
    local lit, words = choice.lit == true, choice.text.text
    if lit then words = "[" .. words .. "]" end
    if choice.line[1].shown ~= lit or choice.line[2].shown ~= lit then words = words .. " half a line" end
    if lit ~= (Tone(choice.text) == BRIGHT) and Tone(choice.text) ~= WHITE then words = words .. " in the wrong color" end
    return words
end
local function Choices(switch, between)
    local words = {}
    for _, choice in ipairs(switch.choices) do if choice:IsVisible() then words[#words + 1] = Choice(choice) end end
    return table.concat(words, between or " ")
end
-- A plate: its words, in brackets where it is lit, in parentheses where it is dim.
local function Button(chip)
    local its = chip.lit and "[" .. chip.text.text .. "]" or chip.text.text
    if ((chip.alpha or 1) < 1) ~= (chip.mouse == false) then its = its .. " half dim" end
    if not chip.tone and (chip.lit == true) ~= (Tone(chip.text) == BRIGHT) and Tone(chip.text) ~= WHITE then
        its = its .. " in the wrong color"
    end
    return (chip.alpha or 1) < 1 and "(" .. its .. ")" or its
end
-- Figures over a word for each (Stage.lua): "Honor a win 583 | Best kills 41*", the word first; "*" behind what is in gold;
-- a record in the figure's place, "Queued alone 4–2".
local function Facts(facts, between)
    local words = {}
    for _, cell in ipairs(facts.cells) do
        if cell:IsVisible() then
            local its = cell.word.text .. (cell.figure.shown and " " .. cell.figure.text or "") .. Record(cell.record)
            local best = Tone(cell.word) == GOLD
            if best then its = its .. "*" end
            if cell.figure.shown and best ~= (Tone(cell.figure) == GOLD) and Tone(cell.figure) ~= WHITE then
                its = its .. " half in gold"
            end
            if not cell.figure.shown and not cell.record[1].shown then its = its .. " of nothing" end
            words[#words + 1] = its
        end
    end
    return table.concat(words, between or " | ")
end

------------------------------------------------------------------ the Summary

-- The Summary's rows, a line each: of the battlegrounds he can play (Fields) "Warsong 4–8 | honor 1,930 | points 495 |
-- marks of Warsong 3 | Friendly 48%"; where no game was won or lost, "Alterac, Not played"; with a Call to Arms, "Arathi 1–2,
-- Call to Arms". Of all else (Others) "World PVP, 14 kills | honor 118" and "Quests, 7 of 10 | honor 700 | points 1,000". How
-- many are up for it comes right behind the name: "Warsong (2 up) 4–8". A figure without its head over it, or without what it
-- tells under the pointer, is told of.
local function Row(w, row, heads)
    local words = { row.name.text }
    local function Wrong(its) words[#words + 1] = its end
    if row.many and row.many.shown then words[1] = words[1] .. " (" .. row.many.many.text .. " up)" end
    words[1] = words[1] .. Record(row.record)
    if row.none.shown then words[1] = words[1] .. ", " .. row.none.text end
    -- The kills out in the world stand as large as a record, their word beside them.
    if row.kills and row.kills.shown then words[1] = words[1] .. ", " .. row.kills.text .. " " .. row.kill.text end
    if row.kills and row.kills.shown ~= row.kill.shown then Wrong("half its kills") end
    local got, all = 0, 0
    for _, week in ipairs(row.weeks) do
        all = all + (week.shown and 1 or 0)
        got = got + (week.shown and week.color[4] == 1 and 1 or 0)
    end
    if all > 0 then words[1] = words[1] .. (", %d of %d"):format(got, all) end
    if row.called.shown then words[1] = words[1] .. ", " .. row.called.text end
    if row.called.shown ~= row.dark.shown then Wrong("half a call") end
    local at = Places(w)
    for _, key in ipairs({ "honor", "points", "marks" }) do
        local figure, over = row.figures[key], row.overs[key]
        if figure.shown then
            local its, hint = at.Rect(figure), at.Rect(over)
            local from = its[1]
            if key == "marks" then
                Wrong(Meaning(w, row.mark) .. " " .. figure.text)
                if row.mark.shown then from = math.min(from, at.Rect(row.mark)[1]) end
            else
                Wrong(key .. " " .. figure.text)
                if not heads[key].shown or math.abs(at.Rect(heads[key])[3] - its[3]) > 0.05 then Wrong("without its head") end
            end
            if hint[1] > from or hint[3] < its[3] then Wrong("not all of it under the pointer") end
        elseif key == "marks" and row.mark.shown then
            Wrong("an icon of nothing")
        end
        if over.shown ~= figure.shown then Wrong("half a hint") end
    end
    if row.back.shown then
        Wrong(("%s %d%%"):format(row.word.text, row.fill.shown and Round(row.fill.width / row.back.width * 100) or 0))
        if Tone(row.word) ~= Tone(row.fill) then Wrong("in two colors") end
    elseif row.word.shown ~= (all > 0) or all > 0 and row.word.text ~= w.ns.W.FIELD then
        Wrong("words with nothing under them")
    end
    if row.back.shown and not row.word.shown or row.back.shown ~= row.standing.shown then Wrong("half a reputation") end
    if not row.glow.shown then Wrong("without its light") end
    if row.painting.whole[1].shown == (row.its.key == "other") then Wrong("a wrong painting") end
    return table.concat(words, " | ")
end
local function Some(w, others)
    local lines, parts = {}, w.ns.SummaryPvp.Parts()
    for _, row in ipairs(parts.rows) do
        if row.shown and (row.its.behind ~= nil) == others then lines[#lines + 1] = Row(w, row, parts.heads) end
    end
    return table.concat(lines, "\n")
end
local function Fields(w) return Some(w, false) end
local function Others(w) return Some(w, true) end

-- What stands over the rows, of all games together: "62–36, 63% won | Last 20: LWLWLLLLWLWLWWLLLWLL | Honor, Rank Points",
-- the oldest of the last ones first; "nothing | Honor" where there were no games.
local function All(w)
    local parts = w.ns.SummaryPvp.Parts()
    local record, last, heads = Record(parts.record), "", {}
    local some = record ~= ""
    local words = some and record:sub(2) .. ", " .. parts.share.text .. " " .. parts.won.text or "nothing"
    if parts.share.shown ~= some or parts.won.shown ~= some or parts.record.over.shown ~= some then words = words .. " half shown" end
    for _, tick in ipairs(parts.ticks) do
        if tick.shown then
            local up, tone = tick.art.points[1][5] > -10, Tone(tick.art)
            last = last .. (up and tone == GREEN and "W" or not up and tone == RED and "L" or "?")
        end
    end
    if parts.lately.shown ~= (last ~= "") then words = words .. " half its last ones" end
    local list = { words, last ~= "" and parts.lately.text .. ": " .. last or nil }
    for _, key in ipairs({ "honor", "points" }) do
        local head = parts.heads[key]
        if head.shown then heads[#heads + 1] = head.text end
        if head.shown ~= head.over.shown then heads[#heads + 1] = "half a head" end
    end
    if heads[1] then list[#list + 1] = table.concat(heads, ", ") end
    return table.concat(list, " | ")
end

-- The last battlegrounds in the minimal view (LastGames.lua): "Honor Points Rep", then a line each: "Warsong 3–2: 583 100 35
-- green".
local function Latest(w)
    local latest, lines, heads = w.ns.SummaryPvp.Parts().latest, {}, {}
    if not latest.title.shown then return "none" end
    for _, key in ipairs({ "honor", "points", "rep" }) do
        if latest.heads[key].shown then heads[#heads + 1] = latest.heads[key].text end
    end
    lines[1] = latest.title.text .. ": " .. table.concat(heads, " ")
    for _, row in ipairs(latest.rows) do
        if row.shown then
            local words = row.name.text .. " " .. row.score.text .. ":"
            for _, key in ipairs({ "honor", "points", "rep" }) do
                words = words .. " " .. (row.figures[key].shown and row.figures[key].text or key == "honor" and row.cap.shown
                    and row.cap.text or "-")
            end
            lines[#lines + 1] = words .. (Tone(row.score) == GREEN and " green" or Tone(row.score) == RED and " red" or " cold")
        end
    end
    return table.concat(lines, "\n")
end

------------------------------------------------------------------ a list of games (HistoryList.lua)

local COLUMNS = { "kills", "deaths", "damage", "honor", "points", "rep" }
-- The heads of its columns, in brackets the one it goes by: "Kills [Honor] Points Rep".
local function Heads(w)
    local words, heads = {}, w.ns.HistoryPvp.Parts().heads
    for _, key in ipairs(COLUMNS) do
        local head = heads[key]
        if head.shown then words[#words + 1] = Tone(head) == GOLD and "[" .. head.text .. "]" or head.text end
        if head.shown ~= head.over.shown then words[#words + 1] = "without its hint" end
    end
    return table.concat(words, " ")
end
-- What of the log is in view, the word in use in brackets: "[All], Warsong, World PVP, Quests"; "" where there is one kind.
local function Kinds(w) return Choices(w.ns.HistoryPvp.Parts().switch, ", ") end
-- The sums under the heads: "8–12, Since Dec 14: 147 1,930 495 -", as many as there are columns.
local function Sum(w)
    local list, words = w.ns.HistoryPvp.Parts().list, ""
    for _, key in ipairs(COLUMNS) do
        local sum = list.sums[key]
        if list.heads[key].shown then words = words .. " " .. (sum.shown and sum.text or "-")
        elseif sum.shown then words = words .. " a sum without its head" end
    end
    return Record(list.record):sub(2) .. (list.since.shown and ", " .. list.since.text or "") .. ":" .. words
end

-- The pieces of a list in view, from the top down.
local function InView(parts)
    local list = {}
    for _, pieces in ipairs({ parts.days, parts.rows }) do
        for _, piece in ipairs(pieces) do if piece.shown and piece:IsVisible() then list[#list + 1] = piece end end
    end
    table.sort(list, function(a, b) return a.points[1][5] > b.points[1][5] end)
    return list
end
local function Pieces(w) return InView(w.ns.HistoryPvp.Parts()) end

-- One of them. A day: "== Friday, Dec 18 1–4: 47 635 200 -", the sums of its columns (Heads), "-" for none, "at cap" for the
-- honor where it could give none. A game: "Warsong 3–2, 4:10 PM: 32 583 100 - green": its score, or how it ended ("Warsong
-- Left early, ..."), when, its figures, and the color of the line at its left and of the score: green won, red lost, gold
-- on, cold any other; without the name in the list of one battleground. A duel: "Warrior Won, 4:10 PM, in Durotar: green".
-- A quest or a place: "For Great Honor x2, 4:10 PM: - 500 - -". " lit" for the one picked.
local function Words(w, piece)
    local heads, only = w.ns.HistoryPvp.Parts().heads, w.ns.HistoryPvp.Parts().only
    local function Figures(texts, cap)
        local words = ""
        for _, key in ipairs(COLUMNS) do
            local text = texts[key]
            if heads[key].shown then
                words = words .. " " .. (text.shown and text.text or key == "honor" and cap.shown and cap.text or "-")
            elseif text.shown then
                words = words .. " a figure without its head"
            end
        end
        return words .. (cap.shown and texts.honor.shown and " and honor at the cap" or "")
    end
    if piece.figures == nil then
        return "== " .. piece.name.text .. Record(piece.record) .. ":" .. Figures(piece.sums, piece.cap)
    end
    local row, words = piece.row, piece.name.shown and piece.name.text or ""
    local game, duel = row.kind == "bg", row.kind == "duel" and only == "duel" and row.entry ~= nil
    if piece.score.shown then words = words .. (words ~= "" and " " or "") .. piece.score.text end
    if piece.clock.shown then
        words = words .. ", " .. piece.clock.text
    elseif row.entry and not row.on then
        -- A name too long for the room its time leaves has that room too; the time is told under the pointer then.
        local left = piece.clock.points[1][4] - piece.clock:GetUnboundedStringWidth() - 12 - piece.name.points[1][4]
        local long = piece.name:GetUnboundedStringWidth() * 11 / piece.name.fontSize
        words = words .. ", " .. (long > left and piece.clock.text or "without its time")
    end
    if piece.place.shown then words = words .. ", in " .. piece.place.text end
    if piece.place.shown ~= duel then words = words .. " half a place" end
    words = words .. Record(piece.record) .. ":" .. Figures(piece.figures, piece.cap)
    if (game or duel) ~= piece.edge.shown or (game or duel) ~= piece.score.shown then words = words .. " half a game" end
    local painted, icon = piece.painting.whole[1].shown, piece.icon.shown
    -- In the list of everything each has a painting, or a sign where there is none for it; a quest and a duel have both. In
    -- one of a kind alone, and in the minimal view, there is neither.
    local bare = only ~= nil or w.ns.Minimal()
    local both = row.kind == "quest" or row.kind == "duel"
    local right = bare and not painted and not icon or not bare and (both and painted and icon or not both and painted ~= icon)
    if not right then words = words .. " with a wrong picture" end
    if game or duel then
        local edge = Tone(piece.edge)
        local names = { [GREEN] = " green", [RED] = " red", [BRIGHT] = " gold", [GRAY] = " cold" }
        words = words .. (names[edge] or " of another color")
        if Tone(piece.score) ~= (edge == GRAY and COLD or edge) then words = words .. " ended in another color" end
    end
    return words .. (piece.lit and " lit" or "")
end
local function List(w)
    local words = {}
    for i, piece in ipairs(Pieces(w)) do words[i] = Words(w, piece) end
    return table.concat(words, "\n")
end
-- The how many-th piece in view whose words begin so.
local function Piece(w, begins, n)
    for _, piece in ipairs(Pieces(w)) do
        if Words(w, piece):sub(1, #begins) == begins then
            n = (n or 1) - 1
            if n == 0 then return piece end
        end
    end
end
-- All of the history, or of what of it is in view, scrolled from its top to its end, and left as it was found.
local function Whole(w)
    local parts = w.ns.HistoryPvp.Parts()
    local pane, words, seen = parts.pane, {}, {}
    local was = pane.offset
    pane.Set(pane.height, 0)
    while true do
        for _, piece in ipairs(InView(parts)) do
            local at = -piece.points[1][5]
            if not seen[at] then
                seen[at] = true
                words[#words + 1] = { at, Words(w, piece) }
            end
        end
        local before = pane.offset
        pane.Move(60)
        if pane.offset == before then break end
    end
    pane.Set(pane.height, was)
    table.sort(words, function(a, b) return a[1] < b[1] end)
    for i, its in ipairs(words) do words[i] = its[2] end
    return table.concat(words, "\n")
end
-- What that should be by the log's figures (PageTotals.History), but for which row is lit; key: of one battleground, World PVP,
-- the duels or the quests alone. The columns are those the list has now (Heads has them told apart). A day with one row alone
-- is its name: the row right under it says the rest.
local ENDED = { won = "Won", lost = "Lost", draw = "Draw", left = "Left early" }
local COLORS = { won = " green", lost = " red" }
local SHORT = { ["Warsong Gulch"] = "Warsong", ["Arathi Basin"] = "Arathi", ["Alterac Valley"] = "Alterac",
    ["Darkspear Islands"] = "Darkspear" }
local function Wanted(w, key)
    local words, own = {}, key == "world" or key == "duel" or key == "quest"
    local heads, field = w.ns.HistoryPvp.Parts().heads, key ~= nil and not own
    local function Told(figure) return figure and w.ns.Thousands(figure) or "-" end
    local function Any(figure) return figure and figure > 0 and w.ns.Thousands(figure) or "-" end
    local function Won(its)
        return its.won + its.lost > 0 and " " .. w.ns.Thousands(its.won) .. "–" .. w.ns.Thousands(its.lost) or ""
    end
    local function Line(name, figures)
        local list = { name .. ":" }
        for _, column in ipairs(COLUMNS) do if heads[column].shown then list[#list + 1] = figures[column] end end
        return table.concat(list, " ")
    end
    for _, day in ipairs(w.ns.PageTotals.History(key)) do
        local damage, capped, one = 0, false, #day.rows == 1
        for _, row in ipairs(day.rows) do
            local its = row.entry or {}
            damage = damage + (its.damage or 0)
            row.capped = row.kind == "bg" and its.games ~= nil and its.result ~= "left" and its.full and row.honor == 0
            capped = capped or not one and row.capped and day.honor == 0
        end
        local none = { kills = "-", deaths = "-", damage = "-", honor = "-", points = "-", rep = "-" }
        local sums = { kills = Any(day.kills), deaths = Any(day.deaths), damage = Any(damage),
            honor = capped and "at cap" or Any(day.honor), points = Any(day.points), rep = Any(day.rep) }
        words[#words + 1] = Line("== " .. day.name .. (one and "" or Won(day)), one and none or sums)
        for _, row in ipairs(day.rows) do
            local its, game = row.entry or {}, row.kind == "bg"
            local duel = key == "duel" and row.entry ~= nil
            local name = field and "" or game and (SHORT[row.name] or row.name) or row.name
            if duel then name = its.who and its.who:match("^%S+") or its.class and w.ns.Share.Who({ class = its.class }) or "Unknown" end
            if (row.times or 0) > 1 then name = name .. " x" .. row.times end
            if game or duel then
                local score = its.score and its.result ~= "left" and not row.on
                    and w.ns.Thousands(its.score[1]) .. "–" .. w.ns.Thousands(its.score[2])
                name = name .. (name ~= "" and " " or "") .. (score or row.on and "In progress" or ENDED[its.result] or "Finished")
            end
            if row.entry and not row.on then
                name = name .. ", " .. (its.late and "before " or "") .. w.env.date("%I:%M %p", row.at):gsub("^0", "")
            end
            if duel then name = name .. ", in " .. (w.ns.char.names[its.key] or "") end
            if not duel and (not row.entry or row.kind == "duel") then name = name .. Won(row) end
            local played = game and its.games and its.result ~= "left"
            words[#words + 1] = Line(name, { kills = played and Told(row.kills) or Any(row.kills),
                deaths = game and Told(its.deaths) or Any(row.deaths), damage = Told(its.damage), points = Any(row.points),
                honor = row.capped and (capped and "-" or "at cap") or played and Told(row.honor) or Any(row.honor),
                rep = Any(row.rep) }) .. (not (game or duel) and "" or row.on and " gold" or COLORS[its.result] or " cold")
            row.capped = nil
        end
    end
    return table.concat(words, "\n")
end

-- The row picked, on the stage (HistoryDetail.lua): "Victory 3–2 | Warsong Gulch | Dec 20, 9:35 PM, 29 minutes", then what is
-- under that (Facts), and who queued with him, with the sign that a click opens that group: "with Grimtusk and Zulgar ›";
-- "nobody" for none.
local TITLES = { Victory = GREEN, Defeat = RED, Cleared = GREEN }
local function Match(w)
    local match = w.ns.HistoryPvp.Parts().match
    if not match.room:IsVisible() then return "nobody" end
    local words = { match.title.text .. (match.score.shown and " " .. match.score.text or "") }
    if Tone(match.title) ~= (TITLES[match.title.text] or CREAM) then words[1] = words[1] .. " in the wrong color" end
    if match.name.shown then words[#words + 1] = match.name.text end
    words[#words + 1] = match.when.text
    local with = match.with.shown and "\n" .. Plain(match.with.text) .. (match.sign.shown and " " .. match.sign.text or "") or ""
    if match.with.shown ~= match.over.shown or match.sign.shown and not match.with.shown then with = with .. " half a line of names" end
    return table.concat(words, " | ") .. "\n" .. Facts(match.facts) .. with
end

------------------------------------------------------------------ what a piece of gear takes and gives

-- What a piece takes, as it stands in a line (ItemValues.lua): "honor 9,000, marks of Alterac 15?, rank 13, gold 45", of an
-- item its picture's number; each part he has not enough of with a "?" behind it, but for the rank; "" for nothing.
local function Price(w, price)
    local list = {}
    for _, its in ipairs(price.parts) do
        local words, gray = its.figure.shown and its.figure.text or nil, nil
        -- Gold as the game writes it: the figure, and its coin behind it.
        local gold = words and words:match("^([%d,]+)|TInterface\\MoneyFrame\\UI%-GoldIcon:0:0:2:0|t$")
        if gold then words = "gold " .. gold end
        if its.icon.shown then
            local art, what = Art(its.icon), Meaning(w, its.icon)
            if art and art:find("^Icon%-%d+$") then what = art == "Icon-" .. tostring(words) and "rank" or "a wrong emblem" end
            words = (tonumber(what) and "item " or "") .. what .. (words and " " .. words or "")
            gray = its.icon.color[4] < 1
        end
        if its.figure.shown then
            local dim = Tone(its.figure) ~= CREAM
            if gray ~= nil and gray ~= dim then words = words .. " half gray" end
            gray = dim
        end
        if words then list[#list + 1] = words .. (gray and "?" or "") end
    end
    return table.concat(list, ", ")
end
-- What a piece gives: "+18 Strength, -1 Crit", more in green, less in red; plain: all in one color.
local function Gains(gains, plain)
    local list = {}
    for i, text in ipairs(gains.texts) do
        if text.shown then
            local tone = plain and PALE or text.text:sub(1, 1) == "-" and RED or GREEN
            list[#list + 1] = text.text .. (Tone(text) == tone and "" or " in " .. Tone(text))
            if i ~= #list then list[#list] = list[#list] .. " after a gap" end
        end
    end
    return table.concat(list, ", ")
end
-- An item's name as the window writes it is in the color of its quality.
local function InColor(w, text, id) return Tone(text) == Tone({ color = w.ns.ItemPicture.Tone(id) }) and "" or " in the wrong color" end

------------------------------------------------------------------ the ranks

-- What a rank unlocks, on the stage and on the rank-up screen (RanksPage.Shelf): "272509 honor 2,250 | 272508 Owned"; what is no
-- item by its words.
local function Shelf(w, pieces)
    local list = {}
    for _, piece in ipairs(pieces) do
        if piece.icon:IsVisible() then
            local its, price = piece.its, Price(w, piece.price)
            local words = its.id and tostring(its.id) or its.words
            if its.id then words = words .. InColor(w, piece.name, its.id) end
            if piece.his.shown then words = words .. " " .. piece.his.text end
            if price ~= "" then words = words .. " " .. price end
            if piece.name.text ~= (its.id and w.ns.Character.Short(its.id) or its.words) then words = words .. " by another name" end
            list[#list + 1] = words
        elseif piece.name.shown or piece.his.shown then
            list[#list + 1] = "left behind"
        end
    end
    return table.concat(list, " | ")
end
-- The ranks that stand as rows, a line each: "[12 General], 1,490 to go, 10 wins, 1,010 / 2,500: 272509 272508": in brackets
-- the one picked; what is still to go or when he reached it, when it opens, how far he is into it; what it unlocks, of
-- weapons how many there are. A small one has what is to go, the wins and the day it opens in columns: those read the same,
-- "8 Legionnaire, 2,315 to go, 24 wins, Opens Dec 29".
local function Ranks(w)
    local lines = {}
    for _, row in ipairs(w.ns.RanksPage.Parts().rows) do
        if row.shown then
            local words = row.number.text .. " " .. row.name.text
            if row.lit then words = "[" .. words .. "]" end
            if (row.lit == true) ~= (Tone(row.name) == GOLD) then words = words .. " in the wrong color" end
            if row.go.shown then words = words .. ", " .. row.go.text end
            if row.opens.shown then words = words .. ", " .. row.opens.text end
            local cells = row.figures
            if cells and cells.left.shown then
                words = words .. ", " .. cells.left.text .. " to go"
                if cells.wins.shown then words = words .. ", " .. cells.wins.text .. (cells.wins.text == "1" and " win" or " wins") end
                if cells.opens.shown then words = words .. ", Opens " .. cells.opens.text end
            elseif cells and (cells.wins.shown or cells.opens.shown) then
                words = words .. ", figures of nothing to go"
            end
            if row.bar and row.bar.shown then words = words .. ", " .. row.bar.text.text end
            local list = {}
            for i, face in ipairs(row.faces) do
                if face.shown then list[#list + 1] = tostring(face.its.id or face.its.words) end
                if row.words[i].shown and not face.shown then list[#list + 1] = "a word without its picture" end
            end
            if row.many.shown then list[#list + 1] = "(" .. row.many.text .. ")" end
            if Art(row.art) ~= "Icon-" .. row.number.text then list[#list + 1] = "with the emblem " .. tostring(Art(row.art)) end
            lines[#lines + 1] = words .. ": " .. (list[1] and table.concat(list, " ") or "-")
        end
    end
    return table.concat(lines, "\n")
end
-- Those he has come past, along the top: "1 2 3 [4] 5*": in brackets the one picked, "*" behind the one he has.
local function Signs(w)
    local list = {}
    for _, sign in ipairs(w.ns.RanksPage.Parts().signs) do
        if sign.shown then
            local words = sign.number.text
            if Art(sign.art) ~= "Icon-" .. words then words = words .. " with the emblem " .. tostring(Art(sign.art)) end
            if sign.lit then words = "[" .. words .. "]" end
            list[#list + 1] = words .. (sign.glow.shown and "*" or "")
        end
    end
    return table.concat(list, " ")
end
-- The one picked, on the stage: "General | Reached December 22 | 272509 honor 2,250 | 272508 honor 2,650".
local function RankStage(w)
    local parts = w.ns.RanksPage.Parts()
    local shelf = Shelf(w, parts.pieces)
    return parts.title.text .. (parts.note.shown and " | " .. parts.note.text or "") .. (shelf ~= "" and " | " .. shelf or "")
end
-- The screen for a new rank: "Rank 12 General | 272509 honor 2,250 | 272508 honor 2,650"; "none" while it is not in view.
local function Rise(w)
    local parts = w.ns.NewRankPage.Parts()
    if not (parts.page and parts.page:IsVisible()) then return "none" end
    local shelf = Shelf(w, parts.pieces)
    return (parts.number.shown and parts.number.text .. " " or "") .. parts.title.text .. (shelf ~= "" and " | " .. shelf or "")
        .. (Art(parts.sign) ~= "Icon-" .. tostring(parts.shown) and " with a wrong emblem" or "")
end

------------------------------------------------------------------ the card after a game

-- "Victory 3–0 / Warsong Gulch | Kills 32 | Deaths 3 | Honor 583 | Rank Points 100 | 125 / 1,950 | 1,825 to Centurion", the
-- figures on its bar and what is left under it; in place of those why it gave no Rank Points; "*" behind what is in gold;
-- "" where there is none. How it ended is green for a game won and red for one lost; how many he has won in a row stands
-- behind the battleground: "Warsong Gulch, 4 wins in a row". The lines at its foot, each with its button: "Grimtusk was in
-- it too [Group up]".
local function Card(w)
    local card, figures, lines, pieces = w.ns.ResultCard.Frame()
    if not (card and card.shown) then return "" end
    local words = { card.title.text .. (card.score.shown and " " .. card.score.text or "") .. " / " .. card.name.text }
    if Tone(card.title) ~= (TITLES[card.title.text] or CREAM) then words[1] = words[1] .. " in the wrong color" end
    if card.row and card.row.shown then
        words[1] = words[1] .. ", " .. card.row.text .. (Tone(card.row) == GOLD and "*" or "")
    end
    for _, its in ipairs(figures) do
        if its.figure.shown then
            local best = Tone(its.word) == GOLD
            words[#words + 1] = its.word.text .. " " .. its.figure.text .. (best and "*" or "")
                .. (best ~= (Tone(its.figure) == GOLD) and " half in gold" or "")
        end
        if its.figure.shown ~= its.word.shown then words[#words + 1] = "half a figure" end
    end
    if card.bar.shown then
        if card.bar.text.shown then words[#words + 1] = card.bar.text.text end
        words[#words + 1] = card.words.text
    end
    if card.bar.shown ~= card.words.shown then words[#words + 1] = "half a bar" end
    if card.none.shown then words[#words + 1] = card.none.text end
    local got = 0
    for _, piece in ipairs(pieces or {}) do got = got + (piece.shown and 1 or 0) end
    if got > 0 then
        words[#words + 1] = card.got.shown and card.got.text .. (got > 1 and " and more" or "") or got .. " pieces"
    elseif card.got and card.got.shown then
        words[#words + 1] = "a name without a piece"
    end
    for _, line in ipairs(lines or {}) do
        if line.words.shown then
            words[#words + 1] = Plain(line.words.text) .. (line.chip.shown and " " .. Button(line.chip) or "")
        end
        if line.words.shown ~= line.rule.shown or line.chip.shown and not line.words.shown then words[#words + 1] = "half a line" end
    end
    return table.concat(words, " | ")
end

------------------------------------------------------------------ the pages Macros and Settings

-- Rows under the words over their groups, a line each group in the order they stand: column after column, or line by line
-- from left to right (across). Name(row): how it is written.
local function Grouped(heads, rows, Name, across)
    local list, lines = {}, {}
    for _, its in ipairs(heads) do
        if its.shown then list[#list + 1] = { its.points[1][4], -its.points[1][5], its.text } end
        if its.shown ~= its.over.shown then list[#list + 1] = { its.points[1][4], -its.points[1][5], its.text .. " half a head" } end
    end
    for _, row in ipairs(rows) do
        if row.shown then list[#list + 1] = { row.points[1][4] + 6, -row.points[1][5] + row.height / 2, nil, Name(row) } end
    end
    local first, second = across and 2 or 1, across and 1 or 2
    table.sort(list, function(a, b)
        if math.abs(a[first] - b[first]) > 0.5 then return a[first] < b[first] end
        return a[second] < b[second]
    end)
    for _, its in ipairs(list) do
        if its[3] then
            lines[#lines + 1] = its[3] .. ":"
        else
            lines[#lines] = lines[#lines] .. (lines[#lines]:sub(-1) == ":" and " " or ", ") .. its[4]
        end
    end
    return table.concat(lines, "\n")
end
-- The list of the page Macros, all that scrolls: "Gap closer: [Charge 1], [Intercept], (Charge/Intercept)*". In brackets
-- those he has already, their name bright, with the key they are on; in parentheses those he has not learned; "*" behind the
-- one that stands on the stage.
local function Macros(w)
    local parts = w.ns.MacrosPage.Parts()
    if parts.none.shown then return parts.none.text end
    return Grouped(parts.heads, parts.rows, function(row)
        local name, made = row.name.text, Tone(row.name) == BRIGHT
        if row.key.shown then name = name .. " " .. row.key.text end
        if made then name = "[" .. name .. "]" end
        if (row.alpha or 1) < 1 then name = "(" .. name .. ")" end
        if made ~= (row.its.made ~= nil and row.its.made ~= false) or row.key.shown and not made then name = name .. " in the wrong color" end
        if (row.lit == true) ~= (row.its == parts.now) then name = name .. " half picked" end
        return name .. (row.lit and "*" or "")
    end, true)
end
-- A box to tick: "on", "some", "off", with what is wrong in it.
local function Box(box)
    local state = box.state
    if box.check.shown ~= (state == "on") or box.bar.shown ~= (state == "some") then state = state .. " half ticked" end
    return state
end
-- What stands over that list, and the weapons on the stage: "[Basic] Advanced | Undo Replace all | stun x | [/startattack] |
-- 272592 272591 272604": in parentheses what is dim, in brackets what is lit or ticked; nothing for what is not there, "-"
-- for no plate under the weapons.
local function Over(w)
    local parts, words = w.ns.MacrosPage.Parts(), {}
    words[1] = Choices(parts.kinds)
    local right = {}
    for _, chip in ipairs({ parts.back, parts.all }) do if chip.shown then right[#right + 1] = Button(chip) end end
    words[2] = right[1] and table.concat(right, " ") or "-"
    local text = parts.field:GetText()
    words[3] = (text == "" and parts.field.hint.text or text) .. (parts.cross.shown and " x" or "")
    if parts.field.hint.shown ~= (text == "") then words[3] = words[3] .. " with its hint wrong" end
    if parts.box.shown then
        local on = Box(parts.box.box) == "on"
        words[#words + 1] = on and "[" .. parts.box.name.text .. "]" or parts.box.name.text
        if on ~= (Tone(parts.box.name) == CREAM) then words[#words] = words[#words] .. " in the wrong color" end
    end
    local arms = {}
    for _, one in ipairs(parts.held) do
        if one.shown then arms[#arms + 1] = one.its.item .. (one.thing.icon.shown and "" or " without its picture") end
    end
    if arms[1] then words[#words + 1] = table.concat(arms, " ") end
    if parts.arms.shown ~= (arms[1] ~= nil) or parts.arms.over.shown ~= (arms[1] ~= nil) then words[#words + 1] = "half the weapons" end
    return table.concat(words, " | ")
end
-- The macro on the stage: "Charge | On your bar, F3 | Goes to Battle Stance, then Charge and auto attack. | #showtooltip
-- Charge / /startattack / /cast Charge": what it does, and its own text as far as it stands there; "nobody" for none.
local function Picked(w)
    local parts = w.ns.MacrosPage.Parts()
    if not parts.title.shown then return "nobody" end
    local function Shown(lines)
        local list = {}
        for _, line in ipairs(lines) do if line.shown then list[#list + 1] = line.text end end
        return list
    end
    return table.concat({ parts.title.text, parts.state.text, table.concat(Shown(parts.does), " "),
        table.concat(Shown(parts.lines), " / ") }, " | ")
end
-- One of its rows, by its name; nil where there is none in view.
local function Macro(w, name)
    for _, row in ipairs(w.ns.MacrosPage.Parts().rows) do if row.shown and row.its.name == name then return row end end
    return nil
end

-- The question over the page: "Replace 2 abilities with macros? | Charge 1, Disarm | Uses 2 of your 30 free macro slots. |
-- Your keys stay the same. ... | Replace all, Cancel"; "" for none.
local function Asked(w)
    local parts = w.ns.Dialog.Parts()
    if not (parts.room and parts.room:IsVisible()) then return "" end
    local list = {}
    for i, line in ipairs(parts.lines) do
        if line.name.shown then list[i] = line.name.text .. (line.key.shown and " " .. line.key.text or "") end
        if line.rim.shown ~= line.icon.shown or line.icon.shown and not line.name.shown then list[#list + 1] = "half a line" end
    end
    local words = { parts.plate.head.text, table.concat(list, ", "), parts.plate.note.text,
        parts.yes.text.text .. ", " .. parts.no.text.text }
    if parts.plate.takes.shown then table.insert(words, 3, parts.plate.takes.text) end
    return table.concat(words, " | ")
end

-- The page Settings, a line each: its parts and the field to search in, "[Addon] Game Profiles | Search"; the groups, in
-- brackets those that are all on, in parentheses those with nothing on, "Sharing 6 of 8" with some, a name alone for one
-- without a box, "*" behind the one in view; the plate under them, "-" for none. Then what there is to set, under its small
-- words "== With": "[Clicks]" on, "Clicks" off, "Card position <Move it>" with a plate, "Window size <90% [100%] 115%>",
-- "[Clicks] at Sounds" for one that was found; "*" behind the one he was led to.
local function Settings(w, only)
    local parts = w.ns.SettingsPage.Parts()
    if not parts.page:IsVisible() then return "none" end
    local text = parts.field:GetText()
    local first = Choices(parts.parts) .. " | " .. (text == "" and parts.field.hint.text or text)
        .. (parts.field.cross.shown and " x" or "")
    if parts.field.hint.shown ~= (text == "") or parts.field.cross.shown == (text == "") then first = first .. " half a field" end
    local groups, lines = {}, {}
    for _, row in ipairs(parts.groups) do
        if row.shown then
            local words, state = row.name.text, row.tick.shown and Box(row.box) or nil
            if state == "on" then words = "[" .. words .. "]" elseif state == "off" then words = "(" .. words .. ")"
            elseif state then words = words .. " " .. row.many.text end
            if row.many.shown ~= (state == "some") or state and #state > 4 then words = words .. " half a box" end
            groups[#groups + 1] = words .. (row.its.key == parts.open and "*" or "")
        end
    end
    local list = {}
    for _, head in ipairs(parts.heads) do if head.shown then list[#list + 1] = { -head.points[1][5], 0, "== " .. head.text } end end
    for _, row in ipairs(parts.rows) do
        if row.shown then
            local words, state = Plain(row.name.text), row.box.state
            if state then
                state = Box(row.box)
                if state == "on" then words = "[" .. words .. "]" elseif state ~= "off" then words = words .. " " .. state end
                if (state == "on") ~= (Tone(row.name) == CREAM) then words = words .. " in the wrong color" end
            elseif row.box.edge.shown then
                words = words .. " half a box"
            end
            local sizes = Choices(row.pick)
            if sizes ~= "" then words = words .. " <" .. sizes .. ">" end
            if row.act.shown then words = words .. " <" .. Button(row.act) .. ">" end
            if row.place.shown then words = words .. " at " .. row.place.text.text end
            list[#list + 1] = { -row.points[1][5] + 5, row.points[1][4], words .. (row.lit and "*" or "") }
        end
    end
    table.sort(list, function(a, b)
        if math.abs(a[1] - b[1]) > 0.5 then return a[1] < b[1] end
        return a[2] < b[2]
    end)
    for i, its in ipairs(list) do lines[i] = its[3] end
    if only then return table.concat(lines, ", ") end
    if parts.none.shown then table.insert(lines, 1, parts.none.text) end
    if groups[1] then table.insert(lines, 1, table.concat(groups, ", ") .. " | " .. (parts.foot.shown and Button(parts.foot) or "-"))
    elseif parts.foot.shown then table.insert(lines, 1, "a plate without groups") end
    table.insert(lines, 1, first)
    return table.concat(lines, "\n")
end
-- What is explained on the stage: "Always show | Nameplates over every enemy in sight, not only in combat."
local function Told(w)
    local parts = w.ns.SettingsPage.Parts()
    local words = { parts.title.text }
    for _, lines in ipairs({ parts.words, parts.note }) do
        local list = {}
        for _, line in ipairs(lines) do if line.shown and line.text ~= "" then list[#list + 1] = line.text end end
        if list[1] then words[#words + 1] = table.concat(list, " ") end
    end
    return table.concat(words, " | ")
end
-- The profiles, line after line: "[PVE], PVP, +", the one in use in brackets, "+" for the plate that makes one; where a name
-- is written the field with its letters, "|Raid|", "|Raid!|" where it is red.
local function Profiles(w)
    local parts, list = w.ns.SettingsPage.Parts(), {}
    local name = parts.name
    local typed = name.shown and "|" .. name:GetText() .. (name.tone ~= nil and "!" or "") .. "|" or nil
    for _, card in ipairs(parts.cards) do
        if card.shown then
            local words = card.name.shown and card.name.text or typed or "no field"
            if card.name.shown ~= card.does.shown or card.name.shown == card.keep.shown or card.keep.shown ~= card.leave.shown
                or card.name.shown and card.use.shown ~= card.drop.shown then words = words .. " half a row" end
            if card.check.shown == card.use.shown and card.name.shown then words = words .. " half in use" end
            list[#list + 1] = card.check.shown and "[" .. words .. "]" or words
            if not card.name.shown then typed = nil end
        end
    end
    if parts.add.shown then list[#list + 1] = "+" end
    if parts.add.shown == parts.add.keep.shown or parts.add.keep.shown ~= (typed ~= nil) then list[#list + 1] = "half a field" end
    if typed then list[#list + 1] = typed end
    return table.concat(list, ", ")
end

------------------------------------------------------------------ the page Gear

-- The next upgrades as the page opens: "Next upgrade, From", or with the roles, "[Arms], Fury | Next upgrade"; then a line
-- each: "Head: 279246 | Leatherworking", "Shoulders: 272509 | honor 2,250, rank 12"; or one place's own view (Slot).
local function Steps(w)
    local parts, lines = w.ns.GearPage.Parts(), {}
    local roles, heads = Choices(parts.roles, ", "), {}
    for _, head in ipairs(parts.heads) do if head.shown then heads[#heads + 1] = head.text end end
    lines[1] = (roles ~= "" and roles .. " | " or "") .. table.concat(heads, ", ")
    if parts.none.shown then lines[#lines + 1] = parts.none.text end
    for _, row in ipairs(parts.rows) do
        if row.shown then
            local id = row.its.its.id
            local price, rank = Price(w, row.price), Price(w, row.rank)
            local from = row.from.shown and row.from.text or price .. (rank ~= "" and ", " .. rank or "")
            if row.from.shown and (price ~= "" or rank ~= "") then from = from .. " and a price" end
            lines[#lines + 1] = row.slot.text .. ": " .. id .. InColor(w, row.name, id) .. " | " .. from
        end
    end
    return table.concat(lines, "\n")
end
-- One place's own view, or a vendor's: "Head", its name with what is told beside it; then the groups with the words over
-- them, "== Rare set", and their pieces: "272507 | honor 2,650, rank 13? | +5 Strength, -3 Crit": "+" behind the number of one
-- he wears or has, with that in place of the price; "*" of one that is tried on, "!" of one he has all for that it takes;
-- where it is from and who has it there, "Hyjal Summit, Archimonde"; "Goal" for his goal; in brackets what the plate under
-- it says.
local function Slot(w)
    local parts = w.ns.SlotView.Parts()
    if not parts.page:IsVisible() then return "no slot" end
    local lines, list = { parts.name.text .. (parts.note.shown and ", " .. parts.note.text or "") }, {}
    for _, head in ipairs(parts.heads) do
        if head.shown then list[#list + 1] = { -head.points[1][5], "== " .. head.text } end
    end
    for _, row in ipairs(parts.rows) do
        if row.shown then
            local id, price = row.its.id, Price(w, row.price)
            local own = row.from.shown and (row.from.text == w.ns.W.WORN or row.from.text == w.ns.W.HIS)
            local words = { id .. (own and "+" or "") .. (row.lit and "*" or "") .. (row.glow.shown and "!" or "")
                .. InColor(w, row.name, id) }
            words[2] = row.from.shown and row.from.text .. (row.who.shown and ", " .. row.who.text or "") or price
            if row.from.shown and price ~= "" then words[2] = words[2] .. " and a price" end
            local kit = w.ns.Character
            local gives = Gains(row.gains, row.worn or kit.Wears(id) or row.its.mine and not kit.Has(id))
            if gives ~= "" then words[#words + 1] = gives end
            if row.goal.shown then words[#words + 1] = row.goal.text end
            if row.aim.shown then words[#words + 1] = "[" .. row.aim.text.text .. "]" end
            list[#list + 1] = { -row.points[1][5], "  " .. table.concat(words, " | ") }
        end
    end
    table.sort(list, function(a, b) return a[1] < b[1] end)
    for _, its in ipairs(list) do lines[#lines + 1] = its[2] end
    if parts.none.shown then lines[#lines + 1] = parts.none.text end
    return table.concat(lines, "\n")
end
local function Gear(w)
    local parts = w.ns.GearPage.Parts()
    return parts.list:IsVisible() and Steps(w) or Slot(w)
end
-- What he is after, at the character's foot: "272507 | honor 2,650, marks of Alterac 14, rank 13", where it is from, or that
-- he can buy it now; "" for none.
local function Goal(w)
    local parts = w.ns.GearGoal.Parts()
    if not (parts.room.shown and parts.piece) then return "" end
    local price = Price(w, parts.rest)
    if parts.where.shown == (price ~= "") then price = price .. " half told" end
    return parts.piece.id .. " | " .. (parts.where.shown and parts.where.text or price)
end
-- What is at his feet there: "4 of 8 epic set | 25,000 honor at cap | 30 23 1 1 | Take off | goal 272507 | ...": the marks in
-- the order of the battlegrounds, "-" where he has none.
local function Feet(w)
    local parts, words, marks = w.ns.GearPage.Parts(), {}, {}
    if parts.set.shown then
        words[1] = (parts.set.figure.shown and parts.set.figure.text .. " " or "") .. parts.set.word.text
        if Tone(parts.set.word) ~= (parts.set.key == "epic" and EPIC or RARE) then words[1] = words[1] .. " in the wrong color" end
    end
    if parts.honor.shown then
        words[#words + 1] = parts.honor.words.text .. (parts.honor.note.shown and " " .. parts.honor.note.text or "")
    end
    for i, mark in ipairs(parts.marks) do
        marks[i] = mark.many.shown and mark.many.text or "-"
        if mark.many.shown ~= (mark.icon.gray == nil or mark.icon.gray == 0) then marks[i] = marks[i] .. " in a wrong light" end
    end
    words[#words + 1] = table.concat(marks, " ")
    if parts.off.shown then words[#words + 1] = Button(parts.off) end
    local goal = Goal(w)
    if goal ~= "" then words[#words + 1] = "goal " .. goal end
    return table.concat(words, " | ")
end
-- The places around him, "head 272480, neck -": what he wears in each, or what is tried on there, "*" behind it; the one
-- whose view is open in brackets; one that is not shown is left out. page: "People": of the one on the page Guild.
local DOLL = { 1, 2, 3, 15, 5, 9, 16, 17, 18, 10, 6, 7, 8, 11, 12, 13, 14 }
local function Doll(w, page)
    local doll, list = w.ns[page or "GearPage"].Parts().doll, {}
    for _, slot in ipairs(DOLL) do
        local square = doll.squares[slot]
        if square:IsVisible() then
            local id, gray = square.its.id, square.icon.gray ~= nil and square.icon.gray ~= 0
            local words = square.place .. " " .. (id or "-") .. (square.lit and "*" or "")
            if gray ~= (id == nil) or (square.lit == true) ~= (Tone(square.rim) == WHITE) then words = words .. " in a wrong light" end
            if square.glow.shown ~= (square.ready == true) then words = words .. " half picked" end
            list[#list + 1] = square.ready and "[" .. words .. "]" or words
        end
    end
    return list[1] and table.concat(list, ", ") or "no places"
end

------------------------------------------------------------------ the page Career

-- The table, a line a column: "Warsong 15–25: Won 38%, Kills 22.7, ..."; over those "Per game" or "Total", as is picked;
-- under them the kills out in the world and the duels, "World PVP kills: 123", "Duels: 5–3"; then the most there was in one
-- game: "79 Kills".
local function Career(w)
    local parts, lines = w.ns.CareerPvp.Parts(), {}
    local views = Choices(parts.views, ", ")
    if views ~= "" then
        lines[1] = views == "[Per game], Total" and "Per game" or views == "Per game, [Total]" and "Total" or "the views: " .. views
    end
    if (views ~= "") ~= (parts.columns[1] ~= nil) then lines[#lines + 1] = "without its views" end
    for n in ipairs(parts.columns) do
        local head, words, record = parts.heads[n], {}, ""
        for i, its in ipairs(parts.lines) do
            local row = parts.rows[i]
            local cell = row.cells[n]
            if its.key == "record" then record = Record(row.records[n])
            elseif cell.shown and not its.figure then words[#words + 1] = row.word.text .. " " .. cell.text end
        end
        lines[#lines + 1] = (head.shown and head.text or "no head") .. record .. ": " .. table.concat(words, ", ")
        if head.shown and math.abs(head.points[1][4] - (parts.rows[1].cells[n].points[1] and parts.rows[1].records[n][3].shown
            and w.ns.Look.LEFT - 8 + parts.rows[1].records[n][3].points[1][4] + parts.rows[1].records[n][3]:GetUnboundedStringWidth()
            or head.points[1][4])) > 0.6 then lines[#lines] = lines[#lines] .. " beside its head" end
    end
    for i, its in ipairs(parts.lines) do
        local row = parts.rows[i]
        if its.figure then lines[#lines + 1] = row.word.text .. ": " .. row.cells[1].text
        elseif its.won then lines[#lines + 1] = row.word.text .. ":" .. Record(row.records[1]) end
        if not row.shown then lines[#lines] = lines[#lines] .. " not shown" end
    end
    for i = #parts.lines + 1, #parts.rows do if parts.rows[i].shown then lines[#lines + 1] = "a row left behind" end end
    local best = Facts(parts.facts, "\n")
    if parts.best.shown ~= (best ~= "") then lines[#lines + 1] = "half his best" end
    for one in best:gmatch("[^\n]+") do lines[#lines + 1] = (one:gsub("^(.-) ([%d,]+)$", "%2 %1")) end
    if parts.nothing.shown then lines[#lines + 1] = parts.nothing.text end
    return table.concat(lines, "\n")
end
-- What is over it: "17,610 Rank Points | 98 bars | 7 8 9 10 11 | Dec 18, 19, 20": the season's Rank Points, how many bars the
-- climb has, the ranks over them, and the days under them; "nothing" for none.
local function Climb(w)
    local parts, words = w.ns.CareerPvp.Parts(), {}
    if parts.total.shown then words[1] = parts.total.text .. " " .. parts.word.text end
    if parts.climb.shown then
        local bars, marks, days = 0, {}, {}
        for _, bar in ipairs(parts.bars) do bars = bars + (bar.shown and 1 or 0) end
        for _, mark in ipairs(parts.marks) do
            if mark.sign.shown then
                table.insert(marks, 1, mark.number.text .. (Art(mark.sign) == "Icon-" .. mark.number.text and "" or " with another emblem"))
            end
        end
        for _, day in ipairs(parts.days) do if day.date.shown then days[#days + 1] = day.date.text end end
        words[#words + 1] = bars .. (bars == 1 and " bar" or " bars")
        if marks[1] then words[#words + 1] = table.concat(marks, " ") end
        words[#words + 1] = table.concat(days, ", ")
    end
    return words[1] and table.concat(words, " | ") or "nothing"
end

------------------------------------------------------------------ the rows of groups (GroupRows.lua)

-- What stands in place of a rank's emblem for dungeons and raids: "(HD) ", the signs of the roles one plays, or "(Priest) ",
-- the ring of his class; nothing for an emblem.
local ROLES = { Tank = "T", Healer = "H", DPS = "D" }
local function Plays(signs)
    local words = ""
    for _, sign in ipairs(signs) do
        local art = sign.shown and Art(sign) or ""
        words = words .. (ROLES[art:match("^UI%-LFG%-RoleIcon%-(%a+)%-Micro$") or ""] or art:match("^ClassTrial%-(%a+)%-Ring$") or "")
    end
    return words ~= "" and "(" .. words .. ") " or ""
end
-- One: "Zulgar Ironjaw, with Skarn, Velka | Warsong, Arathi, In the queue for 4 min, 3 of 10 | [Ask to join]". One of a single
-- line: "Grimtusk Ironjaw, Orc Rogue | In Orgrimmar | Invite", "-" where nothing stands there; under: what the heading over it
-- says of them all, which then comes behind that: "In Orgrimmar, Online".
local function Crew(row, under)
    local words = Plays(row.signs or { row.emblem }) .. Plain(row.name.text) .. (row.with.shown and ", " .. Plain(row.with.text) or "")
    local what, how = row.what.shown and Plain(row.what.text) or nil, row.how.shown and Plain(row.how.text) or nil
    if what then
        words = words .. " | " .. what .. (how and ", " .. how or "")
    else
        local names = under and row.its.leader and under or nil
        words = words .. " | " .. (how and names and how .. ", " .. names or how or names or "-")
    end
    -- The number of a rank stands beside its emblem, none beside that of one who has no rank.
    local emblem = (Art(row.emblem) or ""):match("^Icon%-(%d+)$")
    if row.number.shown and row.number.text ~= emblem or not row.number.shown and emblem then words = words .. " with another emblem" end
    if row.chip.shown then words = words .. " | " .. Button(row.chip) end
    return words
end
-- Some of them, from the top down.
local function CrewRows(rows, under)
    local list = {}
    for _, row in ipairs(rows) do
        if row.shown and row:IsVisible() then list[#list + 1] = { -row.points[1][5], Crew(row, under) } end
    end
    table.sort(list, function(a, b) return a[1] < b[1] end)
    for i, its in ipairs(list) do list[i] = its[2] end
    return list
end
-- Such a list on the page of a battleground or of World PVP: "Play it with | [Tell the guild]", then its rows, or the words
-- that stand there where it has none.
local function Crews(w)
    local crews = w.ns.DetailPage.Parts().crews
    local lines = CrewRows(crews.rows)
    if crews.none.shown ~= (lines[1] == nil) then lines[#lines + 1] = "half an empty list" end
    if crews.none.shown then lines[#lines + 1] = crews.none.text end
    table.insert(lines, 1, crews.head.text .. (crews.chip.shown and " | " .. Button(crews.chip) or ""))
    return table.concat(lines, "\n")
end

------------------------------------------------------------------ a page over the Summary

-- What stands on the stage of a battleground's own page: "Warsong Gulch 4–8, 33% won", with ", Call to Arms" where there is
-- one; and its figures (Facts), a line each.
local function Ground(parts)
    local lines = { parts.name.text .. Record(parts.record) .. (parts.share.shown and ", " .. parts.share.text or "")
        .. (parts.called.shown and ", " .. parts.called.text or "") }
    for _, some in ipairs({ parts.facts, parts.more }) do
        local facts = Facts(some, "\n")
        if facts ~= "" then lines[#lines + 1] = facts end
    end
    return table.concat(lines, "\n")
end
-- That of World PVP: "World PVP, 812 kills", then its figures; of a place on the map, "Tanaris 3–1, kills–deaths" with how
-- many dots, "| map 1446, 4 dots"; of others' fight, its place, their names and "a spot".
local function World(parts)
    local lines = { parts.name.text .. Record(parts.record) .. ", " .. Plain(parts.line.text) }
    local chart = parts.chart.Parts()
    if chart.room.shown then
        local dots, spot = 0, false
        for _, some in ipairs(chart.dots) do
            for _, dot in ipairs(some) do
                if dot.its.shown then dots, spot = dots + 1, spot or Tone(dot.its) == BRIGHT end
                if dot.its.shown ~= dot.ring.shown then lines[1] = lines[1] .. " half a dot" end
            end
        end
        lines[1] = lines[1] .. (" | map %s, %s"):format(chart.map, spot and "a spot" or dots .. (dots == 1 and " dot" or " dots"))
    end
    for _, some in ipairs({ parts.facts, parts.more }) do
        local facts = Facts(some, "\n")
        if facts ~= "" then lines[#lines + 1] = facts end
    end
    return table.concat(lines, "\n")
end
-- That of the quests: "Week 8, Kill 25 players in the Battle Ring, 17 of 25, 68%", or from whom, while it is still to be had;
-- and what the weeks have given so far, "Weeks done 7 of 10 | Honor 2,100".
local function Week(parts)
    local lines = { parts.name.text .. ", " .. parts.asks.text .. (parts.far.shown and ", " .. parts.far.text or "") }
    if parts.back.shown then
        lines[1] = lines[1] .. (", %d%%"):format(parts.fill.shown and Round(parts.fill.width / parts.back.width * 100) or 0)
    elseif parts.fill.shown then
        lines[1] = lines[1] .. " half a bar"
    end
    local so = Facts(parts.so)
    if so ~= "" then lines[#lines + 1] = so end
    return table.concat(lines, "\n")
end
-- Any of the three.
local function Field(w)
    local parts, picked = w.ns.DetailPage.Parts(), w.ns.DetailPage.Picked()
    if not picked then return "closed" end
    return (picked == "world" and World or picked == "quest" and Week or Ground)(parts)
end

-- What stands in a line of them of the next standing: how far that is, and what the bar under it says, "2,950 / 6,000 49%".
local function Next(row)
    if not row.part.shown then return row.back.shown and " a bar of nothing" or "" end
    local have, need = row.part.text:gsub(",", ""):match("^(%d+) / (%d+)$")
    local full, words = row.fill.shown and row.fill.width / row.back.width or 0, " " .. row.part.text
    if not row.back.shown then words = words .. " without its bar" end
    if math.abs(full - have / need) > 0.008 then words = words .. " by another bar" end
    return words
end
-- What a game gives, in such a line: "269 honor, 100 rank points, 12 min".
local function Given(row)
    local list = {}
    for i, figure in ipairs(row.figures) do
        if figure.shown then list[#list + 1] = figure.text .. " " .. row.units[i].text end
        if figure.shown ~= row.units[i].shown then list[#list + 1] = "half a figure" end
    end
    return list[1] and ": " .. table.concat(list, ", ") or ""
end
-- The rewards of a battleground: who has them, then a line each: of a game, "Win: 269 honor, 100 rank points, 12 min";
-- "Friendly, 3,050 to go, 12 wins 2,950 / 6,000: 20426, 19534~", in the order they stand: "~" for one he can not have yet,
-- "!" one he can have now, "+" one he has, "*" tried on; what stands there at the right: "Week 3, Kill 25 players: 17 / 25,
-- 300 honor".
local function Rewards(w)
    local parts, lines = w.ns.DetailPage.Parts(), {}
    local at = Places(w)
    lines[1] = parts.title.text .. (parts.seller.shown and " | " .. parts.seller.text or "")
    for _, row in ipairs(parts.rows) do
        if row.shown then
            local words, its, pieces = row.name.text .. (row.under.shown and ", " .. row.under.text or ""), at.Rect(row), {}
            if row.check.shown then words = words .. " (reached)" end
            words = words .. Next(row) .. Given(row)
            for _, piece in ipairs(parts.pieces) do
                if piece.shown then
                    local place = at.Rect(piece)
                    if place[2] >= its[2] and place[4] <= its[4] then
                        local sign = piece.lit and "*" or piece.ready and "!" or piece.icon.gray == 1 and "~" or ""
                        pieces[#pieces + 1] = { place[1], piece.its.id .. sign .. (piece.mark.shown and "+" or "") }
                    end
                end
            end
            table.sort(pieces, function(a, b) return a[1] < b[1] end)
            for i, piece in ipairs(pieces) do pieces[i] = piece[2] end
            if row.right.shown then pieces[#pieces + 1] = row.right.text end
            if row.below.shown then pieces[#pieces + 1] = row.below.text end
            lines[#lines + 1] = words .. (pieces[1] and ": " .. table.concat(pieces, ", ") or "")
        end
    end
    return table.concat(lines, "\n")
end

-- The places of World PVP: "Your places: Kills–deaths Honor Last", then a line each, "Tanaris 3–1 22 Dec 18", "*" for the one
-- on the stage; and his duels, "Duels 46–29: Warrior 3–2, Mage 1–0".
local function Seats(w)
    local parts, lines, heads = w.ns.DetailPage.Parts(), {}, {}
    for _, head in ipairs(parts.heads) do if head.shown then heads[#heads + 1] = head.text end end
    lines[1] = parts.title.text .. ": " .. (heads[1] and table.concat(heads, " ") or parts.none.shown and parts.none.text or "nothing")
    local pane, seen, found, was = parts.pane, {}, {}, parts.pane.offset
    pane.Set(pane.height, 0)
    while true do
        for _, row in ipairs(parts.rows) do
            local at = row.shown and row:IsVisible() and -row.points[1][5]
            if at and not seen[at] then
                seen[at] = true
                found[#found + 1] = { at, row.name.text .. Record(row.record) .. " " .. (row.honor.shown and row.honor.text or "-")
                    .. " " .. row.last.text .. (parts.picked == row.its.key and "*" or "") }
            end
        end
        local before = pane.offset
        pane.Move(60)
        if pane.offset == before then break end
    end
    pane.Set(pane.height, was)
    table.sort(found, function(a, b) return a[1] < b[1] end)
    for _, its in ipairs(found) do lines[#lines + 1] = its[2] end
    if parts.duels.shown then
        local foes = {}
        for _, cell in ipairs(parts.foes) do
            if cell.shown then foes[#foes + 1] = cell.name.text .. Record(cell.record) end
        end
        lines[#lines + 1] = parts.duels.text .. Record(parts.score) .. (foes[1] and ": " .. table.concat(foes, ", ") or "")
    elseif Record(parts.score) ~= "" then
        lines[#lines + 1] = "duels without their name"
    end
    return table.concat(lines, "\n")
end

-- The weeks at the right of the quests' page: "8 Kill 25 players in the Battle Ring: 300 1,000 17 / 25", "done" where it has
-- the check, "*" for the one on the stage; who else is at that one, "On it too: Zulgar Ironjaw, Troll Shaman | 3 of 25 |
-- Invite", a line each; then the marks, which stand on the stage, "Marks: 30 1,000 honor, ..., 3 of each 500 honor", in
-- parentheses what it would give; and the quests there are once: "One-time quests: A, B (In your log)".
local function Weeks(w)
    local parts, lines, marks, once = w.ns.DetailPage.Parts(), {}, {}, {}
    for i, row in ipairs(parts.weeks) do
        lines[i] = row.number.text .. " " .. row.words.text .. ":"
        for _, key in ipairs({ "honor", "points" }) do
            lines[i] = lines[i] .. " " .. (row.gives[key].shown and row.gives[key].text or "-")
        end
        lines[i] = lines[i] .. (row.state.shown and " " .. row.state.text or "") .. (row.check.shown and " done" or "")
            .. (row.its == parts.week and "*" or "")
        if row.state.shown == row.check.shown then lines[i] = lines[i] .. " half a state" end
    end
    for i, cell in ipairs(parts.cells) do
        local gives = cell.gives.shown and cell.gives.text or "nothing"
        marks[i] = cell.many.text .. " " .. (Tone(cell.gives) == GOLD and gives or "(" .. gives .. ")")
    end
    local others = CrewRows(parts.who.rows)
    if parts.also.shown ~= (others[1] ~= nil) then lines[#lines + 1] = "half a heading" end
    for i, one in ipairs(others) do lines[#lines + 1] = (i == 1 and parts.also.text .. ": " or "") .. one end
    lines[#lines + 1] = "Marks: " .. table.concat(marks, ", ")
    for _, one in ipairs(parts.names) do
        if one.shown then once[#once + 1] = one.words.text .. (one.state.shown and " (" .. one.state.text .. ")" or "") end
    end
    if parts.once.shown then
        lines[#lines + 1] = parts.once.text .. ": " .. (parts.none.shown and parts.none.text or table.concat(once, ", "))
    elseif once[1] or parts.none.shown then
        lines[#lines + 1] = "quests without their heading"
    end
    return table.concat(lines, "\n")
end

------------------------------------------------------------------ the pages Groups and Guild

-- The words in the middle of an empty list: "Nobody is up for one right now | a line | another line"; nil for none.
local function Nobody(parts)
    if not parts.nobody.shown then return nil end
    local words = { parts.nobody.text }
    for _, line in ipairs(parts.how) do if line.shown then words[#words + 1] = line.text end end
    return table.concat(words, " | ")
end
-- Whether the headings of the list on the page Groups stand where they belong: one over those who are up for something, one
-- over those of a single line, who are only online, with how many they are; nil where they do, or there are none in a build
-- before 2.2.0.
local function Headings(w, parts)
    if not parts.titles then return nil end
    local at, found, many = Places(w), {}, 0
    for _, row in ipairs(parts.rows) do
        if row.shown and row:IsVisible() then
            found[#found + 1] = { at.Rect(row)[2], row.what.shown and "up" or "low" }
            if not row.what.shown then many = many + (row.its.many or #row.its.names) end
        end
    end
    for _, title in ipairs(parts.titles) do
        if title.name:IsVisible() then
            found[#found + 1] = { at.Rect(title.name)[2], title.name.text, title.many.shown and title.many.text or nil }
        end
    end
    table.sort(found, function(a, b) return a[1] < b[1] end)
    local heading, seen = "none", {}
    for _, its in ipairs(found) do
        if its[2] == "up" or its[2] == "low" then
            local right = its[2] == "up" and w.ns.W.WHO_ELSE or w.ns.W.ONLINE
            if heading ~= right then return "a row under the heading " .. heading end
        else
            heading = its[2]
            if seen[heading] or heading == w.ns.W.WHO_ELSE and seen[w.ns.W.ONLINE] then return "a heading twice or too late" end
            seen[heading] = true
            -- How many they are is told of those online; in full view, that can be counted.
            if (its[3] ~= nil) ~= (heading == w.ns.W.ONLINE) then return heading .. " with the number " .. tostring(its[3]) end
            if its[3] and not parts.pane.knob.shown and its[3] ~= tostring(many) then
                return ("%s says %s, there are %d"):format(heading, its[3], many)
            end
        end
    end
    return nil
end
-- The page Groups: "I'm up for: Warsong, [Arathi], Alterac, Darkspear, World PVP | [Invite all (3)] | Tell the guild | Alerts
-- off": in brackets what he is up for, in the queue for or inside; then its rows, a line each (Crew), of those under the
-- heading Online with that word; the headings themselves are told of only where one is wrong. For dungeons and raids also the
-- roles: "I play [T] D", in brackets those he plays, or "We need T [H] D".
local function Groups(w)
    local parts, tiles, lines = w.ns.GroupsPage.Parts(), {}, {}
    for _, tile in ipairs(parts.tiles) do
        if tile:IsVisible() then
            local words = tile.name.text .. (tile.rest.shown and " " .. tile.rest.text or "")
            if tile.lit then words = "[" .. words .. "]" end
            if (tile.lit == true) ~= (Tone(tile.name) == BRIGHT) then words = words .. " in the wrong color" end
            -- One he can pick is in color and its name bright, one he can not is gray.
            if tile.can ~= nil and not tile.lit and Tone(tile.name) ~= (tile.can and CREAM or GRAY) then
                words = words .. (tile.can and " as if he could not" or " as if he could")
            end
            tiles[#tiles + 1] = words
        end
    end
    lines[1] = Plain(parts.up.text) .. ": " .. (parts.none and parts.none.shown and parts.none.text or table.concat(tiles, ", "))
    if parts.plays and parts.plays.shown then       -- a build before 2.0.0 has neither
        lines[1] = lines[1] .. " | " .. parts.plays.text
        for _, sign in ipairs(parts.signs) do
            if sign.shown then lines[1] = lines[1] .. (sign.lit and " [" .. sign.role .. "]" or " " .. sign.role) end
        end
    end
    for _, chip in ipairs({ parts.all, parts.say }) do if chip.shown then lines[1] = lines[1] .. " | " .. Button(chip) end end
    if parts.quiet.shown then lines[1] = lines[1] .. " | " .. parts.quiet.text.text end
    lines[#lines + 1] = Headings(w, parts)
    for _, row in ipairs(CrewRows(parts.rows, w.ns.W.ONLINE)) do lines[#lines + 1] = row end
    lines[#lines + 1] = Nobody(parts)
    lines[#lines + 1] = parts.nowhere and Nobody({ nobody = parts.nowhere, how = parts.nohow }) or nil
    return table.concat(lines, "\n")
end
-- What one can do to get hold of somebody (ContactButtons.lua): "[Invite] / Whisper / + Friend"; "" for nothing.
local function Contact(contact)
    local words = {}
    for _, chip in ipairs({ contact.join, contact.write, contact.friend }) do
        if chip:IsVisible() then words[#words + 1] = Button(chip) end
    end
    return table.concat(words, " / ")
end
-- Its lists Past groups and Players: their heads, "Record, [Last game]", in brackets the one it goes by; or over a group that
-- is open "Back | Group of 5, Last game yesterday | [Invite 2] | Their games"; then the rows in view, a line each: "Grimtusk,
-- Zulgar | 7–2 | Yesterday | [Invite 2] ›", of a player with his rank's number, who he is and how he stands now, "11 Zulgar
-- Ironjaw, Troll Rogue, Online | 3–1 | Yesterday | [Invite] / Whisper"; "*" behind the one on the stage.
local function Fellows(w)
    local parts, heads, lines, list = w.ns.PastGroups.Parts(), {}, {}, {}
    if not parts.room:IsVisible() then return "none" end
    for _, key in ipairs({ "record", "last" }) do
        local head = parts.heads[key]
        if head.shown then heads[#heads + 1] = head.arrow.shown and "[" .. head.text.text .. "]" or head.text.text end
    end
    if heads[1] then lines[1] = table.concat(heads, ", ") end
    if parts.opened then
        lines[1] = parts.plate.text.text .. " | " .. parts.title.text .. ", " .. parts.note.text
            .. (parts.all.shown and " | " .. Button(parts.all) or "") .. " | " .. Button(parts.games) .. (heads[1] and " with heads" or "")
    elseif parts.plate.shown or parts.title.shown or parts.note.shown or parts.all.shown or parts.games.shown then
        lines[#lines + 1] = "half open"
    end
    for _, row in ipairs(parts.rows) do
        if row.shown and row:IsVisible() then
            local words = Plays(row.signs) .. (row.number.shown and row.number.text .. " " or "") .. Plain(row.name.text)
            if row.more.shown then words = words .. " " .. Plain(row.more.text) end
            if row.who and row.who.shown then words = words .. ", " .. row.who.text:gsub(",$", "") end   -- a build before 2.2.0
            local player = not (row.its.group or row.its.alone)
            if row.state.shown and player then words = words .. ", " .. row.state.text end
            words = words .. " |" .. Record(row.record) .. " | " .. (row.last.shown and row.last.text or "-")
            if row.state.shown and not player then words = words .. " | " .. row.state.text end
            if row.chip.shown then words = words .. " | " .. Button(row.chip) end
            local contact = Contact(row.contact)
            if contact ~= "" then words = words .. " | " .. contact end
            if row.sign.shown then words = words .. " " .. row.sign.text end
            if row.number.shown and Art(row.emblem) ~= "Icon-" .. row.number.text then words = words .. " with another emblem" end
            local lit = parts.opened and row.its.names[1] == parts.one or not parts.opened and row.its.key == parts.picked
            if (row.lit == true) ~= lit then words = words .. " half picked" end
            list[#list + 1] = { -row.points[1][5], words .. (row.lit and "*" or "") }
        end
    end
    table.sort(list, function(a, b) return a[1] < b[1] end)
    for _, its in ipairs(list) do lines[#lines + 1] = its[2] end
    for _, its in pairs(parts.nobody) do lines[#lines + 1] = Nobody({ nobody = its.title, how = its.lines }) end
    return table.concat(lines, "\n")
end

-- The stage of the page Groups: how he does alone and in a group while he is alone and up for nothing, "Alone, 71% won 12–5 |
-- In a group, 65% won 15–8", in the minimal view after his name. Else who stands there, each with the
-- number of his rank, "+" for who heals, "an emblem" where that of his class stands in his place, and the games with him:
-- "Odoba 12, Grimtusk 9 7–2, Zulgar + (an emblem)"; how many more there are; then the word with the record at its end, the
-- battlegrounds, the figures; the list of more than five, and what gets him hold of one alone (Contact): "In queue 7–2 |
-- Warsong Gulch, 4 minutes, you usually wait 5 | List: Odoba Madeup, Zulgar Ironjaw 3–1, 2 more".
local function GroupsStage(w)
    local own, parts, words, names = w.ns.GroupsPage.Parts(), w.ns.GroupCaption.Parts(), {}, {}
    if own.block then                               -- a build before 2.2.0: his rank
        if own.block.title:IsVisible() or own.block.name:IsVisible() then words[1] = Block(own.block) end
    elseif own.room:IsVisible() then
        if own.name.shown then words[1] = own.name.text end
        local facts = Facts(own.facts)
        if facts ~= "" then words[#words + 1] = facts end
        if parts.view.shown then words[#words + 1] = "himself and somebody" end
    end
    if not parts.view.shown then return table.concat(words, " | ") end
    for i, label in ipairs(parts.labels) do
        if label.name.shown then
            local its = Plays({ label.emblem }) .. label.name.text
            if label.number.shown and not label.number.text:find("^%d") then
                its = its .. ", " .. label.number.text
            elseif label.number.shown then
                its = its .. " " .. label.number.text
                if Art(label.emblem) ~= "Icon-" .. label.number.text:match("^%d+") then its = its .. " with another emblem" end
            end
            if label.sign.shown then its = its .. " +" end
            local crest = parts.crests[i]
            if crest and crest.ring.shown then its = its .. " (an emblem)" end
            names[#names + 1] = its .. Record(label.record)
        end
    end
    if parts.more.shown then names[#names + 1] = parts.more.text end
    if names[1] then words[#words + 1] = table.concat(names, ", ") end
    if parts.word.shown then words[#words + 1] = parts.word.text .. Record(parts.record) end
    for _, its in ipairs(parts.lines) do
        if its.name.shown then words[#words + 1] = its.name.text .. (its.note.shown and ", " .. its.note.text or "") end
    end
    for _, facts in ipairs({ parts.all, parts.each, parts.game }) do
        local its = Facts(facts)
        if its ~= "" then words[#words + 1] = its end
    end
    names = {}
    for _, its in ipairs(parts.list) do
        if its.name.shown then names[#names + 1] = its.name.text .. Record(its.record) end
    end
    if names[1] then words[#words + 1] = "List: " .. table.concat(names, ", ") end
    local contact = Contact(parts.contact)
    if contact ~= "" then words[#words + 1] = contact end
    return table.concat(words, " | ")
end

-- The page Guild: its heads, "[To next rank], Kills, Epic, Legendary", in brackets the one it goes by, the last of them an orange
-- plate; then its rows in view, a line each: "11 Zulgar Ironjaw: 940, 4,021, 4, 2! | Online": the rank's number, what remains
-- to the next one, the kills, the epic pieces, "-" for none; in how many challenges he has a Legendary step, where he has
-- any; and the state; "*" behind the one on the stage.
local function People(w)
    local parts, heads, lines, list = w.ns.GuildPage.Parts(), {}, {}, {}
    for _, key in ipairs({ "rank", "kills", "epic", "legend" }) do
        local head = parts.heads[key]
        if head and head:IsVisible() then
            local words = head.mark and head.mark.edge:IsVisible() and "Legendary" or head.text.text
            heads[#heads + 1] = head.arrow.shown and "[" .. words .. "]" or words
        end
    end
    lines[1] = table.concat(heads, ", ")
    for _, row in ipairs(parts.rows) do
        if row.shown and row:IsVisible() then
            local figures = {}
            for i, key in ipairs({ "rank", "kills", "epic" }) do figures[i] = row[key].shown and row[key].text or "-" end
            if row.legend and row.legend.shown then figures[4] = row.legend.text .. "!" end
            local words = (row.number.shown and row.number.text .. " " or "") .. row.name.text .. ": " .. table.concat(figures, ", ")
                .. " | " .. row.state.text
            local sign = Art(row.emblem)
            if row.number.shown and sign ~= "Icon-" .. row.number.text then words = words .. " with the emblem " .. tostring(sign) end
            if (row.lit == true) ~= (row.one == parts.shown) then words = words .. " half picked" end
            list[#list + 1] = { -row.points[1][5], words .. (row.lit and "*" or "") }
        end
    end
    table.sort(list, function(a, b) return a[1] < b[1] end)
    for _, its in ipairs(list) do lines[#lines + 1] = its[2] end
    lines[#lines + 1] = Nobody(parts)
    if lines[1] == "" then table.remove(lines, 1) end
    return table.concat(lines, "\n")
end
-- The page Challenges: its words, "[Challenges], Milestones", and what orange means there, "| 2 Legendary"; the words over
-- the columns; then its rows, a line each. A challenge's: "Win streak, 11: 5+ 10+ 15=20% 25! 50! | Zulgar 23!", its steps, those
-- reached with "+", the next one with how far he is, a Legendary one, or a figure that is one, with "!", and who has the most
-- of it where there are others. A Milestone's: "Warsong Gulch, 29 of 50: 2 of 5". "*" for the one on the stage.
local ORANGE = 0.5
local function Orange(text) return math.abs(text.color[2] - ORANGE) < 0.01 and text.color[3] < 0.01 end
local function Challenges(w)
    local parts = w.ns.ChallengesPage.Parts()
    if not parts.page:IsVisible() then return "none" end
    local first = Choices(parts.switch, ", ") .. (parts.legend:IsVisible() and " | " .. parts.legend.word.text or "")
    local heads = (parts.mine.shown and parts.mine.text or "") .. (parts.most.shown and " " .. parts.most.text or "")
    local lines = { first, heads ~= "" and heads or nil }
    local function Ends(row, words)
        if (row.lit == true) ~= (row.its == parts.shown) then words = words .. " half picked" end
        lines[#lines + 1] = words .. (row.lit and "*" or "")
    end
    for _, row in ipairs(parts.rows) do
        if row.shown and row:IsVisible() then
            local steps = {}
            for _, plate in ipairs(row.plates) do
                if plate.number.shown then
                    local words = plate.number.text .. (plate.reached and "+" or "")
                    if plate.share then words = words .. ("=%.0f%%"):format(plate.share * 100) end
                    if plate.fill.shown ~= (plate.share ~= nil and plate.share > 0) then words = words .. " half filled" end
                    steps[#steps + 1] = words .. (plate.orange and "!" or "")
                end
            end
            local words = row.name.text .. (row.figure.shown and ", " .. row.figure.text .. (Orange(row.figure) and "!" or "") or "")
                .. ": " .. table.concat(steps, " ")
            if row.who.shown then words = words .. " | " .. row.who.text .. " " .. row.most.text .. (Orange(row.most) and "!" or "") end
            if row.who.shown ~= row.most.shown then words = words .. " half a best one" end
            Ends(row, words)
        end
    end
    for _, row in ipairs(parts.lows) do
        if row.shown and row:IsVisible() then
            local many, lit = 0, 0
            for _, mark in ipairs(row.marks) do
                if mark.shown then many, lit = many + 1, lit + (mark.color[4] == 1 and 1 or 0) end
            end
            Ends(row, ("%s, %s: %d of %d"):format(row.name.text, row.far.text, lit, many))
        end
    end
    return table.concat(lines, "\n")
end
-- The one on its stage: "Win streak 11, 3 right now | Battlegrounds won in a row. | Dec 17 5+ | ... | 4 to go 15 | Legendary
-- 25! | How everyone is doing: 1. Zulgar Ironjaw 25!, 2. Odoba Madeup 11": its steps as in a row, each behind what stands
-- under it.
local function Challenge(w)
    local parts, words = w.ns.ChallengesPage.Parts(), {}
    local function Figure(text) return text.text .. (Orange(text) and "!" or "") end
    words[1] = parts.name.text .. (parts.figure.shown and " " .. Figure(parts.figure) or "")
        .. (parts.left.shown and ", " .. parts.left.text or "")
    words[2] = parts.tip.text
    for i, step in ipairs(parts.shown.feat.steps) do
        local cell, reached = parts.steps.cells[i], i <= parts.shown.reached
        local orange = Orange(cell.figure) or Tone(cell.figure) == Tone({ color = w.ns.Look.EMBER })
        words[#words + 1] = (cell.word.text ~= " " and cell.word.text .. " " or "") .. cell.figure.text
            .. (reached and "+" or "") .. (orange and "!" or "")
        if cell.figure.text ~= w.ns.Thousands(step) then words[#words] = words[#words] .. " of another step" end
        if Tone(cell.word) == GOLD ~= reached and not orange then words[#words] = words[#words] .. " half in gold" end
    end
    local others = {}
    for _, one in ipairs(parts.people) do
        if one.shown then others[#others + 1] = one.name.text .. " " .. Figure(one.figure) end
    end
    if parts.more.shown then others[#others + 1] = parts.more.text end
    if others[1] then words[#words + 1] = parts.here.text .. ": " .. table.concat(others, ", ") end
    if parts.here.shown ~= (others[1] ~= nil) then words[#words + 1] = "half a heading" end
    return table.concat(words, " | ")
end
-- Who stands on the stage of the page Guild: his rank (Block), "an emblem" where that of his class stands there in his place,
-- and what gets one hold of him (Contact).
local function PeopleStage(w)
    local parts = w.ns.GuildPage.Parts()
    local contact = Contact(parts.contact)
    return Block(parts.block) .. (parts.crest.shown and " | an emblem" or "") .. (contact ~= "" and " | " .. contact or "")
end

-- The alert: "Zulgar +1 | queued for | Warsong Gulch | [Ask to join]", with "Call to Arms" after the battleground where it
-- says so; several names without their colors: "Zulgar, Velka +2"; "none" while there is none; "!" at the end of what is
-- Legendary, by its edge.
local function Alert(w)
    local frame = w.ns.Alerts.Parts().frame
    if not (frame and frame.shown) then return "none" end
    local words = { Plain(frame.name.text) .. (frame.more.shown and " " .. frame.more.text or ""), frame.what.text }
    if frame.field.shown then words[#words + 1] = frame.field.text end
    if frame.called and frame.called.shown then words[#words + 1] = frame.called.text end
    if frame.chip.shown then words[#words + 1] = Button(frame.chip) end
    -- The painting of a battleground, or of the world with some night over it.
    local world = w.ns.Art.Face("world").file
    if not frame.painting.whole[1].shown then words[#words + 1] = "no picture" end
    if frame.dusk.shown ~= (frame.painting.whole[1].file == world) then words[#words + 1] = "half a night" end
    -- At its left one picture: an emblem, or that of a challenge with its edge (Face); a build before 2.2.0 has emblems alone.
    local icon = frame.icon
    if icon and (icon.shown ~= frame.edge.shown or icon.shown == frame.emblem.shown) then words[#words + 1] = "half a face" end
    return table.concat(words, " | ") .. (Orange(frame.field) and "!" or "")
end
-- What stands at the alert's left: "Icon-12", the emblem of a rank; "best", a challenge by its key, "best!" with the orange
-- edge of a Legendary step.
local function Face(w)
    local frame, Feats = w.ns.Alerts.Parts().frame, w.ns.Challenges
    if frame.emblem.shown then return tostring(Art(frame.emblem)) end
    local names, tone = {}, Tone(frame.edge)
    for number = 1, 200 do
        local feat = Feats.Number(number)
        if feat and (w.ns.Challenges.Icon or w.ns.ChallengesPage.Icon)(feat) == frame.icon.file then names[#names + 1] = feat.key end
    end
    return (names[1] and table.concat(names, " or ") or "a picture of nothing")
        .. (tone == LEGENDARY and "!" or tone == BRONZE and "" or " in the wrong color")
end

-- All the writing in view, line by line from the top, what stands on the stage before what stands at its right; what stands
-- in one line has a stroke between.
local function Page(w)
    local at, halves = Places(w), { {}, {} }
    for _, p in ipairs(at.pieces) do
        local r = p.r
        if r.kind == "FontString" and r.text and r.text ~= "" and p.seen and at.Alpha(r) > 0 then
            local rect = at.Rect(r)
            local half = halves[(rect[1] < 500 and rect[2] > 60) and 1 or 2]
            half[#half + 1] = { text = Plain(r.text), x = rect[1], y = (rect[2] + rect[4]) / 2 }
        end
    end
    local words = {}
    for _, half in ipairs(halves) do
        table.sort(half, function(a, b) return a.y < b.y end)
        local i = 1
        while i <= #half do
            local line, from = {}, half[i].y
            while half[i] and half[i].y - from < 7 do
                line[#line + 1] = half[i]
                i = i + 1
            end
            table.sort(line, function(a, b) return a.x < b.x end)
            for n, one in ipairs(line) do line[n] = one.text end
            words[#words + 1] = table.concat(line, " | ")
        end
    end
    return table.concat(words, "\n")
end

return { Page = Page, Round = Round, Color = Color, Tone = Tone, Last = Last, Art = Art, Plain = Plain, Record = Record,
    Meaning = Meaning, Block = Block, Person = Person, Filled = Filled, Tabs = Tabs, Newer = Newer, Menu = Menu,
    Choice = Choice, Choices = Choices, Button = Button, Facts = Facts, Fields = Fields, Others = Others, All = All,
    Heads = Heads, Pieces = Pieces, Words = Words, List = List, Piece = Piece, Whole = Whole, Wanted = Wanted,
    Kinds = Kinds, Sum = Sum, Match = Match, Price = Price, Gains = Gains, Shelf = Shelf, Ranks = Ranks, Signs = Signs,
    RankStage = RankStage, Rise = Rise, Card = Card, Macros = Macros, Over = Over, Picked = Picked, Macro = Macro,
    Asked = Asked, Settings = Settings, Told = Told, Profiles = Profiles, Box = Box,
    Gear = Gear, Steps = Steps, Slot = Slot, Goal = Goal, Feet = Feet, Doll = Doll, Career = Career, Climb = Climb,
    Field = Field, Rewards = Rewards, Places = Seats, Weeks = Weeks, Crews = Crews, Crew = Crew, Contact = Contact,
    Groups = Groups, Fellows = Fellows, GroupsStage = GroupsStage, People = People, PeopleStage = PeopleStage,
    Challenges = Challenges, Challenge = Challenge, Latest = Latest, Alert = Alert, Face = Face }
