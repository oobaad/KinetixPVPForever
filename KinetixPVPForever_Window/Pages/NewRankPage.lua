local _, ns = ...
if not ns.NAME then return end

-- The screen for a new rank. It has the whole window to itself: he roars before a great medal, with what the rank lets him
-- buy on him, and beside him are its number, its title and each of those pieces with what it takes. When it comes is told
-- by NewRank.lua. A click closes it, or Escape: then the window is gone again, or on the page it was on. In a fight it is in
-- the way: it goes, and where he hardly had the time to see it, it comes again after that. Where the game has let the addon
-- write nothing of it in the guild's chat, a button here puts that line into the chat's field (Wins.lua).

local NewRankPage = {}
ns.NewRankPage = NewRankPage
local W, Look, Art, Game = ns.W, ns.Look, ns.Art, ns.Game

local STAGE = { x = 330, y = 538, high = 402, wide = 700 }  -- where he stands, and how much of the window he has
local MEDAL, ACROSS, DOWN = 262, 289, 252           -- the medal's middle, over him, and how large it is, to either side
local TOP = 90                                      -- the night over it, so far down
local DARK, NIGHT = 500, 0.9                        -- the night at his side, where the words are: from there on, how dark
local LEFT = 590                                    -- where they begin
local SIGN, SIGN_HIGH, NUMBER, RANK = 30, 84, 84, 150   -- the insignia's middle, its size; the number's left; their line
local TITLE, TALL, LEAST = 226, 84, 34              -- the middle of the title, how large it is, and how small it may get
local PIECES, STEP, SIZE = 306, 66, 44              -- the first piece, from one to the next, the size of its picture
local LIGHT, HEART = { 1, 0.75, 0.40 }, { 1, 0.50, 0.18 }   -- the light in the medal, and around it
-- When the medal, the words and the pieces come, and how long each of them takes, in seconds; how much larger the medal is
-- at first.
local COMING, LARGER = { { 0, 0.4 }, { 0.35, 0.35 }, { 0.8, 0.4 } }, 0.22
local BRIEF = 4                                     -- in view for less than that, it comes again after the fight

local page, ring, sign, number, title, shelf, click, chip
local offer                                         -- what that button does (Wins.After)
local rooms = {}                                    -- of the medal, the words and the pieces
local shown, at                                     -- the one in view, and since when
local alone                                         -- whether the window is there for it alone
local passed = 0                                    -- how long it has been coming

------------------------------------------------------------------ the screen

local function Step(_, more)
    passed = passed + math.min(more, 0.1)
    local whole = true
    for i, its in ipairs(COMING) do
        local share = math.max(0, math.min(1, (passed - its[1]) / its[2]))
        rooms[i]:SetAlpha(share)
        whole = whole and share == 1
        if i == 1 then
            local k = 1 + LARGER * (1 - share) ^ 2
            Look.Around(ring, STAGE.x, MEDAL, ACROSS * k, DOWN * k)
        end
    end
    if whole then ns.Script(click, "OnUpdate", nil) end
end

function NewRankPage.Make(window)
    page = ns.Stage.Page(window)
    local dark = Look.Shade(page, "BACKGROUND", 0, "VERTICAL", Look.NIGHT, 0, Look.NIGHT, 1)
    Look.Place(dark, Look.RIM, Look.RIM, Look.WIDE - 2 * Look.RIM, TOP)
    local back, side = Look.Room(page, 0), Game.Alliance() and Art.Side() or nil
    Look.Around(Look.Glow(back, "BACKGROUND", 1, side and side.shine or HEART, 0.6), STAGE.x, MEDAL, 255)
    ring = Look.Piece(back, Art.MEDAL, "BACKGROUND", 2)
    ring:SetAlpha(0.9)
    Look.Around(Look.Glow(back, "BACKGROUND", 3, side and side.light or LIGHT, 0.5), STAGE.x, MEDAL - 20, 150)

    -- Over him: the night his hand goes into, and all that is written.
    local over, rim, last = page.caption, Look.METAL, STAGE.wide
    local dusk, high = Look.Shade(over, "BACKGROUND", 0, "HORIZONTAL", Look.NIGHT, 0, Look.NIGHT, NIGHT), Look.HIGH - 2 * rim
    Look.Place(dusk, DARK, rim, last - DARK, high)
    Look.Place(Look.Flat(over, "BACKGROUND", 0, Look.NIGHT, NIGHT), last, rim, Look.WIDE - rim - last, high)
    click = CreateFrame("Button", nil, over)
    click:SetAllPoints(over)
    click:RegisterForClicks("AnyUp")
    ns.Grip(click)
    ns.Script(click, "OnClick", function() NewRankPage.Close() end)
    local words, pieces = Look.Room(over, 2), Look.Room(over, 2)
    rooms = { back, words, pieces }
    sign, number = Look.Picture(words, nil, "ARTWORK"), Look.Write(words, Look.BIG, Look.CREAM)
    title = Look.Write(words, TALL, Look.GOLD)
    chip = Look.Chip(words, function()
        Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
        offer.Press()
    end, function() return offer and offer.Tell() end)
    shelf = ns.RanksPage.Shelf(pieces, function() NewRankPage.Close() end)
end

function NewRankPage.Draw()
    local name, words = Game.RankName(shown), W.RANK:format(shown)
    Look.Cut(sign, Art.Emblem(shown))
    Look.Around(sign, LEFT + SIGN, RANK, SIGN_HIGH / 2)
    Look.Say(number, words, "LEFT", LEFT + NUMBER, RANK + 2)
    number:SetShown(name ~= words)
    Look.Say(title, name, "LEFT", LEFT, TITLE, Look.RIGHT - LEFT, LEAST)
    offer = ns.Wins.After((ns.News.RankLine(shown)))
    chip:SetShown(offer ~= nil)
    if offer then chip.Put(offer.button, "RIGHT", Look.RIGHT, RANK + 2, { lit = true }) end
    shelf.Put(shown, LEFT, PIECES, Look.RIGHT, SIZE, STEP)
end

function NewRankPage.Stage()
    local wear, empty = ns.RanksPage.Wear(shown, shown)
    return { x = STAGE.x, y = STAGE.y, high = STAGE.high, wide = STAGE.wide, wear = wear, empty = empty }
end
function NewRankPage.Show(on) page.Turn(on) end

-- The rank whose screen is in view; nil for none.
function NewRankPage.Picked() return shown end

-- It goes with the window, and with another page picked. By itself: the window closes too, where it came for this alone.
-- Whether there was one.
function NewRankPage.Off() shown = nil end
function NewRankPage.Close()
    if not shown then return false end
    shown = nil
    if alone then ns.Close() else ns.Redraw() end
    return true
end

------------------------------------------------------------------ as it comes, and goes

-- For a rank he has just come to.
function NewRankPage.Open(rank)
    alone = not ns.IsOpen() or shown ~= nil and alone
    shown, at, passed = rank, GetTime(), 0
    if ns.IsOpen() then ns.Figure.Act(ns.Moves.Rank()) else ns.Toggle() end
    ns.Redraw()
    Step(nil, 0)
    ns.Script(click, "OnUpdate", Step)
    Look.Sound(ns.NewRank.SOUND, "rank")
end
-- A loading screen, and a fight: it is over, and hardly seen it comes again.
ns.On({ "LOADING_SCREEN_ENABLED", "PLAYER_REGEN_DISABLED" }, function()
    if not shown then return end
    if GetTime() - at < BRIEF then ns.char.rise = shown end
    NewRankPage.Close()
end)

ns.Pages.Add(NewRankPage, { key = "rise", over = 3, alone = true })

-- Its pieces, for the tests.
function NewRankPage.Parts()
    return { page = page, ring = ring, sign = sign, number = number, title = title, pieces = shelf, click = click,
        chip = chip, rooms = rooms, waits = ns.char and ns.char.rise, shown = shown }
end
