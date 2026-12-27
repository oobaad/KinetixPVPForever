local _, ns = ...
if not ns.NAME then return end

-- The PVP quests (PvpQuests.lua), on two pages. The first is the Field of Honor: at the left the week he is at, or the one
-- picked, with what it asks, how far he is with it and what it gives; at the right all ten, and who of his guild,
-- communities and friends is at the same one. The other has the quests that are done but once: those that are open to him,
-- and those he has done. here.week: the one picked.

local QuestsPage, OncePage = {}, {}
ns.QuestsPage, ns.OncePage = QuestsPage, OncePage
local W, Game, Look, Style, Dates, Rows, PvpQuests = ns.W, ns.Game, ns.Look, ns.Style, ns.Dates, ns.Rows, ns.PvpQuests
local GroupRows, Queue = ns.GroupRows, ns.Queue

local PLACE = "quest"                               -- the painting behind both

------------------------------------------------------------------ the weeks

local function Picked(list, here)
    return list[here.week or 0] or PvpQuests.Current(list) or list[#list]
end
local function Opens(its) return W.OPENS_AT:format(Dates.DateShort(Game.DayOf(its.opens))) end

local function TellWeek(its)
    local lines = { W.WEEK_NAME:format(its.week), its.words, long = true }
    if its.honor > 0 then lines[#lines + 1] = { W.HONOR, ns.Thousands(its.honor) } end
    if its.points > 0 then lines[#lines + 1] = { W.POINTS, ns.Thousands(its.points) } end
    if its.legacy then lines[#lines + 1] = { W.LEGACY, "1" } end
    if its.state == "open" or its.state == "ready" then
        lines[#lines + 1] = { W.FROM_WHOM, W.WITH_PLACE:format(PvpQuests.GIVER, PvpQuests.TOWN) }
    end
    if its.state == "shut" then lines[#lines + 1] = W.AFTER_WEEK:format(its.week - 1) end
    if its.state == "later" then lines[#lines + 1] = Opens(its) end
    if its.honor + its.points == 0 and its.state == "later" then lines[#lines + 1] = W.WEEK_LATER end
    if PvpQuests.Early() and its.state ~= "done" then lines[#lines + 1] = W.WEEK_LEVEL end
    return lines
end

function QuestsPage.Left(here)
    local its = Picked(PvpQuests.All(), here)
    local function Tip() return TellWeek(its) end
    local left = { place = PLACE, name = W.WEEK_NAME:format(its.week), tone = Style.GOLD, Tip = Tip,
        big = its.need, after = W.WEEK_COUNTS[its.week], facts = {} }
    if its.state == "on" or its.state == "ready" then
        left.big = W.OUT_OF:format(ns.Thousands(its.have), ns.Thousands(its.need))
    end
    if its.state == "done" then
        left.sub, left.subtone = W.IS_DONE, Style.WIN
    elseif its.state == "later" then
        left.sub = Opens(its)
    elseif its.state == "shut" then
        left.sub = W.AFTER_WEEK:format(its.week - 1)
    else
        local giver = W.WITH_PLACE:format(PvpQuests.GIVER, PvpQuests.TOWN)
        local ready = its.state == "ready"
        left.sub, left.subtone = ready and W.TURN_IN_TO:format(giver) or giver, ready and Style.BRIGHT or nil
    end
    if its.honor > 0 then left.facts[1] = { its.honor, W.FIGURES.honor, Tip = Tip } end
    if its.points > 0 then left.facts[#left.facts + 1] = { its.points, W.FIGURES.points, Tip = Tip } end
    left.button = GroupRows.Ready("week:" .. its.week, Queue.Mine())
    return left
end

-- All ten, five to a line: a tick on those that are done, an edge of gold around the one picked.
local WIDE, HIGH, ACROSS, DOWN, EACH = 86, 42, 91.4, 50, 5
local DONE, PLAIN = Style.Color("ffbe5a"), Style.Color("3b2f22")
local function Weeks(list, picked, here)
    return { high = DOWN + HIGH, bare = true, Draw = function(pen)
        for i, its in ipairs(list) do
            local x, y = (i - 1) % EACH * ACROSS, math.floor((i - 1) / EACH) * DOWN
            local done, lit = its.state == "done", its == picked
            pen:Box(x, y, WIDE, HIGH, lit and Style.PICKED or done and DONE or Style.GROUND, lit and 0.17 or done and 0.16
                or 0.05, lit and Style.GOLD or done and Style.EDGE or PLAIN)
            pen:Text(its.week, "CENTER", x + (done and 30 or WIDE / 2), y + HIGH / 2, Style.NAME,
                lit and Style.GOLD or done and Style.DIM or its.state == "later" and Style.LOW or nil)
            if done then pen:Tick(x + 55, y + HIGH / 2, 18) end
            pen:Spot(x, y, WIDE, HIGH, { Tip = function() return TellWeek(its) end, Click = function()
                Look.Sound("IG_CHARACTER_INFO_TAB")
                here.week = its.week
                ns.Redraw()
            end })
        end
    end }
end

-- What the weeks he has done gave, all together.
local function TellWeeks(list, many)
    local honor, points = 0, 0
    for _, its in ipairs(list) do
        if its.state == "done" then honor, points = honor + its.honor, points + its.points end
    end
    local lines = { W.FIELD, { W.WEEKS_DONE, W.OF:format(many, #list) }, long = true }
    if honor > 0 then lines[3] = { W.HONOR, ns.Thousands(honor) } end
    if points > 0 then lines[#lines + 1] = { W.POINTS, ns.Thousands(points) } end
    lines[#lines + 1] = { W.LEGACIES, W.OF:format(PvpQuests.Legacy(list)) }
    lines[#lines + 1] = W.LEGACY_TIP
    return lines
end

-- Who is at the same week, those who are up for it first. How many they are: with more than so many of them they stand
-- closer, so that what comes under them stays in view.
local ROOMY = 4
local function Also(list, its)
    if its.state == "done" then return 0 end
    GroupRows.Fresh()
    local mine, key, rows, far = Queue.Mine(), "week:" .. its.week, {}, {}
    local also = ns.Challenges.AtWeek(its.week)     -- { name, have, need } each
    for _, one in ipairs(also) do far[one.name] = one end
    local function Add(name, group)
        local one = far[name]
        rows[#rows + 1] = one and GroupRows.At({ its = one, group = group }, mine, key) or GroupRows.Row(group, mine, key)
        far[name] = nil
    end
    for _, group in ipairs(GroupRows.For(key, mine)) do Add(group.leader, group) end
    for _, one in ipairs(also) do
        if far[one.name] then Add(one.name, Queue.Group(one.name)) end
    end
    if not rows[1] then return 0 end
    list[#list + 1] = Rows.Heading({ words = W.WEEK_ALSO:format(its.week), gap = #rows > ROOMY and 14 or 24 })
    for _, row in ipairs(rows) do
        if #rows <= ROOMY then row.high, row.gap = 54, 6 end
        list[#list + 1] = row
    end
    return #rows
end

function QuestsPage.Right(here)
    local weeks, done = PvpQuests.All(), 0
    for _, its in ipairs(weeks) do done = done + (its.state == "done" and 1 or 0) end
    local picked = Picked(weeks, here)
    local list = { Rows.Heading({ words = W.FIELD, right = W.SO_WEEKS:format(done, #weeks),
        Tip = function() return TellWeeks(weeks, done) end }), Weeks(weeks, picked, here) }
    local many = Also(list, picked)
    local open, late, over = PvpQuests.Once()
    if #open + late + #over > 0 then
        list[#list + 1] = Rows.Heading({ words = W.ONE_TIME, gap = many > ROOMY and 14 or 24, link = {
            W.SO_DONE:format(#over, #open + late + #over), function() ns.Go("once") end } })
    end
    return list
end

------------------------------------------------------------------ those that are done but once

function OncePage.Left()
    local open, late, done = PvpQuests.Once()
    return { place = PLACE, name = W.ONE_TIME, tone = Style.GOLD, big = W.OUT_OF:format(#done, #open + late + #done),
        after = W.IS_DONE, facts = {} }
end

local function TellOnce(its, done)
    local where = its.field == Game.WORLD and W.WORLD or Game.FieldName(its.field)
    local lines = { its.name, { W.ABOUT, where or "" }, long = true }
    if its.honor > 0 then lines[3] = { W.HONOR, ns.Thousands(its.honor) } end
    lines[#lines + 1] = done and W.DONE or its.ready and W.TURN_IN or its.on and W.IN_LOG or nil
    return lines
end

function OncePage.Right()
    local open, late, done = PvpQuests.Once()
    local list = {}
    for i, part in ipairs({ open, done }) do
        if part[1] or i == 1 then list[#list + 1] = Rows.Heading({ words = i == 1 and W.OPEN or W.DONE, gap = 15.5 }) end
        for _, its in ipairs(part) do
            if its.name then
                list[#list + 1] = Rows.Plain({ words = its.name, high = 29, gap = 3.5, tick = i == 2,
                    tone = i == 2 and Style.DIM or nil,
                    figure = its.ready and W.SMALL:format(W.TURN_IN) or its.on and W.SMALL:format(W.IN_LOG) or nil,
                    Tip = function() return TellOnce(its, i == 2) end })
            end
        end
        if i == 1 and not open[1] then
            local words = W.SMALL:format(late > 0 and W.LOADING or W.ONCE_DONE)
            list[#list + 1] = Rows.Plain({ words = words, high = 29, bare = true })
        end
    end
    return list
end

ns.Pages.Add(QuestsPage, { key = "quests", side = "pvp", under = "summary" })
ns.Pages.Add(OncePage, { key = "once", side = "pvp", under = "summary" })
