-- How all that is in view looks, in five signs: what is written, its size, color and place; the pictures; the plain shades;
-- what takes the mouse; and the figures. A page has the signs it had before only where every piece of it looks as it did and
-- stands where it stood. For the tests: tour_test.lua has those of every page.
-- usage (from the project's folder): local Looks = dofile("tests/looks.lua")
--   Looks.Lines(w[, frame])  a line for each piece, by kind: { words = { ... }, pictures = ..., shades = ..., clicks = ...,
--                            figures = ... }; the window by default
--   Looks.Signs(some, ...)   "1f0c55a2 9d3e...": the signs of one such list, or of several together
--   Looks.KINDS              the kinds, in the order of their signs
local Places = dofile("tests/places.lua")
local Looks = { KINDS = { "words", "pictures", "shades", "clicks", "figures" } }

-- A number as it is written into a line: in tenths, or in so many parts of one.
local function Whole(value, parts)
    if type(value) ~= "number" then return tostring(value) end
    return tostring(math.floor(value * (parts or 10) + 0.5))
end
local function All(list, parts)
    local some = {}
    for i = 1, 8 do some[i] = list and list[i] ~= nil and Whole(list[i], parts) or nil end
    return table.concat(some, " ")
end
local function Tone(color) return color and All({ color.r or color[1], color.g or color[2], color.b or color[3], color.a or color[4] }, 255) or "" end

local function Written(r)
    return table.concat({ r.text, tostring(r.letters or r.font), Whole(r.fontSize), r.flags or "", Tone(r.color), r.justify or "",
        Tone(r.shadow), All(r.shadowAt) }, "|")
end
local function Drawn(r)
    local masks = {}
    for i, mask in ipairs(r.masks or {}) do masks[i] = tostring(mask.file) end
    local gradient = r.gradient and table.concat({ tostring(r.gradient.way), Tone(r.gradient.from), Tone(r.gradient.to) }, " ") or ""
    return table.concat({ tostring(r.file), All(r.coords, 1000), Tone(r.color), gradient, Whole(r.gray == true and 1 or r.gray or 0, 100),
        r.blend or "", table.concat(masks, " ") }, "|")
end

function Looks.Lines(w, window)
    window = window or w.env.KinetixPVPForeverFrame
    local at, by = Places(w, window), {}
    for _, kind in ipairs(Looks.KINDS) do by[kind] = {} end
    local function Add(kind, frame, r, ...)
        by[kind][#by[kind] + 1] = table.concat({ All(at.Rect(r)), "level " .. tostring(frame.level), ... }, "|")
    end
    for _, its in ipairs(at.pieces) do
        local r = its.r
        if its.figure then
            local camera = {}
            for name, values in pairs(r.set or {}) do camera[#camera + 1] = name .. " " .. All(values, 1000) end
            table.sort(camera)
            Add("figures", r, r, table.concat(camera, ", "))
            for _, actor in ipairs(r.cast or {}) do
                local model = actor.model or {}
                Add("figures", r, r, tostring(actor.shown), All(actor.place, 100), Whole(actor.size, 1000), Whole(actor.yaw, 100),
                    All(actor.animation, 100), tostring(actor.sheathed), tostring(model.look or model.extra or model.race or model.of),
                    tostring(actor.seated ~= nil), Whole(at.Alpha(r), 100))
            end
        elseif its.seen and not (its.kind == 2 and (r.text == nil or r.text == "")) then
            local file = tostring(r.file)
            local plain = file:find("WHITE8X8", 1, true) or file:find("Glow.tga", 1, true)
            Add(its.kind == 2 and "words" or plain and "shades" or "pictures", r.parent, r, its.layer .. " " .. its.sub,
                Whole(at.Alpha(r), 100), its.kind == 2 and Written(r) or Drawn(r))
        end
    end
    for _, frame in ipairs(w.frames) do
        local takes = frame.kind == "Button" or frame.kind == "CheckButton" or frame.kind == "EditBox" or frame.mouse
        if takes and at.Inside(frame) and frame:IsVisible() and (#frame.points > 0 or frame == window) then
            Add("clicks", frame, frame, frame.kind, frame.scripts.OnClick and "click" or "", frame.scripts.OnDragStart and "drag" or "")
        end
    end
    for _, kind in ipairs(Looks.KINDS) do table.sort(by[kind]) end
    return by
end

-- One sign for many lines, of eight figures.
local function Sign(lines)
    local sum = 2166136261
    for _, line in ipairs(lines) do
        for i = 1, #line do sum = (sum ~ line:byte(i)) * 16777619 & 0xffffffff end
        sum = (sum ~ 10) * 16777619 & 0xffffffff
    end
    return ("%08x"):format(sum)
end
function Looks.Signs(...)
    local signs = {}
    for i, kind in ipairs(Looks.KINDS) do
        local lines = {}
        for _, some in ipairs({ ... }) do for _, line in ipairs(some[kind]) do lines[#lines + 1] = line end end
        signs[i] = Sign(lines)
    end
    return table.concat(signs, " ")
end

return Looks
