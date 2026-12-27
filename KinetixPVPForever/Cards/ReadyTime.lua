local _, ns = ...

-- How long he can still enter a battleground whose turn has come: a bar under the game's own window that asks him, which
-- does not tell it. It runs down from what the game gave him, and is there as long as that window is.

local ReadyTime = {}
ns.ReadyTime = ReadyTime
local W, Game, Number = ns.W, ns.Game, ns.Number
local Ask = Game.Ask

local WIDE, HIGH = 250, 21              -- the bar's size
local OFTEN = 0.1                       -- seconds between two looks at the time

local frame
local bar
local whole = {}                        -- how long he had, by the place of the queue: the most the game has told
local passed = 0                        -- since the last look

local function Draw()
    local dialog = _G.PVPReadyDialog
    local i = type(dialog) == "table" and dialog:IsShown() and Number(dialog.activeIndex)
    local left = i and Number((Ask(GetBattlefieldPortExpiration, i))) or 0
    bar:SetShown(left > 0)
    if left <= 0 then return end
    whole[i] = math.max(whole[i] or 0, left)
    frame:ClearAllPoints()
    frame:SetPoint("TOP", dialog, "BOTTOM", 0, -2)
    left = math.ceil(left)
    bar.Put(left / whole[i], nil, left == 1 and W.TO_ENTER[1] or W.TO_ENTER[2]:format(left))
end

local function Make()
    frame = CreateFrame("Frame", nil, UIParent)
    frame:SetFrameStrata("DIALOG")
    frame:SetSize(WIDE, HIGH)
    bar = ns.RankBar.New(frame, 0, 0, WIDE, HIGH)
    ns.Script(frame, "OnUpdate", function(_, seconds)
        passed = passed + seconds
        if passed < OFTEN then return end
        passed = 0
        Draw()
    end)
end

-- It looks only while there is one he can enter: the game's window may come a moment after the game tells of it.
function ReadyTime.Look()
    local turn = false
    for _, its in ipairs(ns.Wants("in:time") and Game.Queued() or ns.EMPTY) do turn = turn or its.turn end
    if not turn then
        whole = {}
        if frame then frame:Hide() end
        return
    end
    if not frame then Make() end
    Draw()
    frame:Show()
end
ns.On({ "UPDATE_BATTLEFIELD_STATUS", "PLAYER_ENTERING_WORLD" }, function() if ns.char then ReadyTime.Look() end end)

-- The bar, nil before the first; for the tests.
function ReadyTime.Parts() return { frame = frame, bar = bar } end
