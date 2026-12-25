local _, ns = ...
if not ns.NAME then return end

-- The page of the quests of PVP (DetailPage.lua): where he is with them, who is at the same, and what he can hand in. At the
-- right are the ten weeks of the Field of Honor with what each asks, what it gives and how far he is; who of his guild,
-- communities and friends is at the same week (Challenges.lua); and the quests there are only once that he has not done.
-- On the stage is the week he is at, or the one that is clicked on; what the weeks he has done gave, all together; and
-- the marks of honor he can turn in, with the honor for those.

local QuestsPage = {}
ns.QuestsPage = QuestsPage
ns.DetailPage.VIEWS.quest = QuestsPage
local W, Game, Look, Controls, Art, Dates, PvpQuests = ns.W, ns.Game, ns.Look, ns.Controls, ns.Art, ns.Dates, ns.PvpQuests
local Queue, GroupRows = ns.Queue, ns.GroupRows

-- On the stage: the middles of the week's name, of what it asks and of the bar; of the figures, so many to a line, and of
-- the marks under them: how wide each is, half as large as its picture, and where its words begin.
local DetailPage = ns.DetailPage
local NAME, ASKS, BAR = DetailPage.NAME, DetailPage.LINE - 2, 464
local WIDE = Look.END - Look.SIDE
local SO, EACH = DetailPage.CELLS, DetailPage.EACH
local MARKS, CELL, ICON, BESIDE = SO + DetailPage.DOWN + 4, 88, 9, 27
-- At the right: the middle of the heading, the first week's top, how high one is; the middle of its number, where its words
-- begin, and the right ends of the honor, the points and how it stands with it.
local TITLE, TOP, HIGH = DetailPage.TITLE, DetailPage.TOP, 20
local ACROSS = Look.RIGHT - Look.LEFT
local NUMBER, WORDS, HONOR, POINTS, STATE = 14, 30, 312, 387, ACROSS - 10
local MOST = 3                                      -- so many who are at the same week are in view whatever is under them
local LINE, LOW, LINES = 18, 15, 5                  -- the quests there are once: how high a line is in two columns, and in
                                                    -- three, where there are more than ten; so many lines at the most;
local UNDER, NONE = 14, 28                          -- from their heading to the first line, and to the words for none

local view, name, asks, back, fill, far, so, also, who
local page, title, heads, cells, once, none
local weeks, names = {}, {}
local picked, week                                  -- the week clicked on, by its number; and the one on the stage

-- "Opens Dec 29".
local function Opens(its) return W.OPENS_AT:format(Dates.DateShort(Game.DayOf(its.opens))) end

-- How it stands with a week, in a few words, and their color; none for one that is done, which has the check.
local function State(its)
    if its.state == "ready" then return W.TURN_IN, Look.BRIGHT end
    if its.state == "on" then return W.OF:format(ns.Thousands(its.have), ns.Thousands(its.need)), Look.CREAM end
    if its.state == "open" then return W.NOT_ACCEPTED, Look.CREAM end
    if its.state == "shut" then return W.AFTER_WEEK:format(its.week - 1), Look.GRAY end
    if its.state == "later" then return Opens(its), Look.GRAY end
end

-- A week under the pointer; short: on a battleground's page, where a click opens this one.
function QuestsPage.TellWeek(its, short)
    local lines = { W.WEEK_NAME:format(its.week), its.words, long = true }
    if its.honor > 0 then lines[#lines + 1] = { W.HONOR, ns.Thousands(its.honor) } end
    if its.points > 0 then lines[#lines + 1] = { W.POINTS, ns.Thousands(its.points) } end
    if its.legacy then lines[#lines + 1] = { W.LEGACY, "1" } end
    if its.state == "open" then
        lines[#lines + 1] = { W.FROM_WHOM, W.WITH_PLACE:format(PvpQuests.GIVER, PvpQuests.TOWN) }
    end
    if its.honor + its.points == 0 and its.state == "later" then lines[#lines + 1] = W.WEEK_LATER end
    if PvpQuests.Early() and its.state ~= "done" then lines[#lines + 1] = W.WEEK_LEVEL end
    if short then lines[#lines + 1] = { W.WEEK_TIP, tone = Look.GRAY } end
    return lines
end

------------------------------------------------------------------ on the stage

-- What the weeks he has done gave, all together. How far down it reaches; nil where he has done none.
local function DrawSo(list)
    local done, honor, points, some = 0, 0, 0, {}
    for _, its in ipairs(list) do
        if its.state == "done" then done, honor, points = done + 1, honor + its.honor, points + its.points end
    end
    local has, all = PvpQuests.Legacy(list)
    for _, its in ipairs({ { done > 0 and W.OF:format(done, #list), W.WEEKS_DONE }, { honor, W.HONOR },
        { points, W.POINTS, W.RAISES }, { has > 0 and W.OF:format(has, all), W.LEGACIES, W.LEGACY_TIP } }) do
        if its[1] and its[1] ~= 0 then
            some[#some + 1] = { figure = its[1], word = its[2], Tell = function()
                return { its[2], its[3] or W.SO_TIP, long = true }
            end }
        end
    end
    local foot = so.Put(some, Look.SIDE, SO, { each = EACH, wide = WIDE / EACH, high = 0, rows = true })
    return some[1] and foot
end

local function DrawStage(all)
    local its = week
    Look.Say(name, W.WEEK_NAME:format(its.week), "LEFT", Look.SIDE, NAME)
    local on = its.state == "on" or its.state == "ready"
    local through = its.need > 0 and math.min(1, its.have / its.need) or 0
    -- How far he is, with the bar of that, once he has it; before that who gives it.
    far:SetShown(on or its.state == "open")
    local long = 0
    if on then
        far.size = Look.LARGE
        Look.Tone(far, its.state == "ready" and Look.BRIGHT or Look.CREAM)
        local words = its.state == "ready" and W.TURN_IN or W.OF:format(ns.Thousands(its.have), ns.Thousands(its.need))
        long = Look.Say(far, words, "RIGHT", Look.END, ASKS) + 14
    elseif its.state == "open" then
        far.size = Look.SMALL
        Look.Tone(far, Look.COLD)
        Look.Say(far, W.WITH_PLACE:format(PvpQuests.GIVER, PvpQuests.TOWN), "LEFT", Look.SIDE, BAR, WIDE, 11)
    end
    Look.Say(asks, its.words, "LEFT", Look.SIDE, ASKS, WIDE - long, 12)
    back:SetShown(on)
    fill:SetShown(on and through > 0)
    Look.Place(back, Look.SIDE, BAR - 2, WIDE, 5)
    Look.Place(fill, Look.SIDE, BAR - 2, math.max(1, WIDE * through), 5)
    Look.Tint(fill, Look.GOLD)
    -- The marks stand under that; where he has done no week yet, in its place.
    local foot = DrawSo(all)
    return foot == nil and SO + 4 or ns.Minimal() and foot + 26 or MARKS
end

------------------------------------------------------------------ the marks

local function TellMark(cell)
    local key = cell.key
    if not key then
        local times, honor, each = PvpQuests.Great()
        return { W.ALL_FOUR, { W.TURN_INS_NOW, tostring(times) }, { W.HONOR, ns.Thousands(honor) },
            W.ALL_FOUR_TIP:format(PvpQuests.MARKS, each), long = true }
    end
    local many, times, honor, gives = PvpQuests.Turn(key)
    local lines = { ns.Character.ItemName(Game.MARKS[key]) or W.MARKS_OF:format(Game.FieldName(key) or ""),
        W.HAVE_MARKS:format(ns.Thousands(many)), long = true }
    if gives then
        lines[3], lines[4] = { W.TURN_INS_NOW, tostring(times) }, { W.HONOR, ns.Thousands(honor) }
        lines[5] = W.TURN_TIP:format(PvpQuests.MARKS, gives)
    end
    return lines
end

local function DrawMarks(y)
    local least = Look.SMALL
    for i, cell in ipairs(cells) do
        local key = cell.key
        local many, _, honor, gives = PvpQuests.Turn(key)
        if not key then many, honor, gives = PvpQuests.Great() end
        cell.icon:SetDesaturation(honor > 0 and 0 or 1)
        Look.Say(cell.many, key and ns.Thousands(many) or W.ALL_FOUR, "LEFT", BESIDE, 11, CELL - BESIDE - 4, 11)
        Look.Tone(cell.many, many > 0 and Look.CREAM or Look.GRAY)
        -- In gray what it would give with marks enough for it.
        cell.words = (honor > 0 or gives) and W.EACH_HONOR:format(ns.Thousands(honor > 0 and honor or gives))
        cell.gives:SetShown(cell.words and true or false)
        cell.gives.size = Look.SMALL
        if cell.words then
            local _, _, size = Look.Say(cell.gives, cell.words, "LEFT", BESIDE, 27, CELL - BESIDE - 2, 9)
            least = math.min(least, size or least)
        end
        Look.Tone(cell.gives, honor > 0 and Look.GOLD or Look.COLD)
        cell.Put(Look.SIDE + (i - 1) * CELL - 4, y - 11, CELL, 38)
    end
    -- All of them in the size of the longest.
    for _, cell in ipairs(cells) do
        cell.gives.size = least
        if cell.words then Look.Say(cell.gives, cell.words, "LEFT", BESIDE, 27) end
    end
end

------------------------------------------------------------------ the weeks

local function Week(i)
    local row = CreateFrame("Button", nil, page)
    Controls.Ground(row)
    row.number, row.words = Look.Write(row, Look.PLAIN, Look.GOLD), Look.Write(row, Look.PLAIN, Look.CREAM)
    row.gives = { honor = Look.Write(row, Look.PLAIN, Look.CREAM), points = Look.Write(row, Look.PLAIN, Look.CREAM) }
    row.state, row.check = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Picture(row, Art.CHECK, "ARTWORK")
    Look.Around(row.check, STATE - 8, HIGH / 2, 9)
    Look.Tip(row, function() return QuestsPage.TellWeek(row.its) end)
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
        Look.Say(row.words, its.words, "LEFT", WORDS, middle, HONOR - 32 - WORDS, 11)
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

------------------------------------------------------------------ who else is at it, and the quests there are once

-- How many lines the quests there are once take, in how many columns, and how high each is: two columns, or three with
-- smaller letters where they are too many for that.
local function Shape(many)
    local across = many > 2 * LINES and 3 or 2
    return math.min(LINES, math.ceil(many / across)), across, across == 3 and LOW or LINE
end

-- Who else is at that week, those he can group up with first, a line each: as many in view as there is room for over the
-- quests there are once. The middle of what comes under them.
local function DrawOthers(y)
    local some = {}
    for _, its in ipairs(week.state ~= "done" and ns.Challenges.AtWeek(week.week) or ns.EMPTY) do
        some[#some + 1] = { its = its, group = Queue.Group(its.name) }
    end
    also:SetShown(some[1] ~= nil)
    if some[1] then Look.Say(also, W.ALSO_ON, "LEFT", Look.LEFT, y) end
    local quests, open = PvpQuests.Once()
    local lines, _, high = Shape(#quests)
    local under = quests[1] and DetailPage.NEXT + UNDER + lines * high or not open and DetailPage.NEXT + NONE + 9 or 0
    local room = math.floor((Look.FOOT + 4 - y - DetailPage.BEGINS - under) / GroupRows.LOW)
    who.list, who.high = some, math.min(#some, math.max(MOST, room)) * GroupRows.LOW
    who.pane.Put(y + DetailPage.BEGINS, math.max(1, who.high))
    who.pane.Set(#some * GroupRows.LOW)
    return some[1] and y + DetailPage.BEGINS + who.high + DetailPage.NEXT or y
end
local function DrawWho(offset)
    local n, mine = 0, Queue.Mine()
    for i, one in ipairs(who.list) do
        local at = (i - 1) * GroupRows.LOW
        if at + GroupRows.LOW > offset and at < offset + who.high then
            n = n + 1
            local row = who.rows[n] or GroupRows.Row(who.pane.content)
            who.rows[n] = row
            Look.Place(row, 0, at, ACROSS, GroupRows.LOW)
            GroupRows.At(row, one, mine, i % 2 == 1)
        end
    end
    for i = n + 1, #who.rows do who.rows[i]:Hide() end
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

local function DrawOnce(y)
    -- With nothing under it while the game has yet to tell the name of any it is not there.
    local list, open = PvpQuests.Once()
    once:SetShown(list[1] ~= nil or not open)
    none:SetShown(list[1] == nil and not open)
    if once:IsShown() then Look.Say(once, W.ONE_TIME, "LEFT", Look.LEFT, y) end
    if none:IsShown() then Look.Say(none, W.ONCE_DONE, "LEFT", Look.LEFT, y + NONE) end
    local lines, across, high = Shape(#list)
    local most, wide = across * lines, ACROSS / across
    for i = 1, math.max(#names, math.min(most, #list)) do
        local its, one = i <= most and list[i] or nil, names[i] or Once(i)
        one:SetShown(its ~= nil)
        if its then
            one.its, one.words.size = its, across == 2 and Look.PLAIN or Look.SMALL
            Look.Place(one, Look.LEFT + math.floor((i - 1) / lines) * wide, y + UNDER + (i - 1) % lines * high, wide - 8,
                high)
            one.state:SetShown(its.on)
            local long = its.on and Look.Say(one.state, its.ready and W.TURN_IN or W.IN_LOG, "RIGHT", wide - 12, high / 2)
                or 0
            Look.Say(one.words, its.name, "LEFT", 0, high / 2, wide - 20 - long, 10)
            Look.Tone(one.words, its.on and Look.CREAM or Look.PALE)
        end
    end
end

------------------------------------------------------------------ the page

function QuestsPage.Make(room, caption)
    page, view = room, caption
    name, asks = Look.Write(view, Look.GREAT, { 1, 0.98, 0.94 }), Look.Write(view, Look.LARGE, Look.PALE)
    back, fill = Look.Flat(view, "ARTWORK", 0, Look.WHITE, 0.16), Look.Flat(view, "ARTWORK", 1, Look.WHITE)
    far, so = Look.Write(view, Look.LARGE, Look.CREAM), ns.Stage.Facts(view)
    title, also = Look.Write(page, Look.LARGE, Look.GOLD), Look.Write(page, Look.LARGE, Look.GOLD)
    who = { rows = {}, list = ns.EMPTY, high = 0, pane = ns.ScrollPane.New(page, Look.LEFT, ACROSS, 2 * GroupRows.LOW,
        DrawWho) }
    once, none = Look.Write(page, Look.LARGE, Look.GOLD), Look.Write(page, Look.PLAIN, Look.GRAY)
    heads = { honor = Look.Write(page, Look.SMALL, Look.COLD), points = Look.Write(page, Look.SMALL, Look.COLD) }
    cells = {}
    for i = 1, #Game.FIELDS + 1 do
        local cell
        cell = Look.Over(view, function() return TellMark(cell) end)
        cell.key = Game.FIELDS[i]
        cell.icon, cell.many = Look.Picture(cell, nil, "ARTWORK"), Look.Write(cell, Look.PLAIN, Look.CREAM)
        cell.gives = Look.Write(cell, Look.SMALL, Look.COLD)
        if cell.key then Look.Icon(cell.icon, Art.Face(cell.key).marks) else Look.Cut(cell.icon, Art.Side().crest) end
        Look.Around(cell.icon, 4 + ICON, 19, ICON)
        cells[i] = cell
    end
end

function QuestsPage.Draw()
    local list = PvpQuests.All()
    week = list[picked] or PvpQuests.Current(list) or list[#list]
    Look.Say(title, W.FIELD, "LEFT", Look.LEFT, TITLE)
    Look.Say(heads.honor, W.HEADS.honor, "RIGHT", Look.LEFT + HONOR, TITLE + 2)
    Look.Say(heads.points, W.POINTS, "RIGHT", Look.LEFT + POINTS, TITLE + 2)
    GroupRows.Fresh()
    DrawWeeks(list)
    DrawOnce(DrawOthers(TOP + #list * HIGH + DetailPage.NEXT - 2))
    DrawMarks(DrawStage(list))
end

function QuestsPage.Stage() return { place = "quest", x = 234, y = DetailPage.STAND, high = DetailPage.TALL, top = NAME } end
function QuestsPage.Off() picked = nil end

function QuestsPage.Parts()
    return { view = view, name = name, asks = asks, far = far, back = back, fill = fill, so = so, cells = cells,
        title = title, heads = heads, weeks = weeks, also = also, who = who, once = once, names = names, none = none,
        picked = picked, week = week }
end
