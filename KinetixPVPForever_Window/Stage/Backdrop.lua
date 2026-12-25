local _, ns = ...
if not ns.NAME then return end

-- What is behind the character on the stage at the window's left (Stage.lua): the cloth of his side with its crest around
-- him, or the painting of a battleground he is shown in; up into the dark under the menu's words, light on it, the window's
-- night at its edges and at its foot, where what is written about him stands; the floor under him and the shadows there. In
-- the minimal view it is the night alone, and a thin line between it and the page.

local Backdrop = {}
ns.Backdrop = Backdrop
local Look, Art = ns.Look, ns.Art

local RIM, NIGHT = Look.RIM, Look.NIGHT
local HIGH = Look.HIGH - 2 * RIM                  -- how high it is; its corner is that of what the edge holds
-- The cloth is a tall banner of the game's, COLUMNS by ROWS dots. Only what is between FROM and TO is drawn, without its
-- gold hems, and of its height what is between TOP and END; the plain cloth at either side of that is drawn out over the
-- rest, so much of the whole (HEM).
local COLUMNS, ROWS, FROM, TO, TOP, END, HEM = 341, 506, 57, 287, 102, 482, 0.15
local BRIGHTER = 0.5                              -- how much of it is laid over it as light
local SEEN, LAID = 0.62, 0.8                      -- how strong a painting is there, and its own light over it
-- The night over it at its right and its foot: over so much of it, and at the foot how far down that is not yet all.
local RIGHT, FOOT, FALL = 170, 230, 138
local cloth, painting, dark, shine, floor = {}, {}, {}, nil, nil
local LINE = { Look.PART + 1, 70, Look.HIGH - 90 }    -- the thin line: its place, its top, how long it is
local stage, line, shadows = nil, nil, {}
local laid                                        -- how wide it is now

-- All of it, so wide.
local function Lay(wide)
    if wide == laid then return end
    laid = wide
    local side = wide * HEM
    local parts = { { side, wide - 2 * side }, { 0, side }, { wide - side, side } }
    for i, part in ipairs(cloth) do
        local its = parts[math.ceil(i / 2)]
        Look.Place(part, RIM + its[1], RIM, its[2], HIGH)
    end
    for _, part in ipairs(painting) do Look.Place(part, RIM, RIM, wide, HIGH) end
    Look.Around(shine, RIM + wide / 2, 243, 250)
    for i, its in ipairs({ { 0, 0, 70, HIGH }, { 0, 0, wide, 100 }, { wide - RIGHT, 0, RIGHT + 1, HIGH },
        { wide, 0, Look.WIDE - 2 * RIM - wide, HIGH }, { 0, HIGH - FOOT, wide, FALL },
        { 0, HIGH - FOOT + FALL, wide, FOOT - FALL } }) do
        Look.Place(dark[i], RIM + its[1], RIM + its[2], its[3], its[4])
    end
end

function Backdrop.Make(window)
    stage = window
    Look.Place(Look.Flat(window, "BACKGROUND", -8, NIGHT), RIM, RIM, Look.WIDE - 2 * RIM, HIGH)

    for _, its in ipairs({ { FROM, TO }, { FROM - 4, FROM }, { TO, TO + 4 } }) do
        for sub, light in pairs({ [-7] = false, [-6] = true }) do
            local part = Look.Piece(window, Art.Side().cloth, "BACKGROUND", sub, its[1] / COLUMNS, its[2] / COLUMNS,
                TOP / ROWS, END / ROWS)
            if light then
                part:SetBlendMode("ADD")
                part:SetAlpha(BRIGHTER)
            end
            cloth[#cloth + 1] = part
        end
    end
    for i = 1, 2 do painting[i] = Look.Picture(window, nil, "BACKGROUND", i - 8) end
    painting[2]:SetBlendMode("ADD")
    shine = Look.Glow(window, "BACKGROUND", -5, Art.Side().light, 0.26)

    -- The night at its left, at its top, at its right, where the pages begin, all there, and at its foot.
    for i, its in ipairs({ { -4, "HORIZONTAL", 0.85, 0 }, { -3, "VERTICAL", 0, 1 }, { -2, "HORIZONTAL", 0, 1 },
        { -2, "HORIZONTAL", 1, 1 }, { -1, "VERTICAL", 0.94, 0 }, { -1, "VERTICAL", 1, 0.94 } }) do
        dark[i] = Look.Shade(window, "BACKGROUND", its[1], its[2], NIGHT, its[3], NIGHT, its[4])
    end
    floor = Look.Glow(window, "BACKGROUND", 0, Look.WHITE, 0.34)
    line = Look.Flat(window, "BACKGROUND", 0, Look.WHITE, 0.09)
    Look.Place(line, LINE[1], LINE[2], 1, LINE[3])
    Lay(Look.PART - RIM)
end

-- As the page in view has it (Stage.lua): the painting of a place behind him, or his side's cloth; where on the floor he
-- stands; and how wide it is.
function Backdrop.Set(its)
    local bare = ns.Minimal()
    local face = its.place and Art.Face(its.place)
    Lay(its.wide or Look.PART - RIM)
    line:SetShown(bare)
    floor:SetShown(not bare)
    for _, part in ipairs(cloth) do part:SetShown(not (face or bare)) end
    shine:SetShown(not (face or bare))
    for i, part in ipairs(painting) do
        part:SetShown(face ~= nil and not bare)
        if face and not bare then
            Look.Show(part, face.file)
            part:SetTexCoord(face.stage[1], face.stage[2], face.stage[3], face.stage[4])
            part:SetDesaturation(face.plain and 1 or 0)
            Look.Tint(part, face.color, i == 1 and SEEN or SEEN * LAID * face.light)
        end
    end
    Look.Tint(floor, face and face.glow or Art.Side().floor, 0.34)
    Look.Around(floor, its.x, its.y - 1, its.party and 236 or 180, its.party and 38 or 33)
end

-- The shadows on it, under whoever stands there: { x, y (the middle of one), wide, high (to either side), how dark } each.
function Backdrop.Shade(list)
    for i, its in ipairs(list) do
        shadows[i] = shadows[i] or Look.Glow(stage, "BACKGROUND", 1, Look.BLACK, 1)
        Look.Tint(shadows[i], Look.BLACK, its[5])
        Look.Around(shadows[i], its[1], its[2], its[3], its[4])
        shadows[i]:Show()
    end
    for i = #list + 1, #shadows do shadows[i]:Hide() end
end

-- Its pieces, for the tests.
function Backdrop.Shadows() return shadows end
function Backdrop.Parts() return { cloth = cloth, painting = painting, floor = floor, line = line } end
