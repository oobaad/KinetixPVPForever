local _, ns = ...
if not ns.NAME then return end

-- The page Attunements: what lets him into a dungeon or raid, or further into it (Attunements.lua). At the right all of
-- them, each with how far he is; the one picked is at the left, over the painting of what it opens, with the step he is at
-- and where that is done. A click on the word there brings its steps into the list: those that are done, the one he is at,
-- lit, and those to come; at each stand those of his guild, communities and friends who are at it too, and under them all
-- who have it already. here.pick: the number of the dungeon it is told of (Attunements.LIST); here.steps: they are in view.

local AttunementsPage = {}
ns.AttunementsPage = AttunementsPage
local W, Look, Style, Rows, Character, Attunements, PersonRows = ns.W, ns.Look, ns.Style, ns.Rows, ns.Character,
    ns.Attunements, ns.PersonRows

local END = Style.WIDE - Style.INSET                -- where the figures end
local LINK = 571.7                                  -- at the left: the middle of its lowest line, where the place stands
local NUMBER, NAME, MARK, NEXT = 30, 44, 23.5, 38   -- in a step's row: where its number ends and its name begins; from the
                                                    -- row's end the middle of the check mark, and where a name ends
local SOME = 8                                      -- so many names are told under the pointer

local all, shown                                    -- all there are, and the one at the left

------------------------------------------------------------------ the others

-- Everyone who has begun one or has it, those online first: { name, its, had, at: the step he is at } each.
local function Others(sum)
    local key, there, list = sum.its.place, ns.Share.There(), {}
    for name, its in pairs(ns.char.people) do
        local far = its.pve and its.pve.keys[key]
        if far then
            list[#list + 1] = { name = name, its = its, had = far == true, on = there[name] ~= nil,
                at = far ~= true and math.min(sum.of, far + 1) or nil }
        end
    end
    table.sort(list, function(a, b)
        if a.on ~= b.on then return a.on end
        return a.name < b.name
    end)
    return list
end

-- The names of those Fits is true for, of so many at the most; nil for none.
local function Names(list, Fits)
    local names = {}
    for _, one in ipairs(list) do if Fits(one) then names[#names + 1] = one.name end end
    local more = #names - SOME
    for i = #names, SOME + 1, -1 do names[i] = nil end
    if more > 0 then names[#names + 1] = W.MORE_OF:format(more) end
    return names[1] and table.concat(names, ", ") or nil
end

------------------------------------------------------------------ at the left

-- The one to begin with: the first he is in the middle of; else, of those he lacks, the one for the highest level he has
-- reached, or the one he is the nearest to; else the first.
local function Low(sum) return ns.Dungeons.Get(sum.its.key).low end
local function First()
    local level, best, near = Character.Level(), nil, nil
    for _, sum in ipairs(all) do if sum.begun and not sum.had and sum.of > 1 then return sum end end
    for _, sum in ipairs(all) do
        if not sum.had and Low(sum) <= level then
            if not best or Low(sum) > Low(best) then best = sum end
        elseif not sum.had and (not near or Low(sum) < Low(near)) then
            near = sum
        end
    end
    return best or near or all[1]
end

-- What one is, what it does, who needs it, and how he and the others stand with it.
local function Tell(sum, row)
    local its, level = sum.its, Attunements.Level(sum.its)
    local lines = { Attunements.Name(its), long = true }
    if its.item then lines[2] = { Character.ItemName(its.item) or "", tone = Style.Item(its.item) } end
    lines[#lines + 1] = W.KEY_DOES[its[1]]
    lines[#lines + 1] = Attunements.Whose(its)
    lines[#lines + 1] = Attunements.Far(sum)
    if not sum.had and level and level > Character.Level() then
        lines[#lines + 1] = { W.LEVELS, W.AT_LEAST:format(level) }
    end
    local others = Others(sum)
    local had, same = Names(others, function(one) return one.had end), not sum.had and sum.begun
        and Names(others, function(one) return one.at == sum.done + 1 end)
    if had then lines[#lines + 1] = { W.WHO_HAS, had } end
    if same then lines[#lines + 1] = { W.SAME_STEP, same } end
    lines[#lines + 1] = not row and W.ITS_PAGE or nil
    return lines
end

function AttunementsPage.Left(here)
    all, shown = Attunements.All(), nil
    for _, sum in ipairs(all) do if sum.its[1] == here.pick then shown = sum end end
    shown = shown or First()
    PersonRows.Fresh()
    local sum, its = shown, shown.its
    local now, item = not sum.had and sum.steps[sum.now or 1], its.item
    local left = { place = its.key, name = Attunements.Name(its), Click = function() ns.OpenPlace(its.key) end,
        NameTip = function() return Tell(sum) end, Tip = item and function() return { item = item } end or nil }
    if sum.had then
        left.big, left.after = W.DONE, item and Character.ItemName(item) or nil
    else
        local far = Attunements.StepFar(now)
        left.big, left.after = W.OUT_OF:format(sum.done, sum.of), W.SO_STEPS[sum.of == 1 and 1 or 2]
        left.line = Attunements.StepName(now) .. (far and " {" .. far .. "}" or "")
        local place = Attunements.StepPlace(now)
        left.Draw = place ~= "" and function(pen, up)
            pen:Word(W.IN_PLACE_NAMED:format(place), "RIGHT", Style.LAST - 12, LINK - up, Style.LINE, { tone = Style.DIM,
                Click = now.step.run and function() ns.OpenPlace(now.step.run) end })
        end or nil
    end
    local words = here.steps and W.ALL_KEYS or sum.of > 1 and W.EVERY_STEP:format(sum.of) or Others(sum)[1] and W.WHO_HAS
    if words then
        left.link = { words, function()
            Look.Sound("IG_CHARACTER_INFO_TAB")
            here.steps, here.pick, here.offset = not here.steps, its[1], nil
            ns.Redraw()
        end }
    end
    return left
end

------------------------------------------------------------------ the list

local function Keys(here)
    local list = { Rows.Heading({ words = W.KEYS, columns = { { END, W.SO_STEPS[2] } } }) }
    for _, sum in ipairs(all) do
        local its = sum.its
        list[#list + 1] = Rows.Place({ place = its.key, name = Attunements.Name(its, true), wide = 70, high = 42,
            lit = sum == shown, tick = sum.had, Tip = function() return Tell(sum, true) end,
            right = not sum.had and (sum.begun and W.OUT_OF:format(sum.done, sum.of) or W.SMALL:format(sum.of)) or nil,
            Click = function()
                Look.Sound("IG_CHARACTER_INFO_TAB")
                here.pick = its[1]
                ns.Redraw()
            end })
    end
    return list
end

local function TellStep(one)
    local words, good = Attunements.StepFar(one)
    local lines = { Attunements.StepName(one), { W.WHERE, Attunements.StepPlace(one) } }
    lines[3] = words and (good and { words, tone = Look.GREEN } or { W.PROGRESS, words }) or W.STEP_STATES[one.state]
    if one.step.run then lines[4] = W.TO_PAGE end
    return lines
end

-- The names of those at a step, at the end of its row: the first of them, and how many more. How wide that is.
local function Beside(pen, some, right, middle)
    local first, more = some[1], #some > 1 and " " .. W.SOME_MORE:format(#some - 1) or ""
    local name = first.name:match("^%S+") or first.name
    local wide = pen:Text(name .. more, "RIGHT", right, middle, Style.LINE, Style.Class(first.its.class))
    pen:Spot(right - wide - 6, middle - 13, wide + 12, 26, { Click = function()
        ns.Go("people", { pick = first.name })
    end, Tip = function()
        local lines = { W.ON_STEP }
        for i = 1, math.min(#some, 2 * SOME) do
            lines[#lines + 1] = { some[i].name, some[i].on and W.ONLINE or nil, tone = Style.Class(some[i].its.class) }
        end
        return lines
    end })
    return wide + 12
end

local function Step(one, i, some)
    local done, right = one.state == "done", nil
    return { high = 29, gap = 3, lit = i == shown.now and not shown.had, Tip = function() return TellStep(one) end,
        Click = one.step.run and function() ns.OpenPlace(one.step.run) end, Draw = function(pen, wide)
            local middle = 14.5
            pen:Text(tostring(i), "RIGHT", NUMBER, middle, Style.SMALL, Style.GOLD)
            if done then pen:Tick(wide - MARK, middle, 17) end
            right = wide - (done and NEXT or Style.INSET)
            if some[1] then right = right - Beside(pen, some, right, middle) end
            pen:Text(Attunements.StepName(one), "LEFT", NAME, middle, Style.LINE, done and Style.DIM or nil,
                { wide = right - NAME })
        end }
end

local function Steps()
    local list, at, had = { Rows.Heading({ words = Attunements.Name(shown.its) }) }, {}, {}
    for i = 1, shown.of do at[i] = {} end
    for _, one in ipairs(Others(shown)) do
        local some = one.had and had or at[one.at]
        some[#some + 1] = one
    end
    for i, one in ipairs(shown.steps) do list[#list + 1] = Step(one, i, at[i]) end
    if had[1] then list[#list + 1] = Rows.Heading({ words = W.WHO_HAS }) end
    for _, one in ipairs(had) do list[#list + 1] = PersonRows.Row(PersonRows.One(one.name), {}) end
    return list
end

function AttunementsPage.Right(here) return here.steps and Steps() or Keys(here) end

ns.Pages.Add(AttunementsPage, { key = "attune", side = "pve", menu = 30 })
