-- Where every visible piece of KinetixPVPForever's window stands, as the made-up game holds it, in the order the game draws
-- them in, and what is wrong with them. For the window's tests and for draw.lua, which draws it.
-- usage (from the project's folder): local at = dofile("tests/places.lua")(w[, frame])   -- the window by default
--   at.pieces   { r = the picture, the writing or the scene of the figure }, from the back to the front
--   at.Before(r, other)  which of two one reads first
--   at.Rect(r)  its left, top, right and bottom from the window's top left, in the window's units; at.Clip(frame): the part
--               of the window it is seen in, nil for all of it; at.Alpha(r)
--   at.wrong    in words: pieces of one height that lie over each other and do not look the same whichever is first (the
--               game may draw either first); writing over writing with nothing solid between them, or out of the window,
--               the frame or the page it belongs to, or on the window's own edge; a circle beside the picture it is cut from;
--               a picture whose strength was set in two ways that may be one; a frame without a size, as the game shows
--               nothing that stands in one; a shade over the metal along the window's edge

local FX = { LEFT = 0, RIGHT = 1, TOP = 0.5, BOTTOM = 0.5, CENTER = 0.5, TOPLEFT = 0, TOPRIGHT = 1, BOTTOMLEFT = 0, BOTTOMRIGHT = 1 }
local FY = { LEFT = 0.5, RIGHT = 0.5, TOP = 0, BOTTOM = 1, CENTER = 0.5, TOPLEFT = 0, TOPRIGHT = 0, BOTTOMLEFT = 1, BOTTOMRIGHT = 1 }
local LAYER = { BACKGROUND = 1, BORDER = 2, ARTWORK = 3, OVERLAY = 4, HIGHLIGHT = 5 }
-- The bronze frame, large and small: its outermost dots are clear, and nothing but these may lie over a neighbor.
local CLEAR = { [8203427] = 1.5, [8203429] = 1.5 }
-- The window with the pages: how wide it is, and how near its edge no writing of its own may come.
local PAGES, EDGE = 1040, 13
-- That edge: the picture of its corners, and how far its metal reaches in.
local CORNER, METAL = 8069116, 6

return function(w, window)
    window = window or w.env.KinetixPVPForeverFrame
    local at = { pieces = {}, wrong = {}, cut = {} }
    local rects = { [window] = { 0, 0, window.width, window.height } }

    local function Rect(r)
        if rects[r] then return rects[r] end
        local parent = r.parent and Rect(r.parent) or { 0, 0, 0, 0 }
        local wide, high = r.width or 0, r.height or 0
        if r.kind == "FontString" then
            if wide == 0 then wide = r:GetUnboundedStringWidth() end
            high = r:GetStringHeight()
        end
        local rect
        if r.parent and r.parent.child == r then
            local y = parent[2] - (r.parent.vscroll or 0)
            rect = { parent[1], y, parent[1] + wide, y + high }
        elseif #r.points == 0 then
            error("a piece without a place: " .. r.kind .. " " .. tostring(r.text or r.file))
        elseif r.points[1][1] == "ALL" then
            rect = Rect(r.points[1][2] or r.parent)
        else
            local p = r.points[1]
            local point, to, corner, x, y = p[1], p[2], p[3], p[4], p[5]
            if r.points[2] or type(to) ~= "table" then error("a piece with a place of another kind") end
            local other = Rect(to)
            local x1 = other[1] + (other[3] - other[1]) * FX[corner] + (x or 0) - wide * FX[point]
            local y1 = other[2] + (other[4] - other[2]) * FY[corner] - (y or 0) - high * FY[point]
            rect = { x1, y1, x1 + wide, y1 + high }
        end
        rects[r] = rect
        return rect
    end
    at.Rect = Rect
    -- Which of two one reads first: the higher one, then the one further left, then the smaller one.
    function at.Before(a, b)
        local one, other = Rect(a), Rect(b)
        for _, n in ipairs({ 2, 1, 4, 3 }) do if math.abs(one[n] - other[n]) > 0.001 then return one[n] < other[n] end end
        return false
    end

    function at.Clip(frame)
        local clip
        while frame do
            if frame.kind == "ScrollFrame" then
                local r = Rect(frame)
                clip = clip and { math.max(clip[1], r[1]), math.max(clip[2], r[2]), math.min(clip[3], r[3]), math.min(clip[4], r[4]) } or r
            end
            frame = frame.parent
        end
        return clip
    end
    function at.Alpha(frame)
        local alpha = 1
        while frame do
            alpha = alpha * (frame.alpha or 1)
            frame = frame.parent
        end
        return alpha
    end

    ------------------------------------------------------------------ the pieces, in the order they are drawn

    local function Inside(frame)
        while frame do
            if frame == window then return true end
            frame = frame.parent
        end
        return false
    end
    at.Inside = Inside
    local frames, pieces = {}, at.pieces
    for i, frame in ipairs(w.frames) do frames[frame] = i end
    for kind, list in ipairs({ w.textures, w.texts }) do
        for i, r in ipairs(list) do
            -- What lights a button up is seen under the pointer alone.
            if not r.mask and r ~= r.parent.HighlightTexture and Inside(r.parent) and r:IsVisible() then
                pieces[#pieces + 1] = { r = r, kind = kind, level = r.parent.level, frame = frames[r.parent], layer = LAYER[r.layer],
                    sub = r.sub or 0, number = i }
            end
        end
    end
    for frame, i in pairs(frames) do
        if frame.kind == "ModelScene" and Inside(frame) and frame:IsVisible() then
            pieces[#pieces + 1] = { r = frame, kind = 1, level = frame.level, frame = i, layer = 0, sub = 0, number = 0, figure = true }
        end
    end
    table.sort(pieces, function(a, b)
        for _, key in ipairs({ "level", "layer", "sub", "kind" }) do
            if a[key] ~= b[key] then return a[key] < b[key] end
        end
        -- Those of one height as one reads them: the code may make them in any order, and a page is made as it is needed.
        -- Where two of them lie over each other and do not look the same whichever is first, that is told below.
        if at.Before(a.r, b.r) then return true elseif at.Before(b.r, a.r) then return false end
        for _, key in ipairs({ "frame", "number" }) do
            if a[key] ~= b[key] then return a[key] < b[key] end
        end
        return false
    end)

    ------------------------------------------------------------------ what is wrong with them

    local told = {}
    local function Wrong(words, ...)
        words = words:format(...)
        if not told[words] then at.wrong[#at.wrong + 1] = words end
        told[words] = true
    end
    local function Name(p) return p.figure and "the figure" or tostring(p.r.text or p.r.file) end
    -- With WHERE set outside, its four sides and its color, too: to find it.
    local function Where(p)
        if not os.getenv("WHERE") then return "" end
        local r, c = Rect(p.r), p.r.color or {}
        return (" (%.1f %.1f %.1f %.1f; %s)"):format(r[1], r[2], r[3], r[4], table.concat({ c[1] or "-", c[2], c[3], c[4] }, " "))
    end
    -- What of a piece is seen; nil for nothing.
    local function Seen(p)
        local r, clip = Rect(p.r), at.Clip(p.r.parent)
        if not clip then return r end
        local seen = { math.max(r[1], clip[1]), math.max(r[2], clip[2]), math.min(r[3], clip[3]), math.min(r[4], clip[4]) }
        return seen[1] < seen[3] and seen[2] < seen[4] and seen or nil
    end
    local function Over(a, b, by) return a[1] < b[3] - by and b[1] < a[3] - by and a[2] < b[4] - by and b[2] < a[4] - by end
    local function Beside(a, b) return a[1] < b[1] - 0.5 or a[3] > b[3] + 0.5 end    -- a not between b's sides
    -- Two plain shades or two soft shadows of one color: whichever is drawn first, they look the same.
    local function Plain(r)
        local c = r.gradient and { r.gradient.from.r, r.gradient.from.g, r.gradient.from.b } or r.color
        local file = tostring(r.file)
        return (file:find("WHITE8X8", 1, true) or file:find("Glow.tga", 1, true)) and c and table.concat({ c[1], c[2], c[3] }, " ")
    end
    -- A plain shade nothing is seen through.
    local function Solid(p)
        local r = p.r
        if p.kind ~= 1 or p.figure or not Plain(r) or not tostring(r.file):find("WHITE8X8", 1, true) or at.Alpha(r) < 1 then return false end
        if r.gradient then return (r.gradient.from.a or 1) == 1 and (r.gradient.to.a or 1) == 1 end
        return (r.color[4] or 1) == 1
    end
    -- Whether one such lies between two pieces, over all they have in common.
    local function Hidden(j, i)
        local a, b = pieces[i].seen, pieces[j].seen
        local l, t, r, d = math.max(a[1], b[1]), math.max(a[2], b[2]), math.min(a[3], b[3]), math.min(a[4], b[4])
        for k = j + 1, i - 1 do
            local s = pieces[k].seen
            if s and Solid(pieces[k]) and s[1] <= l and s[2] <= t and s[3] >= r and s[4] >= d then return true end
        end
        return false
    end
    local metal                                         -- how high the edge stands
    for _, p in ipairs(pieces) do if p.r.file == CORNER then metal = p.level end end
    for i, a in ipairs(pieces) do
        a.seen = Seen(a)
        if metal and a.level > metal and a.seen and tostring(a.r.file):find("WHITE8X8", 1, true) and (a.seen[1] < METAL
            or a.seen[2] < METAL or a.seen[3] > window.width - METAL or a.seen[4] > window.height - METAL) then
            Wrong("over the window's edge: %s", Name(a))
        end
        local frame = a.r.parent
        while frame and frame ~= window do
            local r = Rect(frame)
            if r[3] - r[1] < 1 or r[4] - r[2] < 1 then Wrong("in a frame without a size: %s", Name(a)) end
            frame = frame.parent
        end
        local writing = a.kind == 2 and a.r.text ~= "" and a.r.text ~= nil
        if a.seen and writing then
            -- What stands within a frame that reaches out of the window itself, as a tab at its edge, belongs there.
            local own = Rect(a.r.parent)
            local within = a.seen[1] >= own[1] and a.seen[2] >= own[2] and a.seen[3] <= own[3] and a.seen[4] <= own[4]
            if not within and (a.seen[1] < 0 or a.seen[2] < 0 or a.seen[3] > window.width or a.seen[4] > window.height) then
                Wrong("out of the window: %s", Name(a))
            end
            if Beside(a.seen, Rect(a.r.parent)) then Wrong("out of its frame: %s", Name(a)) end
            local s = a.seen
            if window.width == PAGES and (s[1] < EDGE or s[2] < EDGE or s[3] > PAGES - EDGE or s[4] > window.height - EDGE) then
                Wrong("on the window's edge: %s", Name(a))
            end
            if a.r.wrap == false and a.r.width and a.r.width > 0 and a.r:GetUnboundedStringWidth() > a.r.width then
                at.cut[#at.cut + 1] = a.r.text
            end
        end
        local page = at.Clip(a.r.parent)
        if page and Beside(Rect(a.r), page) then
            Wrong("out of its page at the side: %s", Name(a))
        end
        for _, mask in ipairs(a.r.masks or {}) do
            for n, side in ipairs(Rect(mask)) do
                if math.abs(side - Rect(a.r)[n]) > 0.5 then Wrong("a circle beside its picture: %s", Name(a)) end
            end
        end
        if a.kind == 1 and (a.r.alpha or 1) ~= 1 and (a.r.color and a.r.color[4] or 1) ~= 1 then
            Wrong("strength set twice: %s", Name(a))
        end
        for j = 1, i - 1 do
            local b = pieces[j]
            if a.seen and b.seen and Over(a.seen, b.seen, math.max(0.5, CLEAR[a.r.file] or 0, CLEAR[b.r.file] or 0)) then
                local same = Plain(a.r) and Plain(a.r) == Plain(b.r)
                if writing and b.kind == 2 and b.r.text ~= "" and b.r.text ~= nil then
                    if not Hidden(j, i) then Wrong("writing over writing: %s, %s", Name(b), Name(a)) end
                elseif a.level == b.level and a.layer == b.layer and a.sub == b.sub and a.frame ~= b.frame
                    and a.r.parent ~= b.r and b.r.parent ~= a.r and not same then
                    Wrong("level %d: %s over %s", a.level, Name(b) .. Where(b), Name(a) .. Where(a))
                elseif a.kind == 1 and b.kind == 1 and a.frame == b.frame and a.layer == b.layer and a.sub == b.sub
                    and Over(a.seen, b.seen, 1.01) and not same then
                    Wrong("one layer: %s over %s", Name(b), Name(a))
                end
            end
        end
    end
    return at
end
