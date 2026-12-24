local _, ns = ...

-- The button on the minimap's edge: a click opens or closes the window, a drag moves the button around the edge, and it
-- stays where it was left; Settings can take it away. Its rim is the one every minimap button of the game's has, its
-- picture the game's own for honor. A number on it tells how many groups there are to get into a battleground, a dungeon or
-- a raid with (Queue.lua), its tooltip which.

local W, Game, Look, Queue = ns.W, ns.Game, ns.Look, ns.Queue
local SIZE = 31
local OUT = 5                  -- how far outside the minimap's edge its middle stands
local START = 190              -- where it stands at first, in degrees from the right, against the clock
local PICTURE = "Interface\\Icons\\INV_BannerPVP_01"
-- The game's pictures for a button on the minimap, by the numbers it keeps its files under: MiniMap-TrackingBorder,
-- UI-Minimap-Background and UI-Minimap-ZoomButton-Highlight.
local RIM, BACK, LIGHT = 136430, 136467, 136477
local MOST = 6                 -- its tooltip names so many groups at most
local button
local Atan2 = math.atan2 or math.atan

-- Puts the button at its place on the edge: round, or along the sides of a square minimap (the addon that makes the
-- minimap square says so in GetMinimapShape).
local function Place()
    local angle = math.rad(ns.db and ns.db.angle or START)
    local x, y = math.cos(angle), math.sin(angle)
    if type(GetMinimapShape) == "function" and GetMinimapShape() == "SQUARE" then
        local far = math.max(math.abs(x), math.abs(y))
        x, y = x / far, y / far
    end
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", x * (Minimap:GetWidth() / 2 + OUT), y * (Minimap:GetHeight() / 2 + OUT))
end

-- While dragged, the button follows the pointer around the edge.
local function Follow()
    local midX, midY = Minimap:GetCenter()
    local x, y = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    ns.db.angle = math.deg(Atan2(y / scale - midY, x / scale - midX)) % 360
    Place()
end

local function Picture()
    local _, _, icon = Game.Honor()
    button.icon:SetTexture(icon or PICTURE)
end

-- There, or not, as he wants it (Switches.lua).
function ns.ShowButton()
    if button then button:SetShown(ns.Wants("button")) end
end

-- How many groups there are now, where he wants the number.
function ns.Badge()
    if button then button.many.Put(ns.Wants("count") and Queue.Count() or 0, SIZE - 5, 6) end
end

-- What it is, and those groups: "Velka +2" and what they are up for.
local function Tell()
    local lines = { ns.NAME, W.DRAG }
    for i, group in ipairs(Queue.Near()) do
        if i > MOST then break end
        local name = group.leader
        if group.many > 1 then name = ("%s +%d"):format(name, group.many - 1) end
        lines[#lines + 1] = { name, (Queue.Brief(group.fields)) }
    end
    Look.Tell(lines)
end

local function Make()
    local b = CreateFrame("Button", "KinetixPVPForeverMinimapButton", Minimap)
    button = b
    b:SetSize(SIZE, SIZE)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(8)
    local back = b:CreateTexture(nil, "BACKGROUND")
    back:SetTexture(BACK)
    back:SetSize(20, 20)
    back:SetPoint("TOPLEFT", b, "TOPLEFT", 7, -5)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(17, 17)
    b.icon:SetPoint("TOPLEFT", b, "TOPLEFT", 7, -6)
    b.icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
    local rim = b:CreateTexture(nil, "OVERLAY")
    rim:SetTexture(RIM)
    rim:SetSize(53, 53)
    rim:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
    b:SetHighlightTexture(LIGHT, "ADD")
    b.many = Look.Badge(b)
    b:RegisterForClicks("LeftButtonUp")
    b:RegisterForDrag("LeftButton")
    ns.Script(b, "OnClick", function() ns.Toggle() end)
    ns.Script(b, "OnDragStart", function(self)
        GameTooltip:Hide()
        ns.Script(self, "OnUpdate", Follow)
    end)
    ns.Script(b, "OnDragStop", function(self) ns.Script(self, "OnUpdate", nil) end)
    ns.Script(b, "OnEnter", function(self)
        if self:GetScript("OnUpdate") then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        Tell()
    end)
    ns.Script(b, "OnLeave", function(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
    Minimap:HookScript("OnSizeChanged", ns.Safe(Place))
end

-- Made on the way into the world, and put in its place again at each arrival: another addon may have changed the minimap.
ns.On({ "PLAYER_ENTERING_WORLD" }, function()
    if not button then Make() end
    ns.ShowButton()
    Picture()
    Place()
    ns.Badge()
end)
