local _, ns = ...

-- The mounts the character has, and the ones of PVP he has yet to earn, each as it looks. The button at his feet opens them
-- over the page in view, and "Back" or any word of the menu leads back. A click on one picks it, to be seen with him; under
-- him stands its name, and how he is seen with it: on foot, beside it, or on it.

local Stable = {}
ns.Stable = Stable
local W, Mounts, Look = ns.W, ns.Mounts, ns.Look

local TOP, END = 108, Look.FOOT                     -- where the mounts begin, and end
local WORD, HEAD, APART = 8, 22, 14                 -- a group's word: its middle, the room for it, and before another one
local GAP, NAME, SHAPE = 8, 19, 0.72                -- between two of them, the room for a name, how high one is to its width
local EACH, WHEEL = 3, 60                           -- so many to a line; the wheel
local FOOT, TALL, WIDE, TURN = 0.12, 0.94, 1.08, math.rad(38)     -- where it stands in its place, as shares of that; turned
local FACE, EDGE = 34, 2                            -- the button's picture, and the edge around it
local TITLE, HOW = 474, 508                         -- the middles of the name under him, and of the ways to be seen with it
local IRON = { 0.427, 0.325, 0.204 }
local WAYS = { "foot", "beside", "ride" }
local page, plate, name, ways, button, pane
local heads, tiles = {}, {}
local seen, spare = {}, {}                          -- the tiles in view, by the number of the mount on them; and the others
local all, long, high = {}, 0, 0                    -- every mount with its place in the list, and how large a tile is
local open = false

-- Opened over the page in view, or closed.
function Stable.Pick(on)
    if on and not open then Mounts.Renew() end
    if on and not open and pane.height then pane.Set(pane.height, 0) end
    open = on
end
function Stable.Picked() return open end

------------------------------------------------------------------ a mount

local function Stand(tile)
    local a, b = ns.Measure(tile.actor)
    if not a then a, b = { -1.5, -0.6, 0 }, { 1.5, 0.6, 2.4 } end
    tile.actor:SetYaw(TURN)
    local wide, tall = tile.across, tile.tall
    tile.scene.Fit(ns.Corners(a, b, 1, 0, 0, TURN), { ground = { 0, 0 }, foot = FOOT * tall, top = TALL * tall,
        wide = WIDE * wide, centre = wide / 2 })
end

-- How it looks, as soon as the game has its model; its icon where the game has no such scene.
local function Dress(tile, its)
    local wide, tall = long - 2, high - NAME - 1
    if not tile.scene then
        Look.Icon(tile.icon, its.icon)
        return Look.Around(tile.icon, long / 2, tall / 2, tall / 3)
    end
    if tile.display == its.display and tile.across == wide then return end
    tile.across, tile.tall = wide, tall
    tile.scene.Put(1, 1, wide, tall)
    if tile.display ~= its.display then
        tile.display = its.display
        tile.scene:SetAlpha(0)
        tile.actor:SetModelByCreatureDisplayID(its.display, true)
        tile.actor:SetAnimation(0)
    end
    ns.Script(tile.scene, "OnUpdate", function()
        if not tile.actor:IsLoaded() then return end
        ns.Script(tile.scene, "OnUpdate", nil)
        Stand(tile)
        tile.scene:SetAlpha(1)
    end)
end

-- Of one he lacks the game's own tooltip of the item it is got as, which tells what that takes; of one he has only its
-- name, which may be cut short on the tile.
local function Tip(tile)
    local its = tile.its
    if not its.mine and its.item then return { item = its.item } end
    return { its.name }
end

local function Tile()
    local tile = CreateFrame("Button", nil, pane.content)
    Look.Ground(tile)
    tile.rim, tile.name = Look.Rim(tile, "BORDER", Look.GOLD), Look.Write(tile, Look.SMALL, Look.CREAM)
    local ok, scene = pcall(ns.Scene, tile)
    if ok then
        tile.scene, tile.actor = scene, scene.Actor()
        scene:SetFrameLevel(tile:GetFrameLevel() + 1)
    else
        tile.icon = Look.Picture(tile, nil, "ARTWORK")
    end
    Look.Tip(tile, function() return Tip(tile) end)
    tile:RegisterForClicks("LeftButtonUp")
    ns.Script(tile, "OnClick", function()
        -- Whoever picks one while he is on foot wants to see him on it.
        Mounts.Pick(tile.its.id, Mounts.Way() or "ride")
        ns.Redraw()
    end)
    tiles[#tiles + 1] = tile
    return tile
end

local function Put(tile, one)
    local its = one.its
    local lit = Mounts.Way() ~= nil and its == Mounts.Picked()
    tile.its = its
    Look.Place(tile, one.x, one.y, long, high)
    tile.Ground(long, high, lit, true)
    tile.rim.Put(long, high, lit and 0.85 or 0)
    Look.Tone(tile.name, lit and Look.GOLD or Look.CREAM)
    Look.Say(tile.name, its.name, "CENTER", long / 2, high - 11, long - 8, 9)
    Dress(tile, its)
    tile:Show()
end

------------------------------------------------------------------ the page

-- Those in view; as it scrolls, the tiles of those that left are given to those that come.
local function Show(offset)
    local function Is(one) return one and one.y + high > offset and one.y < offset + END - TOP end
    for number, tile in pairs(seen) do
        if not Is(all[number]) then
            seen[number], spare[#spare + 1] = nil, tile
            tile:Hide()
        end
    end
    for number, one in ipairs(all) do
        if Is(one) then
            seen[number] = seen[number] or table.remove(spare) or Tile()
            Put(seen[number], one)
        end
    end
end

-- Every one with its place. How high it all is.
local function Lay(groups)
    all, long = {}, (Look.RIGHT - Look.LEFT + GAP) / EACH - GAP
    high = long * SHAPE + NAME
    local y = 0
    for g, group in ipairs(groups) do
        local head = heads[g]
        if not head then
            head = Look.Write(pane.content, Look.SMALL, Look.COLD)
            head.over = Look.Over(pane.content, function() return { head.word, head.tip } end)
            heads[g] = head
        end
        y = y + (g > 1 and APART - GAP or 0)
        head.word, head.tip = group.word, group.tip
        head.over.Put(0, y + WORD - 10, Look.Say(head, group.word, "LEFT", 0, y + WORD), 20)
        y = y + HEAD
        for i, its in ipairs(group.list) do
            local line = math.floor((i - 1) / EACH)
            all[#all + 1] = { its = its, x = (i - 1 - line * EACH) * (long + GAP), y = y + line * (high + GAP) }
        end
        y = y + math.ceil(#group.list / EACH) * (high + GAP)
    end
    for g = #groups + 1, #heads do
        heads[g]:Hide()
        heads[g].over:Hide()
    end
    return y - GAP
end

function Stable.Make(window)
    page = ns.Stage.Page(window)
    plate = ns.Stage.Back(page, function() Stable.Pick(false) end)
    pane = ns.Pane(page, Look.LEFT, Look.RIGHT - Look.LEFT, WHEEL, Show)
    pane.Put(TOP, END - TOP)
    name = Look.Write(page.caption, Look.BIG, Look.GOLD)
    ways = Look.Switch(page.caption, Look.PLAIN, function(way)
        Mounts.Pick(Mounts.Picked().id, way)
        ns.Redraw()
    end, function(way) return { W.WAYS[way], W.WAY_TIPS_MOUNT[way] } end)

    -- The button stands over the character (Window.lua).
    button = CreateFrame("Button", nil, Look.Room(window, 12))
    local whole = FACE + 2 * EDGE
    button:SetSize(whole, whole)
    button.edge = Look.Flat(button, "BACKGROUND", 0, IRON)
    Look.Place(button.edge, 0, 0, whole, whole)
    Look.Place(Look.Flat(button, "BACKGROUND", 1, Look.BLACK), 1, 1, whole - 2, whole - 2)
    button.icon = Look.Picture(button, nil, "ARTWORK", 0)
    Look.Place(button.icon, EDGE, EDGE, FACE, FACE)
    Look.Tip(button, function() return { W.PAGES.mount, W.PAGE_TIPS.mount } end)
    function button.Light(over)
        Look.Tint(button.edge, over and Look.GOLD or IRON)
        Look.Tint(button.icon, over and Look.WHITE or { 0.88, 0.88, 0.88 })
    end
    button:RegisterForClicks("LeftButtonUp")
    ns.Script(button, "OnClick", function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        Stable.Pick(true)
        ns.Redraw()
    end)
end

function Stable.Draw()
    local mine, earn = Mounts.Lists()
    local list, groups, way = {}, {}, Mounts.Way()
    local its = Mounts.Picked()
    for i, one in ipairs(WAYS) do list[i] = { one, W.WAYS[one] } end
    name:SetShown(way ~= nil)
    if way then Look.Say(name, its.name, "LEFT", Look.SIDE, TITLE, Look.END - Look.SIDE, 18) end
    ways.Put(its and list or ns.EMPTY, way or "foot", "LEFT", Look.SIDE, HOW)
    if mine[1] then groups[1] = { word = W.YOURS, tip = W.YOURS_MOUNTS, list = mine } end
    if earn[1] then groups[#groups + 1] = { word = W.TO_EARN, tip = W.TO_EARN_MOUNTS, list = earn } end
    pane.Set(Lay(groups))
end

function Stable.Stage() return { x = 234, y = 428, high = 316, ride = true } end
function Stable.Show(on) page.Turn(on) end

-- The button at his feet, with the picture of the mount picked: at so far right and down, where the page in view has it;
-- nil: none. Nor is there one where the game has no mount to show, or no figure to see.
function Stable.Button(at)
    local its = at and Mounts.Picked()
    button:SetShown(its ~= nil and its ~= false and ns.Figure.Scene() ~= nil)
    if not button:IsShown() then return end
    Look.Place(button, at[1] - EDGE, at[2] - EDGE)
    Look.Icon(button.icon, its.icon)
    button.Light(button:IsMouseOver())
end

-- Its pieces, for the tests.
function Stable.Parts()
    return { page = page, plate = plate, name = name, button = button, pane = pane, ways = ways, heads = heads,
        tiles = tiles, seen = seen }
end
