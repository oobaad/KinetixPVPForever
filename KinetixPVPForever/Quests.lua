local _, ns = ...

-- The page of the quests of PVP (Field.lua): where he is with them, who is at the same, and what he can hand in. At the
-- right are the ten weeks of the Field of Honor with what each asks, what it gives and how far he is; the marks of honor he
-- can turn in, and the honor for those; and the quests there are only once that he has not done. On the stage is the week he
-- is at, or the one that is clicked on, and who of his guild, communities and friends is at the same one (Feats.lua).

local Quests = {}
ns.Quests = Quests
ns.Field.VIEWS.quest = Quests
local W, Game, Look, Art, Totals, Weekly = ns.W, ns.Game, ns.Look, ns.Art, ns.Totals, ns.Weekly
local Queue, Share, Crews = ns.Queue, ns.Share, ns.Crews

-- On the stage: the middles of the week's name, of what it asks, of the bar and of the figures; the middle of the heading of
-- who else is at it, of the first of those, from one to the next, and so many at the most.
local NAME, ASKS, BAR, CELLS, EACH = 378, 412, 434, 466, 4
local ALSO, FIRST, STEP, MOST = 510, 535, 28, 2
-- where nobody is: the heading of what the weeks have given so far, and that;
local SOON, SO = 510, 542
local HIGHER = 44                                   -- either so much higher where the week's own reward is not known
local WIDE = Look.END - Look.SIDE + 4
-- At the right: the middle of the heading, the first week's top, how high one is; the middle of its number, where its words
-- begin, and the right ends of the honor, the points and how it stands with it.
local TITLE, TOP, HIGH = 116, 130, 24
local ACROSS = Look.RIGHT - Look.LEFT
local NUMBER, WORDS, HONOR, POINTS, STATE = 16, 34, 319, 374, ACROSS - 10
-- the marks: the middle of their heading, how wide one of the five is
local MARKS, CELL, ICON, BESIDE = 398, ACROSS / 5, 13, 33
local ONCE, LINE, LINES = 472, 18, 5                -- the quests there are once: that of theirs, how high a line is, so many
                                                    -- lines in two columns, or in three where there are more than ten

local view, name, asks, back, fill, far, facts, so, also
local page, title, heads, marks, cells, once, none
local weeks, others, names = {}, {}, {}
local picked, week                                  -- the week clicked on, by its number; and the one on the stage

-- "Opens Dec 29".
local function Opens(its) return W.OPENS_AT:format(Totals.DateShort(Game.DayOf(its.opens))) end

-- How it stands with a week, in a few words, and their color; none for one that is done, which has the check.
local function State(its)
    if its.state == "ready" then return W.TURN_IN, Look.BRIGHT end
    if its.state == "on" then return W.OF:format(ns.Thousands(its.have), ns.Thousands(its.need)), Look.CREAM end
    if its.state == "open" then return W.NOT_ACCEPTED, Look.CREAM end
    if its.state == "shut" then return W.AFTER_WEEK:format(its.week - 1), Look.GRAY end
    if its.state == "later" then return Opens(its), Look.GRAY end
end

-- A week under the pointer; short: on a battleground's page, where a click opens this one.
function Quests.TellWeek(its, short)
    local lines = { W.WEEK_NAME:format(its.week), its.words, long = true }
    if its.honor > 0 then lines[#lines + 1] = { W.HONOR, ns.Thousands(its.honor) } end
    if its.points > 0 then lines[#lines + 1] = { W.POINTS, ns.Thousands(its.points) } end
    if its.legacy then lines[#lines + 1] = { W.LEGACY, "1" } end
    if its.state == "open" then
        lines[#lines + 1] = { W.FROM_WHOM, W.WITH_PLACE:format(Weekly.GIVER, Weekly.TOWN) }
    end
    if its.honor + its.points == 0 and its.state == "later" then lines[#lines + 1] = W.WEEK_LATER end
    if Weekly.Early() and its.state ~= "done" then lines[#lines + 1] = W.WEEK_LEVEL end
    if short then lines[#lines + 1] = { W.WEEK_TIP, tone = Look.GRAY } end
    return lines
end

------------------------------------------------------------------ on the stage

local function Also(i)
    local one = CreateFrame("Button", nil, view)
    one.name, one.far = Look.Write(one, Look.PLAIN, Look.CREAM), Look.Write(one, Look.PLAIN, Look.COLD)
    Look.Tip(one, function() return one.its and ns.Fellows.TellPlayer(one.its.name) end)
    one:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    ns.Script(one, "OnClick", function(_, button)
        if button == "RightButton" then ns.Menu.Open(one, one.its.name) end
    end)
    one.chip = Look.Chip(one, function()
        Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
        Queue.Act(one.group)
        ns.Redraw()
    end, function() return { one.its.name, W.WAY_TIPS[one.way] or nil, long = true } end)
    others[i] = one
    return one
end

-- What the weeks he has done gave, all together.
local function DrawSo(list, y)
    local done, honor, points, cells_ = 0, 0, 0, {}
    for _, its in ipairs(list) do
        if its.state == "done" then done, honor, points = done + 1, honor + its.honor, points + its.points end
    end
    local has, all = Weekly.Legacy(list)
    also:SetShown(done > 0)
    if done > 0 then Look.Say(also, W.WEEKS_SO, "LEFT", Look.SIDE, SOON - y) end
    for _, its in ipairs({ { done > 0 and W.OF:format(done, #list), W.WEEKS_DONE }, { honor, W.HONOR }, { points, W.POINTS,
        W.RAISES },
        { has > 0 and W.OF:format(has, all), W.LEGACIES, W.LEGACY_TIP } }) do
        if its[1] and its[1] ~= 0 then
            cells_[#cells_ + 1] = { figure = its[1], word = its[2], Tell = function() return { its[2], its[3] or W.SO_TIP,
                long = true } end }
        end
    end
    so.Put(cells_, Look.SIDE, SO - y, { each = EACH, wide = WIDE / EACH, high = 0 })
end

-- Who else is at that week, those he can group up with first; up: so much higher. Whether there are any.
local function DrawOthers(mine, up)
    local list = week.state ~= "done" and ns.Feats.AtWeek(week.week) or ns.EMPTY
    also:SetShown(list[1] ~= nil)
    if list[1] then
        local rest = #list - MOST
        Look.Say(also, rest > 0 and W.AT_CLOCK:format(W.ALSO_ON, W.MORE_OF:format(rest)) or W.ALSO_ON, "LEFT", Look.SIDE,
            ALSO - up)
    end
    for i = 1, math.max(#others, math.min(MOST, #list)) do
        local its, one = i <= MOST and list[i] or nil, others[i] or Also(i)
        one:SetShown(its ~= nil)
        if its then
            one.its, one.group = its, Queue.Group(its.name)
            Look.Place(one, Look.SIDE - 4, FIRST - up + (i - 1) * STEP - STEP / 2, WIDE, STEP)
            local right = WIDE - 4
            one.way = one.group and Queue.Way(one.group, mine)
            if one.group and Crews.Button(one.chip, one.group, right, STEP / 2, mine) then right = right - Crews.BUTTON - 12
            else one.chip:Hide() end
            local long = Look.Say(one.far, W.OF:format(ns.Thousands(its.have), ns.Thousands(its.need)), "RIGHT", right,
                STEP / 2)
            Look.Say(one.name, its.name, "LEFT", 4, STEP / 2, right - long - 16, 11)
            Look.Tone(one.name, Share.Tone(ns.Met.Facts(its.name)))
        end
    end
    return list[1] ~= nil
end

local function DrawStage(all)
    local its, list = week, {}
    Look.Say(name, W.WEEK_NAME:format(its.week), "LEFT", Look.SIDE, NAME)
    Look.Say(asks, its.words, "LEFT", Look.SIDE, ASKS, WIDE, 12)
    local through = its.need > 0 and math.min(1, its.have / its.need) or 0
    -- One that is not begun has none.
    back:SetShown(its.state == "on" or its.state == "ready" or its.state == "done")
    Look.Place(back, Look.SIDE, BAR, Look.END - Look.SIDE, 5)
    fill:SetShown(back:IsShown() and through > 0)
    Look.Place(fill, Look.SIDE, BAR, math.max(1, (Look.END - Look.SIDE) * through), 5)
    Look.Tint(fill, its.state == "done" and Look.GREEN or Look.GOLD)
    local words, tone = State(its)
    Look.Say(far, words or W.DONE, "RIGHT", Look.END, NAME + 6)
    Look.Tone(far, tone or Look.GREEN)
    local function Add(figure, word, tip)
        if figure > 0 then
            list[#list + 1] = { figure = figure, word = word, Tell = function() return { word, tip, long = true } end }
        end
    end
    Add(its.honor, W.HONOR, W.WEEK_GIVES)
    Add(its.points, W.POINTS, W.RAISES)
    Add(its.legacy and 1 or 0, W.LEGACY, W.LEGACY_TIP)
    facts.Put(list, Look.SIDE, CELLS, { each = EACH, wide = WIDE / EACH, high = 0 })
    local up = list[1] and 0 or HIGHER
    if DrawOthers(Queue.Mine(), up) then return so.Put(ns.EMPTY, Look.SIDE, SO, { each = EACH, wide = WIDE, high = 0 }) end
    DrawSo(all, up)
end

------------------------------------------------------------------ the weeks

local function Week(i)
    local row = CreateFrame("Button", nil, page)
    Look.Ground(row)
    row.number, row.words = Look.Write(row, Look.PLAIN, Look.GOLD), Look.Write(row, Look.PLAIN, Look.CREAM)
    row.gives = { honor = Look.Write(row, Look.PLAIN, Look.CREAM), points = Look.Write(row, Look.PLAIN, Look.CREAM) }
    row.state, row.check = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Picture(row, Art.CHECK, "ARTWORK")
    Look.Around(row.check, STATE - 8, HIGH / 2, 9)
    Look.Tip(row, function() return Quests.TellWeek(row.its) end)
    row:RegisterForClicks("LeftButtonUp")
    ns.Script(row, "OnClick", function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        picked = row.its.week
        ns.Redraw()
    end)
    weeks[i] = row
    return row
end

local function DrawWeeks(list)
    local middle = HIGH / 2
    for i, its in ipairs(list) do
        local row, done = weeks[i] or Week(i), its.state == "done"
        local soon = its.state == "shut" or its.state == "later"
        row.its = its
        Look.Place(row, Look.LEFT, TOP + (i - 1) * HIGH, ACROSS, HIGH)
        row.Ground(ACROSS, HIGH, its == week, i % 2 == 1, 0.16)
        Look.Say(row.number, tostring(its.week), "CENTER", NUMBER, middle)
        local tone = soon and Look.GRAY or done and Look.PALE or Look.CREAM
        for key, right in pairs({ honor = HONOR, points = POINTS }) do
            row.gives[key]:SetShown(its[key] > 0)
            if its[key] > 0 then Look.Say(row.gives[key], ns.Thousands(its[key]), "RIGHT", right, middle) end
            Look.Tone(row.gives[key], tone)
        end
        Look.Say(row.words, its.words, "LEFT", WORDS, middle, HONOR - 38 - WORDS, 11)
        Look.Tone(row.words, tone)
        local words, color = State(its)
        row.check:SetShown(done)
        row.state:SetShown(words ~= nil)
        if words then
            Look.Say(row.state, words, "RIGHT", STATE, middle)
            Look.Tone(row.state, color)
        end
    end
end

------------------------------------------------------------------ the marks, and the quests there are once

local function TellMark(cell)
    local key = cell.key
    if not key then
        local times, honor, each = Weekly.Great()
        return { W.ALL_FOUR, { W.TURN_INS_NOW, tostring(times) }, { W.HONOR, ns.Thousands(honor) },
            W.ALL_FOUR_TIP:format(Weekly.MARKS, each), long = true }
    end
    local many, times, honor, gives = Weekly.Turn(key)
    local lines = { ns.Kit.ItemName(Game.MARKS[key]) or W.MARKS_OF:format(Game.FieldName(key) or ""),
        W.HAVE_MARKS:format(ns.Thousands(many)), long = true }
    if gives then
        lines[3], lines[4] = { W.TURN_INS_NOW, tostring(times) }, { W.HONOR, ns.Thousands(honor) }
        lines[5] = W.TURN_TIP:format(Weekly.MARKS, gives)
    end
    return lines
end

local function DrawMarks()
    Look.Say(marks, W.MARKS_IN, "LEFT", Look.LEFT, MARKS)
    for i, cell in ipairs(cells) do
        local key = cell.key
        local many, _, honor, gives = Weekly.Turn(key)
        if not key then many, honor, gives = Weekly.Great() end
        local x = Look.LEFT + (i - 1) * CELL
        cell.icon:SetDesaturation(honor > 0 and 0 or 1)
        Look.Say(cell.many, key and ns.Thousands(many) or W.ALL_FOUR, "LEFT", BESIDE, 12, CELL - BESIDE, 11)
        Look.Tone(cell.many, many > 0 and Look.CREAM or Look.GRAY)
        -- In gray what it would give with marks enough for it.
        local words = (honor > 0 or gives) and W.EACH_HONOR:format(ns.Thousands(honor > 0 and honor or gives))
        cell.gives:SetShown(words and true or false)
        if words then Look.Say(cell.gives, words, "LEFT", BESIDE, 28, CELL - BESIDE, 9) end
        Look.Tone(cell.gives, honor > 0 and Look.GOLD or Look.COLD)
        cell.Put(x - 4, MARKS + 14, CELL, 38)
    end
end

local function Once(i)
    local one = CreateFrame("Button", nil, page)
    one.words, one.state = Look.Write(one, Look.PLAIN, Look.PALE), Look.Write(one, Look.SMALL, Look.BRIGHT)
    Look.Tip(one, function()
        local its = one.its
        local where = its.field == "world" and W.WORLD or Game.FieldName(its.field)
        local lines = { its.name, { W.ABOUT, where or "" }, long = true }
        if its.honor > 0 then lines[3] = { W.HONOR, ns.Thousands(its.honor) } end
        lines[#lines + 1] = its.ready and W.TURN_IN or its.on and W.IN_LOG or nil
        return lines
    end)
    names[i] = one
    return one
end

local function DrawOnce()
    -- With nothing under it while the game has yet to tell the name of any it is not there.
    local list, open = Weekly.Once()
    once:SetShown(list[1] ~= nil or not open)
    none:SetShown(list[1] == nil and not open)
    if once:IsShown() then Look.Say(once, W.ONE_TIME, "LEFT", Look.LEFT, ONCE) end
    if none:IsShown() then Look.Say(none, W.ONCE_DONE, "LEFT", Look.LEFT, ONCE + 28) end
    -- In two columns, or in three with smaller letters where they are too many for that.
    local across = #list > 2 * LINES and 3 or 2
    local most, wide = across * LINES, ACROSS / across
    for i = 1, math.max(#names, math.min(most, #list)) do
        local its, one = i <= most and list[i] or nil, names[i] or Once(i)
        one:SetShown(its ~= nil)
        if its then
            one.its, one.words.size = its, across == 2 and Look.PLAIN or Look.SMALL
            Look.Place(one, Look.LEFT + math.floor((i - 1) / LINES) * wide, ONCE + 14 + (i - 1) % LINES * LINE, wide - 8,
                LINE)
            one.state:SetShown(its.on)
            local long = its.on and Look.Say(one.state, its.ready and W.TURN_IN or W.IN_LOG, "RIGHT", wide - 12, LINE / 2)
                or 0
            Look.Say(one.words, its.name, "LEFT", 0, LINE / 2, wide - 20 - long, 10)
            Look.Tone(one.words, its.on and Look.CREAM or Look.PALE)
        end
    end
end

------------------------------------------------------------------ the page

function Quests.Make(room, caption)
    page, view = room, caption
    name, asks = Look.Write(view, Look.GREAT, { 1, 0.98, 0.94 }), Look.Write(view, Look.LARGE, Look.PALE)
    back, fill = Look.Flat(view, "ARTWORK", 0, Look.WHITE, 0.16), Look.Flat(view, "ARTWORK", 1, Look.WHITE)
    far, also = Look.Write(view, Look.LARGE, Look.CREAM), Look.Write(view, Look.PLAIN, Look.GOLD)
    facts, so = ns.Facts(view), ns.Facts(view)
    title, marks = Look.Write(page, Look.LARGE, Look.GOLD), Look.Write(page, Look.LARGE, Look.GOLD)
    once, none = Look.Write(page, Look.LARGE, Look.GOLD), Look.Write(page, Look.PLAIN, Look.GRAY)
    heads = { honor = Look.Write(page, Look.SMALL, Look.COLD), points = Look.Write(page, Look.SMALL, Look.COLD) }
    cells = {}
    for i = 1, #Game.FIELDS + 1 do
        local cell
        cell = Look.Over(page, function() return TellMark(cell) end)
        cell.key = Game.FIELDS[i]
        cell.icon, cell.many = Look.Picture(cell, nil, "ARTWORK"), Look.Write(cell, Look.PLAIN, Look.CREAM)
        cell.gives = Look.Write(cell, Look.SMALL, Look.COLD)
        if cell.key then Look.Icon(cell.icon, Art.Face(cell.key).marks) else Look.Cut(cell.icon, Art.Side().crest) end
        Look.Around(cell.icon, 4 + ICON, 19, ICON)
        cells[i] = cell
    end
end

function Quests.Draw()
    local list = Weekly.All()
    week = list[picked] or Weekly.Current(list) or list[#list]
    Look.Say(title, W.FIELD, "LEFT", Look.LEFT, TITLE)
    Look.Say(heads.honor, W.HEADS.honor, "RIGHT", Look.LEFT + HONOR, TITLE + 2)
    Look.Say(heads.points, W.HEADS.points, "RIGHT", Look.LEFT + POINTS, TITLE + 2)
    DrawWeeks(list)
    DrawMarks()
    DrawOnce()
    DrawStage(list)
end

function Quests.Stage() return { place = "quest", x = 234, y = 334, high = 237, top = NAME } end
function Quests.Off() picked = nil end

function Quests.Parts()
    return { view = view, name = name, asks = asks, far = far, back = back, fill = fill, facts = facts, so = so,
        also = also, others = others, title = title, heads = heads, weeks = weeks, marks = marks, cells = cells,
        once = once, names = names, none = none, picked = picked, week = week }
end
