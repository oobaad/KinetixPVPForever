local _, ns = ...
if not ns.NAME then return end

-- The page Gear. On the stage he stands in what he wears, the places for that at both sides of him (GearSlots.lua); at
-- his feet are how much of a PVP set he has, the honor and the marks of honor he has to spend, and his goal
-- (GearGoal.lua). At the right is the next step up for every place, and where that comes from (Upgrades.lua). A click on
-- one of those, or on a place around him, leads to that place's whole way up; one on the honor, or on the marks of a
-- battleground, to all there is to buy there (SlotView.lua). A piece looked at is on him, until it is taken off or the
-- page is left. In the half for dungeons and raids the steps are those from there, for what he plays (UpgradesPve.lua),
-- and at his feet are his gear's level, what of it could be enchanted and is not, and how well he withstands the schools
-- of magic.

local GearPage = {}
ns.GearPage = GearPage
local W, Game, Character, HonorGear, PvpGear, Upgrades, Look, Controls, Art = ns.W, ns.Game, ns.Character, ns.HonorGear,
    ns.PvpGear, ns.Upgrades, ns.Look, ns.Controls, ns.Art

local WIDE = Look.RIGHT - Look.LEFT
-- The list: how high a row is at the most, its picture, where the picture and the name begin, the room at its ends; where a
-- rank ends, beside the honor.
local ROW, FACE, ICON, NAME, PAD, RANK = 36, 26, 86, 120, 8, 94
-- On the stage: where he stands; the middles of the lines at his feet, and what stands in them.
local X, Y, HIGH = 239, 400, 287
local SET, WORD, HONOR, MARKS = 446, 452, 493, 527
local CREST, COIN, SIGN, APART, STEP = 22, 20, 28, 24, 30
local GREEN, GRAY = { 0.1, 1, 0.1 }, { 0.5, 0.5, 0.5 }   -- the game's colors for what a set gives him, and what not yet
local page, list, heads, roles, none, doll, set_, honor, off
local top                                           -- where the list begins, under the roles of a class that has some
local rows, marks = {}, {}
local feet, worth, bare = {}, nil, { pieces = {} }  -- what is at his feet in each half; and in the one for dungeons
local resists = {}
local picked                                        -- the place in view, by the game's number for it; nil: none
local source                                        -- the vendor in view, "honor" or a battleground's key; nil: none
local fitting = ns.TryOn.New()                        -- what is tried on him (TryOn.lua)

------------------------------------------------------------------ what is tried on

-- What can not be seen on him, a ring, a necklace and a trinket, shows in the squares around him alone (GearSlots.lua).
local SLOTS = { head = 1, shoulders = 3, chest = 5, waist = 6, legs = 7, feet = 8, wrist = 9, hands = 10 }
local LEFT = 17                                     -- the game's number for his left hand

-- A piece on him, or off again.
function GearPage.Try(slot, id)
    fitting.Try(slot, id)
    ns.Redraw()
end
GearPage.On = fitting.On

-- All of a set, or none of it where it is all on him.
local function IsOn(set, key)
    for _, its in ipairs(set) do
        if fitting.On(SLOTS[its.slot]) ~= its[key] then return false end
    end
    return set[1] ~= nil
end
local function TryAll(set, key)
    local whole = IsOn(set, key)
    for _, its in ipairs(set) do fitting.Put(SLOTS[its.slot], not whole and its[key] or nil) end
    ns.Redraw()
end

------------------------------------------------------------------ the view of its own

function GearPage.Picked() return picked end

-- A piece looked at brings the set it is of, where the class has more than one.
local function Bring(id)
    local function Has(set)
        for _, its in ipairs(set) do
            if its.blue == id or its.epic == id then return true end
        end
        return false
    end
    local shown, sets = HonorGear.Mine()
    if not shown or Has(shown) then return end
    for _, set in ipairs(sets) do
        if Has(set) then ns.char.set = set.role end
    end
end

local function View(slot, from)
    picked, source = slot, from
    ns.SlotView.Reset()
    Look.Sound("IG_CHARACTER_INFO_TAB")
end

-- A place's own view, with a piece on him if one is given; nil: back to the list.
function GearPage.Open(slot, id)
    if id then
        if not ns.Pve() then Bring(id) end
        if slot then fitting.Put(slot, id) end
    end
    View(slot)
    ns.Redraw()
end

-- All there is to buy with honor ("honor"), or at a battleground's quartermaster, by its key.
function GearPage.From(key)
    View(nil, key)
    ns.Redraw()
end

-- Back from there: all of it. Whether one of these was in view.
function GearPage.All()
    if not picked and not source then return false end
    picked, source = nil, nil
    ns.SlotView.Reset()
    return true
end

-- Where a piece goes: of two rings and trinkets the place that has it, or an empty one, or the first.
function GearPage.Where(id)
    local kind = Character.Place(id)
    local first = kind and ns.GearSlots.Slot(kind)
    if kind == "ring" or kind == "trinket" then
        for _, its in ipairs({ id, false }) do
            for slot = first, first + 1 do
                if (Character.Worn(slot) or false) == its then return slot end
            end
        end
    end
    return first
end

------------------------------------------------------------------ the places around him

local function Around(slot)
    local tried = fitting.On(slot)
    if slot == LEFT and Character.BothHands() and not tried then return nil end
    return { id = tried or Character.Worn(slot), tone = slot == picked and Look.GOLD or nil, ready = slot == picked,
        lit = tried ~= nil }
end

local function Place(square)
    local id = square.its and square.its.id
    local tried = fitting.On(square.slot)
    local lines = { item = tried, worn = not tried and id and square.slot or nil }
    if not id then lines[1] = W.PLACES[square.place] end
    lines[#lines + 1] = W.PLACE_TIP
    return lines
end

------------------------------------------------------------------ at his feet

-- How much of the epic set of his class and role he has, or of the rare one as long as he has none of that.
local function Count(set)
    local many = { blue = 0, epic = 0 }
    for _, piece in ipairs(set) do
        for key in pairs(many) do many[key] = many[key] + (PvpGear.Piece(piece, key).mine and 1 or 0) end
    end
    local key = many.epic > 0 and "epic" or "blue"
    return key, many[key]
end

-- What a set gives for so many pieces, green where he wears that many, as in the game's own tooltips; and what the rest of
-- it takes, and how much of that he has.
local function TellSet()
    local set, key = set_.its, set_.key
    if not set then return nil end
    local worn = HonorGear.Worn(set, key)
    local lines = { { key == "epic" and W.EPIC_SET or W.RARE_SET, W.OF:format(set_.many, #set) }, long = true }
    for _, told in ipairs(set.gives[key]) do
        local words = Character.SpellWords(told[2]) or W.BONUS[told[2]] or Character.SpellName(told[2]) or ""
        lines[#lines + 1] = { W.SO_MANY:format(told[1]) .. " " .. words, tone = worn >= told[1] and GREEN or GRAY }
    end
    local takes, by = {}, {}
    for _, piece in ipairs(set) do
        for _, part in ipairs(PvpGear.Piece(piece, key).mine and ns.EMPTY or PvpGear.Whole(PvpGear.Piece(piece, key))) do
            local what = part.what .. (part.key or "")
            local its = by[what]
            if not its then by[what], takes[#takes + 1] = part, part
            elseif part.what == "honor" or part.what == "marks" then its.need = its.need + part.need
            else its.need = math.max(its.need, part.need) end
        end
    end
    if takes[1] then
        lines[#lines + 1] = " "
        lines[#lines + 1] = key == "epic" and W.TO_GET_ALL or W.TO_GET
    end
    for _, part in ipairs(takes) do
        local word = part.what == "honor" and W.HONOR or part.what == "rank" and W.A_RANK
            or part.what == "marks" and W.MARKS_OF:format(Game.FieldName(part.key) or "")
        if word then lines[#lines + 1] = { word, W.OF:format(ns.Thousands(part.have), ns.Thousands(part.need)) } end
    end
    lines[#lines + 1] = IsOn(set, key) and W.OFF_TIP or W.TRY_TIP
    return lines
end

local function MakeFeet()
    feet.pvp, feet.pve = Look.Room(page.caption, 0), Look.Room(page.caption, 0)
    local caption = feet.pvp
    set_ = Look.Over(caption, TellSet, function() TryAll(set_.its, set_.key) end)
    set_.figure, set_.word = Look.Write(set_, Look.GREAT, Look.CREAM), Look.Write(set_, Look.LARGE, Look.EPIC)
    honor = Look.Over(caption, function()
        local lines = ns.RankCaption.Honor() or { W.HONOR }
        lines[#lines + 1] = W.BUYS_TIP
        return lines
    end, function() GearPage.From("honor") end)
    honor.crest = Look.Picture(honor, nil, "ARTWORK")
    honor.words, honor.note = Look.Write(honor, Look.PLAIN, Look.CREAM), Look.Write(honor, Look.SMALL, Look.GOLD)
    for i, key in ipairs(Game.FIELDS) do
        local mark = Look.Over(caption, function()
            local many = Game.Marks(Game.MARKS[key]) or 0
            local lines = { { W.MARKS_OF:format(Game.FieldName(key) or ""), ns.Thousands(many) } }
            local standing = PvpGear.Standing(key)
            if standing then lines[2] = { W.REPUTATION, standing } end
            lines[#lines + 1] = W.SELLS_TIP
            return lines
        end, function() GearPage.From(key) end)
        mark.icon, mark.many = Look.Picture(mark, nil, "ARTWORK"), Look.Write(mark, Look.PLAIN, Look.CREAM)
        marks[i] = mark
    end
    off = Look.Chip(page.caption, function()
        fitting.Clear()
        ns.Redraw()
    end, function() return { W.TAKE_OFF, W.TAKE_OFF_TIP } end)
    ns.GearGoal.Make(page.caption)
end

local function DrawFeet(set)
    set_.its = set
    set_:SetShown(set ~= nil)
    if set then
        local key, many = Count(set)
        set_.key, set_.many = key, many
        local figure, long = many > 0 and W.OF:format(many, #set) or nil, 0
        set_.figure:SetShown(figure ~= nil)
        if figure then long = Look.Say(set_.figure, figure, "LEFT", 4, SET - 420) + 14 end
        Look.Tone(set_.word, key == "epic" and Look.EPIC or Look.RARE)
        long = long + Look.Say(set_.word, figure and (key == "epic" and W.EPIC_OF or W.RARE_OF) or W.RARE_SET, "LEFT",
            4 + long, WORD - 420)
        set_.Put(Look.SIDE - 4, 420, long + 8, 48)
    end

    local now, most = Game.Honor()
    honor:SetShown(now ~= nil)
    if now then
        Look.Cut(honor.crest, Art.Side().crest)
        Look.Place(honor.crest, 3, 1, CREST, CREST)
        Look.Tone(honor.words, now > 0 and Look.CREAM or Look.GRAY)
        local long = 29 + Look.Say(honor.words, now > 0 and W.HONOR_NOW:format(ns.Thousands(now)) or W.HONOR, "LEFT", 29, 12)
        local cap = (most or 0) > 0 and now >= most
        honor.note:SetShown(cap)
        if cap then long = long + 7 + Look.Say(honor.note, W.AT_CAP, "LEFT", long + 7, 12.5) end
        honor.Put(Look.SIDE - 4, HONOR - 12, long + 4, 24)
    end

    local x = Look.SIDE - 4
    for i, key in ipairs(Game.FIELDS) do
        local mark, many = marks[i], Game.Marks(Game.MARKS[key]) or 0
        Look.Icon(mark.icon, Art.Face(key).marks)
        mark.icon:SetDesaturation(many > 0 and 0 or 1)
        Look.Tint(mark.icon, Look.WHITE, many > 0 and 1 or 0.6)
        Look.Place(mark.icon, 4, 2, COIN, COIN)
        mark.many:SetShown(many > 0)
        local long = many > 0 and 6 + Look.Say(mark.many, ns.Thousands(many), "LEFT", 4 + COIN + 6, 12) or 0
        mark.Put(x, MARKS - 12, COIN + long + 8, 24)
        x = x + COIN + long + APART
    end
end

-- In the other half: the average level of what he wears; of what an enchanter could better the pieces that have nothing
-- yet, once he is as high as he gets; and his resistances, of those he has.
local ENCHANTED, FULL, SMALL = { 15, 5, 9, 10, 8, 16, 17 }, 60, 24
local function MakeWorth()
    local caption = feet.pve
    worth = Look.Over(caption, function()
        local now, best = Game.GearLevel()
        local lines = { { W.ITEM_LEVEL_TIP[1], tostring(now or 0) }, W.ITEM_LEVEL_TIP[2], long = true }
        if (best or 0) > (now or 0) then table.insert(lines, 2, { W.WITH_BAGS, tostring(best) }) end
        return lines
    end)
    worth.figure, worth.word = Look.Write(worth, Look.GREAT, Look.CREAM), Look.Write(worth, Look.LARGE, Look.GOLD)
    bare.over = Look.Over(caption, function() return { W.BARE, W.BARE_TIP, long = true } end)
    bare.word = Look.Write(bare.over, Look.PLAIN, Look.PALE)
    for i in ipairs(ENCHANTED) do
        bare.pieces[i] = ns.ItemPicture.New(caption, function(piece) return { worn = piece.slot, W.PLACE_TIP } end,
            function(piece) GearPage.Open(piece.slot) end)
    end
    for i = 1, 5 do
        local its
        its = Look.Over(caption, function() return { { W.RESIST:format(W.SCHOOLS[its.school]), tostring(its.many) } } end)
        its.icon, its.figure = Look.Picture(its, nil, "ARTWORK"), Look.Write(its, Look.PLAIN, Look.CREAM)
        resists[i] = its
    end
end
local function DrawWorth()
    local now = Game.GearLevel()
    worth:SetShown(now ~= nil)
    if now then
        local long = Look.Say(worth.figure, tostring(now), "LEFT", 4, SET - 420) + 12
        long = long + Look.Say(worth.word, W.GEAR_LEVEL, "LEFT", 4 + long, WORD - 420)
        worth.Put(Look.SIDE - 4, 420, long + 8, 48)
    end

    local without = {}
    for _, slot in ipairs(Character.Level() >= FULL and ENCHANTED or ns.EMPTY) do
        local id = Character.Worn(slot)
        if id and Character.IsEnchanted(slot) == false and Character.Into(id) ~= "INVTYPE_HOLDABLE" then
            without[#without + 1] = { slot, id }
        end
    end
    bare.over:SetShown(without[1] ~= nil)
    local x = Look.SIDE
    if without[1] then
        local long = Look.Say(bare.word, W.BARE, "LEFT", 4, 12)
        bare.over.Put(x - 4, HONOR - 12, long + 8, 24)
        x = x + long + 12
    end
    for i, piece in ipairs(bare.pieces) do
        local its = without[i]
        if its then
            piece.slot = its[1]
            piece.Put(Character.ItemIcon(its[2]), x + (i - 1) * STEP, HONOR - SMALL / 2, SMALL,
                { tone = ns.ItemPicture.Tone(its[2]) })
        else
            piece:Hide()
        end
    end

    local list_ = Character.Resists()
    x = Look.SIDE - 4
    for i, its in ipairs(resists) do
        its:SetShown(list_[i] ~= nil)
        if list_[i] then
            its.school, its.many = list_[i][1], list_[i][2]
            Look.Cut(its.icon, Art.SCHOOLS[its.school])
            Look.Place(its.icon, 0, 12 - SIGN / 2, SIGN, SIGN)
            local long = SIGN + 3 + Look.Say(its.figure, tostring(its.many), "LEFT", SIGN + 3, 12)
            its.Put(x, MARKS - 12, long + 4, 24)
            x = x + long + APART - 4
        end
    end
end

------------------------------------------------------------------ the next steps

local function Row(i)
    local row = CreateFrame("Button", nil, list)
    Controls.Ground(row)
    row.slot, row.name = Look.Write(row, Look.PLAIN, Look.PALE), Look.Write(row, Look.PLAIN, Look.CREAM)
    row.thing, row.from = Controls.Thing(row), Look.Write(row, Look.PLAIN, Look.CREAM)
    row.price, row.rank = ns.ItemValues.Price(row, Look.PLAIN), ns.ItemValues.Price(row, Look.PLAIN)
    Look.Tip(row, function()
        local lines = PvpGear.Tell(row.its.its)
        lines[#lines + 1] = W.WAY_TIP
        return lines
    end)
    row:RegisterForClicks("LeftButtonUp")
    ns.Script(row, "OnClick", function() GearPage.Open(row.its.slot, row.its.its.id) end)
    rows[i] = row
    return row
end

-- Where a piece is from at the row's right end: the place, or the honor it takes, and the rank it asks for in a line of its
-- own, under the others. How wide that is, and whether honor buys it.
local function From(row, its, middle)
    local right, place = WIDE - PAD, Upgrades.Place(its)
    row.from:SetShown(place ~= nil)
    if place then
        row.price.Hide()
        row.rank.Hide()
        return Look.Say(row.from, place, "RIGHT", right, middle)
    end
    local rank, rest = {}, {}
    for _, part in ipairs(ns.SlotView.Takes(its)) do table.insert(part.what == "rank" and rank or rest, part) end
    local long = row.price.Put(rest, "RIGHT", right, middle)
    if not rank[1] then
        row.rank.Hide()
        return long, true
    end
    local at = math.max(long + 18, RANK - PAD)
    return at + row.rank.Put(rank, "RIGHT", right - at, middle), true
end

local function DrawRows()
    local steps = Upgrades.List()
    for i = steps and #steps + 1 or 1, #rows do rows[i]:Hide() end
    local nothing = steps ~= nil and not steps[1]
    none:SetShown(nothing)
    if nothing then
        Look.Say(none, ns.Pve() and W.NO_SPOIL or W.NO_STEP, "LEFT", Look.LEFT + PAD, Look.TOP + 26)
    end
    if not steps or not steps[1] then
        for _, head in ipairs(heads) do head:Hide() end
        return
    end
    local high = math.min(ROW, math.floor((Look.FOOT - top) / math.max(1, #steps)))
    for i, its in ipairs(steps) do
        local row, middle, id = rows[i] or Row(i), high / 2, its.its.id
        row.its = its
        Look.Place(row, Look.LEFT, top + (i - 1) * high, WIDE, high)
        row.Ground(WIDE, high, false, i % 2 == 1)
        Look.Say(row.slot, W.PLACE[its.kind] or W.PLACES[its.kind], "LEFT", PAD, middle, ICON - PAD - 6, Look.SMALL)
        row.thing.Put(Character.ItemIcon(id), ICON, middle - FACE / 2, FACE, ns.ItemPicture.Tone(id))
        local long, bought = From(row, its.its, middle)
        local room = WIDE - NAME - PAD - long - 14
        Look.Tone(row.name, ns.ItemPicture.Tone(id))
        local _, cut = Look.Say(row.name, Character.Short(id), "LEFT", NAME, middle, room, Look.SMALL)
        if cut and bought then Look.Say(row.name, Character.Bare(id), "LEFT", NAME, middle, room, Look.SMALL) end
        row:Show()
    end
end

------------------------------------------------------------------ the page

function GearPage.Make(window)
    page = ns.Stage.Page(window)
    list = Look.Room(page)
    heads = { Look.Write(list, Look.SMALL, Look.COLD), Look.Write(list, Look.SMALL, Look.COLD) }
    none = Look.Write(list, Look.PLAIN, Look.COLD)
    roles = Controls.Switch(list, Look.PLAIN, function(role)
        if ns.Pve() then ns.char.role = role else ns.char.set = role end
        fitting.Clear()
        ns.Redraw()
    end, function(role)
        if ns.Pve() then return { W.SPECS[role], W.SPEC_TIPS[role], long = true } end
        return { W.ROLE_TIP:format(W.SETS[role]) }
    end)
    doll = ns.GearSlots.Make(page.caption, Place, function(square)
        GearPage.Open(picked ~= square.slot and square.slot or nil)
    end)
    MakeFeet()
    MakeWorth()
    ns.SlotView.Make(page)
end

-- Over the list what it is, and where each is from; for a class with more than one role those, the one shown lit.
local function Heads(sets, set)
    local words, lit = {}, set and set.role
    if ns.Pve() then
        local list_ = ns.UpgradesPve.Roles(Character.Class())
        for i, role in ipairs(#list_ > 1 and list_ or ns.EMPTY) do words[i] = { role, W.SPECS[role] } end
        lit = ns.UpgradesPve.Role()
    else
        for _, its in ipairs(sets) do
            if its.role then words[#words + 1] = { its.role, W.SETS[its.role] } end
        end
    end
    roles.Put(words, lit, "LEFT", Look.LEFT, Look.FIRST)
    top = Look.TOP + (words[1] and 6 or -2)
    if words[1] then
        Look.Say(heads[1], W.NEXT_FROM, "RIGHT", Look.RIGHT - PAD, Look.FIRST - 1)
        heads[1]:Show()
        heads[2]:Hide()
    else
        Look.Say(heads[1], W.NEXT_STEP, "LEFT", Look.LEFT + ICON, Look.FIRST - 1)
        Look.Say(heads[2], W.FROM_HEAD, "RIGHT", Look.RIGHT - PAD, Look.FIRST - 1)
        heads[1]:Show()
        heads[2]:Show()
    end
end

function GearPage.Draw()
    local set, sets = HonorGear.Mine()
    local own, pve = picked ~= nil or source ~= nil, ns.Pve()
    list:SetShown(not own)
    ns.SlotView.Show(own)
    if own then
        if picked then ns.SlotView.Draw(picked) else ns.SlotView.From(source) end
    else
        Heads(sets, set)
        DrawRows()
    end
    doll.Put(Around)
    feet.pvp:SetShown(not pve)
    feet.pve:SetShown(pve)
    if pve then DrawWorth() else DrawFeet(set) end
    if fitting.Any() then off.Put(W.TAKE_OFF, "RIGHT", Look.END, HONOR) else off:Hide() end
    ns.GearGoal.Draw()
end

-- Here it is his gear that is looked at: he stands on his feet, whatever mount he is seen with elsewhere.
function GearPage.Stage()
    local wear, empty = fitting.Wear()
    return { x = X, y = Y, high = HIGH, mount = { 418, 410 }, wear = wear, empty = empty }
end

-- Once the page is left, or the window closed, he stands in his own again.
function GearPage.Show(shown)
    page.Turn(shown)
    if not shown then GearPage.Off() end
end
function GearPage.Off()
    fitting.Clear()
    picked, source = nil, nil
end

ns.Pages.Add(GearPage, { key = "gear", menu = 80 })

-- Its pieces, for the tests.
function GearPage.Parts()
    return { page = page, list = list, heads = heads, none = none, roles = roles, rows = rows, doll = doll, set = set_,
        honor = honor, marks = marks, off = off, On = fitting.On, worth = worth, bare = bare, resists = resists }
end
