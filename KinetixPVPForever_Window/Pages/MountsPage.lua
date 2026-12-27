local _, ns = ...
if not ns.NAME then return end

-- The mounts the character has, and the ones of PVP he has yet to earn, each as it looks. The button at his feet
-- (MountButton.lua) leads here. A click on one picks it, to be seen with him; the words above them are how he is seen with
-- it: on foot, beside it, or on it.

local MountsPage = {}
ns.MountsPage = MountsPage
local W, Mounts, Style = ns.W, ns.Mounts, ns.Style

local WAYS = { "foot", "beside", "ride" }
local TOP, GAP = 106, 8                             -- where they begin; between two of them
local WIDE, HIGH = (Style.WIDE - GAP) / 2, 144      -- two to a line
local SCENE, NAME = 116, 127                        -- how much of that is for how it looks; the middle of its name
local HE = { 262, 471, 350 }                        -- where he is on it, and how tall
local shown = false

-- Whoever picks one while he is on foot wants to see him on it.
local function Pick(its)
    Mounts.Pick(its.id, Mounts.Way() or "ride")
    ns.Look.Sound("IG_CHARACTER_INFO_TAB")
    ns.Redraw()
end

-- Of one he lacks the game's own tooltip of the item it is got as, which tells what that takes; of one he has only its
-- name, which may be cut short.
local function Tip(its) return not its.mine and its.item and { item = its.item } or { its.name } end

local function Tile(pen, its, x)
    local lit = Mounts.Way() ~= nil and its == Mounts.Picked()
    pen:Flat(x, 0, WIDE, HIGH, lit and Style.PICKED or Style.GROUND, lit and 0.17 or 0.05)
    pen:Creature(its.display, its.icon, x, 1, WIDE, SCENE)
    pen:Text(its.name, "CENTER", x + WIDE / 2, NAME, Style.LINE, lit and Style.GOLD or nil, { wide = WIDE - 12 })
    pen:Spot(x, 0, WIDE, HIGH, { Click = function() Pick(its) end, Tip = function() return Tip(its) end })
end

local function Put(rows, list)
    for i = 1, #list, 2 do
        rows[#rows + 1] = { high = HIGH, gap = GAP, bare = true, Draw = function(pen)
            Tile(pen, list[i], 0)
            if list[i + 1] then Tile(pen, list[i + 1], WIDE + GAP) end
        end }
    end
end

function MountsPage.Left()
    local way = Mounts.Way()
    local his = way == "ride" and HE or ns.EMPTY
    return { x = his[1], y = his[2], high = his[3], ride = true, dim = ns.Pve() and ns.SummaryPve.DIM or nil,
        name = way and Mounts.Picked().name, tone = Style.GOLD }
end

function MountsPage.Right()
    local mine, earn = Mounts.Lists()
    local rows, its = { top = TOP, choices = {}, picked = Mounts.Way() or "foot", stays = true }, Mounts.Picked()
    for i, way in ipairs(its and WAYS or ns.EMPTY) do rows.choices[i] = { way, W.WAYS[way] } end
    function rows.Pick(way) Mounts.Pick(its.id, way) end
    function rows.Tip(way) return { W.WAYS[way], W.WAY_TIPS_MOUNT[way] } end
    if mine[1] and earn[1] then
        rows[1] = ns.Rows.Heading({ words = W.YOURS, Tip = function() return { W.YOURS, W.YOURS_MOUNTS } end })
    end
    Put(rows, mine)
    if earn[1] then
        rows[#rows + 1] = ns.Rows.Heading({ words = W.TO_EARN, Tip = function() return { W.TO_EARN, W.TO_EARN_MOUNTS } end })
    end
    Put(rows, earn)
    return rows
end

-- There may be a new one since he was here last.
function MountsPage.Show(on)
    if on and not shown then Mounts.Renew() end
    shown = on
end

ns.Pages.Add(MountsPage, { key = "mount", under = "summary" })
