local _, ns = ...
if not ns.NAME then return end

-- The window: on its top the two tabs, PVP and PVE, along it the menu of the one in front (Menu.lua); under that at its left
-- a picture with the character, or whatever is picked (Stage.lua, Figure.lua), and at its right a list (Column.lua). What
-- is in both the page in view says (Pages.lua). It stands in the middle of the screen until it is dragged elsewhere, by any
-- part of it that is not there to be dragged itself. It is built once and only shown and hidden after.

local Window = {}
ns.Window = Window
local Look, Pages, Menu, Edge = ns.Look, ns.Pages, ns.Menu, ns.Edge
local AROUND, FIGURE = 7, 9                         -- how far above the window its edge and the figure stand
local frame, around
local moving = false                                -- whether the mouse is dragging it
local seen                                          -- where he is (Menu.lua); nil while the window is closed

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
    if ns.Fields.Writing() then return end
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
-- So far something of it stands out of it: its edge, and at its top the tabs.
local function Above() return Menu.Both() and Menu.ABOVE or Edge.OUT end
local function Most()
    local wide, high = UIParent:GetSize()
    return math.min(wide / (Look.WIDE + 2 * Edge.OUT), high / (Look.HIGH + Edge.OUT + Above()))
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

-- As large as he has it, in the middle of the screen with its tabs, or as far from there as it was dragged. The game counts
-- that in the window's own units, which grow with it.
local function Stand()
    local place, size, above = ns.char.place, Window.Size(), Above()
    frame:SetScale(size)
    frame:SetClampRectInsets(-Edge.OUT, Edge.OUT, above, -Edge.OUT)
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", place and place[1] / size or 0,
        place and place[2] / size or (Edge.OUT - above) / 2)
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

-- What it is to show as it opens: { a page's key, its tab, what is picked on it }; nil: the Summary of the tab he used last.
local wanted

-- What goes with it as it is closed.
local function Closed()
    aside = false
    Pages.Show(frame)
    Menu.Close()
    ns.Dialog.Close()
    ns.PageTotals.Forget()
    seen = nil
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
    ns.Stage.Make(f)
    ns.Column.Make(f)
    Menu.Make(f)
    around = Edge.New(Look.Room(f, AROUND), 0, true)
    around.Put(0, 0, Look.WIDE, Look.HIGH)
    Menu.Around(around)
    ns.Figure.Make(f, level + FIGURE)
    ns.Party.Make(f, level + FIGURE)
    ns.MountButton.Make(f)
    ns.Dialog.Make(f)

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
        local rises = wanted and wanted[1] == "rise"
        if not rises then Look.Sound("IG_CHARACTER_INFO_OPEN") end
        if wanted then
            Menu.Start(wanted[1], wanted[2], wanted[3])
        else
            Menu.Start("summary")
            ns.Settle()
        end
        ns.Figure.Open(rises and ns.Moves.Rank())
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
    local at = Menu.At()
    if not at then return end
    local its, here = Pages.Get(at.key, at.side), at.here
    -- What was asked on a page goes with it, and is not answered.
    if at ~= seen then ns.Dialog.Close() end
    seen = at
    local page = its.page
    Pages.Show(frame, its)
    Menu.Draw()
    ns.Stage.Draw(page.Left and page.Left(here), at)
    ns.Column.Draw(page.Right and page.Right(here), here)
    if page.Draw then page.Draw(here) end
    Look.Retell()
end

-- With the whole interface hidden, or before the log is loaded, there is nothing to open or close.
function ns.Toggle()
    if not (ns.char and UIParent:IsShown()) then return end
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
function ns.InView() return seen and seen.key end

-- The window on one of its pages, by its key, of a tab ("pvp" or "pve") or of the one in front; here: what is picked on it.
-- Open already, it goes there from the page it is on, and the way back leads to that one.
function ns.Page(key, side, here)
    if ns.IsOpen() then
        Menu.Go(key, side, here)
        return ns.Redraw()
    end
    wanted = { key, side, here }
    ns.Toggle()
    wanted = nil
end
-- From one page to another, by a click on it; and back to the one before.
function ns.Go(key, here)
    Look.Sound("IG_CHARACTER_INFO_TAB")
    ns.Page(key, nil, here)
end
function ns.Back()
    Look.Sound("IG_CHARACTER_INFO_TAB")
    Menu.Back()
    ns.Redraw()
end

local function Half(pve) return pve and "pve" or "pvp" end
function ns.OpenGame(number) ns.Page("history", "pvp", { pick = number }) end
function ns.OpenRun(number) ns.Page("history", "pve", { pick = number }) end
function ns.OpenPlace(key)
    if ns.Dungeons.Is(key) then return ns.Page("dungeon", "pve", { place = key }) end
    local week = ns.Game.QuestWeek(key)
    if week or key == "quest" then return ns.Page("quests", "pvp", { week = week }) end
    if key == ns.Game.WORLD then return ns.Page("world", "pvp") end
    ns.Page("field", "pvp", { place = key })
end
function ns.OpenChallenge(key) ns.Page("challenges", Half(ns.Challenges.Get(key).pve), { pick = key }) end
function ns.OpenRank(rank) ns.NewRankPage.Open(rank) end

-- Where the addon's latest version is to be had: no addon can open a page, so it is an address to copy.
local PLACE, FIELD = "https://www.curseforge.com/wow/addons/kinetixpvpforever", 28
function ns.OpenUpdate()
    local version, W = ns.NewVersion.Newest(), ns.W
    if not version then return end
    if not ns.IsOpen() then ns.Toggle() end
    if not ns.IsOpen() then return end
    local how = W.GET_NOTE:format(ns.Report.Mac() and "Cmd" or "Ctrl")
    ns.Dialog.Copy(W.GET_VERSION:format(version), PLACE, how, FIELD)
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
