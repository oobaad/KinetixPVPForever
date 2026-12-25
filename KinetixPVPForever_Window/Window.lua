local _, ns = ...
if not ns.NAME then return end

-- The window: along its top the menu that leads to its pages (Tabs.lua); under that at its left the stage with the character
-- (Stage.lua, Backdrop.lua, Figure.lua), which shows whatever is picked, and at its right the page in view. It stands in the
-- middle of the screen until it is dragged elsewhere, by any part of it that is not there to be dragged itself. It is built
-- once and only shown and hidden after.

local Window = {}
ns.Window = Window
local Look, Controls, Art, Pages, Tabs = ns.Look, ns.Controls, ns.Art, ns.Pages, ns.Tabs
local EDGE, FIGURE = 8, 9                           -- how far above the window its edge and the figure stand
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
    if Controls.Writing() then return end
    if key == "ESCAPE" then
        Pass(false)
        if not (ns.Dialog.Close() or ns.NewRankPage.Close()) then frame:Hide() end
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
function Window.Sizes()
    local list, most = {}, Most()
    for _, size in ipairs(SIZES) do if size <= most then list[#list + 1] = size end end
    return list
end
-- The one he picked, or the nearest to that there is; on a screen too small for any of them, as large as there is room for.
function Window.Size()
    local wanted, found = ns.db and ns.db.scale or 1, nil
    for _, size in ipairs(Window.Sizes()) do
        if not found or math.abs(size - wanted) < math.abs(found - wanted) then found = size end
    end
    return found or math.max(LEAST, math.floor(Most() * 20) / 20)
end

-- As large as he has it, in the middle of the screen, or as far from there as it was dragged. The game counts that in the
-- window's own units, which grow with it.
local function Stand()
    local place, size = ns.char and ns.char.place, Window.Size()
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
-- that stands elsewhere, as the button of the alert does (Alerts.lua), moves nothing.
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
    Pages.Uncover()
    Pages.Call("Off")
    ns.Dialog.Close()
    ns.PageTotals.Forget()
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
    ns.Backdrop.Make(f)
    Pages.For(f)
    Tabs.Make(f)
    Edge(EDGE)
    ns.Figure.Make(f, level + FIGURE)
    ns.Party.Make(f, level + FIGURE)
    ns.MountButton.Make(f)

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
        ns.Upgrades.Ask()
        ns.Lockouts.Ask()
        local new = ns.NewRankPage.Picked()
        if not new then Look.Sound("IG_CHARACTER_INFO_OPEN") end
        ns.Settle()
        ns.ScrollPane.Tops()
        Pages.Call("Reset")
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
    if not (ns.char and frame) then return end
    local its = Pages.Over() or Pages.Get(Tabs.Picked())
    -- What was asked on a page goes with it, and is not answered.
    if its.key ~= seen then ns.Dialog.Close() end
    seen = its.key
    Pages.Show(its)
    Tabs.Turn(not its.alone)
    Tabs.Draw()
    its.page.Draw()
    ns.Stage.Set(its.page.Stage())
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

------------------------------------------------------------------ what leads into it

-- The page in view, by its key; nil while the window is closed.
function ns.InView() return seen end

-- The window open on one of its pages, by its key, of a half ("pvp" or "pve") or of the one in view; Pick(its): what is
-- picked there, once the page is made. The half is turned to before it opens, as what he does then goes by that (Moves.lua);
-- and once more after that, as it leaves a half he has turned off (ns.Settle): what leads there still does. As the window
-- opens, the pages forget what was picked: that comes last.
function ns.Page(key, side, Pick, its)
    side = side or Tabs.Side()
    Tabs.Turned(side)
    if not ns.IsOpen() then
        ns.char.tab = key                -- so that it opens on that page, and makes no other for a moment
        ns.Toggle()
    end
    Tabs.Turned(side)
    Tabs.Open(key)
    if Pick and frame then
        Pages.Made(Pages.Get(key).page)
        Pick(its)
    end
    ns.Redraw()
end
local function Half(pve) return pve and "pve" or "pvp" end
function ns.OpenGame(number) ns.Page("history", "pvp", ns.HistoryPvp.Find, number) end
function ns.OpenRun(number) ns.Page("history", "pve", ns.HistoryPve.Find, number) end
function ns.OpenPlace(key) ns.Page("summary", Half(ns.Dungeons.Is(key)), ns.DetailPage.Pick, key) end
function ns.OpenChallenge(key) ns.Page("challenges", Half(ns.Challenges.Get(key).pve), ns.ChallengesPage.Find, key) end
function ns.OpenRank(rank) ns.NewRankPage.Open(rank) end

-- Where the addon's latest version is to be had: no addon can open a page, so it is an address to copy.
local PLACE, FIELD = "https://www.curseforge.com/wow/addons/kinetixpvpforever", 28
function ns.OpenUpdate()
    local version, W = ns.NewVersion.Newest(), ns.W
    if not version then return end
    if not ns.IsOpen() then ns.Toggle() end
    if not ns.IsOpen() then return end
    local how = W.GET_NOTE:format(ns.Report.Mac() and "Cmd" or "Ctrl")
    ns.Dialog.Copy(frame, W.GET_VERSION:format(version), PLACE, how, FIELD)
end

------------------------------------------------------------------ keeping it in step

-- What the log holds has changed: drawn again while in view (and on showing, while not).
function ns.Again()
    if ns.IsOpen() then ns.Redraw() end
end
-- One thing that happens may change several: it is drawn once for all of them.
ns.OnChange(function() if ns.IsOpen() then ns.Soon(ns.Again) end end)

-- What the pages show besides: honor spent, a reputation, what he wears, carries and has learned, the game's macros, bars,
-- keys and settings, the names of items, which come later. Often many of these come at once: it is drawn once for them.
ns.On({ "CURRENCY_DISPLAY_UPDATE", "UPDATE_FACTION", "UPDATE_MACROS", "SPELLS_CHANGED", "PLAYER_EQUIPMENT_CHANGED",
    "BAG_UPDATE_DELAYED", "GET_ITEM_INFO_RECEIVED", "ITEM_DATA_LOAD_RESULT", "ACTIONBAR_SLOT_CHANGED", "UPDATE_BINDINGS",
    "CVAR_UPDATE", "ACTIVE_TALENT_GROUP_CHANGED", "QUEST_LOG_UPDATE", "QUEST_DATA_LOAD_RESULT" }, function()
        if ns.IsOpen() then ns.Soon(ns.Again) end
    end)

-- Another screen, or the interface in another size, may leave it less room.
ns.On({ "DISPLAY_SIZE_CHANGED", "UI_SCALE_CHANGED" }, function() ns.Soon(ns.Resize) end)

-- A fight beginning or ending changes what the window may ask of the keyboard.
ns.On({ "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED" }, function()
    if frame then Listen() end
end)
