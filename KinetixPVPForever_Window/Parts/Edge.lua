local _, ns = ...
if not ns.NAME then return end

-- The bronze edge around the window and its two tabs, cut out of the game's own picture of a frame (Art.EDGE). Its corners
-- are always as large as they are; what is between them is drawn as long as it takes.

local Edge = {}
ns.Edge = Edge
local Look, Art = ns.Look, ns.Art

local CUT = 38 / 160                                -- a corner, as a share of the picture's side
local SIZE, OUT = 19, 9                             -- how large one is drawn; so far of it stands outside what it is around
local IN = SIZE - OUT
Edge.OUT = OUT
-- Each part of the picture: its left, right, top and foot, as shares of it.
local PARTS = { left = { 0, CUT, CUT, 1 - CUT }, right = { 1 - CUT, 1, CUT, 1 - CUT },
    top = { CUT, 1 - CUT, 0, CUT }, foot = { CUT, 1 - CUT, 1 - CUT, 1 },
    topleft = { 0, CUT, 0, CUT }, topright = { 1 - CUT, 1, 0, CUT },
    footleft = { 0, CUT, 1 - CUT, 1 }, footright = { 1 - CUT, 1, 1 - CUT, 1 } }

local function Part(parent, name, sub)
    local cut = PARTS[name]
    return Look.Piece(parent, Art.EDGE, "BORDER", sub, cut[1], cut[2], cut[3], cut[4])
end

-- Around something on three sides, open at its foot, as a tab stands on the window; or, with its foot, on all four, where
-- the line along the top has a gap for the tab in front. Put(x, y, wide, high, tone): around what is there; tone: how much
-- of its light it has. Gap(from, till): where the line along the top is left out; without them, nowhere.
function Edge.New(parent, sub, whole)
    local edge = { left = Part(parent, "left", sub), right = Part(parent, "right", sub), top = Part(parent, "top", sub),
        topleft = Part(parent, "topleft", sub), topright = Part(parent, "topright", sub) }
    if whole then
        edge.rest = Part(parent, "top", sub)
        for _, name in ipairs({ "foot", "footleft", "footright" }) do edge[name] = Part(parent, name, sub) end
    end
    local box
    function edge.Put(x, y, wide, high, tone)
        box = { x = x, y = y, wide = wide }
        local side = high - IN - (whole and IN or 0)
        Look.Place(edge.topleft, x - OUT, y - OUT, SIZE, SIZE)
        Look.Place(edge.topright, x + wide - IN, y - OUT, SIZE, SIZE)
        Look.Place(edge.left, x - OUT, y + IN, SIZE, side)
        Look.Place(edge.right, x + wide - IN, y + IN, SIZE, side)
        if whole then
            Look.Place(edge.footleft, x - OUT, y + high - IN, SIZE, SIZE)
            Look.Place(edge.footright, x + wide - IN, y + high - IN, SIZE, SIZE)
            Look.Place(edge.foot, x + IN, y + high - IN, wide - 2 * IN, SIZE)
        end
        edge.Gap()
        for _, its in pairs(edge) do
            if type(its) == "table" then its:SetVertexColor(tone or 1, tone or 1, tone or 1) end
        end
    end
    function edge.Gap(from, till)
        local first, last = box.x + IN, box.x + box.wide - IN
        Look.Place(edge.top, first, box.y - OUT, (from or last) - first, SIZE)
        if not edge.rest then return end
        edge.rest:SetShown(till ~= nil)
        if till then Look.Place(edge.rest, till, box.y - OUT, last - till, SIZE) end
    end
    return edge
end
