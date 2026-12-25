local _, ns = ...
if not ns.NAME then return end

-- The stage: the window's left, which shows whatever is picked at its right. Each page tells what that is, by its Stage():
-- { place: whose painting is behind him, "bg:529", "world"; nil: the cloth of his side
--   x, y: where on the floor he stands; high: how high he is there
--   pose: "ready", to fight; nil: at ease
--   ride: whether he may be seen with his mount there; mount: { x, y } the place of the button for that, nil: none
--   wear, empty: what is put on him over what he wears, and which of his places are empty meanwhile (Figure.lua)
--   who: another in his place, by { name, race, sex }, who wears that alone; none: nobody stands there
--   party: several side by side in his place (Party.lua)
--   wide: how wide it is where it takes more of the window than its left (NewRankPage.lua)
--   top: the middle of the first line of what is written under him; nil where that has its place without him too }.
-- What is written there is the page's own, in its caption, a room over him; most of it is figures over a word for each. In
-- the minimal view nobody stands there, and it is higher up, with its first line right under the menu.

local Stage = {}
ns.Stage = Stage
local Look, Controls = ns.Look, ns.Controls

local OVER = 11                                     -- so far above the window that room is; he stands under it (Window.lua)
local FIRST = 92                                    -- the middle of the first line there without him
Stage.FIRST = FIRST
local pages = {}

function Stage.Set(its)
    local bare = ns.Minimal()
    for _, page in ipairs(pages) do page.Raise(bare and its.top and its.top - FIRST or 0) end
    if bare then its = { x = its.x, y = its.y, high = its.high, wide = its.wide, none = true } end
    ns.Backdrop.Set(its)
    ns.Figure.Show(its)
    ns.Party.Show(its.party)
    ns.MountButton.Put(its.mount)
end

-- Figures with a word under each, side by side and line under line. Put(list, x, y, its): list: { figure (a number, or
-- words) or record ({ won, lost }), word, best (in gold), dim, Tell() (the lines of its tooltip), Click() } each; x: the
-- left end of the first, y: the middle of the first line; its: each: how many to a line; wide, high: how far from one to
-- the next, and from line to line; size: of the figures; rows: in the minimal view a line for each, its word at the left
-- and its figure at the right. Where the last line ends. Hide().
local BENEATH = { [Look.PLAIN] = 16, [Look.LARGE] = 18, [Look.BIG] = 23 }
local ROW, INSET = 24, 8
Stage.ROW = ROW
function Stage.Facts(parent)
    local facts = { cells = {} }
    local function Cell(i)
        local cell = CreateFrame("Button", nil, parent)
        cell.ground = Look.Flat(cell, "BACKGROUND", 0, Look.WHITE, 0.035)
        cell.figure, cell.word = Look.Write(cell, Look.LARGE, Look.CREAM), Look.Write(cell, Look.SMALL, Look.COLD)
        cell.record = Controls.Record(cell, Look.LARGE)
        Look.Tip(cell, function() return cell.its and cell.its.Tell and cell.its.Tell() end)
        function cell.Light(on)
            local its = cell.its
            Look.Tone(cell.figure, on and its.Click and Look.WHITE or its.tone or its.best and Look.GOLD
                or its.dim and Look.GRAY or Look.CREAM)
        end
        cell:RegisterForClicks("LeftButtonUp")
        ns.Script(cell, "OnClick", function() if cell.its.Click then cell.its.Click() end end)
        facts.cells[i] = cell
        return cell
    end
    -- One of them as a line of its own, from edge to edge.
    local function Line(cell, one, x, y, faint)
        local from, wide = x - INSET, Look.END - x + 2 * INSET
        cell.its, cell.figure.size, cell.word.size = one, Look.PLAIN, Look.PLAIN
        local words, middle = type(one.figure) == "number" and ns.Thousands(one.figure) or one.figure, ROW / 2
        cell.figure:SetShown(words ~= nil)
        local long = words and Look.Say(cell.figure, words, "RIGHT", wide - INSET, middle) or 0
        local won, lost = one.record and one.record.won or 0, one.record and one.record.lost or 0
        long = math.max(long, cell.record.Put(won, lost, "RIGHT", wide - INSET, middle, Look.PLAIN / Look.LARGE))
        Look.Say(cell.word, one.word, "LEFT", INSET, middle, wide - long - 3 * INSET, 10)
        Look.Tone(cell.word, one.best and Look.GOLD or Look.COLD)
        Look.Place(cell, from, y, wide, ROW)
        cell.ground:SetShown(faint)
        Look.Place(cell.ground, 0, 0, wide, ROW)
    end
    function facts.Put(list, x, y, its)
        if its.rows and ns.Minimal() then
            for i, one in ipairs(list) do
                local cell = facts.cells[i] or Cell(i)
                Line(cell, one, x, y + (i - 1) * ROW, i % 2 == 1)
                cell.Light(cell:IsMouseOver())
                cell:Show()
            end
            for i = #list + 1, #facts.cells do facts.cells[i]:Hide() end
            return y + #list * ROW
        end
        local size, down = its.size or Look.LARGE, 0
        for i, one in ipairs(list) do
            local cell = facts.cells[i] or Cell(i)
            local across, line = (i - 1) % its.each, math.floor((i - 1) / its.each)
            local half = size / 2 + 3
            cell.its, cell.figure.size, cell.word.size, down = one, size, Look.SMALL, line
            cell.ground:Hide()
            local words, long = type(one.figure) == "number" and ns.Thousands(one.figure) or one.figure, 0
            cell.figure:SetShown(words ~= nil)
            if words then long = Look.Say(cell.figure, words, "LEFT", 0, half, its.wide - 8, 12) end
            local won, lost = one.record and one.record.won or 0, one.record and one.record.lost or 0
            long = math.max(long, cell.record.Put(won, lost, "LEFT", 0, half, size / Look.LARGE))
            long = math.max(long, (Look.Say(cell.word, one.word, "LEFT", 0, half + BENEATH[size], its.wide - 8, 9)))
            Look.Tone(cell.word, one.tone or one.best and Look.GOLD or Look.COLD)
            Look.Place(cell, x + across * its.wide, y + line * its.high - half, long + 4, half + BENEATH[size] + 8)
            cell.Light(cell:IsMouseOver())
            cell:Show()
        end
        for i = #list + 1, #facts.cells do facts.cells[i]:Hide() end
        return y + down * its.high + BENEATH[size] + 8
    end
    return facts
end

------------------------------------------------------------------ a page

-- The plate at a page's left over all else that leads from what stands over another page back to that. Close() takes it
-- away.
function Stage.Back(page, Close)
    local back = Look.Chip(page, function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        Close()
        ns.Redraw()
    end, function() return { ns.W.BACK_TO:format(ns.W.PAGES[ns.Tabs.Picked()]) } end)
    back.Put(ns.W.BACK, "LEFT", Look.LEFT, Look.FIRST - 1, { least = 62 })
    return back
end

-- A page: its room at the window's right, and in that its caption, the room for what it writes on the stage, neither to be
-- seen until it is turned to. Turn(on): both shown or hidden together; one that was not in view comes up softly, but at once
-- in the minimal view. Raise(up): the caption so much higher than it is made.
local SOFT = 0.16                                   -- how long that takes, in seconds
function Stage.Page(window)
    local page = Look.Room(window)
    page.caption = Look.Room(window, OVER)
    page:Hide()
    page.caption:Hide()
    local seen, passed = false, 0
    local function Rise(_, more)
        passed = passed + more
        local share = math.min(1, passed / SOFT)
        page:SetAlpha(share)
        page.caption:SetAlpha(share)
        if share == 1 then ns.Script(page, "OnUpdate", nil) end
    end
    function page.Turn(on)
        page:SetShown(on)
        page.caption:SetShown(on)
        if on and not seen and ns.Minimal() then
            Rise(page, SOFT)
        elseif on and not seen then
            passed = 0
            ns.Script(page, "OnUpdate", Rise)
            Rise(page, 0)
        end
        seen = on
    end
    local raised = 0
    function page.Raise(up)
        if up == raised then return end
        raised = up
        page.caption:ClearAllPoints()
        page.caption:SetPoint("TOPLEFT", window, "TOPLEFT", 0, up)
        page.caption:SetSize(Look.WIDE, Look.HIGH)
    end
    pages[#pages + 1] = page
    return page
end
