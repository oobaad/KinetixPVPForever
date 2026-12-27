local _, ns = ...
if not ns.NAME then return end

-- The page Gear. At the left he stands in what he wears, the places for that at both sides of him (GearSlots.lua), one of
-- them picked, and a green arrow at those there is something better for. At the right is what is better for that one, each
-- piece with where it comes from or what it takes, and what it gives more and less than what he wears (Upgrades.lua): the
-- one he came for, his goal (GearGoal.lua) and what he has already, then the next step up, and after it what he can get
-- now, the best of that first, before what is far. The first three alone, until he asks for all. A click on one puts it on
-- him, another one takes it off, and while it is on him he can make it his goal. Under him are how good his gear is, how
-- much of a PVP set he has, what he still lacks for his goal, and the honor and the marks of honor he can spend; a click on
-- the honor lists all it buys. On the PVE tab the pieces are those from dungeons and raids, for what he plays
-- (UpgradesPve.lua).
-- here.slot: the place he picked, by the game's number for it; here.at: the one shown; here.id: a piece to show, on him;
-- here.all: every piece; here.honor: all that honor buys, in the place of those; here.fit: what is tried on (TryOn.lua).

local GearPage = {}
ns.GearPage = GearPage
local W, Game, Character, Look, Style, Art, Rows = ns.W, ns.Game, ns.Character, ns.Look, ns.Style, ns.Art, ns.Rows
local HonorGear, PvpGear, Upgrades, GearGoal, ItemValues = ns.HonorGear, ns.PvpGear, ns.Upgrades, ns.GearGoal, ns.ItemValues

-- At the left: where he stands, how bright what is behind him is, and where that begins to go dark; the middles of the lines
-- under him, on each tab, with his goal between them and without one; where the set's words end; the honor and the marks.
local HE, DIM, FALLS = { 255, 460, 343 }, { pvp = 0.55, pve = 0.43 }, 420
local LEVEL, WITH_GOAL = { pvp = 506, pve = 528 }, { pvp = { 499, 529 }, pve = { 512, 544 } }
local SET, LOWER = 474, 2.7                         -- (what is written smaller in that line stands so much lower)
local COINS, COIN, BEHIND, APART = 558, 26, 33, 28
-- A piece at the right: how high its row is, how far under the one before, its picture; where what is written begins, and
-- how wide it may be; the middles of its three lines; the button under them, and how much higher the row is with it.
local HIGH, GAP, FACE, FROM, WIDE = 104, 9, { 16, 22, 60 }, 94, 344
local ONE, TWO, THREE = 26.4, 52.7, 79.7
local BUTTON, MORE = { 96, 112, 28 }, 34
-- And in the list of all that honor buys.
local LOW, SMALL, NEAR, BUY = 52, { 9, 8, 36 }, 58, { 17, 36.5 }
local UNDER = 106                                   -- where the list begins, under what one of his class can play
local FEW = 3                                       -- so many pieces, or one more, stand there at first
local MAIN, LEFT = 16, 17                           -- the game's numbers for his hands

local steps = {}                                    -- [a place] = the next step up for it (Upgrades.List)

local function Tab() return ns.Pve() and "pve" or "pvp" end
local function Name(id, size, pen, wide)
    local name = Character.Short(id)
    -- Without the title that a rank's piece begins with, where that is too long.
    return pen and pen:Long(name, size) > wide and Character.Bare(id) or name
end

------------------------------------------------------------------ as he comes here

-- A piece that is of the set of another role than the one shown brings that one.
local function Bring(id)
    local function Has(set)
        for _, its in ipairs(set) do if its.blue == id or its.epic == id then return true end end
        return false
    end
    local shown, sets = HonorGear.Mine()
    if not shown or Has(shown) then return end
    for _, set in ipairs(sets) do if Has(set) then ns.char.set = set.role end end
end

local function Show(here, id)
    if not ns.Pve() then Bring(id) end
    here.slot, here.came, here.id, here.honor = ns.GearSlots.Where(id), id, nil, nil
    here.at = here.slot
    if here.slot then here.fit.Put(here.slot, id) end
end

-- The place he picked, or that of a piece he came for; else that of his goal, or the first one there is something for.
local function Come(here)
    here.fit = here.fit or ns.TryOn.New()
    if here.id then Show(here, here.id) end
    local list = Upgrades.List()
    steps = {}
    for _, its in ipairs(list or ns.EMPTY) do steps[its.slot] = its.its end
    here.at = here.slot or here.at
    if here.at then return end
    local goal = GearGoal.Piece()
    here.at = goal and ns.GearSlots.Where(goal.id) or list and (list[1] and list[1].slot or 1) or nil
end

------------------------------------------------------------------ the places around him

local function Its(here, slot)
    local tried, main = here.fit.On(slot), here.fit.On(MAIN)
    local both = main and Character.IsBoth(main) or not main and Character.BothHands()
    if slot == LEFT and both and not tried then return nil end
    -- What takes both hands is put away for a shield.
    local worn = not (slot == MAIN and both and here.fit.On(LEFT)) and Character.Worn(slot) or nil
    return { id = tried or worn, tried = tried, up = steps[slot] ~= nil, lit = slot == here.at and not here.honor }
end

local function Tell(its)
    local lines = { item = its.tried, worn = not its.tried and its.id and its.slot or nil }
    if not its.id then lines[1] = W.PLACES[its.place] end
    local step = steps[its.slot]
    if step then lines[#lines + 1] = { W.NEXT_STEP, Look.Signed(Name(step.id), Style.Item(step.id)) } end
    if not its.lit then lines[#lines + 1] = W.PLACE_TIP end
    return lines
end

------------------------------------------------------------------ under him

-- How much of the epic set of his class and role he has, or of the rare one as long as he has none of that.
local function Count(set)
    local many = { blue = 0, epic = 0 }
    for _, piece in ipairs(set) do
        for key in pairs(many) do many[key] = many[key] + (PvpGear.Piece(piece, key).mine and 1 or 0) end
    end
    local key = many.epic > 0 and "epic" or "blue"
    return key, many[key]
end

-- Whether all of a set is on him; and all of it on him, or off again.
local function Place(its) return ns.GearSlots.Slot(its.slot) end
local function IsOn(here, set, key)
    for _, its in ipairs(set) do if here.fit.On(Place(its)) ~= its[key] then return false end end
    return set[1] ~= nil
end
local function Wear(here, set, key)
    local whole = IsOn(here, set, key)
    for _, its in ipairs(set) do here.fit.Put(Place(its), not whole and its[key] or nil) end
    ns.Redraw()
end

-- What a set gives for so many pieces, green where he wears that many, as in the game's own tooltips; and what the rest of
-- it takes, and how much of that he has.
local GREEN, GRAY = { 0.1, 1, 0.1 }, { 0.5, 0.5, 0.5 }   -- the game's colors for that
local function TellSet(here, set, key, many)
    local worn = HonorGear.Worn(set, key)
    local lines = { { key == "epic" and W.EPIC_SET or W.RARE_SET, W.OF:format(many, #set) }, long = true }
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
    lines[#lines + 1] = IsOn(here, set, key) and W.OFF_TIP or W.TRY_TIP
    return lines
end

local function Set(pen, here, y)
    local set = HonorGear.Mine()
    if not set then return end
    local key, many = Count(set)
    local tone = key == "epic" and Style.EPIC or Style.RARE
    local words = many > 0 and W.OF:format(many, #set) .. " " .. Look.Signed(key == "epic" and W.EPIC_OF or W.RARE_OF, tone)
        or Look.Signed(W.RARE_SET, tone)
    local long = pen:Text(words, "RIGHT", SET, y + LOWER, Style.LINE)
    pen:Spot(SET - long - 6, y - 11, long + 12, 27, { Click = function() Wear(here, set, key) end,
        Tip = function() return TellSet(here, set, key, many) end })
end

-- What of his pieces an enchanter could better and has nothing yet, once he is as high as he gets.
local ENCHANTED, FULL = { 15, 5, 9, 10, 8, 16, 17 }, 60
local function Bare()
    local list = {}
    for _, slot in ipairs(Character.Level() >= FULL and ENCHANTED or ns.EMPTY) do
        local id = Character.Worn(slot)
        if id and Character.IsEnchanted(slot) == false and Character.Into(id) ~= "INVTYPE_HOLDABLE" then
            list[#list + 1] = Look.Signed(Name(id), Style.Item(id))
        end
    end
    return list
end
-- His gear's level; with the best in his bags; and on the PVE tab what is not enchanted, and how well he withstands the
-- schools of magic.
local function TellLevel(now, best)
    local lines = { W.ITEM_LEVEL_TIP[1], W.ITEM_LEVEL_TIP[2], long = true }
    if best > now then lines[3] = { W.WITH_BAGS, tostring(best) } end
    if not ns.Pve() then return lines end
    local bare, resists = Bare(), Character.Resists()
    if bare[1] or resists[1] then lines[#lines + 1] = " " end
    for i, name in ipairs(bare) do lines[#lines + 1] = { i == 1 and W.BARE or " ", name } end
    for _, its in ipairs(resists) do lines[#lines + 1] = { W.RESIST:format(W.SCHOOLS[its[1]]), tostring(its[2]) } end
    return lines
end

-- His goal, and what he still lacks for it, or where it is to be had. A click leads to it.
local function Goal(pen, here, its, y)
    local lacks, place = GearGoal.Lacks(its), its.from and Upgrades.Place(its)
    if not lacks[1] and not place then lacks = PvpGear.ALL end
    local word = pen:Text(W.GOAL, "LEFT", Style.LEFT, y + 0.7, Style.SMALL, Style.DIM) + 8
    local rest = place and pen:Long(place, Style.LINE) or ItemValues.Price(pen, lacks, nil, nil, Style.LINE)
    local room = Style.LAST - Style.LEFT - word - rest - APART / 2
    local long = pen:Text(Name(its.id, Style.LINE, pen, room), "LEFT", Style.LEFT + word, y, Style.LINE, Style.Item(its.id),
        { wide = room }) + APART / 2
    local x = Style.LEFT + word + long
    if place then pen:Text(place, "LEFT", x, y, Style.LINE) else ItemValues.Price(pen, lacks, x, y, Style.LINE) end
    pen:Spot(Style.LEFT - 6, y - 14, word + long + rest + 12, 28, { Click = function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        here.offset = 0
        Show(here, its.id)
        ns.Redraw()
    end, Tip = function() return PvpGear.Tell(its, nil, nil, true) end })
end

-- The honor and the marks he can spend.
local function Coins(pen, here)
    local list, room = {}, Style.LAST - Style.LEFT
    local function Add(its)
        its.long = (its.many and pen:Long(its.many, Style.NAME) or COIN - BEHIND)
        list[#list + 1], room = its, room - BEHIND - its.long
    end
    local now, most = Game.Honor()
    if now then
        local has = (most or 0) > 0
        local full = has and now >= most
        Add({ crest = Art.Side().crest, many = ns.Thousands(now), lit = here.honor,
            tone = full and Style.LOSS, Click = function()
            Look.Sound("IG_CHARACTER_INFO_TAB")
            here.honor, here.offset = true, 0
            ns.Redraw()
        end, Tip = function()
            return { { W.HONOR, has and W.OF:format(ns.Thousands(now), ns.Thousands(most)) or ns.Thousands(now) },
                full and W.AT_CAP_TIP or W.BUYS_TIP, full and W.BUYS_TIP or nil }
        end })
    end
    for _, key in ipairs(Game.FIELDS) do
        local many = Game.Marks(Game.MARKS[key]) or 0
        Add({ icon = Art.Face(key).marks, gray = many == 0, many = many > 0 and ns.Thousands(many) or nil,
            Click = function() ns.Go("field", { place = key }) end, Tip = function()
                return { { W.MARKS_OF:format(Game.FieldName(key) or ""), ns.Thousands(many) }, W.TO_FIELD }
            end })
    end
    local x, apart = Style.LEFT, math.min(APART, math.floor(room / math.max(1, #list - 1)))
    for _, its in ipairs(list) do
        local long = BEHIND + its.long
        if its.crest then pen:Piece(its.crest, x, COINS - COIN / 2, COIN, COIN) end
        if its.icon then pen:Icon(its.icon, x, COINS - COIN / 2, COIN, { gray = its.gray }) end
        if its.many then
            pen:Text(its.many, "LEFT", x + BEHIND, COINS, Style.NAME, its.lit and Style.GOLD or its.tone or nil)
        end
        pen:Spot(x - 5, COINS - 18, long + 10, 36, its)
        x = x + long + apart
    end
end

function GearPage.Left(here)
    Come(here)
    local wear, empty = here.fit.Wear()
    return { x = HE[1], y = HE[2], high = HE[3], dim = DIM[Tab()], falls = FALLS, wear = wear, empty = empty,
        Draw = function(pen)
            ns.GearSlots.Draw(pen, function(slot) return Its(here, slot) end, Tell, function(its)
                Look.Sound("IG_CHARACTER_INFO_TAB")
                if its.slot ~= here.at or here.honor then here.honor, here.came, here.all, here.offset = nil, nil, nil, 0 end
                here.slot = its.slot
                ns.Redraw()
            end)
            local goal, now, best = GearGoal.Piece(), Game.GearLevel()
            local y = goal and WITH_GOAL[Tab()][1] or LEVEL[Tab()]
            if here.fit.Any() then
                pen:Word(W.TAKE_OFF, "CENTER", HE[1], y + LOWER, Style.LINE, { Click = function()
                    here.fit.Clear()
                    ns.Redraw()
                end, Tip = function() return { W.TAKE_OFF, W.TAKE_OFF_TIP } end })
            end
            if now then
                local long = pen:Text(W.ITEM_LEVEL:format(now), "LEFT", Style.LEFT, y, Style.TITLE, Style.GOLD)
                pen:Spot(Style.LEFT - 6, y - 16, long + 12, 32, { Tip = function() return TellLevel(now, best or 0) end })
            end
            if goal then Goal(pen, here, goal, WITH_GOAL[Tab()][2]) end
            if not ns.Pve() then
                Set(pen, here, y)
                Coins(pen, here)
            end
        end }
end

------------------------------------------------------------------ a piece

-- What he wears that a piece would take the place of, in the place given: one that takes both hands, that of both; one for
-- the left hand, what is there, or the one that takes both.
local function Against(id, at)
    local list = {}
    local function Add(place)
        local worn = Character.Worn(place)
        if worn then list[#list + 1] = { id = worn, slot = place } end
    end
    if at == LEFT and Character.BothHands() then Add(MAIN) else Add(at) end
    if at == MAIN and Character.IsBoth(id) then Add(LEFT) end
    return list
end
-- What it gives more and less than that, of what counts for his class; nil for what he wears, and where the game has yet to
-- tell of one of them.
local function Gives(id, at)
    if not at or Character.Wears(id) then return nil end
    local found = ItemValues.Compare({ { id = id } }, Against(id, at))
    for n = #(found or ns.EMPTY), 1, -1 do
        if not Upgrades.Counts(found[n].key) then table.remove(found, n) end
    end
    local does = Upgrades.Does(id)
    if found and does then table.insert(found, 1, { text = does, more = 1 }) end
    return found and found[1] and found or nil
end

local function TellPiece(here, its, at)
    local on = here.fit.On(at) == its.id
    local lines, found = PvpGear.Tell(its, nil, nil, GearGoal.Is(its.id)), Gives(its.id, at)
    if found then
        lines[#lines + 1] = " "
        lines[#lines + 1] = W.COMPARED
        lines[#lines + 1] = { ItemValues.Words(found), long = true }
    end
    lines[#lines + 1] = at and (on and W.OFF_TIP or W.TRY_TIP) or nil
    return lines
end

-- Where a piece is from, or what it takes: at a place in its row.
local function From(pen, its, x, y, size)
    local own = Character.Wears(its.id) and W.WORN or its.mine and W.HIS
    if own then return pen:Text(own, "LEFT", x, y, size, Style.GREEN) end
    local place, who = Upgrades.Place(its)
    if its.from and its.from[1] == "made" then who = nil end
    if place then
        pen:Text(who and place .. ", {" .. who .. "}" or place, "LEFT", x, y, size, nil,
            { wide = WIDE, small = size, least = 12 })
    else
        ItemValues.Price(pen, ItemValues.Takes(its), x, y, size)
    end
end

-- As a row of the list: slot, the place it goes in; low: one of many, with its name and its price alone.
local function Piece(here, its, slot, low)
    local id, high = its.id, low and LOW or HIGH
    local on = slot ~= nil and here.fit.On(slot) == id
    local goal, aim = GearGoal.Is(id), on and not its.mine
    return { high = high + (aim and MORE or 0), gap = low and 5 or GAP, lit = on, Draw = function(pen)
        local face, from, size = low and SMALL or FACE, low and NEAR or FROM, low and Style.LINE or Style.NAME
        local gives = not low and Gives(id, slot)
        local shift = not low and not gives and (THREE - TWO) / 2 or 0
        local one, two = low and BUY[1] or ONE + shift, low and BUY[2] or TWO + shift
        pen:Item(id, face[1], face[2], face[3])
        local room = Style.WIDE - Style.INSET - from
        if goal then room = room - pen:Text(W.GOAL, "RIGHT", Style.WIDE - Style.INSET, one, Style.SMALL, Style.GOLD) - 10 end
        pen:Text(Name(id, size, pen, room), "LEFT", from, one, size, Style.Item(id), { wide = room })
        From(pen, its, from, two, low and Style.SMALL or Style.LINE)
        if gives then pen:Text(ItemValues.Words(gives, 3, 1), "LEFT", FROM, THREE, Style.LINE, nil, { wide = WIDE }) end
        if aim then
            pen:Button(goal and W.NO_GOAL or W.SET_GOAL, from, high + MORE - BUTTON[3] - 9, BUTTON[2], BUTTON[3],
                { Click = function()
                    Look.Sound(goal and "IG_MAINMENU_OPTION_CHECKBOX_OFF" or "IG_MAINMENU_OPTION_CHECKBOX_ON")
                    GearGoal.Set(not goal and id or nil)
                    ns.Redraw()
                end, Tip = function()
                    return { goal and W.NO_GOAL or W.SET_GOAL, not goal and W.SET_GOAL_TIP or nil, long = true }
                end })
        end
    end, Click = slot and function()
        here.fit.Try(slot, id)
        ns.Redraw()
    end or nil, Tip = function() return TellPiece(here, its, slot) end }
end

------------------------------------------------------------------ the lists

-- The pieces for the place picked in their order, told at the top.
local function Sorted(here)
    local list, kind = Upgrades.Way(here.at)
    local best, there = 0, false
    for _, its in ipairs(list) do
        if its.mine then best = math.max(best, its.worth) end
        there = there or its.id == here.came
    end
    if here.came and not there then
        local its = Upgrades.Find(here.came) or { id = here.came }
        its.mine = Character.Has(its.id)
        list[#list + 1] = its
    end
    local step, at = steps[here.at], {}
    for _, its in ipairs(list) do
        local first = its.id == here.came and 1 or GearGoal.Is(its.id) and 2 or its.mine and 3
            or step and its.id == step.id and 4 or its.worth > best and 5 or 6
        local near = first > 4 and Upgrades.Near(its) or 0
        at[its] = { first, near, (near == 3 and 1 or -1) * (its.worth or 0), its.id }
    end
    table.sort(list, function(a, b)
        for i, one in ipairs(at[a]) do if one ~= at[b][i] then return one < at[b][i] end end
        return false
    end)
    return list, kind
end

local function Better(rows, here)
    if not here.at then return end
    local list, kind = Sorted(here)
    rows[1] = Rows.Heading({ words = W.PLACE[kind or ""] or W.PLACES[ns.GearSlots.Kind(here.at)] })
    if not list[1] then
        rows[2] = Rows.Plain({ words = W.SMALL:format(ns.Pve() and W.NO_SPOIL or W.NO_STEP), inset = 0, bare = true })
        return
    end
    local many = (here.all or #list <= FEW + 1) and #list or FEW
    for i = 1, many do rows[#rows + 1] = Piece(here, list[i], here.at) end
    if #list > many then
        rows[#rows + 1] = Rows.Links({ gap = 8, { W.MORE_OF:format(#list - many), function()
            Look.Sound("IG_CHARACTER_INFO_TAB")
            here.all = true
            ns.Redraw()
        end } })
    end
end

-- All that honor buys for his class: its sets before the rest.
local GROUPS = { blue = W.RARE_SET, epic = W.EPIC_SET, rest = W.ACCESSORIES, rank = W.LAST_ARMS:format(Game.LAST) }
local function Bought(rows, here)
    local set, _, class = HonorGear.Mine()
    local last, head, many, all
    for _, its in ipairs(PvpGear.All(class, set)) do
        local word = GROUPS[its.key]
        if word then
            if word ~= last then
                head, last, many, all = Rows.Heading({ words = word, gap = 16 }), word, 0, 0
                rows[#rows + 1] = head
            end
            many, all = many + (its.mine and 1 or 0), all + 1
            head.right = many > 0 and W.SMALL:format(W.OF:format(many, all)) or nil
            rows[#rows + 1] = Piece(here, its, ns.GearSlots.Where(its.id), true)
        end
    end
end

-- What one of his class can play, where that is more than one thing.
local function Choices(rows, here)
    local words, lit = {}
    if ns.Pve() then
        local list = ns.UpgradesPve.Roles(Character.Class())
        for i, role in ipairs(#list > 1 and list or ns.EMPTY) do words[i] = { role, W.SPECS[role] } end
        lit = ns.UpgradesPve.Role()
    else
        local set, sets = HonorGear.Mine()
        for _, its in ipairs(sets) do if its.role then words[#words + 1] = { its.role, W.SETS[its.role] } end end
        lit = set and set.role
    end
    if not words[1] then return end
    rows.choices, rows.picked, rows.top = words, lit, UNDER
    function rows.Pick(role)
        if ns.Pve() then ns.char.role = role else ns.char.set = role end
        here.came, here.all = nil, nil
        here.fit.Clear()
    end
    function rows.Tip(role)
        if ns.Pve() then return { W.SPECS[role], W.SPEC_TIPS[role], long = true } end
        return { W.ROLE_TIP:format(W.SETS[role]) }
    end
end

function GearPage.Right(here)
    local rows = {}
    Choices(rows, here)
    if here.honor then Bought(rows, here) else Better(rows, here) end
    return rows
end

ns.Pages.Add(GearPage, { key = "gear", menu = 80, keeps = { "slot" } })
