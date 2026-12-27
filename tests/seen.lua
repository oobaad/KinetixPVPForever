-- What the player sees of KinetixPVPForever's window, and what he can do there, by the words that stand in it: so a test says
-- "click on Warsong" and reads what is there then, and need not know what the page is made of. For the tests, and draw.lua.
-- usage (from the project's folder):
--   local Seen = dofile("tests/seen.lua")
--   local at = Seen(w[, frame])        as it is now, of the window by default; after a click it is asked for anew
--   at.Left(), at.Right()              what is written at the left, and in the list at the right, a line for each: words side
--                                      by side with " | " between them, one under the other in a row with " / "
--   at.Menu(), at.Tabs()               the words of the menu, the one that is lit in [ ]; the same of the tabs
--   at.All()                           everything, for a frame that is not the window
--   at.Has(words)                      whether these stand somewhere
--   at.Find(words[, n])                the piece of writing with these words, the n-th from the top; an error for none
--   at.Click(words[, n[, button]])     a click on what is under them; at.Tip(words[, n]): the pointer there, and what the
--                                      tooltip says: its lines with " / " between them, what stands at their right after " = "
--   at.On(words[, n])                  the piece that takes the mouse where these words stand
--   at.Box(words[, n])                 the box to tick at the left of these words: "on", "some" or "off"; nil for none; and
--                                      the piece a click on it goes to
--   at.Rows()                          the rows of the list that are in view, from the top: { frame, words, box, piece } each,
--                                      box as with at.Box, piece: what takes the mouse where its first words stand
--   at.Row(words)                      the piece of the row there with these words in it, whole ones; an error for none
--   Seen.Each(w, fn)                   the list scrolled from its first row to its last: fn(row, at) for each row, once
--   Seen.Whole(w)                      the words of every row of the list, a line each, as if there were room for all of
--                                      them; Seen.Whole(w, true): with "[x] " or "[ ] " before what has a box
--   Seen.Tips(w)                       what the pointer is told on everything in the list, a line for each, once
--   Seen.To(w, words)                  the list scrolled until a row with these words is in view as a whole, and what is seen
--                                      then; an error for none
--   Seen.Search(w, words)              these words looked for in the field over the list; "" for none
--   at.At(x, y)                        what takes the mouse at a place of the window
--   at.Pieces([true])                  all that takes the mouse in the list, or at the left; at.Tips([true]): what the pointer
--                                      is told on each of them, a line for each
--   at.Icons()                         the pictures to click or to point at in the list, from the top: at.Point(piece)
--   at.wrong, at.cut                   what places.lua finds

local Places = dofile("tests/places.lua")

local LIST, HEAD = 552, 50                          -- where the list at the right begins, and where the menu ends

local function Plain(text)
    return (tostring(text or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T[^|]*|t", function(icon)
        return icon:find("Gold") and "g" or icon:find("Silver") and "s" or icon:find("Copper") and "c" or "*"
    end))
end

local Seen
Seen = setmetatable({ Plain = Plain }, { __call = function(_, w, window)
    window = window or w.env.KinetixPVPForeverFrame
    local at = Places(w, window)
    local texts = {}
    for _, p in ipairs(at.pieces) do
        local r = p.r
        if p.kind == 2 and r.text and r.text ~= "" and p.seen then
            local rect = at.Rect(r)
            texts[#texts + 1] = { r = r, words = Plain(r.text), left = rect[1], right = rect[3], top = rect[2], foot = rect[4],
                y = (rect[2] + rect[4]) / 2, size = r.fontSize or 12, seen = p.seen }
        end
    end
    -- The row of a list a piece belongs to: what stands right under the page that scrolls.
    local function Row(r)
        local frame, row = r.parent, nil
        while frame and frame ~= window do
            local parent = frame.parent
            if parent and parent.parent and parent.parent.child == parent then row = frame end
            frame = parent
        end
        return row
    end

    -- Some of them in words: those of a row, or of one height, in a line.
    local function Lines(Fits)
        local groups, by = {}, {}
        for _, its in ipairs(texts) do
            if Fits(its) then
                local row = Row(its.r)
                local group = row and by[row]
                if not row then
                    for _, one in ipairs(groups) do
                        if not one.row and math.abs(one.y - its.y) < 0.35 * math.max(one.size, its.size) then group = one end
                    end
                end
                if not group then
                    group = { row = row, y = row and at.Rect(row)[2] or its.y, size = its.size }
                    groups[#groups + 1] = group
                    if row then by[row] = group end
                end
                group[#group + 1] = its
            end
        end
        table.sort(groups, function(a, b) if a.y ~= b.y then return a.y < b.y end return a[1].left < b[1].left end)
        local lines = {}
        for i, group in ipairs(groups) do
            -- What stands on one line first put together: "6", "of" and "9" are "6 of 9".
            table.sort(group, function(a, b) if math.abs(a.left - b.left) > 1 then return a.left < b.left end return a.y < b.y end)
            local some = {}
            for _, its in ipairs(group) do
                local before = some[#some]
                local on
                for _, one in ipairs(some) do
                    if math.abs(one.foot - its.foot) < 0.5 * math.max(one.size, its.size) and its.left - one.right < 9
                        and its.left >= one.right - 1 then on = one end
                end
                if on then
                    on.words, on.right, on.foot = on.words .. (its.left - on.right > 1.5 and " " or "") .. its.words, its.right,
                        math.max(on.foot, its.foot)
                elseif before and math.abs(before.left - its.left) <= 1 and its.y > before.y then
                    some[#some + 1] = { words = its.words, left = its.left, right = its.right, foot = its.foot, size = its.size,
                        y = its.y, under = true }
                else
                    some[#some + 1] = { words = its.words, left = its.left, right = its.right, foot = its.foot, size = its.size,
                        y = its.y }
                end
            end
            local words = ""
            for n, one in ipairs(some) do words = words .. (n == 1 and "" or one.under and " / " or " | ") .. one.words end
            lines[i] = words
        end
        return table.concat(lines, "\n")
    end

    function at.Left() return Lines(function(its) return its.left < LIST and its.top > HEAD end) end
    function at.Right() return Lines(function(its) return its.left >= LIST - 8 and its.top > HEAD end) end
    function at.All() return Lines(function() return true end) end
    local function Words(Fits, Lit)
        local some = {}
        for _, its in ipairs(texts) do if Fits(its) then some[#some + 1] = its end end
        table.sort(some, function(a, b) return a.left < b.left end)
        for i, its in ipairs(some) do some[i] = Lit(its) and "[" .. its.words .. "]" or its.words end
        return table.concat(some, ", ")
    end
    -- The words in gold are the lit ones.
    local function Gold(its) return its.r.color and its.r.color[3] and its.r.color[1] == 1 and its.r.color[3] < 0.6 end
    function at.Menu() return Words(function(its) return its.top >= 0 and its.foot <= HEAD end, Gold) end
    function at.Tabs() return Words(function(its) return its.foot < 5 end, Gold) end

    function at.Find(words, n)
        local some = {}
        for _, its in ipairs(texts) do if its.words == words then some[#some + 1] = its end end
        table.sort(some, function(a, b) if a.top ~= b.top then return a.top < b.top end return a.left < b.left end)
        if not some[n or 1] then error(("nowhere to be seen: %s\n%s"):format(words, at.All()), 2) end
        return some[n or 1]
    end
    function at.Has(words)
        for _, its in ipairs(texts) do if its.words:find(words, 1, true) then return true end end
        return false
    end

    -- What takes the mouse at a place: the highest of those that lie there.
    local order = {}
    for i, frame in ipairs(w.frames) do order[frame] = i end
    local function Takes(frame)
        return frame.kind == "Button" or frame.kind == "CheckButton" or frame.kind == "EditBox" or frame.mouse
    end
    function at.At(x, y)
        local best
        for _, frame in ipairs(w.frames) do
            if Takes(frame) and at.Inside(frame) and frame:IsVisible() and (#frame.points > 0 or frame == window) then
                local r, clip = at.Rect(frame), at.Clip(frame)
                local in_ = x >= r[1] and x <= r[3] and y >= r[2] and y <= r[4]
                    and (not clip or x >= clip[1] and x <= clip[3] and y >= clip[2] and y <= clip[4])
                if in_ and (not best or frame.level > best.level or frame.level == best.level and order[frame] > order[best]) then
                    best = frame
                end
            end
        end
        return best
    end
    local function On(its) return at.At((its.seen[1] + its.seen[3]) / 2, (its.seen[2] + its.seen[4]) / 2) end
    -- The piece that takes the mouse where some words stand.
    function at.On(words, n) return On(at.Find(words, n)) end

    function at.Click(words, n, button)
        local piece = On(at.Find(words, n))
        if not w.click(piece, button) then error("nothing happens on a click on: " .. words, 2) end
        return piece
    end
    function at.Point(piece)
        w.point(nil)
        w.point(piece)
        if not (w.tooltip and w.tooltip.shown) then return "" end
        local lines = {}
        for i, line in ipairs(w.tooltip.lines) do
            lines[i] = Plain(line.text) .. (line.right and line.right ~= "" and " = " .. Plain(line.right) or "")
        end
        return table.concat(lines, " / ")
    end
    function at.Tip(words, n) return at.Point(On(at.Find(words, n))) end

    -- A box is a dark square of twenty; in it the tick, larger than there is room for, or a line for some of them.
    local function Box(its)
        local x, y
        for _, p in ipairs(at.pieces) do
            local r = p.kind == 1 and p.seen and at.Rect(p.r)
            if r and math.abs(r[3] - r[1] - 20) < 0.1 and math.abs(r[4] - r[2] - 20) < 0.1 and r[3] <= its.left and r[3] > its.left - 40
                and math.abs((r[2] + r[4]) / 2 - its.y) < 6 then x, y = (r[1] + r[3]) / 2, (r[2] + r[4]) / 2 end
        end
        if not x then return nil end
        local state = "off"
        for _, p in ipairs(at.pieces) do
            local r = p.kind == 1 and p.seen and at.Rect(p.r)
            if r and math.abs((r[1] + r[3]) / 2 - x) < 4 and math.abs((r[2] + r[4]) / 2 - y) < 4 then
                local wide, high = r[3] - r[1], r[4] - r[2]
                if math.abs(wide - high) < 0.1 and wide > 20.5 and wide < 24 then
                    state = "on"
                elseif math.abs(wide - 10) < 0.1 and math.abs(high - 2) < 0.1 then
                    state = "some"
                end
            end
        end
        return state, at.At(x, y)
    end
    function at.Box(words, n) return Box(at.Find(words, n)) end

    function at.Rows()
        local rows, by = {}, {}
        for _, its in ipairs(texts) do
            local row = its.left >= LIST - 8 and Row(its.r)
            if row and not by[row] then
                by[row] = { frame = row, words = Lines(function(one) return Row(one.r) == row end), first = its }
                rows[#rows + 1] = by[row]
            end
            if row and its.left < by[row].first.left then by[row].first = its end
        end
        for _, row in ipairs(rows) do row.box, row.piece = Box(row.first), On(row.first) end
        table.sort(rows, function(a, b) return at.Rect(a.frame)[2] < at.Rect(b.frame)[2] end)
        return rows
    end

    function at.Row(words)
        local sought = "%f[%w]" .. words:gsub("%p", "%%%0") .. "%f[^%w]"
        for _, row in ipairs(at.Rows()) do if row.words:find(sought) then return row.frame end end
        error(("no such row: %s\n%s"):format(words, at.All()), 2)
    end

    -- The signs of the roles in the row of some words, from the left: "T", "TD", "" for none; those behind its line, of whom a
    -- group needs, stand after a blank: "T HD".
    function at.Roles(words)
        local rect, some = at.Rect(at.Row(words)), {}
        for role, name in pairs(w.ns.Roles.ART) do
            local info = w.env.C_Texture.GetAtlasInfo(name)
            for _, p in ipairs(at.pieces) do
                local r = p.kind == 1 and p.r.file == info.file and p.r.coords and at.Rect(p.r)
                if r and p.r.coords[1] == info.leftTexCoord and p.r.coords[3] == info.topTexCoord and r[1] >= rect[1]
                    and r[2] >= rect[2] - 1 and r[4] <= rect[4] + 1 then some[#some + 1] = { r[1], role } end
            end
        end
        table.sort(some, function(a, b) return a[1] < b[1] end)
        local before = false
        for i, its in ipairs(some) do
            local behind = its[1] > rect[1] + 78
            some[i], before = (behind and not before and " " or "") .. its[2], behind
        end
        return table.concat(some)
    end

    -- All that takes the mouse in the list, or at the left, where a click or the pointer reaches it: from the top, then from
    -- the left; the row before what stands in it.
    function at.Pieces(left)
        local some = {}
        for _, frame in ipairs(w.frames) do
            if Takes(frame) and at.Inside(frame) and frame:IsVisible() and #frame.points > 0 then
                local r, clip = at.Rect(frame), at.Clip(frame)
                local top, foot = math.max(r[2], clip and clip[2] or r[2]), math.min(r[4], clip and clip[4] or r[4])
                local y, free = (top + foot) / 2, false
                for _, x in ipairs({ (r[1] + r[3]) / 2, r[1] + 3, r[3] - 3 }) do free = free or at.At(x, y) == frame end
                if free and foot - top > 6 and top > HEAD and (left == true) == ((r[1] + r[3]) / 2 < LIST) then
                    some[#some + 1] = { frame = frame, x = r[1], y = y }
                end
            end
        end
        table.sort(some, function(a, b)
            if math.abs(a.y - b.y) > 2 then return a.y < b.y end
            if a.x ~= b.x then return a.x < b.x end
            return order[a.frame] < order[b.frame]
        end)
        for i, its in ipairs(some) do some[i] = its.frame end
        return some
    end
    -- What the pointer is told on each of them, a line for each that says something.
    function at.Tips(left)
        local lines = {}
        for _, piece in ipairs(at.Pieces(left)) do
            local words = at.Point(piece)
            if words ~= "" then lines[#lines + 1] = words end
        end
        w.point(nil)
        return table.concat(lines, "\n")
    end

    -- What in the list, or at the left, takes the mouse without any words on it: the icons, from the top, then from the left.
    function at.Icons(left)
        local some = {}
        for _, frame in ipairs(w.frames) do
            if frame.kind == "Button" and at.Inside(frame) and frame:IsVisible() and #frame.points > 0 then
                local r, clip = at.Rect(frame), at.Clip(frame)
                local x, y = (r[1] + r[3]) / 2, (r[2] + r[4]) / 2
                local seen = not clip or y > clip[2] and y < clip[4]
                if seen and r[2] > HEAD and (left == true) == (x < LIST) and r[3] - r[1] <= 64 then
                    some[#some + 1] = { frame = frame, x = x, y = y }
                end
            end
        end
        table.sort(some, function(a, b) if math.abs(a.y - b.y) > 2 then return a.y < b.y end return a.x < b.x end)
        for i, its in ipairs(some) do some[i] = its.frame end
        return some
    end
    return at
end })

-- The places around him on Gear and on Guild, by the game's numbers for them: Seen.SLOTS, those at his left, then those at his
-- right; Seen.Squares(w)[a place's number] = what takes the mouse there. One that is not shown is left out, which the left
-- hand's alone can be. Hands back Seen(w) too.
local AT_LEFT, AT_RIGHT = { 1, 2, 3, 15, 5, 9, 16, 17, 18 }, { 10, 6, 7, 8, 11, 12, 13, 14 }
Seen.SLOTS = { 1, 2, 3, 15, 5, 9, 16, 17, 18, 10, 6, 7, 8, 11, 12, 13, 14 }
function Seen.Squares(w)
    local at, sides, by = Seen(w), { {}, {} }, {}
    for _, piece in ipairs(at.Pieces(true)) do
        local r = at.Rect(piece)
        local wide, x = r[3] - r[1], (r[1] + r[3]) / 2
        local side = math.abs(x - 61) < 1 and 1 or math.abs(x - 453) < 1 and 2
        if side and wide < 43 and math.abs(r[4] - r[2] - wide) < 0.5 then table.insert(sides[side], piece) end
    end
    for i, piece in ipairs(sides[1]) do by[#sides[1] < #AT_LEFT and AT_LEFT[i] == 17 and 18 or AT_LEFT[i]] = piece end
    for i, piece in ipairs(sides[2]) do by[AT_RIGHT[i]] = piece end
    return by, at
end

-- How far the list has to go on until the first row that is not yet in view as a whole stands at its top.
local function Far(at)
    local far = 0
    for _, row in ipairs(at.Rows()) do
        local rect, clip = at.Rect(row.frame), at.Clip(row.frame)
        if clip and rect[4] <= clip[4] + 0.5 then far = math.max(far, rect[4] - clip[2] - 2) end
    end
    return far > 0 and far or 100
end
-- So far at a time, and back to where it was.
function Seen.Each(w, fn)
    local pane = w.ns.Column.Parts().pane
    local start, seen = pane.offset, {}
    pane.Move(-1e6)
    repeat
        local before, at = pane.offset, Seen(w)
        for _, row in ipairs(at.Rows()) do
            local its, rect, clip = row.frame.its, at.Rect(row.frame), at.Clip(row.frame)
            local whole = not clip or rect[2] >= clip[2] - 0.5 and rect[4] <= clip[4] + 0.5
            if whole and not seen[its] then
                seen[its] = true
                fn(row, at)
            end
        end
        pane.Move(Far(at))
    until pane.offset == before
    pane.Move(start - pane.offset)
end
-- What the pointer is told on everything in the list, a line for each thing, once: as with at.Tips, for the whole list.
function Seen.Tips(w)
    local pane, lines, told = w.ns.Column.Parts().pane, {}, {}
    local start = pane.offset
    pane.Move(-1e6)
    repeat
        local before, at = pane.offset, Seen(w)
        for _, piece in ipairs(at.Pieces()) do
            local up = piece
            while up and not up.its do up = up.parent end
            local words = at.Point(piece)
            local of = up and up.its or piece
            told[of] = told[of] or {}
            if words ~= "" and not told[of][words] then lines[#lines + 1], told[of][words] = words, true end
        end
        pane.Move(Far(at))
    until pane.offset == before
    w.point(nil)
    pane.Move(start - pane.offset)
    return table.concat(lines, "\n")
end
function Seen.To(w, words)
    local pane, sought = w.ns.Column.Parts().pane, "%f[%w]" .. words:gsub("%p", "%%%0") .. "%f[^%w]"
    pane.Move(-1e6)
    repeat
        local before, at = pane.offset, Seen(w)
        for _, row in ipairs(at.Rows()) do
            local rect, clip = at.Rect(row.frame), at.Clip(row.frame)
            if row.words:find(sought) and (not clip or rect[2] >= clip[2] - 0.5 and rect[4] <= clip[4] + 0.5) then return at end
        end
        pane.Move(Far(at))
    until pane.offset == before
    error(("no such row: %s\n%s"):format(words, Seen.Whole(w)), 2)
end
function Seen.Whole(w, boxes)
    local lines = {}
    Seen.Each(w, function(row)
        lines[#lines + 1] = (boxes and row.box and (row.box == "on" and "[x] " or "[ ] ") or "") .. row.words
    end)
    return table.concat(lines, "\n")
end
function Seen.Search(w, words)
    local field = w.ns.Column.Parts().field
    if field:GetText() ~= "" then w.click(field.cross) end
    field:SetFocus()
    if words ~= "" then w.write(field, words) end
    w.pass(0.2)
    return Seen(w)
end
return Seen
