local _, ns = ...
if not ns.NAME then return end

-- What stands over the page Gear's list once a place or a vendor is picked there. Of a place: what he wears in it, and under
-- that all that is better, the best last, each with where it comes from or what it takes, and what it gives more and less
-- than what he wears (Upgrades.lua). Of a vendor: all there is from there for his class. A click on a piece puts it on him,
-- another one takes it off; under the one that is on him it can be made his goal (GearGoal.lua).

local SlotView = {}
ns.SlotView = SlotView
local W, Game, Character, PvpGear, Upgrades, Look, Controls = ns.W, ns.Game, ns.Character, ns.PvpGear, ns.Upgrades, ns.Look,
    ns.Controls

local WIDE = Look.RIGHT - Look.LEFT
local NAME = 590                                    -- where the view's name begins, beside the way back
-- A piece's row: how high it is with one line of what it gives, and each line more, and the line for the goal; its picture;
-- where its words begin, the room at its right end; the middles of its two lines; a group's name over its rows.
local HIGH, MORE, AIM, FACE, FROM, PAD, ONE, TWO, HEAD = 58, 15, 34, 34, 52, 8, 20, 39, 26
local WHEEL, APART = 116, 14                        -- how far the wheel goes; between what is left and right in a line
local BEFORE = 10                                   -- so far left of its rows the part begins that scrolls, for the light
local RIGHT, LEFT = 16, 17
local page, plate, pane, name, note, none
local heads, rows = {}, {}

------------------------------------------------------------------ what a piece is held against

-- What he wears that a piece would take the place of, in the place given: one that takes both hands, that of both; one for
-- the left hand, what is there, or the one that takes both.
local function Against(id, at)
    local list = {}
    local function Add(place)
        local worn = Character.Worn(place)
        if worn then list[#list + 1] = { id = worn, slot = place } end
    end
    if not at then return list end
    if at == LEFT and Character.BothHands() then Add(RIGHT) else Add(at) end
    if at == RIGHT and Character.IsBoth(id) then Add(LEFT) end
    return list
end

------------------------------------------------------------------ a piece

-- What a piece takes in the order the page writes it: the rank as long as he has not reached it, marks and honor. What its
-- place tells is left out, as the standing it asks for, and a quartermaster's gold. Of an epic one whose rare one and seal
-- he has, that he can buy it.
local ORDER = { rank = 1, marks = 2, item = 3, honor = 4 }
function SlotView.Takes(its)
    local takes = {}
    for _, part in ipairs(PvpGear.Whole(its)) do
        local known = part.what == "standing" or part.what == "quest" or part.what == "gold"
        if not known and not (part.enough and (part.what == "rank" or part.what == "item")) then takes[#takes + 1] = part end
    end
    if not takes[1] and its.blue then return PvpGear.ALL end
    table.sort(takes, function(a, b) return (ORDER[a.what] or 9) < (ORDER[b.what] or 9) end)
    return takes
end

local function Row(i)
    local row = CreateFrame("Button", nil, pane.content)
    Controls.Ground(row)
    row.thing = Controls.Thing(row)
    row.glow = Look.Glow(row, "BACKGROUND", 3, Look.WARM, 0.9)
    row.name, row.goal = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Write(row, Look.SMALL, Look.GOLD)
    row.from, row.who = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Write(row, Look.SMALL, Look.COLD)
    row.price, row.gains = ns.ItemValues.Price(row, Look.PLAIN), ns.ItemValues.Gains(row, Look.SMALL, Look.SMALL)
    Look.Tip(row, function()
        if row.worn then return { worn = row.slot } end
        local lines = PvpGear.Tell(row.its)
        if row.slot then lines[#lines + 1] = ns.GearPage.On(row.slot) == row.its.id and W.OFF_TIP or W.TRY_TIP end
        return lines
    end)
    row:RegisterForClicks("LeftButtonUp")
    ns.Script(row, "OnClick", function()
        if row.slot and not row.worn then ns.GearPage.Try(row.slot, row.its.id) end
    end)
    row.aim = Look.Chip(row, function() ns.GearGoal.Set(not ns.GearGoal.Is(row.its.id) and row.its.id or nil) end, function()
        if ns.GearGoal.Is(row.its.id) then return { W.NO_GOAL } end
        return { W.SET_GOAL, W.SET_GOAL_TIP, long = true }
    end)
    rows[i] = row
    return row
end

-- What stands at its right end: that he wears it or has it; or the place it is from; or what it takes. And under that who
-- has it there; where: neither, the view has it over it; bare: it gives nothing that would stand under its name. How wide
-- each is, and the middle of its first line: that of the row, where there is no other.
local function From(row, its, worn, where, bare)
    local on = worn or its.mine and Character.Wears(its.id)
    local right, place, who = WIDE - PAD, on and W.WORN or its.mine and W.HIS or nil, nil
    if not place and not where then place, who = Upgrades.Place(its) end
    local first = bare and not who and HIGH / 2 or ONE
    row.from:SetShown(place ~= nil)
    row.who:SetShown(who ~= nil)
    Look.Tone(row.from, (worn or its.mine) and Look.COLD or Look.CREAM)
    local long
    if place then
        long = Look.Say(row.from, place, "RIGHT", right, first)
        row.price.Hide()
    else
        long = row.price.Put(SlotView.Takes(its), "RIGHT", right, first)
    end
    return long, who and Look.Say(row.who, who, "RIGHT", right, TWO) or 0, first
end

-- A piece, and the place it goes in; worn: what he wears there; where: the view tells where it is from. How high it is.
local function Put(row, its, y, at, worn, where, faint)
    local id = its.id
    local lit, goal = not worn and at ~= nil and ns.GearPage.On(at) == id, ns.GearGoal.Is(id)
    local tone, high = ns.ItemPicture.Tone(id), HIGH
    row.its, row.slot, row.worn = its, at, worn
    row.thing.Put(Character.ItemIcon(id), PAD, (HIGH - FACE) / 2, FACE, tone)
    row.glow:SetShown(not worn and PvpGear.Ready(its))
    Look.Around(row.glow, PAD + FACE / 2, HIGH / 2, FACE * 0.9)
    -- What he wears, and what was made into something better, is told by itself.
    local own = worn or Character.Wears(id) or its.mine and not Character.Has(id)
    local found = ns.ItemValues.Compare({ { id = id, slot = worn and at } }, own and ns.EMPTY or Against(id, at))
    for n = #(found or ns.EMPTY), 1, -1 do
        if not Upgrades.Counts(found[n].key) then table.remove(found, n) end
    end
    local does = Upgrades.Does(id)
    if found and does then found[#found + 1] = { text = does, more = 1 } end
    local long, under, first = From(row, its, worn, where, found and not found[1])
    local room = WIDE - FROM - PAD
    Look.Tone(row.name, tone)
    local wide = Look.Say(row.name, Character.Short(id), "LEFT", FROM, first, room - long - APART, Look.SMALL)
    row.goal:SetShown(goal and not lit)
    if goal and not lit then Look.Say(row.goal, W.GOAL, "LEFT", FROM + wide + PAD, first + 1) end
    room = under > 0 and room - under - APART or room
    high = high + MORE * (row.gains.Put(found or ns.EMPTY, FROM, TWO, room, own) - 1)
    if lit and not its.mine then
        row.aim.Put(goal and W.NO_GOAL or W.SET_GOAL, "LEFT", FROM, high + AIM / 2 - 5)
        high = high + AIM
    else
        row.aim:Hide()
    end
    Look.Place(row, BEFORE, y, WIDE, high)
    row.Ground(WIDE, high, lit, faint, 0.11)
    row:Show()
    return high
end

------------------------------------------------------------------ the view

function SlotView.Make(parent)
    page = Look.Room(parent)
    plate = ns.Stage.Back(page, ns.GearPage.All)
    name, note = Look.Write(page, Look.LARGE, Look.GOLD), Look.Write(page, Look.PLAIN, Look.CREAM)
    page.over = Look.Over(page, function() return page.told end)
    none = Look.Write(page, Look.PLAIN, Look.COLD)
    pane = ns.ScrollPane.New(page, Look.LEFT - BEFORE, WIDE + BEFORE, WHEEL, function() end)
    pane.Put(Look.TOP + 4, Look.FOOT - Look.TOP - 4)
end

-- Its name, and at its right end what there is to say of it; told: the lines under the pointer there.
local function Title(words, more, told)
    local long = Look.Say(name, words, "LEFT", NAME, Look.FIRST)
    note:SetShown(more ~= nil)
    local room = Look.RIGHT - NAME - PAD - long - APART
    if more then Look.Say(note, more, "RIGHT", Look.RIGHT - PAD, Look.FIRST, room, Look.SMALL) end
    page.told = told
    page.over.Put(NAME, Look.FIRST - 12, more and Look.RIGHT - NAME or long, 24)
end

-- Groups of pieces, { word (over them, nil for none), pieces } each: the place each goes in (At); worn: the first is what he
-- wears; where: they are all from the one the view is named for.
local function List(groups, At, worn, where)
    local y, many, named = 0, 0, 0
    for _, group in ipairs(groups) do
        if group.word then
            named = named + 1
            heads[named] = heads[named] or Look.Write(pane.content, Look.SMALL, Look.COLD)
            Look.Say(heads[named], group.word, "LEFT", BEFORE + PAD, y + HEAD / 2 + (named > 1 and 3 or 0))
            y = y + HEAD + (named > 1 and 3 or 0)
        end
        for i, its in ipairs(group.pieces) do
            many = many + 1
            y = y + Put(rows[many] or Row(many), its, y, At(its), worn and i == 1, where, i % 2 == 1)
        end
    end
    for i = many + 1, #rows do rows[i]:Hide() end
    for i = named + 1, #heads do heads[i]:Hide() end
    pane.Set(y)
end

-- The whole way up for a place.
function SlotView.Draw(slot)
    local list, kind = Upgrades.Way(slot)
    local worn = Character.Worn(slot)
    Title(W.PLACE[kind or ""] or W.PLACES[ns.GearSlots.Kind(slot)])
    none:SetShown(not list[1])
    if not list[1] then
        Look.Say(none, ns.Pve() and W.NO_SPOIL or W.NO_STEP, "LEFT", Look.LEFT + PAD, Look.TOP + (worn and HIGH or 0) + 26)
    end
    if worn then table.insert(list, 1, { id = worn }) end
    List({ { pieces = list } }, function() return slot end, worn ~= nil)
end

-- All there is for his class from one vendor: all that honor buys, its sets before the rest; or what a battleground's
-- quartermaster has, by how well they must think of him there, and over it how well they do.
local HONOR = { blue = W.RARE_SET, epic = W.EPIC_SET, rest = W.ACCESSORIES, rank = W.LAST_ARMS:format(Game.LAST) }
function SlotView.From(key)
    local set, _, class = ns.HonorGear.Mine()
    local groups, by = {}, {}
    for _, its in ipairs(PvpGear.All(class, set)) do
        local word
        if key == "honor" then word = HONOR[its.key]
        elseif its.key == key then
            word = its.quest and W.QUEST_OF:format(its.quest) or its.standing and Game.StandingName(its.standing) or ""
        end
        if word and not by[word] then
            by[word] = { word = word, pieces = {} }
            groups[#groups + 1] = by[word]
        end
        if word then table.insert(by[word].pieces, its) end
    end
    none:Hide()
    if key == "honor" then
        Title(W.HONOR, nil, ns.RankCaption.Honor())
    else
        local now, seller, place = Game.Reputation(key), ns.ReputationGear.Seller(key)
        local more = now and now.word or nil
        if more and now.of > 0 and now.next then
            more = W.STANDS:format(more, W.LEFT_TO:format(ns.Thousands(math.max(0, now.of - now.have)), now.next))
        end
        Title(Game.FieldName(key) or "", more, { Game.FieldName(key) or "", { seller, place } })
    end
    List(groups, function(its) return ns.GearPage.Where(its.id) end, false, true)
end

function SlotView.Show(on) page:SetShown(on) end
-- Another view: its list from the top.
function SlotView.Reset() if pane and pane.height then pane.Set(pane.height, 0) end end

-- Its pieces, for the tests.
function SlotView.Parts()
    return { page = page, plate = plate, pane = pane, name = name, note = note, none = none, heads = heads, rows = rows }
end
