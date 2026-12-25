local _, ns = ...
if not ns.NAME then return end

-- The page Challenges, for the half of the window it is in (Challenges.lua, ChallengesPve.lua): by the two words at its
-- top the challenges, or the Milestones. All of either is in view at once. A row of a challenge has its name and how far
-- he is; its steps as small plates with their numbers, golden once reached, orange where they are Legendary, the next one
-- filled as far as he is; and who of his guild, communities and friends has the most of it. A row of a Milestone is
-- lower: how far it is to the next step, and a small mark for each. On the stage is the one that is picked: its figure,
-- its steps with the day each was reached, and how far everyone else is.

local ChallengesPage = {}
ns.ChallengesPage = ChallengesPage
local W, Game, Look, Controls, Art, Share, Dates, Challenges = ns.W, ns.Game, ns.Look, ns.Controls, ns.Art, ns.Share,
    ns.Dates, ns.Challenges

local ACROSS = Look.RIGHT - Look.LEFT
-- Of the challenges: the middle of the words over the columns; where the rows begin, and how high one is.
local HEADS, TOP, ROW = 109, 121, 38
-- In a row: the icon's middle and half its size, the name's left, the right end of his figure; the plates: the first one's
-- left, how wide and how high one is, and from one to the next; the right end of who has the most, the room for his name
-- with the figure, and for that alone.
local ICON, SIZE, NAME, MINE = 21, 13, 42, 232
local PLATES, PLATE, TALL, STEP = 246, 29, 20, 32
local LAST, ROOM, FIGURE = ACROSS - 10, 86, 30
-- The same of the Milestones; the first of the marks, from one to the next, and half their size.
local LOW_TOP, LOW = 108, 23
local LOW_ICON, LOW_SIZE, LOW_NAME, FAR = 17, 8.5, 34, 398
local MARKS, APART, PIP = 424, 16, 4
local MOST = 5                                      -- no challenge has more steps
-- What orange means, at the right end of the first line: the left of its word, after the small plate.
local BESIDE = 22
-- On the stage: the middles of the name and the figure, of what it counts, and of the steps; the heading of everyone, the
-- first of them, from one to the next, and so many in each of two columns.
local TITLE, COUNTS, STEPS = 386, 415, 454
local HERE, FIRST, LINE, LINES = 502, 525, 20, 3
local WIDE = Look.END - Look.SIDE + 4
-- The ground of a plate, from its foot up: of a step to come, of one reached, and of a Legendary one reached; and the
-- number on that.
local EMPTY, DONE = { { 0.05, 0.04, 0.07 }, { 0.07, 0.06, 0.09 } }, { { 0.22, 0.16, 0.09 }, { 0.36, 0.26, 0.13 } }
local GLOWS, ON = Controls.GLOWS, { 1, 0.80, 0.56 }
local page, switch, legend, mine, most, view, name, tip, rule, figure, left, steps, here, more
local rows, lows, people = {}, {}, {}               -- the challenges' rows, the Milestones', and who is on the stage
local part, picked = "hard", nil                    -- the list in view, "hard" or "quiet"; and the one picked, by its key
local list, shown = {}, nil                         -- what is in it; and the one on the stage

local function Tell(its)
    if not its then return nil end
    local lines = { Challenges.Name(its.feat), Challenges.Tip(its.feat), long = true }
    lines[3] = Challenges.Rule(its.feat)
    if its.next then
        lines[#lines + 1] = { Challenges.Legendary(its.feat, its.next) and W.LEGENDARY_NEXT or W.A_STEP,
            ns.Thousands(its.next) }
        lines[#lines + 1] = { W.TO_GO, ns.Thousands(its.next - its.figure) }
    else
        lines[#lines + 1] = W.ALL_STEPS
    end
    for i, one in ipairs(its.best or ns.EMPTY) do
        if i > 5 then break end
        lines[#lines + 1] = { one.name, ns.Thousands(one.figure) }
    end
    if its.feat.log then
        lines[#lines + 1] = { W.COUNTED_SINCE:format(Dates.Date(Game.DayOf(ns.char.since or Game.Time()))),
            tone = Look.GRAY }
    end
    return lines
end
-- Whether anyone but himself has any of it: only then is there somebody to name.
local function Others(its) return its.best[1] ~= nil and (its.best[2] ~= nil or not its.best[1].me) end

------------------------------------------------------------------ the rows

-- What both kinds of them have: the ground, the icon, the name, what is under the pointer, and the click.
local function Base(high, icon, size)
    local row = CreateFrame("Button", nil, page)
    Controls.Ground(row)
    row.icon, row.name = Look.Picture(row, nil, "ARTWORK"), Look.Write(row, Look.PLAIN, Look.CREAM)
    Look.Around(row.icon, icon, high / 2, size)
    Look.Tip(row, function() return Tell(row.its) end)
    row:RegisterForClicks("LeftButtonUp")
    ns.Script(row, "OnClick", function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        picked = row.its.feat.key
        ns.Redraw()
    end)
    return row
end
local function PutBase(row, i, its, top, high)
    row.its = its
    Look.Place(row, Look.LEFT, top + (i - 1) * high, ACROSS, high)
    row.Ground(ACROSS, high, shown == its, i % 2 == 1, 0.16)
    Look.Icon(row.icon, Challenges.Icon(its.feat))
    row.icon:SetDesaturation(its.reached > 0 and 0 or 1)
    Look.Tone(row.name, its.figure > 0 and Look.CREAM or Look.PALE)
    row:Show()
end

-- A step of a challenge: its edge, its ground, how much of it is filled, and its number. Put(step, reached, share): share:
-- of the next one how much of the way to it he has; nil for all others.
local function Plate(row, n)
    local its = { edge = Look.Flat(row, "ARTWORK", 0, Look.WHITE), back = Look.Flat(row, "ARTWORK", 1, Look.WHITE),
        fill = Look.Flat(row, "ARTWORK", 2, Look.WHITE), number = Look.Write(row, Look.PLAIN, Look.CREAM) }
    local x, y = PLATES + (n - 1) * STEP, (ROW - TALL) / 2
    function its.Put(step, reached, share, orange)
        for _, key in ipairs({ "edge", "back", "fill", "number" }) do its[key]:SetShown(step ~= nil) end
        if not step then return end
        local dot, hue = Game.Dot(row), orange and Look.LEGENDARY or Look.GOLD
        local ground = not reached and EMPTY or orange and GLOWS or DONE
        its.reached, its.share, its.orange = reached, share, orange
        Look.Place(its.edge, x, y, PLATE, TALL)
        Look.Place(its.back, x + dot, y + dot, PLATE - 2 * dot, TALL - 2 * dot)
        Look.Tint(its.edge, hue, reached and 0.85 or share and 0.6 or orange and 0.32 or 0.14)
        Look.Fade(its.back, "VERTICAL", ground[1], 1, ground[2], 1)
        its.fill:SetShown(share ~= nil and share > 0)
        Look.Tint(its.fill, hue, 0.42)
        Look.Place(its.fill, x + dot, y + dot, math.max(1, (PLATE - 2 * dot) * (share or 0)), TALL - 2 * dot)
        Look.Say(its.number, ns.Thousands(step), "CENTER", x + PLATE / 2, ROW / 2, PLATE - 4, 10)
        Look.Tone(its.number, reached and (orange and ON or Look.BRIGHT) or share and Look.CREAM
            or orange and Look.EMBER or Look.GRAY)
    end
    return its
end

local function Row(i)
    local row = Base(ROW, ICON, SIZE)
    row.figure, row.plates = Look.Write(row, Look.LARGE, Look.CREAM), {}
    for n = 1, MOST do row.plates[n] = Plate(row, n) end
    row.who, row.most = Look.Write(row, Look.SMALL, Look.CREAM), Look.Write(row, Look.PLAIN, Look.CREAM)
    rows[i] = row
    return row
end
local function DrawHard()
    for i, its in ipairs(list) do
        local row, feat, one = rows[i] or Row(i), its.feat, its.best[1]
        PutBase(row, i, its, TOP, ROW)
        row.figure:SetShown(its.figure > 0)
        local long = its.figure > 0 and Look.Say(row.figure, ns.Thousands(its.figure), "RIGHT", MINE, ROW / 2) or 0
        Look.Tone(row.figure, Challenges.Legendary(feat, its.figure) and Look.LEGENDARY or its.reached > 0 and Look.GOLD
            or Look.CREAM)
        Look.Say(row.name, Challenges.Name(feat), "LEFT", NAME, ROW / 2, MINE - NAME - long - 8, 11)
        for n, plate in ipairs(row.plates) do
            local step, before = feat.steps[n], feat.steps[n - 1] or 0
            plate.Put(step, n <= its.reached, step and n == its.reached + 1 and (its.figure - before) / (step - before)
                or nil, step and Challenges.Legendary(feat, step))
        end
        -- Only figures are orange there, never a name: a druid's color is nearly the same.
        local others = Others(its)
        row.who:SetShown(others)
        row.most:SetShown(others)
        if others then
            Look.Say(row.most, ns.Thousands(one.figure), "RIGHT", LAST, ROW / 2, FIGURE - 4, 11)
            Look.Say(row.who, one.me and W.YOU or ns.GroupText.Firsts({ one.name })[1], "RIGHT", LAST - FIGURE,
                ROW / 2 + 0.5,
                ROOM - FIGURE, 10)
            Look.Tone(row.who, one.me and Look.GOLD or Share.Tone(one.its))
            Look.Tone(row.most, Challenges.Legendary(feat, one.figure) and Look.LEGENDARY or Look.CREAM)
        end
    end
end

local function Low(i)
    local row = Base(LOW, LOW_ICON, LOW_SIZE)
    row.far, row.marks = Look.Write(row, Look.SMALL, Look.COLD), {}
    for n = 1, MOST do
        row.marks[n] = Look.Picture(row, Art.WEEK, "ARTWORK")
        Look.Around(row.marks[n], MARKS + (n - 1) * APART, LOW / 2, PIP)
    end
    lows[i] = row
    return row
end
local function DrawQuiet()
    for i, its in ipairs(list) do
        local row, feat = lows[i] or Low(i), its.feat
        PutBase(row, i, its, LOW_TOP, LOW)
        local far = its.next and W.OF:format(ns.Thousands(its.figure), ns.Thousands(its.next)) or ns.Thousands(its.figure)
        local long = Look.Say(row.far, far, "RIGHT", FAR, LOW / 2)
        Look.Say(row.name, Challenges.Name(feat), "LEFT", LOW_NAME, LOW / 2, FAR - LOW_NAME - long - 10, 11)
        for n, mark in ipairs(row.marks) do
            mark:SetShown(feat.steps[n] ~= nil)
            Look.Tint(mark, n <= its.reached and Look.GOLD or Look.WHITE, n <= its.reached and 1 or 0.2)
        end
    end
end

------------------------------------------------------------------ on the stage

local function Person(i)
    local one = Look.Over(view, function()
        local its = people[i].its
        return its and { its.name, { Challenges.Name(shown.feat), ns.Thousands(its.figure) } }
    end)
    one.name, one.figure = Look.Write(one, Look.PLAIN, Look.CREAM), Look.Write(one, Look.PLAIN, Look.CREAM)
    people[i] = one
    return one
end

local function DrawStage()
    local its, feat = shown, shown.feat
    figure:SetShown(its.figure > 0)
    local long = its.figure > 0 and Look.Say(figure, ns.Thousands(its.figure), "RIGHT", Look.END, TITLE) or 0
    Look.Tone(figure, Challenges.Legendary(feat, its.figure) and Look.LEGENDARY or Look.GOLD)
    Look.Say(name, Challenges.Name(feat), "LEFT", Look.SIDE, TITLE, WIDE - long - 20, 18)
    -- Of a streak how long it is now, where that is not all of it.
    local now = Challenges.Now(feat)
    long = 0
    left:SetShown(now ~= nil and now < its.figure)
    if now and now < its.figure then
        long = Look.Say(left, W.RIGHT_NOW:format(ns.Thousands(now)), "RIGHT", Look.END, COUNTS)
    end
    rule.Put(Look.SIDE, TITLE - 16, Look.Say(tip, Challenges.Tip(feat), "LEFT", Look.SIDE, COUNTS, WIDE - long - 12, 11),
        COUNTS - TITLE + 26)
    -- Under a step its day, how far it is to the next one, or that it is Legendary.
    local cells = {}
    for i, step in ipairs(feat.steps) do
        local on, at, orange = i <= its.reached, its.at[i], Challenges.Legendary(feat, step)
        cells[i] = { figure = ns.Thousands(step), best = on, dim = not on, tone = orange and (on and Look.LEGENDARY
            or Look.EMBER) or nil, word = on and (at and Dates.DateShort(Game.DayOf(at)) or W.REACHED)
            or step == its.next and W.TO_GO_ALONE:format(ns.Thousands(step - its.figure)) or orange and W.LEGENDARY or " ",
            Tell = function()
                local lines = { Challenges.Did(feat, step) }
                if orange then lines[2] = { W.LEGENDARY, tone = Look.LEGENDARY } end
                lines[#lines + 1] = on and (at and Dates.DayName(Game.DayOf(at)) or W.BEFORE_COUNT)
                    or { W.TO_GO, ns.Thousands(step - its.figure) }
                return lines
            end }
    end
    steps.Put(cells, Look.SIDE, STEPS, { each = MOST, wide = WIDE / MOST, high = 0 })
    -- The others, he among them where there are any.
    local all = its.best
    local many = Others(its) and math.min(#all, 2 * LINES) or 0
    here:SetShown(many > 0)
    more:SetShown(#all > many and many > 0)
    if many > 0 then
        Look.Say(here, W.HOW_OTHERS, "LEFT", Look.SIDE, HERE)
        if #all > many then Look.Say(more, W.MORE_OF:format(#all - many), "RIGHT", Look.END, HERE) end
    end
    for i = 1, math.max(#people, many) do
        local who, one = i <= many and all[i] or nil, people[i] or Person(i)
        one:SetShown(who ~= nil)
        one.its = who
        if who then
            local half = WIDE / 2 - 14
            one.Put(Look.SIDE + (i > LINES and WIDE / 2 + 6 or 0), FIRST - LINE / 2 + (i - 1) % LINES * LINE, half, LINE)
            local wide = Look.Say(one.figure, ns.Thousands(who.figure), "RIGHT", half, LINE / 2)
            Look.Say(one.name, W.IN_PLACE:format(i, who.name), "LEFT", 0, LINE / 2, half - wide - 10, 10)
            Look.Tone(one.name, Share.Tone(who.its))
            Look.Tone(one.figure, Challenges.Legendary(feat, who.figure) and Look.LEGENDARY or Look.CREAM)
        end
    end
end

------------------------------------------------------------------ the page

function ChallengesPage.Make(window)
    page = ns.Stage.Page(window)
    view = page.caption
    switch = Controls.Switch(page, Look.PLAIN, function(key)
        Look.Sound("IG_CHARACTER_INFO_TAB")
        part, picked = key, nil
        ns.Redraw()
    end, function(key) return { W.FEAT_PARTS[key], W.FEAT_PART_TIPS[key], long = true } end)
    legend = Look.Over(page, function()
        local lines = { W.LEGENDARY, W.LEGENDARY_TIP, long = true }
        for _, its in ipairs(Challenges.Legends(nil, true)) do
            lines[#lines + 1] = { Challenges.Did(its.feat, its.step), tone = Look.LEGENDARY }
        end
        return lines
    end)
    legend.mark = Controls.Mark(legend)
    legend.word = Look.Write(legend, Look.SMALL, Look.LEGENDARY)
    mine, most = Look.Write(page, Look.SMALL, Look.COLD), Look.Write(page, Look.SMALL, Look.COLD)
    -- Under the pointer what else there is to know of the one on the stage.
    rule = Look.Over(view, function()
        local more_ = Challenges.Rule(shown.feat)
        return more_ and { Challenges.Name(shown.feat), Challenges.Tip(shown.feat), more_, long = true } or nil
    end)
    name, tip = Look.Write(view, Look.BIG, { 1, 0.98, 0.94 }), Look.Write(view, Look.PLAIN, Look.PALE)
    figure, left = Look.Write(view, Look.BIG, Look.GOLD), Look.Write(view, Look.PLAIN, Look.CREAM)
    steps = ns.Stage.Facts(view)
    here, more = Look.Write(view, Look.PLAIN, Look.GOLD), Look.Write(view, Look.SMALL, Look.COLD)
end

function ChallengesPage.Draw()
    local hard = part == "hard"
    switch.Put({ { "hard", W.FEAT_PARTS.hard }, { "quiet", W.FEAT_PARTS.quiet } }, part, "LEFT", Look.LEFT, Look.FIRST)
    list, shown = Challenges.All(not hard), nil
    local any, others = false, false
    for _, its in ipairs(list) do
        its.best = Challenges.Of(its.feat.key)
        any, others = any or its.figure > 0, others or Others(its)
        if its.feat.key == picked then shown = its end
    end
    shown = shown or list[1]
    -- What orange means, and how many of those he has.
    legend:SetShown(hard)
    if hard then
        local many = #Challenges.Legends(nil, true)
        local long = Look.Say(legend.word, many > 0 and W.LEGENDARY_MANY:format(many) or W.LEGENDARY, "LEFT", BESIDE, 10)
        legend.Put(Look.LEFT + LAST - long - BESIDE, Look.FIRST - 10, long + BESIDE, 20)
        legend.mark.Put(0, 10)
    end
    mine:SetShown(hard and any)
    most:SetShown(hard and others)
    if hard and any then Look.Say(mine, W.YOU, "RIGHT", Look.LEFT + MINE, HEADS) end
    if hard and others then Look.Say(most, W.BEST_HEAD, "RIGHT", Look.LEFT + LAST, HEADS) end
    if hard then DrawHard() else DrawQuiet() end
    for i = hard and #list + 1 or 1, #rows do rows[i]:Hide() end
    for i = hard and 1 or #list + 1, #lows do lows[i]:Hide() end
    DrawStage()
end

-- He stands where the challenge is; of the other half's in the dungeon, or raid, he was in last.
function ChallengesPage.Stage()
    local feat = shown.feat
    return { place = feat.pve and ns.SummaryPve.Place(feat.raid) or feat.place, x = 234, y = 330, high = 235, top = TITLE }
end
function ChallengesPage.Show(on) page.Turn(on) end

-- The challenges, the first one on the stage; and one of either list by its key.
function ChallengesPage.Reset() part, picked = "hard", nil end
function ChallengesPage.Find(key) part, picked = Challenges.Get(key).quiet and "quiet" or "hard", key end
-- Its pieces, for the tests.

ns.Pages.Add(ChallengesPage, { key = "challenges", menu = 50 })

function ChallengesPage.Parts()
    return { page = page, switch = switch, legend = legend, mine = mine, most = most, rows = rows, lows = lows, list = list,
        view = view, name = name, tip = tip, rule = rule, figure = figure, left = left, steps = steps, here = here,
        more = more, people = people, part = part, picked = picked, shown = shown }
end
