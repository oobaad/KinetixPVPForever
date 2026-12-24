local _, ns = ...

-- The window: along its top the menu that leads to its pages (Tabs.lua); under that at its left the stage with the character
-- (Stage.lua, Hero.lua, Figure.lua), which shows whatever is picked, and at its right the page in view. It stands in the
-- middle of the screen until it is dragged elsewhere, by any part of it that is not there to be dragged itself. It is built
-- once and only shown and hidden after.

local Look, Art = ns.Look, ns.Art
local EDGE, FIGURE = 8, 9                           -- how far above the window its edge and the figure stand
-- The pages by their keys. Three of them are over others: "field", a battleground's or a dungeon's own, over the Summary;
-- "mount", which the button at his feet opens; and "rise", the screen for a new rank, which takes the menu's place too. The
-- half for dungeons and raids has some of its own in their place.
local PVE = { summary = "Overview", history = "Journal", attune = "Attune", career = "Deeds" }
local PAGES = { summary = "Summary", field = "Field", history = "Days", ranks = "Ranks", career = "Career",
    challenges = "Challenges", macros = "Macros", gear = "Gear", groups = "Groups", people = "People", settings = "Settings",
    mount = "Stable", rise = "Rise" }
-- The order they are made in: the same each time, as of two pieces of one height the game draws the older one first.
local ORDER = { "Summary", "Overview", "Field", "Days", "Journal", "Attune", "Ranks", "Career", "Deeds", "Challenges",
    "Macros", "Gear", "Stable", "Groups", "People", "Settings", "Rise" }
local frame
local moving = false                                -- whether the mouse is dragging it
local seen                                          -- the page in view, by its key; nil while the window is closed

------------------------------------------------------------------ its edge

-- The game's thin metal all round: a corner, turned over for the other three, and between them as many pieces of its lines
-- as it takes, each a little over the one before. So far each stands outside the window.
local SIDE, OVERHANG, WIDE, HIGH, PIECE = 13.5, 6.5, 95, 100, 128
local function Edge(level)
    local room, across, down = Look.Room(frame, level), Look.WIDE, Look.HIGH
    for _, right in ipairs({ false, true }) do
        for _, top in ipairs({ false, true }) do
            local a, c = right and 1 or 0, top and 1 or 0
            local corner = Look.Piece(room, Art.CORNER, "BORDER", 1, a, 1 - a, c, 1 - c)
            local x, y = right and across - WIDE + SIDE or -SIDE, top and -OVERHANG or down - HIGH + OVERHANG
            Look.Place(corner, x, y, WIDE, HIGH)
        end
    end
    local x, last = WIDE - SIDE - 1, across - WIDE + SIDE
    while x < last do
        local long = math.min(PIECE, last + 1 - x)
        Look.Place(Look.Piece(room, Art.FOOT, "BORDER", 0, 0, long / PIECE), x, down - HIGH + OVERHANG, long, HIGH)
        Look.Place(Look.Piece(room, Art.FOOT, "BORDER", 0, 0, long / PIECE, 1, 0), x, -OVERHANG, long, HIGH)
        x = x + long - 1
    end
    local y, foot = HIGH - OVERHANG - 1, down - HIGH + OVERHANG
    while y < foot do
        local long = math.min(PIECE, foot + 1 - y)
        Look.Place(Look.Piece(room, Art.POST, "BORDER", 0, 0, 1, 0, long / PIECE), -SIDE, y, WIDE, long)
        Look.Place(Look.Piece(room, Art.POST, "BORDER", 0, 1, 0, 0, long / PIECE), across - WIDE + SIDE, y, WIDE, long)
        y = y + long - 1
    end
end

------------------------------------------------------------------ Escape

-- Escape closes the window. The window hears the keyboard for that, and must hand every other key on to the game.
-- Telling the game to hand keys on, or not, is forbidden in a fight: nothing changes then.
local function Pass(on)
    if not ns.InFight() then frame:SetPropagateKeyboardInput(on) end
end

-- The window listens only while keys are sure to go on to the game after it.
local function Listen()
    Pass(true)
    frame:EnableKeyboard(frame:GetPropagateKeyboardInput() == true)
end

-- Out of a fight the Escape press ends here. In a fight no addon may hold a key back, so the press also goes on to
-- the game, which stops a cast or clears the target as it always does. What is written into a field is the field's; and a
-- question that was asked is answered by it, and the window stays.
local function KeyDown(_, key)
    if Look.Writing() then return end
    if key == "ESCAPE" then
        Pass(false)
        if not (ns.Ask.Close() or ns.Rise.Close()) then frame:Hide() end
        -- From the next frame on every key is the game's again.
        ns.After(0, function() Pass(true) end)
    else
        Pass(true)
    end
end

------------------------------------------------------------------ where it stands

-- How large it may be, as a share of its first size: of these what the screen has room for.
local SIZES, LEAST = { 0.9, 1, 1.15 }, 0.5
local OUT = 7                                       -- so far its edge stands out of it
local function Most()
    local wide, high = UIParent:GetSize()
    return math.min(wide / (Look.WIDE + 2 * OUT), high / (Look.HIGH + 2 * OUT))
end
function ns.Sizes()
    local list, most = {}, Most()
    for _, size in ipairs(SIZES) do if size <= most then list[#list + 1] = size end end
    return list
end
-- The one he picked, or the nearest to that there is; on a screen too small for any of them, as large as there is room for.
function ns.Size()
    local wanted, found = ns.db and ns.db.scale or 1, nil
    for _, size in ipairs(ns.Sizes()) do
        if not found or math.abs(size - wanted) < math.abs(found - wanted) then found = size end
    end
    return found or math.max(LEAST, math.floor(Most() * 20) / 20)
end

-- As large as he has it, in the middle of the screen, or as far from there as it was dragged. The game counts that in the
-- window's own units, which grow with it.
local function Stand()
    local place, size = ns.char and ns.char.place, ns.Size()
    frame:SetScale(size)
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", place and place[1] / size or 0, place and place[2] / size or 0)
end
-- size: he has picked this one; without it the screen has changed, or where it stands.
function ns.Resize(size)
    if size then ns.db.scale = size ~= 1 and size or nil end
    if frame then Stand() end
end

local function Let()
    if not moving then return end
    moving = false
    frame:StopMovingOrSizing()
    local x, y = frame:GetCenter()
    local midX, midY = UIParent:GetCenter()
    local size = frame:GetScale()
    if x and midX then ns.char.place = { math.floor(x * size - midX + 0.5), math.floor(y * size - midY + 0.5) } end
    -- The game would keep its place too, and set it there before the log is loaded.
    frame:SetUserPlaced(false)
    Stand()
end

-- The window itself, and each piece in it that takes the mouse for its tooltip (Look.Tip): dragged, it all moves. A piece
-- that stands elsewhere, as the button of the alert does (Call.lua), moves nothing.
function ns.Grip(piece)
    piece:RegisterForDrag("LeftButton")
    ns.Script(piece, "OnDragStart", function()
        local its = piece
        while its and its ~= frame do its = its:GetParent() end
        if not its then return end
        moving = true
        frame:StartMoving()
    end)
    ns.Script(piece, "OnDragStop", Let)
end

------------------------------------------------------------------ the window

-- Hidden with the whole interface it is not closed (aside): it comes back on the page it was on.
local aside = false

-- What goes with it as it is closed.
local function Closed()
    aside = false
    ns.Gear.Off()
    ns.Settings.Off()
    ns.Macros.Off()
    ns.Ranks.Off()
    ns.People.Off()
    ns.Groups.Off()
    ns.Stable.Pick(false)
    ns.Rise.Off()
    ns.Ask.Close()
    ns.char.tab, seen = nil, nil
end

local function Make()
    local f = CreateFrame("Frame", "KinetixPVPForeverFrame", UIParent)
    f:Hide()
    frame = f
    f:SetSize(Look.WIDE, Look.HIGH)
    Stand()
    f:SetFrameStrata("MEDIUM")
    f:SetToplevel(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    ns.Grip(f)

    local level = f:GetFrameLevel()
    ns.Hero.Make(f)
    for _, name in ipairs(ORDER) do ns[name].Make(f) end
    ns.Tabs.Make(f)
    Edge(EDGE)
    ns.Figure.Make(f, level + FIGURE)
    ns.Party.Make(f, level + FIGURE)

    ns.Script(f, "OnKeyDown", KeyDown)
    ns.Script(f, "OnShow", function()
        if aside then
            -- He as he is dressed by then.
            aside = false
            ns.Figure.Draw()
            return ns.Redraw()
        end
        -- Above any other window that stands in the same place.
        f:Raise()
        Listen()
        ns.Paths.Ask()
        ns.Locks.Ask()
        local new = ns.Rise.Picked()
        if not new then Look.Sound("IG_CHARACTER_INFO_OPEN") end
        ns.Tabs.Settle()
        ns.Tops()
        ns.Field.Pick(nil)
        ns.Days.Reset()
        ns.Journal.Reset()
        ns.Attune.Reset()
        ns.Challenges.Reset()
        ns.Figure.Open(new and ns.Moves.Rank())
        ns.Redraw()
    end)
    ns.Script(f, "OnHide", function()
        Let()
        aside = f:IsShown()
        if not aside then
            Look.Sound("IG_CHARACTER_INFO_CLOSE")
            Closed()
        end
        Look.Retell()
    end)
end

-- Everything drawn again from what the log holds now.
function ns.Redraw()
    if not ns.char then return end
    local picked = ns.Rise.Picked() and "rise" or ns.Stable.Picked() and "mount" or ns.Field.Picked() and "field"
        or ns.Tabs.Picked()
    -- What was asked on a page goes with it, and is not answered.
    if picked ~= seen then ns.Ask.Close() end
    seen = picked
    local wanted = ns.Pve() and PVE[picked] or PAGES[picked]
    local page = ns[wanted]
    for _, name in ipairs(ORDER) do ns[name].Show(name == wanted) end
    ns.Tabs.Turn(picked ~= "rise")
    ns.Tabs.Draw()
    page.Draw()
    ns.Stage.Set(page.Stage())
    Look.Retell()
end

-- With the whole interface hidden there is nothing to open or close.
function ns.Toggle()
    if not UIParent:IsShown() then return end
    if not frame then Make() end
    frame:SetShown(not frame:IsShown())
end
function ns.IsOpen() return frame ~= nil and frame:IsShown() end

-- Closed for good, also while the whole interface is hidden: the game tells nothing of it then.
function ns.Close()
    if not ns.IsOpen() then return end
    local inView = frame:IsVisible()
    frame:Hide()
    if not inView then Closed() end
end

-- The window open on one of its pages; on a game, by its entry's number in the history: there, in view and picked. As the
-- window opens, the history forgets the game it was on.
local function Up()
    if not ns.IsOpen() then ns.Toggle() end
end
function ns.Page(key)
    -- As the window opens it leaves a half he has turned off (Tabs.Settle); what leads there still does.
    local side = ns.Tabs.Side()
    Up()
    ns.Tabs.Turned(side)
    ns.Tabs.Open(key)
    ns.Redraw()
end
function ns.Open(number)
    Up()
    ns.Tabs.Turned("pvp")
    ns.Days.Find(number)
    ns.Page("history")
end

------------------------------------------------------------------ keeping it in step

-- What the log holds has changed: drawn again while in view (and on showing, while not).
function ns.Again()
    if ns.IsOpen() then ns.Redraw() end
end
ns.OnChange(ns.Again)

-- What the pages show besides: honor spent, a reputation, what he wears, carries and has learned, the game's macros, bars,
-- keys and settings, the names of items, which come later. Often many of these come at once: it is drawn once for them.
ns.On({ "CURRENCY_DISPLAY_UPDATE", "UPDATE_FACTION", "UPDATE_MACROS", "SPELLS_CHANGED", "PLAYER_EQUIPMENT_CHANGED",
    "BAG_UPDATE_DELAYED", "GET_ITEM_INFO_RECEIVED", "ITEM_DATA_LOAD_RESULT", "ACTIONBAR_SLOT_CHANGED", "UPDATE_BINDINGS",
    "CVAR_UPDATE", "ACTIVE_TALENT_GROUP_CHANGED", "QUEST_LOG_UPDATE", "QUEST_DATA_LOAD_RESULT" },
        function() ns.Soon(ns.Again) end)

-- Built on the way into the world, where no fight is on, so the first press only has to show it.
ns.On({ "PLAYER_ENTERING_WORLD" }, function()
    if not frame and not ns.InFight() then Make() end
end)

-- Another screen, or the interface in another size, may leave it less room.
ns.On({ "DISPLAY_SIZE_CHANGED", "UI_SCALE_CHANGED" }, function() ns.Soon(ns.Resize) end)

-- A fight beginning or ending changes what the window may ask of the keyboard.
ns.On({ "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED" }, function()
    if frame then Listen() end
end)
