local _, ns = ...

-- Where on the screen the cards come up: the one after a game (ResultCard.lua) and all the others (Alerts.lua). As they
-- come it is the middle of its top. From the page Settings he can have a sample there and drag it to where he wants them:
-- ns.db.spot, how far the middle of their top is from that of the screen, to the right and down, in the screen's own
-- units. However high one is, all of it stays on the screen.

local CardSpot = {}
ns.CardSpot = CardSpot
local W, Look = ns.W, ns.Look

local DOWN = 14                                     -- so far down they come up
local WIDE, HIGH, PAD = 344, 84, 16                 -- the sample: as large as a card about others; the room at its edges
local NEAR = 16                                     -- so near to the middle it goes there by itself
local frames = {}                                   -- the cards
local sample

local function Stand(frame)
    local spot = ns.db and ns.db.spot or ns.EMPTY
    frame:ClearAllPoints()
    frame:SetPoint("TOP", UIParent, "TOP", spot[1] or 0, -(spot[2] or DOWN))
end
function CardSpot.Hang(frame)
    frames[#frames + 1] = frame
    frame:SetClampedToScreen(true)
    Stand(frame)
end
-- Somewhere else, or where they come up to begin with.
local function Set(x, y)
    ns.db.spot = x and { x, y } or nil
    for _, frame in ipairs(frames) do Stand(frame) end
end

------------------------------------------------------------------ the sample

local function Draw()
    local right = WIDE - PAD
    sample.done.Put(W.DONE_MOVING, "RIGHT", right, HIGH / 2, { lit = true, least = 58, pad = 10 })
    right = right - sample.done.wide - 6
    if ns.db.spot then
        sample.reset.Put(W.RESET, "RIGHT", right, HIGH / 2, { least = 58, pad = 10 })
        right = right - sample.reset.wide - 6
    else
        sample.reset:Hide()
    end
    Look.Say(sample.name, W.SPOT, "LEFT", PAD, HIGH / 2 - 10, right - PAD, Look.SMALL)
    sample.how.Put(W.SPOT_HOW, PAD, HIGH / 2 + 10, right - PAD, 14)
end

-- Where it was let go, in whole units; near the middle of the screen's top or straight under it, there.
local function Let()
    sample:StopMovingOrSizing()
    sample:SetUserPlaced(false)
    local x, y = sample:GetCenter()
    local midX, midY = UIParent:GetCenter()
    if x and midX then
        local right = math.floor(x - midX + 0.5)
        local down = math.floor(midY + UIParent:GetHeight() / 2 - y - HIGH / 2 + 0.5)
        if math.abs(right) < NEAR then right = 0 end
        if right == 0 and math.abs(down - DOWN) < NEAR then Set() else Set(right, down) end
    end
    Stand(sample)
    Draw()
    ns.Again()
end

local function Make()
    sample = CreateFrame("Frame", nil, UIParent)
    sample:SetSize(WIDE, HIGH)
    sample:SetFrameStrata("DIALOG")
    sample:SetClampedToScreen(true)
    sample:EnableMouse(true)
    sample:SetMovable(true)
    sample:RegisterForDrag("LeftButton")
    Look.Place(Look.Flat(sample, "BACKGROUND", 0, Look.NIGHT), 0, 0, WIDE, HIGH)
    sample.rim = Look.Rim(sample, "BORDER", Look.BRONZE)
    sample.rim.Put(WIDE, HIGH, 0.95)
    sample.name, sample.how = Look.Write(sample, Look.PLAIN, Look.CREAM), Look.Lines(sample, Look.SMALL, Look.COLD)
    sample.done = Look.Chip(sample, function() CardSpot.Move(false) end)
    sample.reset = Look.Chip(sample, function() CardSpot.Reset() end)
    ns.Script(sample, "OnDragStart", function() sample:StartMoving() end)
    ns.Script(sample, "OnDragStop", Let)
end

-- Whether it is there, to be dragged; there, or gone.
function CardSpot.Moving() return sample ~= nil and sample:IsShown() end
function CardSpot.Move(on)
    if on == CardSpot.Moving() then return end
    if on and not sample then Make() end
    if on then
        Stand(sample)
        Draw()
    end
    sample:SetShown(on)
    ns.Again()
end
function CardSpot.Reset()
    Set()
    if not CardSpot.Moving() then return end
    Stand(sample)
    Draw()
end
-- Out of the page Settings, or the window closed.
function CardSpot.Off()
    if CardSpot.Moving() then sample:Hide() end
end

-- Its pieces, for the tests.
function CardSpot.Parts() return { sample = sample, frames = frames, Let = Let } end
