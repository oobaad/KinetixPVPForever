local _, ns = ...
if not ns.NAME then return end

-- The screen for a new rank. It has the whole window to itself: he roars before a great medal and the cloth of his side,
-- with what the rank lets him buy on him, and beside him are its number, its title and each of those pieces with what it
-- takes. When it comes is told by NewRank.lua. A click closes it, or Escape: then the window is gone again, or on the page
-- it was on. In a fight it is in the way: it goes, and where he hardly had the time to see it, it comes again after that.
-- Where the game has let the addon write nothing of it in the guild's chat, a button here puts that line into the chat's
-- field (Wins.lua).
-- here.rank: the rank.

local NewRankPage = {}
ns.NewRankPage = NewRankPage
local W, Look, Style, Art, Game, Character, PvpGear = ns.W, ns.Look, ns.Style, ns.Art, ns.Game, ns.Character, ns.PvpGear
local NIGHT = Style.NIGHT

local STAGE = { x = 330, y = 538, high = 402, wide = 700 }  -- where he stands, and how much of the window he has
-- The cloth is a tall banner of the game's, COLUMNS by ROWS dots. Only what is between FROM and TO is drawn, without its
-- gold hems, and of its height what is between HEAD and END; the plain cloth at either side of that is drawn out over the
-- rest, so much of the whole (HEM). So much of it is laid over it again as light.
local COLUMNS, ROWS, FROM, TO, HEAD, END, HEM, BRIGHTER = 341, 506, 57, 287, 102, 482, 0.15, 0.5
-- The night over it: at its left, at its top, at its right, in all the rest of the window, and at its foot: where, how
-- large, which way it goes, and how dark from there to there.
local DARK = { { 0, 0, 70, Look.HIGH, "HORIZONTAL", 0.85, 0 }, { 0, 0, Look.WIDE, 100, "VERTICAL", 0, 1 },
    { 530, 0, 171, Look.HIGH, "HORIZONTAL", 0, 1 }, { 700, 0, Look.WIDE - 700, Look.HIGH, "HORIZONTAL", 1, 1 },
    { 0, 370, 700, 138, "VERTICAL", 0.94, 0 }, { 0, 508, 700, 92, "VERTICAL", 1, 0.94 } }
local MEDAL, ACROSS, DOWN = 262, 289, 252           -- the medal's middle, over him, and how large it is, to either side
local DUSK, DEEP, RIM = 500, 0.9, 4                 -- the night at his side, where the words are: from there on, how dark,
                                                    -- and not over the window's edge
local LEFT, RIGHT = 590, 1016                       -- where they begin, and end
local SIGN, NUMBER, RANK = 84, 84, 150              -- how large the insignia is, the number's left, the line of both
local TITLE, LARGE, LEAST = 226, 84, 34             -- the middle of the title, how large it is, and how small it may get
local PIECES, STEP, SIZE, NAME = 306, 66, 44, 58    -- the first piece, from one to the next, its picture, and its name
local BUTTON = { 158, 32 }
local ARMS = { onehand = true, twohand = true }
local LIGHT, HEART = { 1, 0.75, 0.40 }, { 1, 0.50, 0.18 }   -- the light in the medal, and around it
-- When the medal, the words and the pieces come, and how long each of them takes, in seconds; how much larger the medal is
-- at first.
local COMING, LARGER = { { 0, 0.4 }, { 0.35, 0.35 }, { 0.8, 0.4 } }, 0.22
local BRIEF = 4                                     -- in view for less than that, it comes again after the fight

local ground, ring, click, over = {}, nil, nil, nil
local rooms, pens = {}, {}                          -- of the medal, the words and the pieces
local since                                         -- since when it is in view
local passed = 0                                    -- how long it has been coming

------------------------------------------------------------------ what is behind him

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

local function Cloth(window)
    local wide, side = STAGE.wide, STAGE.wide * HEM
    local parts = { { FROM, TO, side, wide - 2 * side }, { FROM - 4, FROM, 0, side }, { TO, TO + 4, wide - side, side } }
    for _, its in ipairs(parts) do
        for sub = -7, -6 do
            local part = Look.Piece(window, Art.Side().cloth, "BACKGROUND", sub, its[1] / COLUMNS, its[2] / COLUMNS,
                HEAD / ROWS, END / ROWS)
            if sub == -6 then
                part:SetBlendMode("ADD")
                part:SetAlpha(BRIGHTER)
            end
            Look.Place(part, its[3], 0, its[4], Look.HIGH)
            ground[#ground + 1] = part
        end
    end
    local shine, floor = Look.Glow(window, "BACKGROUND", -5, Art.Side().light, 0.26),
        Look.Glow(window, "BACKGROUND", 0, Art.Side().floor, 0.34)
    Look.Around(shine, wide / 2, 243, 250)
    Look.Around(floor, STAGE.x, STAGE.y - 1, 180, 33)
    ground[#ground + 1], ground[#ground + 2] = shine, floor
    for i, its in ipairs(DARK) do
        local dark = Look.Shade(window, "BACKGROUND", i < 5 and i - 5 or -1, its[5], NIGHT, its[6], NIGHT, its[7])
        Look.Place(dark, its[1], its[2], its[3], its[4])
        ground[#ground + 1] = dark
    end
end

function NewRankPage.Make(window)
    Cloth(window)
    local medal, side = Look.Room(window, 1), Game.Alliance() and Art.Side() or nil
    Look.Around(Look.Glow(medal, "BACKGROUND", 1, side and side.shine or HEART, 0.6), STAGE.x, MEDAL, 255)
    ring = Look.Piece(medal, Art.MEDAL, "BACKGROUND", 2)
    ring:SetAlpha(0.9)
    Look.Around(Look.Glow(medal, "BACKGROUND", 3, side and side.light or LIGHT, 0.5), STAGE.x, MEDAL - 20, 150)

    -- Over him: the night his hand goes into, and all that is written.
    over = Look.Room(window, 12)
    local dusk = Look.Shade(over, "BACKGROUND", 0, "HORIZONTAL", NIGHT, 0, NIGHT, DEEP)
    local high = Look.HIGH - 2 * RIM
    Look.Place(dusk, DUSK, RIM, STAGE.wide - DUSK, high)
    Look.Place(Look.Flat(over, "BACKGROUND", 0, NIGHT, DEEP), STAGE.wide, RIM, Look.WIDE - STAGE.wide - RIM, high)
    click = CreateFrame("Button", nil, over)
    click:SetAllPoints(over)
    click:RegisterForClicks("AnyUp")
    ns.Grip(click)
    ns.Script(click, "OnClick", function() NewRankPage.Close() end)
    rooms = { medal, Look.Room(over, 2), Look.Room(over, 2) }
    for i = 2, 3 do pens[i] = ns.Pen.New(rooms[i]) end
end

------------------------------------------------------------------ what is written

function NewRankPage.Left(here)
    local wear, empty = ns.RanksPage.Wear(here.rank, here.rank)
    return { x = STAGE.x, y = STAGE.y, high = STAGE.high, wide = STAGE.wide, wear = wear, empty = empty, bare = true }
end

-- What the rank lets him buy, piece under piece, each with what it takes but for the rank; of the weapons the one he would
-- hold.
local function Pieces(pen, rank)
    local list = ns.RanksPage.Unlocks(rank)
    for i = 1, list[1] and ARMS[list[1].kind] and 1 or #list do
        local one, x, y, wide = list[i], LEFT + NAME, PIECES + (i - 1) * STEP, RIGHT - LEFT - NAME
        if one.id then
            pen:Item(one.id, LEFT, y, SIZE)
            pen:Spot(LEFT, y, SIZE, SIZE, { Click = NewRankPage.Close, Tip = function()
                return PvpGear.Tell(one, ns.HonorGear.Seller(Character.Place(one.id)))
            end })
            pen:Text(Character.Short(one.id), "LEFT", x, y + SIZE * 0.27, Style.NAME, Style.Item(one.id), { wide = wide })
            if one.mine then
                pen:Text(Character.Wears(one.id) and W.WORN or W.HIS, "LEFT", x, y + SIZE * 0.8, Style.LINE, Style.DIM)
            else
                local takes = {}
                for _, part in ipairs(PvpGear.Whole(one)) do
                    if part.what ~= "rank" then takes[#takes + 1] = part end
                end
                ns.ItemValues.Price(pen, takes, x, y + SIZE * 0.8, Style.LINE)
            end
        else
            pen:Icon(one.icon, LEFT, y, SIZE, { tone = Style.BRONZE })
            pen:Text(one.words, "LEFT", x, y + SIZE / 2, Style.NAME, nil, { wide = wide })
        end
    end
end

function NewRankPage.Draw(here)
    local pen, rank = pens[2], here.rank
    local name, words, offer = Game.RankName(rank), W.RANK:format(rank), ns.Wins.After((ns.News.RankLine(rank)))
    pen:Start()
    pen:Piece(Art.Emblem(rank), LEFT + 30 - SIGN / 2, RANK - SIGN / 2, SIGN, SIGN)
    if name ~= words then pen:Text(words, "LEFT", LEFT + NUMBER, RANK + 2, Style.TITLE) end
    pen:Text(name, "LEFT", LEFT, TITLE, LARGE, Style.GOLD, { wide = RIGHT - LEFT, least = LEAST })
    if offer then
        pen:Button(offer.button, RIGHT - BUTTON[1], RANK + 2 - BUTTON[2] / 2, BUTTON[1], BUTTON[2], { lit = true,
            Click = function()
                Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
                offer.Press()
            end, Tip = offer.Tell })
    end
    pen:Done()
    pen = pens[3]
    pen:Start()
    Pieces(pen, rank)
    pen:Done()
end

------------------------------------------------------------------ as it comes, and goes

function NewRankPage.Show(on)
    for _, its in ipairs(ground) do its:SetShown(on) end
    rooms[1]:SetShown(on)
    over:SetShown(on)
end

-- For a rank he has just come to.
function NewRankPage.Open(rank)
    if ns.InView() == "rise" then
        ns.Menu.At().here.rank = rank
        ns.Redraw()
    else
        local open = ns.IsOpen()
        ns.Page("rise", nil, { rank = rank })
        if open then ns.Figure.Act(ns.Moves.Rank()) end
    end
    since, passed = GetTime(), 0
    Step(nil, 0)
    ns.Script(click, "OnUpdate", Step)
    Look.Sound(ns.NewRank.SOUND, "rank")
end

-- By a click, or Escape: the window closes too, where it came for this alone. Whether it was there.
function NewRankPage.Close()
    if ns.InView() ~= "rise" then return false end
    if ns.Menu.Before() then
        ns.Menu.Back()
        ns.Redraw()
    else
        ns.Close()
    end
    return true
end

-- A loading screen, and a fight: it is over, and hardly seen it comes again.
ns.On({ "LOADING_SCREEN_ENABLED", "PLAYER_REGEN_DISABLED" }, function()
    if ns.InView() ~= "rise" then return end
    if GetTime() - since < BRIEF then ns.char.rise = ns.Menu.At().here.rank end
    NewRankPage.Close()
end)

ns.Pages.Add(NewRankPage, { key = "rise", alone = true })

-- For the tests: its pieces.
function NewRankPage.Parts() return { ring = ring, rooms = rooms, click = click } end
