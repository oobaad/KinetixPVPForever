local _, ns = ...
if not ns.NAME then return end

-- The page Challenges, for the tab it is in (Challenges.lua, ChallengesPve.lua): at the right the challenges, or the
-- Milestones, as is picked: each with a mark for every step, lit once it is reached, and how far he ever came. The one
-- picked is told of at the left: what it counts, its steps with their figures, golden once reached and orange where they are
-- Legendary, and how far those of his guild, communities and friends are with it. here.list: "hard" or "quiet"; here.pick:
-- the one, by its key.

local ChallengesPage = {}
ns.ChallengesPage = ChallengesPage
local W, Game, Look, Style, Dates, Challenges = ns.W, ns.Game, ns.Look, ns.Style, ns.Dates, ns.Challenges

local HE = { 257, 414, 310 }                        -- where he stands, and how tall
local FALLS = 330                                   -- where the picture begins to go dark
local NAME, COUNTS, BOXES, OTHERS = 454, 483.7, 506, 565.7  -- the middles of the name and of what it counts, the top of the
                                                    -- steps, and the middle of the line with the others
local RISE = 332                                    -- so much further up it all is in the minimal view
local BOX, TALL, NEXT, APART = 62, 32, 74, 24       -- a step, and from one to the next; between two of the others
local ROW, GAP, ICON, WORDS = 36, 4, 28, 44         -- a row of the list, its icon, and where its name begins
local MARKS, STEP, FIVE = { hard = 304.5, quiet = 274.5 }, 19, 5    -- the first mark's middle, from one to the next, and so
                                                    -- many at the most
local LISTED = 12                                   -- so many of the others are named under the pointer
local REACHED, EMBER, SHUT = Style.Color("4a3416"), Style.Color("7a4312"), Style.Color("4a3a28")    -- the ground of a step
                                                    -- reached; the edge of a Legendary one; that of what he has none of

local list, shown                                   -- what is in the list, and the one at the left

-- A figure so short that it fits into a step: "10k".
local function Short(figure)
    return figure >= 10000 and figure % 1000 == 0 and ns.Thousands(figure / 1000) .. "k" or ns.Thousands(figure)
end
-- Whether anyone but himself has any of it: only then is there somebody to name.
local function Some(its) return its.best[1] ~= nil and (its.best[2] ~= nil or not its.best[1].me) end

------------------------------------------------------------------ under the pointer

local function Named(lines, best, most)
    for i = 1, math.min(#best, most) do lines[#lines + 1] = { best[i].name, ns.Thousands(best[i].figure) } end
    if #best > most then lines[#lines + 1] = W.MORE_OF:format(#best - most) end
end
local function Tell(its)
    local lines = { Challenges.Name(its.feat), Challenges.Tip(its.feat), long = true }
    lines[3] = Challenges.Rule(its.feat)
    if its.next then
        lines[#lines + 1] = { Challenges.Legendary(its.feat, its.next) and W.LEGENDARY_NEXT or W.A_STEP,
            ns.Thousands(its.next) }
        lines[#lines + 1] = { W.TO_GO, ns.Thousands(its.next - its.figure) }
    else
        lines[#lines + 1] = W.ALL_STEPS
    end
    if Some(its) then Named(lines, its.best, FIVE) end
    if its.feat.log then
        lines[#lines + 1] = { W.COUNTED_SINCE:format(ns.PlaceRows.Began()), tone = Look.GRAY }
    end
    return lines
end
local function TellStep(its, i)
    local feat, step, at = its.feat, its.feat.steps[i], its.at[i]
    local lines = { Challenges.Did(feat, step), long = true }
    if i <= its.reached then
        lines[2] = at and W.REACHED_ON:format(Dates.DayName(Game.DayOf(at))) or W.BEFORE_COUNT
    else
        lines[2] = { W.TO_GO, ns.Thousands(step - its.figure) }
    end
    if Challenges.Legendary(feat, step) then
        lines[3], lines[4] = { W.LEGENDARY, tone = Look.LEGENDARY }, W.LEGENDARY_TIP
    end
    return lines
end

------------------------------------------------------------------ at the left

local function Steps(pen, its, y)
    for i, step in ipairs(its.feat.steps) do
        local x, done, orange = Style.LEFT + (i - 1) * NEXT, i <= its.reached, Challenges.Legendary(its.feat, step)
        pen:Box(x, y, BOX, TALL, done and REACHED or Look.BLACK, done and 0.8 or 0.4,
            done and Style.BRONZE or orange and EMBER or SHUT)
        pen:Text(Short(step), "CENTER", x + BOX / 2, y + TALL / 2, Style.NAME,
            orange and (done and Style.LEGENDARY or Style.UNREACHED_LEGENDARY) or done and Style.GOLD or nil,
            { wide = BOX - 8 })
        pen:Spot(x, y, BOX, TALL, { Tip = function() return TellStep(its, i) end })
    end
end

-- The others and he himself, the most first: as many as there is room for, he among them in any case, and how many more
-- there are.
local function Others(pen, its, y)
    local best, words, long, mine = its.best, {}, {}, nil
    for i, one in ipairs(best) do
        words[i] = Look.Signed(one.me and W.YOU or ns.GroupText.Firsts({ one.name })[1],
            one.me and Style.GOLD or Style.Class(one.its.class)) .. " " .. ns.Thousands(one.figure)
        long[i], mine = pen:Long(words[i], Style.LINE) + APART, one.me and i or mine
    end
    local many, room = #best, Style.LAST - Style.LEFT + APART
    local function Wide()
        local sum = many < #best and pen:Long(W.MORE_OF:format(#best - many), Style.LINE) + APART or 0
        for i = 1, many do sum = sum + long[i] end
        return sum + (mine and mine > many and long[mine] or 0)
    end
    while many > 1 and Wide() > room do many = many - 1 end
    local x = Style.LEFT
    local function Word(text, tone, Click)
        local wide = pen:Text(text, "LEFT", x, y, Style.LINE, tone)
        pen:Spot(x - 6, y - 13, wide + 12, 26, { Click = Click, Tip = function()
            local lines = { Challenges.Name(its.feat) }
            Named(lines, best, LISTED)
            return lines
        end })
        x = x + wide + APART
    end
    local function One(i)
        Word(words[i], nil, not best[i].me and function() ns.Go("people", { pick = best[i].name }) end or nil)
    end
    for i = 1, many do One(i) end
    if mine and mine > many then One(mine) end
    local more = #best - many - (mine and mine > many and 1 or 0)
    if more > 0 then Word(W.MORE_OF:format(more), Style.DIM) end
end

local function Draw(pen)
    local its, up = shown, ns.Minimal() and RISE or 0
    local wide = pen:Text(Challenges.Name(its.feat), "LEFT", Style.LEFT, NAME - up, Style.TITLE, Style.GOLD)
    pen:Spot(Style.LEFT - 6, NAME - 17 - up, wide + 12, 34, { Tip = function() return Tell(its) end })
    -- Of a streak how long it is now, where that is not all of it.
    local now = Challenges.Now(its.feat)
    if now and now < its.figure then
        pen:Text(W.RIGHT_NOW:format(ns.Thousands(now)), "LEFT", Style.LEFT + wide + 14, NAME + 3.8 - up,
            Style.LINE, Style.DIM)
    end
    pen:Text(Challenges.Tip(its.feat), "LEFT", Style.LEFT, COUNTS - up, Style.LINE, Style.DIM,
        { wide = Style.LAST - Style.LEFT, least = 12 })
    Steps(pen, its, BOXES - up)
    if Some(its) then Others(pen, its, OTHERS - up) end
end

function ChallengesPage.Left(here)
    local one = here.pick and Challenges.Get(here.pick)
    here.list = here.list or one and one.quiet and "quiet" or "hard"
    list, shown = Challenges.All(here.list == "quiet"), nil
    for _, its in ipairs(list) do if its.feat == one then shown = its end end
    shown = shown or list[1]
    shown.best = Challenges.Of(shown.feat.key)
    return { x = HE[1], y = HE[2], high = HE[3], falls = FALLS, dim = ns.Pve() and ns.SummaryPve.DIM or nil, Draw = Draw }
end

------------------------------------------------------------------ the list

local function Row(its, here)
    local feat, any = its.feat, its.figure > 0
    return { high = ROW, gap = GAP, lit = its == shown, Click = function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        here.pick = feat.key
        ns.Redraw()
    end, Tip = function()
        its.best = its.best or Challenges.Of(feat.key)
        return Tell(its)
    end, Draw = function(pen, wide)
        local middle, first = ROW / 2, MARKS[here.list] + (FIVE - #feat.steps) * STEP
        pen:Icon(Challenges.Icon(feat), 4, 4, ICON, { tone = any and Style.BRONZE or SHUT, gray = not any })
        for i in ipairs(feat.steps) do pen:Step(first + (i - 1) * STEP, middle, i <= its.reached) end
        if any then
            pen:Text(its.figure, "RIGHT", wide - Style.INSET, middle, Style.NAME,
                Challenges.Legendary(feat, its.figure) and Style.LEGENDARY or nil)
        end
        pen:Text(Challenges.Name(feat), "LEFT", WORDS, middle, Style.LINE, not any and Style.DIM or nil,
            { wide = first - STEP / 2 - WORDS - 8 })
    end }
end

function ChallengesPage.Right(here)
    local rows = { picked = here.list, choices = { { "hard", W.FEAT_PARTS.hard }, { "quiet", W.FEAT_PARTS.quiet } } }
    for i, its in ipairs(list) do rows[i] = Row(its, here) end
    function rows.Pick(key) here.list, here.pick = key, nil end
    -- With what orange means, and what he has of that.
    function rows.Tip(key)
        local lines = { W.FEAT_PARTS[key], W.FEAT_PART_TIPS[key], long = true }
        for _, its in ipairs(key == "hard" and Challenges.Legends(nil, true) or ns.EMPTY) do
            lines[#lines + 1] = { Challenges.Did(its.feat, its.step), tone = Look.LEGENDARY }
        end
        return lines
    end
    return rows
end

ns.Pages.Add(ChallengesPage, { key = "challenges", menu = 50 })
