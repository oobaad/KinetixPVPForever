local _, ns = ...
if not ns.NAME then return end

-- The page Attunements: what lets him into a dungeon or raid, or further in (Attunements.lua). At the top each of them as
-- a small picture, with a check where he has it, else how far he is; a click picks one. Under them are its steps in their
-- order: those that are done, the one he is at, lit, with how far it is, and those to come; each with the place where it
-- is done. Under these is who else of his guild, communities and friends has begun it or has it, as many as there is room
-- for, those at the same step first, with what gets him hold of each. On the stage he stands in the place it is for;
-- under him are how far he is, what he has in the end, and what that does.

local AttunementsPage = {}
ns.AttunementsPage = AttunementsPage
local W, Look, Controls, Art, Share, Attunements = ns.W, ns.Look, ns.Controls, ns.Art, ns.Share, ns.Attunements
local Character, Queue = ns.Character, ns.Queue

local WIDE = Look.RIGHT - Look.LEFT
-- The pictures: their top, from one to the next either way, and so many beside each other; from their foot to the steps.
local TILES, STEP, DOWN, EACH, UNDER = 72, 102, 62, 5, 16
local ROW, WHEEL = 27, 81                           -- how high a step's row is; how far a turn of the wheel goes
local MARK, NAME, PLACE, PIP = 14, 30, WIDE - 10, 4.5       -- in it: the mark's middle and half its size, where the name
                                                    -- begins, and where the place ends
local ONE, HEAD, LEAST = 28, 26, 3                  -- the others: how high a row and the heading are; so many at the least
local STATE, ROOM, REACH = 176, 136, WIDE - 8       -- in it: where their state stands, how long it may be, and where the
                                                    -- buttons end
local GAP = 14                                      -- from the steps to the others
-- On the stage: the middles of the name, the line under it and the bar; the thing: its top and size, and the middles of the
-- lines beside it.
local TITLE, LINE, BAR = 447, 480, 497
local THING, SIZE, BESIDE = 520, 44, { 527, 547, 563 }

local page, view, pane, name, line, back, fill, thing, thingName, does, needs, who, more
local tiles, rows, ones = {}, {}, {}
-- the one picked, by its place in Attunements.LIST; nil: the first that is open
local picked
local list, shown = {}, nil                         -- all there are, and the one on the stage
local reach                                         -- how it stands with everyone, for one drawing (Queue.Reach)
local stood                                         -- which one the steps were last drawn of

------------------------------------------------------------------ the pictures

local function TellTile(tile)
    local sum = tile.sum
    local lines, level = { Attunements.Name(sum.its), long = true }, Attunements.Level(sum.its)
    if sum.its.item then lines[2] = { Character.ItemName(sum.its.item) or "", tone = ns.ItemPicture.Tone(sum.its.item) } end
    lines[#lines + 1] = Attunements.Far(sum)
    if not sum.had and level and level > Character.Level() then lines[#lines + 1] = { W.LEVELS,
        W.AT_LEAST:format(level) } end
    if sum ~= shown then lines[#lines + 1] = W.KEY_PICK end
    return lines
end

local function PutTiles()
    for i, sum in ipairs(list) do
        local tile = tiles[i]
        if not tile then
            tile = ns.PlaceTile.New(page, TellTile, function(its)
                Look.Sound("IG_CHARACTER_INFO_TAB")
                picked = its.sum.its.place
                ns.Redraw()
            end)
            tiles[i] = tile
        end
        tile.sum = sum
        tile.Put(sum.its.key, Attunements.Name(sum.its, true), Look.LEFT + (i - 1) % EACH * STEP,
            TILES + math.floor((i - 1) / EACH) * DOWN,
            { lit = sum == shown, can = true, done = sum.had, word = sum.begun and sum.of > 1
                and W.STEPS_SHORT:format(sum.done, sum.of) or nil })
    end
    for i = #list + 1, #tiles do tiles[i]:Hide() end
    return TILES + math.ceil(#list / EACH) * DOWN
end

------------------------------------------------------------------ the steps

local function TellStep(one)
    local place, words, good = Attunements.StepPlace(one), Attunements.StepFar(one)
    local lines = { Attunements.StepName(one), { W.WHERE, place } }
    lines[3] = words and (good and { words, tone = Look.GREEN } or { W.PROGRESS, words }) or W.STEP_STATES[one.state]
    if one.step.run then lines[4] = W.TO_PAGE end
    return lines
end

local function Row(i)
    local row = CreateFrame("Button", nil, pane.content)
    Controls.Ground(row)
    row.pip, row.check = Look.Picture(row, Art.WEEK, "ARTWORK"), Look.Picture(row, Art.CHECK, "ARTWORK")
    row.name, row.far = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Write(row, Look.SMALL, Look.CREAM)
    row.place = Look.Write(row, Look.SMALL, Look.COLD)
    Look.Around(row.pip, MARK, ROW / 2, PIP)
    Look.Around(row.check, MARK, ROW / 2, 7)
    Look.Tip(row, function() return row.its and TellStep(row.its) end)
    row:RegisterForClicks("LeftButtonUp")
    ns.Script(row, "OnClick", function()
        if not row.its.step.run then return end
        Look.Sound("IG_CHARACTER_INFO_TAB")
        ns.OpenPlace(row.its.step.run)
    end)
    rows[i] = row
    return row
end

local function PutRow(row, one, i)
    local current = one.state == "log" or one.state == "next"
    row.its = one
    row.Ground(WIDE, ROW, current, i % 2 == 1, 0.16)
    row.check:SetShown(one.state == "done")
    row.pip:SetShown(one.state ~= "done")
    Look.Tint(row.pip, current and Look.GOLD or Look.WHITE, current and 1 or 0.18)
    local words, good = Attunements.StepFar(one)
    row.far:SetShown(words ~= nil)
    local place = Look.Say(row.place, Attunements.StepPlace(one), "RIGHT", PLACE, ROW / 2, 170, 10)
    local most = PLACE - place - 14 - NAME
    local room = words and most - Look.Say(row.far, words, "LEFT", 0, ROW / 2) - 10 or most
    local long = Look.Say(row.name, Attunements.StepName(one), "LEFT", NAME, ROW / 2, room, 11)
    if words then
        Look.Say(row.far, words, "LEFT", NAME + long + 10, ROW / 2)
        Look.Tone(row.far, good and Look.GREEN or Look.GOLD)
    end
    Look.Tone(row.name, current and Look.CREAM or one.state == "done" and Look.COLD or Look.GRAY)
    Look.Tone(row.place, current and Look.CREAM or Look.GRAY)
    row:Show()
end

local function DrawRows(offset)
    local n = 0
    for i, one in ipairs(shown.steps) do
        local y = (i - 1) * ROW
        if y + ROW > offset and y < offset + pane.high then
            n = n + 1
            local row = rows[n] or Row(n)
            Look.Place(row, 0, y, WIDE, ROW)
            PutRow(row, one, i)
        end
    end
    for i = n + 1, #rows do rows[i]:Hide() end
end

------------------------------------------------------------------ the others

-- How one stands to it beside him, in words; good: at the same step.
local function Beside(one)
    if one.had then return W.HAS_IT[shown.its.all == true] end
    if shown.had then return W.AT_STEP:format(one.done, shown.of) end
    local apart = one.done - shown.done
    if apart == 0 then return W.SAME_STEP, true end
    local words = apart < 0 and W.STEPS_BEHIND or W.STEPS_AHEAD
    return words[math.abs(apart) == 1 and 1 or 2]:format(math.abs(apart))
end

-- Everyone who has begun it or has it: { name, done, had, on } each. Who is online first; of these who is at the same step,
-- or, where one who has it is enough and he has not, those; then the nearest.
local function Others()
    local all, key = {}, shown.its.place
    for other, its in pairs(ns.char.people) do
        local far = its.pve and its.pve.keys[key]
        if far then
            all[#all + 1] = { name = other, its = its, had = far == true, done = far == true and shown.of or far,
                on = reach.there[other] ~= nil }
        end
    end
    local first = not shown.had and not shown.its.all
    table.sort(all, function(a, b)
        if a.on ~= b.on then return a.on end
        if a.had ~= b.had then
            if first then return a.had end
            return b.had
        end
        local x, y = math.abs(a.done - shown.done), math.abs(b.done - shown.done)
        if x ~= y then return x < y end
        return a.name < b.name
    end)
    return all
end

local function One(i)
    local row = CreateFrame("Frame", nil, page)
    Controls.Ground(row)
    row.name, row.state = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Write(row, Look.SMALL, Look.COLD)
    row.contact = ns.ContactButtons.New(row)
    Look.Tip(row, function() return row.its and ns.PastGroups.TellPlayer(row.its.name, reach.there) end)
    ones[i] = row
    return row
end
local function PutOthers(all, y)
    local many = math.min(math.max(LEAST, math.floor((Look.FOOT - y - HEAD) / ONE)), #all)
    who:SetShown(many > 0)
    more:SetShown(#all > many)
    more.over:SetShown(#all > many)
    more.over.all, more.over.from = all, many
    if many > 0 then Look.Say(who, W.ON_IT, "LEFT", Look.LEFT, y + HEAD / 2 - 2) end
    if #all > many then
        local long = Look.Say(more, W.MORE_OF:format(#all - many), "RIGHT", Look.RIGHT - 10, y + HEAD / 2)
        more.over.Put(Look.RIGHT - 14 - long, y + 2, long + 8, 22)
    end
    for i = 1, math.max(many, #ones) do
        local one, row = i <= many and all[i] or nil, ones[i] or One(i)
        row:SetShown(one ~= nil)
        row.its = one
        if one then
            local words, good = Beside(one)
            Look.Place(row, Look.LEFT, y + HEAD + (i - 1) * ONE, WIDE, ONE)
            row.Ground(WIDE, ONE, false, i % 2 == 1, 0.16)
            Look.Say(row.name, one.name, "LEFT", 10, ONE / 2, STATE - 20, 10)
            Look.Tone(row.name, Share.Tone(one.its))
            Look.Say(row.state, words, "LEFT", STATE, ONE / 2, ROOM, 9)
            Look.Tone(row.state, good and Look.GREEN or Look.COLD)
            row.contact.Hide()
            if one.on then row.contact.One(one.name, reach, REACH, ONE / 2, true) end
        end
    end
end

------------------------------------------------------------------ on the stage

local function DrawStage()
    local sum = shown
    local its = sum.its
    Look.Say(name, Attunements.Name(its), "LEFT", Look.SIDE, TITLE, Look.END - Look.SIDE, 24)
    local words, good = Attunements.Far(sum)
    Look.Say(line, words or W.ONE_STEP, "LEFT", Look.SIDE, LINE)
    Look.Tone(line, good and Look.GREEN or Look.CREAM)
    local bar = not sum.had and sum.of > 1
    back:SetShown(bar)
    fill:SetShown(bar and sum.done > 0)
    if bar then
        local long = Look.END - Look.SIDE
        Look.Place(back, Look.SIDE, BAR, long, 4)
        Look.Place(fill, Look.SIDE, BAR, math.max(1, long * sum.done / sum.of), 4)
    end
    -- What he has in the end, and what it does.
    local id = its.item
    local x = id and Look.SIDE + SIZE + 14 or Look.SIDE
    if id then
        thing.Put(Character.ItemIcon(id), Look.SIDE, THING, SIZE, { tone = ns.ItemPicture.Tone(id), dim = not sum.had,
            dead = true })
        Look.Say(thingName, Character.ItemName(id) or "", "LEFT", x, BESIDE[1], Look.END - x, 11)
        Look.Tone(thingName, ns.ItemPicture.Tone(id))
    else
        thing:Hide()
    end
    thingName:SetShown(id ~= nil)
    Look.Say(does, W.KEY_DOES[its[1]] or "", "LEFT", x, BESIDE[2], Look.END - x, 10)
    Look.Say(needs, Attunements.Whose(its) or "", "LEFT", x, BESIDE[3], Look.END - x, 10)
end

------------------------------------------------------------------ the page

function AttunementsPage.Make(window)
    page = ns.Stage.Page(window)
    view = page.caption
    pane = ns.ScrollPane.New(page, Look.LEFT, WIDE, WHEEL, DrawRows)
    who, more = Look.Write(page, Look.LARGE, Look.GOLD), Look.Write(page, Look.SMALL, Look.COLD)
    more.over = Look.Over(page, function()
        local lines = { W.ON_IT }
        for i = more.over.from + 1, math.min(#more.over.all, more.over.from + 15) do
            local one = more.over.all[i]
            lines[#lines + 1] = { one.name, (Beside(one)) }
        end
        return lines
    end)
    name, line = Look.Write(view, Look.GREAT, { 1, 0.98, 0.94 }), Look.Write(view, Look.LARGE, Look.CREAM)
    back, fill = Look.Flat(view, "ARTWORK", 0, Look.WHITE, 0.16), Look.Flat(view, "ARTWORK", 1, Look.GOLD)
    thing = ns.ItemPicture.New(view, function() return { item = shown.its.item } end)
    thingName = Look.Write(view, Look.PLAIN, Look.CREAM)
    does, needs = Look.Write(view, Look.SMALL, Look.PALE), Look.Write(view, Look.SMALL, Look.COLD)
end

-- The one to begin with: the first he is in the middle of; else, of those he lacks, the one for the highest level he has
-- reached, or the one he is the nearest to; else the first.
local function Low(sum) return ns.Dungeons.Get(sum.its.key).low end
local function First()
    local level, best, near = Character.Level(), nil, nil
    for _, sum in ipairs(list) do if sum.begun and not sum.had and sum.of > 1 then return sum end end
    for _, sum in ipairs(list) do
        if not sum.had and Low(sum) <= level then
            if not best or Low(sum) > Low(best) then best = sum end
        elseif not sum.had and (not near or Low(sum) < Low(near)) then
            near = sum
        end
    end
    return best or near or list[1]
end

function AttunementsPage.Draw()
    list, shown, reach = Attunements.All(), nil, Queue.Reach()
    for _, sum in ipairs(list) do if sum.its.place == picked then shown = sum end end
    shown = shown or First()
    local top = PutTiles() + UNDER - 6
    local all = Others()
    local high = #shown.steps * ROW
    local room = Look.FOOT - top - (all[1] and HEAD + math.min(LEAST, #all) * ONE + GAP or 0)
    pane.high = math.min(high, math.floor(room / ROW) * ROW)
    pane.Put(top, pane.high)
    -- With another one the step he is at is brought into view.
    local new = stood ~= shown.its
    stood = shown.its
    pane.Set(high, new and ((shown.now or 1) - 1) * ROW - (pane.high - ROW) / 2 or nil)
    PutOthers(all, top + pane.high + GAP)
    DrawStage()
end

function AttunementsPage.Stage()
    return { place = shown and shown.its.key, x = 234, y = 400, high = 296, top = TITLE }
end
function AttunementsPage.Show(on) page.Turn(on) end
function AttunementsPage.Reset() picked, stood = nil, nil end

-- One of them picked.
function AttunementsPage.Pick(its) picked, stood = its.place, nil end

ns.Pages.Add(AttunementsPage, { key = "attune", side = "pve", menu = 30 })

-- Its pieces, for the tests.
function AttunementsPage.Parts()
    return { page = page, view = view, tiles = tiles, pane = pane, rows = rows, ones = ones, who = who, more = more,
        name = name, line = line, back = back, fill = fill, thing = thing, thingName = thingName, does = does, needs = needs,
        shown = shown, list = list }
end
