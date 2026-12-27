local _, ns = ...
if not ns.NAME then return end

-- What is behind all that is on a page: one picture from the window's left end to where the list begins, which goes dark
-- toward the list and at its foot, where the page's own words stand (Stage.lua). It is the painting of the place the page is
-- about; else his homeland on the PVP tab, and on the PVE tab the painting of the dungeon or raid he was in last. In the
-- minimal view it is the window's dark ground alone.

local Backdrop = {}
ns.Backdrop = Backdrop
local Look, Style, Art, Game = ns.Look, ns.Style, ns.Art, ns.Game

local TOP, PART = Style.TOP, Style.PART
local HIGH = Look.HIGH - TOP
local CUT = { 0.127, 0.669, 0.060, 0.777 }  -- the part of his homeland's picture that is seen: left, right, top, foot
local BRIGHT = 0.85                                 -- how bright a picture is, where the page does not say
local FOOT, SIDE = Style.Color("090604"), Style.Color("0c0806") -- the dark at its foot, and that toward the list
-- The dark toward the list: from where to where, and how much of it at either end.
local SIDES = { { 430, 576, 0, 0.95 }, { 576, PART, 0.95, 0.985 } }
local FALLS, DEEP = 400, 0.94                       -- where the one at its foot begins, and how dark it is at the end
local BACK, OVER = 72, 0.62                         -- the one at its top, behind the way back: how high, and how dark
local window, land, painting, foot, head
local sides, shadows = {}, {}

function Backdrop.Make(frame)
    window = frame
    Look.Place(Look.Flat(window, "BACKGROUND", -8, Style.NIGHT), 0, 0, Look.WIDE, Look.HIGH)
    land = Look.Picture(window, nil, "BACKGROUND", -7)
    Look.Place(land, 0, TOP, PART, HIGH)
    painting = Look.Painting(window, "BACKGROUND", -7)
    for i, its in ipairs(SIDES) do
        sides[i] = Look.Shade(window, "BACKGROUND", -5, "HORIZONTAL", SIDE, its[3], SIDE, its[4])
        Look.Place(sides[i], its[1], TOP, its[2] - its[1], HIGH)
    end
    foot = Look.Shade(window, "BACKGROUND", -4, "VERTICAL", FOOT, DEEP, FOOT, 0)
    head = Look.Shade(window, "BACKGROUND", -4, "VERTICAL", FOOT, 0, FOOT, OVER)
    Look.Place(head, 0, TOP, PART, BACK)
end

-- The dungeon or raid he was in last, by its key; nil where the log has none.
local function Last()
    local runs = ns.char and ns.char.runs or ns.EMPTY
    for i = #runs, 1, -1 do
        local parts = ns.Dungeons.Of(runs[i].map)
        if parts then return parts[1].key end
    end
end

-- its: { place: whose painting, dim: how bright it is, falls: where the dark at its foot begins, back: the way back stands
-- on it, bare: none of it, as the page has a ground of its own }.
function Backdrop.Set(its)
    local bare, place = ns.Minimal() or its.bare == true, its.place or ns.Pve() and Last() or nil
    local home = not (bare or place) and Game.Piece(Art.Land())
    for _, side in ipairs(sides) do side:SetShown(not bare) end
    foot:SetShown(not bare)
    head:SetShown(not bare and its.back == true)
    land:SetShown(home ~= nil and home ~= false)
    if home then
        Look.Cut(land, Art.Land(), CUT[1], CUT[2], CUT[3], CUT[4])
        local bright = its.dim or BRIGHT
        land:SetVertexColor(bright, bright, bright)
    end
    if place and not bare then
        painting.Put(place, "open", 0, TOP, PART, HIGH, its.dim or 1)
    else
        painting.Hide()
    end
    local falls = its.falls or FALLS
    Look.Place(foot, 0, falls, PART, Look.HIGH - falls)
end

-- The shadows on it, under whoever stands there: { x, y (the middle of one), wide, high (to either side), how dark } each.
function Backdrop.Shade(list)
    for i, its in ipairs(list) do
        shadows[i] = shadows[i] or Look.Glow(window, "BACKGROUND", 1, Look.BLACK, 1)
        Look.Tint(shadows[i], Look.BLACK, its[5])
        Look.Around(shadows[i], its[1], its[2], its[3], its[4])
        shadows[i]:Show()
    end
    for i = #list + 1, #shadows do shadows[i]:Hide() end
end

-- Its pieces, for the tests.
function Backdrop.Shadows() return shadows end
function Backdrop.Parts() return { land = land, painting = painting, foot = foot, head = head, sides = sides } end
