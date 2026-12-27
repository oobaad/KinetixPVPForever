-- What stands outside the window of KinetixPVPForever, read back in words from its pieces: the alert, and the card after a
-- game or a run. What is wrong with the pieces themselves is told in the same words: "half a picture", "in the wrong color".
-- Besides, what comes over the window, by the words the player sees there (seen.lua): the question before one click changes
-- much, and the screen for a new rank. The window's pages are read by seen.lua alone.
-- usage (from the project's folder): local Read = dofile("tests/read_cards.lua"); Read.Alert(w), w being the made-up game

local ATLAS, Seen = dofile("tests/atlas.lua"), dofile("tests/seen.lua")
-- To the nearest whole number; a half, which may come out a hair less, up.
local function Round(x) return math.floor(x + 0.500001) end
-- A piece's color as the six digits one writes a color with.
local function Tone(r) return ("%02x%02x%02x"):format(Round(r.color[1] * 255), Round(r.color[2] * 255), Round(r.color[3] * 255)) end
-- The colors by their names (Look.lua).
local GOLD, BRIGHT, CREAM, WHITE = "ffd27d", "ffdf9a", "f6ecd9", "ffffff"
local GREEN, RED, LEGENDARY, BRONZE = "73e073", "ff7361", "ff8000", "8a6a43"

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

-- A card's button: "[Invite]" where it is lit, "(Invite)" where it can not be clicked.
local function Button(chip)
    local its = chip.lit and "[" .. chip.text.text .. "]" or chip.text.text
    if ((chip.alpha or 1) < 1) ~= (chip.mouse == false) then its = its .. " half dim" end
    if not chip.tone and (chip.lit == true) ~= (Tone(chip.text) == BRIGHT) and Tone(chip.text) ~= WHITE then
        its = its .. " in the wrong color"
    end
    return (chip.alpha or 1) < 1 and "(" .. its .. ")" or its
end

------------------------------------------------------------------ the card after a game or a run

local TITLES = { Victory = GREEN, Defeat = RED, Cleared = GREEN }

-- "Victory 3–1 / Warsong Gulch, 7 in a row* | Honor 398 | Rank Points 100* | 1,160 / 1,950 | 760 to Marshal | Grats [Say]":
-- how it ended and where, then each figure, "*" for a best one in gold, the rank's bar and what is under it, what was
-- looted, and the lines at its foot with their buttons; "" while there is none.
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
            words[#words + 1] = Seen.Plain(line.words.text) .. (line.chip.shown and " " .. Button(line.chip) or "")
        end
        if line.words.shown ~= line.rule.shown or line.chip.shown and not line.words.shown then words[#words + 1] = "half a line" end
    end
    return table.concat(words, " | ")
end
-- Its bar, from where to where it is filled, and its brighter part, in the rank's points, of which there are so many:
-- "0-1160, 1060-1160".
local LEFT, LONG = 19, 402
local function Filled(w, need)
    local bar = w.ns.ResultCard.Frame().bar
    local function Span(fill)
        if not fill.shown then return "none" end
        local from = (fill.points[1][4] - LEFT) / LONG * need
        return ("%d-%d"):format(Round(from), Round(from + fill.width / LONG * need))
    end
    return Span(bar.fill) .. ", " .. Span(bar.part)
end

------------------------------------------------------------------ the alert

-- "Zulgar +1 | queued for | Warsong Gulch | [Ask to join]", with "Call to Arms" after the battleground where it says so;
-- several names without their colors: "Zulgar, Velka +2"; "none" while there is none; "!" at the end of what is Legendary, by
-- its edge.
local function Orange(text) return math.abs(text.color[2] - 0x80 / 255) < 0.01 and text.color[3] < 0.01 end
local function Alert(w)
    local frame = w.ns.Alerts.Parts().frame
    if not (frame and frame.shown) then return "none" end
    local words = { Seen.Plain(frame.name.text) .. (frame.more.shown and " " .. frame.more.text or ""), frame.what.text }
    if frame.field.shown then words[#words + 1] = frame.field.text end
    if frame.called and frame.called.shown then words[#words + 1] = frame.called.text end
    if frame.chip.shown then words[#words + 1] = Button(frame.chip) end
    -- The painting of a battleground, or of the world with some night over it.
    local world, painting = w.ns.Art.Face("world").file, frame.painting.whole or frame.painting
    if not painting[1].shown then words[#words + 1] = "no picture" end
    if frame.dusk.shown ~= (painting[1].file == world) then words[#words + 1] = "half a night" end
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

------------------------------------------------------------------ what comes over the window

local function InALine(words) return (words:gsub("\n", " | ")) end
-- The question, what it is about, and its buttons: "Replace all? | Charge, 1 | … | Replace all | Cancel"; "" for none.
local function Asked(w)
    local parts = w.ns.Dialog.Parts()
    return parts.room and parts.room:IsVisible() and InALine(Seen(w, parts.plate).All()) or ""
end
-- The screen for a new rank: "Rank 12 | General | Champion's Greatsword | …"; "none" while it is not there.
local function Rise(w)
    if not w.ns.IsOpen() or w.ns.InView() ~= "rise" then return "none" end
    return InALine(Seen(w).All())
end
-- All that is written in the window under its menu: what stands at the left, then the list.
local function Page(w)
    local at = Seen(w)
    return at.Left() .. "\n" .. at.Right()
end
-- Where he is: "pvp history", the tab and the page; "closed". And the menu's word that is lit: "History".
local function Where(w)
    return w.ns.IsOpen() and w.ns.Menu.Side() .. " " .. tostring(w.ns.InView()) or "closed"
end
local function Lit(w) return Seen(w).Menu():match("%[(.-)%]") or "none" end

return { Round = Round, Tone = Tone, Art = Art, Plain = Seen.Plain, Button = Button, Card = Card, Filled = Filled, Alert = Alert,
    Face = Face, Asked = Asked, Rise = Rise, Page = Page, Where = Where, Lit = Lit, Seen = Seen }
