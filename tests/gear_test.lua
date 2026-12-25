-- KinetixPVPForever's page Gear: the next step up for each of his places and where it is from, for every class and role; a
-- place's own view with all that is better there and what each piece gives more or less; what there is from each vendor, his
-- set and what the rest of it takes, what is tried on him, his goal, the vendors' prices.
-- usage (from the project's folder): lua tests/gear_test.lua KinetixPVPForever [stop | write]
local addonDir = arg[1] or "KinetixPVPForever"
local Scenes = dofile("tests/scenes.lua")
local Places = dofile("tests/places.lua")
local Read = dofile("tests/read_window.lua")
local THINGS = dofile("tests/things.lua")
for id, its in pairs(dofile("tests/path_things.lua")) do THINGS.items[id] = THINGS.items[id] or its end

local count, failed = 0, 0
local function check(ok, what)
    count = count + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. what)
        if arg[2] == "stop" then os.exit(1) end
    end
end
local function same(got, want, what)
    check(got == want, ("%s: got [%s], wanted [%s]"):format(what, tostring(got), tostring(want)))
end

local CLASSES = { "WARRIOR", "ROGUE", "MAGE", "WARLOCK", "HUNTER", "PRIEST", "DRUID", "PALADIN", "SHAMAN" }
-- The places around him, by the game's numbers for them.
local SLOTS = { 1, 2, 3, 15, 5, 9, 16, 17, 18, 10, 6, 7, 8, 11, 12, 13, 14 }
-- The vendors there are at his feet, in their order: what honor buys, then a battleground's quartermaster each.
local FIELDS = { "bg:489", "bg:529", "bg:30", "bg:2997" }
local VENDORS = { "honor", table.unpack(FIELDS) }
local function Char(w) return w.env.KinetixPVPForeverChar end
local function Parts(w) return w.ns.GearPage.Parts() end
local function Lines(...) return table.concat({ ... }, "\n") end
local function Name(id) return THINGS.items[id][1] end
-- As the page writes it: without the word nearly all that honor buys has before its name.
local function Short(id) return (Name(id):gsub("^Premier ", "")) end
-- One of the logs of scenes.lua, its window open on the page; game: the made-up game's figures; char: what is kept of him.
local function Open(game, char, opt)
    opt = opt or {}
    opt.game = game
    local w = Scenes.week(addonDir, opt)
    for key, value in pairs(char or {}) do Char(w)[key] = value end
    Char(w).tab = "gear"
    w.ns.Toggle()
    return w
end
local function Click(w, piece, what) check(piece and w.click(piece), "a click on " .. what) end
local function TabOf(w, key)
    for _, word in ipairs(w.ns.Tabs.Parts().words) do if word.key == key then return word end end
end
-- The tooltip's lines, a word and its figure with a colon between.
local function Tip(w, piece)
    w.enterFrame(piece)
    local words = {}
    for i, line in ipairs(w.tooltip.shown and w.tooltip.lines or {}) do
        words[i] = line.right and line.text .. ": " .. line.right or line.text
    end
    w.leaveFrame(piece)
    check(not w.tooltip.shown, "the tooltip goes with the pointer")
    return table.concat(words, " | ")
end
-- Nothing wrong in how what is in view stands; what was cut short, if anything, in a line.
local function Stands(w, what)
    local at = Places(w)
    for _, wrong in ipairs(at.wrong) do check(false, what .. ": " .. wrong) end
    count = count + 1
    return table.concat(at.cut, ", ")
end
-- What the figure was given to wear over his own.
local function Wears(w)
    local scene = w.ns.Figure.Scene()
    return scene and table.concat(scene.actor.wears or {}, ", ") or "no figure"
end
local function Square(w, slot) return Parts(w).doll.squares[slot] end
-- The step up for a place, by its number; a piece's row in the view that is open, not the one of what he wears there.
local function Step(w, slot)
    for _, row in ipairs(Parts(w).rows) do if row:IsVisible() and row.its.slot == slot then return row end end
end
local function Block(w, id)
    for _, row in ipairs(w.ns.SlotView.Parts().rows) do if row:IsVisible() and row.its.id == id and not row.worn then return row end end
end
local GREEN, RED = " in 73e073", " in ff6b5a"
-- The view that is open, in words. What a piece in his bags gives is held against what he wears, in green and red as of any
-- other: Read has all that is his in one color.
local function View(w)
    local lines = {}
    for line in Read.Slot(w):gmatch("[^\n]+") do
        local id = tonumber(line:match("^  (%d+)%+"))
        if id and w.ns.Character.Has(id) and not w.ns.Character.Wears(id) then
            line = line:gsub("(%+[%d.,]+ [%a ]-)" .. GREEN, "%1"):gsub("(%-[%d.,]+ [%a ]-)" .. RED, "%1")
                :gsub("([|,] %a[%a ]-)" .. GREEN, "%1")
        end
        lines[#lines + 1] = line
    end
    return table.concat(lines, "\n")
end
-- The line of the view that tells of a piece.
local function Line(w, id)
    for line in View(w):gmatch("[^\n]+") do
        if line:find("^  " .. id .. "[+*!]* ") then return (line:gsub("^  ", "")) end
    end
    return nil
end
local function Back(w) Click(w, w.ns.SlotView.Parts().plate, "Back") end
-- All there is from a vendor: a click on the honor, or on the marks of a battleground, at his feet.
local function From(w, key)
    for i, its in ipairs(VENDORS) do
        if its == key then Click(w, i == 1 and Parts(w).honor or Parts(w).marks[i - 1], "the vendor " .. key) end
    end
end
-- The same by the numbers alone, "+" behind what is his and "!" behind what he has all for; then back, unless stay.
local function Items(w, key, stay)
    From(w, key)
    local ids = {}
    for id in Read.Slot(w):gmatch("\n  (%d+[+!*]*)") do ids[#ids + 1] = id end
    if not stay then Back(w) end
    return table.concat(ids, " ")
end
local function Told(w) w.fire("BAG_UPDATE_DELAYED") w.pass(0.1) end
-- What so many pieces of his set give, in its tooltip: "(2) +40 Attack Power*; ...", "*" behind what he has of that, which is
-- in the game's green; the rest in its gray.
local function Bonus(w)
    local name = Parts(w).set
    w.enterFrame(name)
    local lines = {}
    for _, line in ipairs(w.tooltip.shown and w.tooltip.lines or {}) do
        local tone = table.concat(line.color or {}, " ")
        if tone == "0.1 1 0.1" then lines[#lines + 1] = line.text .. "*" elseif tone == "0.5 0.5 0.5" then lines[#lines + 1] = line.text end
    end
    w.leaveFrame(name)
    return table.concat(lines, "; ")
end
-- What the rest of it takes, there.
local function Rest(w) return Tip(w, Parts(w).set):match(" |   | (.+) | Click: [^|]+$") end

------------------------------------------------------------------ the page as it opens

-- A warrior who has some of it: what he wears, what is in his bags or in the bank, an epic one whose blue one is gone, and a
-- seal bought for another.
local SOME = { worn = { [3] = 272637, [5] = 272479, [6] = 272512 }, bags = { 272478, 275242 }, bank = { [272481] = 1 },
    items = { [20558] = 9, [20559] = 15 } }
local GAVE = "(2) +40 Attack Power%s; (4) Intercept cooldown -5 sec%s; (6) +20 Stamina%s"
local MORE = "(2) +20 Stamina%s; (3) Intercept cooldown -5 sec%s; (6) +40 Attack Power%s"
do
    local w = Open(SOME)
    -- The cloak and the trinket he can buy now, the epic legs are made of what he has; for all else he can set out, but for
    -- the shoulders and the waist, where there is nothing better near.
    local function Has(part, what)
        check((Read.Gear(w) .. "\n"):find(part .. "\n", 1, true) ~= nil, what .. ": " .. part .. " in " .. Read.Gear(w))
    end
    local legs = Step(w, 7)
    check(legs.from.shown or Read.Price(w, legs.price) ~= "", "the legs, whose rare one and seal he has: what it takes, or where it is from")
    same(Read.Gear(w), Lines("Next upgrade, From", "Head: 279253 | Leatherworking",
        "Neck: 17044 | Stratholme",
        "Shoulders: 272108 | Darkspear, Exalted", "Cloak: 272589 | marks of Arathi 10, honor 4,500", "Chest: 11726 | Blackrock Depths",
        "Wrist: 13400 | Stratholme", "Hands: 13162 | Lower Blackrock Spire", "Waist: 278303 | Hyjal Summit",
        "Legs: 272508 | You can buy it now",
        "Feet: 273947 | Blacksmithing", "Ring: 275972 | The Watchers, Honored", "Trinket: 274444 | honor 5,250",
        "Two-hand: 279260 | Blacksmithing", "Ranged: 280020 | Shaper's Terrace"), "the next step for each place")
    same(Stands(w, "the Gear"), "", "nothing cut")
    same(Read.Feet(w), "1 of 8 epic set | 8,177 honor | 9 15 - -", "what he has of it, and to spend")
    same(Tip(w, Step(w, 1)), Name(279253) .. " |   | Leatherworking: Crafted | Click: see it on you, and every upgrade for this slot",
        "a step's tooltip")
    same(Tip(w, Step(w, 15)), Name(272589) .. " |   | Honor: 8,177 of 4,500 | Arathi Basin marks: 15 of 10 | Rank: 6 of 3 | Brave Stonehide: "
        .. "Hall of Legends | Click: see it on you, and every upgrade for this slot", "one that honor buys")
    same(Bonus(w), MORE:format("", "", ""), "what so many pieces give")
    same(Rest(w), "For the missing pieces, the rare ones with them | Honor: 8,177 of 33,500 | Alterac Valley marks: 0 of 15 | Rank: 6 of 13 | "
        .. "Warsong Gulch marks: 9 of 10 | Darkspear Islands marks: 0 of 10", "what the rest of it takes, the rare ones with it")
    same(Tip(w, Parts(w).honor) .. " / " .. Tip(w, Parts(w).marks[1]) .. " / " .. Tip(w, Parts(w).marks[4]), "Honor: 8,177 of 25,000 | "
        .. "Click: all gear honor buys / Warsong Gulch marks: 9 | Click: the quartermaster's gear / Darkspear Islands marks: 0 | Click: the "
        .. "quartermaster's gear", "what he has to spend, and what a click there shows")
    -- All there is from each vendor, a click away.
    for key, ids in pairs({ honor = "272480 272637+ 272479+ 272579 272478+ 273324+ 272481+ 272477 "
            .. "272507 272509 272506 272511 272513 272512+ 272508! 272510 272578! 272589! 274444! "
            .. "272592 272452 272684 272600 272596 272597 272598 272593 272601 272604 272602 272594 272595 272599 272591",
        ["bg:489"] = "19510 19534 19550 19542 19558 19578 22651", ["bg:529"] = "20072 20204 20208 20212 20068",
        ["bg:30"] = "19087 19083 19095 19103 19099 19325 19323 19321 19324 17909 19106 20648 19107",
        ["bg:2997"] = "272064 272079 272091 272095 272108" }) do same(Items(w, key), ids, "all there is from " .. key) end
    -- In groups, with what each takes.
    From(w, "honor")
    local heads = {}
    for head in View(w):gmatch("== ([^\n]+)") do heads[#heads + 1] = head end
    same(View(w):match("^[^\n]+") .. ": " .. table.concat(heads, ", "), "Honor: Rare set, Epic set, Accessories, Rank 14 weapons", "what honor buys")
    same(Line(w, 272480), "272480 | marks of Alterac 15?, honor 9,000? | +509 Armor", "what the helmet takes")
    same(Line(w, 272478), "272478+ | Owned | +392 Armor", "the one in his bags against nothing worn")
    Back(w)

    -- What he can spend shows at once: a light around what he has all it takes for.
    local function Honors(id, want, what)
        From(w, "honor")
        local line = Line(w, id)
        same(line and line:match("^(.-) |") .. " | " .. line:match("| ([^|]*[^| ])"), want, what)
        Back(w)
    end
    w.honor(1500)
    w.game.items[20558], w.game.items[20560] = 10, 15
    Told(w)
    w.pass(1)
    Honors(272480, "272480! | marks of Alterac 15, honor 9,000", "enough for the helmet, with a light around it")
    Honors(272579, "272579! | marks of Warsong 10, honor 4,500", "and for the bracers")
    Honors(272507, "272507 | rank 13, marks of Alterac 15, honor 11,650?", "not the rank for the epic one")
    Has("Head: 272480 | marks of Alterac 15, honor 9,000", "what he can buy now is the step")
    Has("Wrist: 272579 | marks of Warsong 10, honor 4,500", "there too")
    w.points(6400)
    w.pass(5)
    same(w.ns.Game.Rank().rank, 10, "a higher rank")
    Honors(272513, "272513! | honor 2,250", "as high as one takes, and its blue one is there")
    Honors(272511, "272511 | marks of Warsong 10, honor 5,700", "higher than one takes, but without its blue one")
    Honors(272509, "272509 | rank 12, honor 2,250", "not high enough")
    Has("Hands: 272513 | honor 2,250", "the epic hands are the step now")
    -- One bought: his, and less to get.
    w.game.bags[3] = 272480
    Told(w)
    Honors(272480, "272480+ | Owned", "bought")
    same(Rest(w):match("Alterac[^|]+"), nil, "none of its marks any more")
    check(not Read.Gear(w):find("Head: 272480", 1, true), "no step any more")
    w.game.worn[15], w.game.bags[4] = 272589, 274444
    w.fire("PLAYER_EQUIPMENT_CHANGED", 15)
    w.pass(0.1)
    same(Items(w, "honor"):match("272578.-274444%+?"), "272578! 272589+ 274444+", "one cloak of two, and the trinket")
    check(not Step(w, 13) and not Step(w, 14), "none for a trinket: the one that frees him is his")
    -- The seal used: the epic one there, the seal gone; and back, should he get the piece again.
    for _, its in ipairs({ { 272508, "272508+" }, { 275242, "272508!" }, { 14530, "272508 " } }) do
        w.game.bags[2] = its[1]
        Told(w)
        local ids = Items(w, "honor") .. " "
        check(ids:find(its[2], 1, true) ~= nil, "with " .. Name(its[1]) .. ": " .. ids)
        check(ids:find(" 273324+ 272481+ ", 1, true) ~= nil, "its blue one is done in any case")
    end
    -- Exactly as much honor as a piece takes is enough, one less is not.
    w.pass(5)
    w.ns.NewRankPage.Close()
    w.honor(9000 - w.ns.Game.Honor())
    w.pass(1)
    w.game.bags[3] = 14530
    w.honor(-1)
    w.pass(1)
    Honors(272480, "272480 | marks of Alterac 15, honor 9,000?", "one too few")
    w.honor(1)
    w.pass(1)
    Honors(272480, "272480! | marks of Alterac 15, honor 9,000", "just enough")

    -- What he wears is his, whether or not the game counts it; what is no place of his clothes is not looked at.
    w = Open({ worn = { [1] = 272480, [19] = 272637, [20] = 272479, [0] = 272579 } })
    for told = 0, 1 do
        w.env.C_Item.GetItemCount = function() if told == 1 then return 0 end end
        w.ns.Redraw()
        same(Read.Feet(w):match("^[^|]+"), "2 of 8 rare set ", "two of the four")
    end
    same(Read.Feet(Open({})), "Rare set | 8,177 honor | - - - -", "none of it: its name alone")
    same(Read.Feet(Open({ honor = 25000 })), "Rare set | 25,000 honor at cap | - - - -", "no more honor to be had")
    -- All of it his: nothing to get.
    local bags = {}
    for _, its in ipairs(w.ns.HonorGear.Sets("WARRIOR")[1]) do bags[#bags + 1] = its.epic end
    w = Open({ bags = bags })
    same(Read.Feet(w) .. " / " .. Tip(w, Parts(w).set), "8 of 8 epic set | 8,177 honor | - - - - / Epic set: 8 of 8 | (2) +20 Stamina | "
        .. "(3) Intercept cooldown -5 sec | (6) +40 Attack Power | Click: try it on", "all of it, and nothing it takes")
    same(Items(w, "honor"):match("^(.-) 272578"), "272480+ 272637+ 272479+ 272579+ 272478+ 273324+ 272481+ 272477+ "
        .. "272507+ 272509+ 272506+ 272511+ 272513+ 272512+ 272508+ 272510+", "each rare one is done with its epic one")
    -- One piece short, with the honor and the rank for it: the marks of its rare one.
    table.remove(bags, 1)
    w = Open({ bags = bags, honor = 12000, total = 24750 })
    local function Short_(many)
        same(Rest(w), "For the missing pieces, the rare ones with them | Honor: 12,000 of 11,650 | Alterac Valley marks: " .. many .. " of 15"
            .. " | Rank: 14 of 13",
            many .. " marks of it")
        same(Stands(w, "with one missing"), "", "nothing cut")
    end
    Short_(0)
    w.game.items[20560] = 14
    Told(w)
    Short_(14)
    w.game.items[20560] = 15
    Told(w)
    Short_(15)
    same(Items(w, "honor"):match("^272480! .- 272507 ") ~= nil, true, "the rare one can be bought, the epic one after it")
    Has("Head: 272480 | marks of Alterac 15, honor 9,000", "that is the step")
end

-- What so many pieces of a set give: of those he wears, not of those in his bags; six of the eight count, the bracers and the
-- belt do not, nor do the two sets together.
do
    local BLUE, EPIC = { [1] = 272480, [3] = 272637, [5] = 272479, [9] = 272579, [10] = 272478, [6] = 273324, [7] = 272481, [8] = 272477 },
        { [1] = 272507, [3] = 272509, [5] = 272506, [9] = 272511, [10] = 272513, [6] = 272512, [7] = 272508, [8] = 272510 }
    -- What he wears of either set, how many of that count of the rare one and of the epic one, and how much of what they give is
    -- his. The one at his feet is the epic one as soon as he has some of it.
    for _, its in ipairs({ { "1", 1, 0, 0, 0 }, { "1 3", 2, 0, 1, 0 }, { "9 6 1", 1, 0, 0, 0 }, { "1 3 5", 3, 0, 1, 0 }, { "1 3 5 10", 4, 0, 2, 0 },
        { "3 5 7 8 9", 4, 0, 2, 0 }, { "1 3 5 7 8", 5, 0, 2, 0 }, { "1 3 5 10 7 8", 6, 0, 3, 0 }, { "1 3 | 5 10 8", 2, 3, 1, 2 },
        { "| 1 3", 0, 2, 0, 1 }, { "| 1 3 5 10 7", 0, 5, 0, 2 }, { "| 1 3 5 10 7 8", 0, 6, 0, 3 }, { "1 | 3 6 9", 1, 1, 0, 0 } }) do
        local worn, of, epic = {}, BLUE, its[1]:find("|", 1, true) ~= nil
        for word in its[1]:gmatch("%S+") do
            if word == "|" then of = EPIC else worn[tonumber(word)] = of[tonumber(word)] end
        end
        local w = Open({ worn = worn, bags = epic and { 272480, 272637, 272479, 272507, 272509 } or { 272480, 272637, 272479 } })
        local set = w.ns.HonorGear.Mine()
        same(w.ns.HonorGear.Worn(set, "blue") .. " " .. w.ns.HonorGear.Worn(set, "epic"), its[2] .. " " .. its[3], "that count: " .. its[1])
        local function Bright(many) return many > 0 and "*" or "", many > 1 and "*" or "", many > 2 and "*" or "" end
        same(Bonus(w), (epic and MORE or GAVE):format(Bright(its[epic and 5 or 4])), "what he wears gives him: " .. its[1])
    end
    -- In the game's own words where it has them, else in short; and what a click does.
    local w = Open({ says = { [14049] = "Increases attack power by 40.", [22738] = "Reduces the cooldown of your Intercept ability by 5 sec." } })
    local set = Parts(w).set
    same(Tip(w, set):match("^(.-) |   |") .. " / " .. Tip(w, set):match("[^|]+$"), "Rare set: 0 of 8 | (2) Increases attack power by 40. | "
        .. "(4) Reduces the cooldown of your Intercept ability by 5 sec. | (6) +20 Stamina /  Click: try it on", "in the game's words")
end

-- Of a class that does not learn it by itself, one the game says can hold a weapon in either hand has those for the left one
-- too: the claw for that hand alone, and there an axe.
for _, both in ipairs({ false, true }) do
    local w = Open({ class = "SHAMAN", both = both })
    local claw, axe = false, false
    for _, its in ipairs(w.ns.HonorGear.Arms("SHAMAN")) do
        for _, id in ipairs(its.ids) do claw = claw or id == 272598 end
    end
    w.game.worn = { [16] = 272592, [17] = 272845 }
    for _, its in ipairs((w.ns.Upgrades.Way(17))) do axe = axe or w.ns.Character.Into(its.id) == "INVTYPE_WEAPON" end
    w.game.worn = {}
    for _, its in ipairs((w.ns.Upgrades.Way(17))) do axe = axe or w.ns.Character.Into(its.id) == "INVTYPE_WEAPON" end
    same(tostring(claw) .. " " .. tostring(axe), tostring(both) .. " " .. tostring(both), "a shaman with a weapon in either hand: " .. tostring(both))
    same(tostring(w.ns.Character.HasBoth("WARRIOR")) .. " " .. tostring(w.ns.Character.HasBoth("DRUID")), "true false",
        "another class: as it learns it")
end

-- What each class can wear by the game's own rules: the heaviest cloth, leather, mail and plate, and before level 40; which
-- weapons, by the game's numbers for their kinds; and whether a shield. A libram, an idol and a totem are for one class each.
local ARMOR = { WARRIOR = { 4, 3 }, PALADIN = { 4, 3 }, HUNTER = { 3, 2 }, SHAMAN = { 3, 2 }, ROGUE = { 2, 2 }, DRUID = { 2, 2 }, MAGE = { 1, 1 },
    WARLOCK = { 1, 1 }, PRIEST = { 1, 1 } }
local WEAPONS = { WARRIOR = "0 1 2 3 4 5 6 7 8 10 13 15 16 18", ROGUE = "2 3 4 7 13 15 16 18", HUNTER = "0 1 2 3 6 7 8 10 13 15 16 18",
    MAGE = "7 10 15 19", WARLOCK = "7 10 15 19", PRIEST = "4 10 15 19", DRUID = "4 5 10 13 15", PALADIN = "0 1 4 5 6 7 8",
    SHAMAN = "0 1 4 5 10 13 15" }
local SHIELDS, RELIC = { WARRIOR = true, PALADIN = true, SHAMAN = true }, { [7] = "PALADIN", [8] = "DRUID", [9] = "SHAMAN" }
local function CanUse(class, level, id)
    local its = THINGS.items[id]
    local place, kind, sort = its[3], its[4], its[5]
    if (its[6] or 0) > level then return false end
    if kind == 2 then return (" " .. WEAPONS[class] .. " "):find(" " .. sort .. " ", 1, true) ~= nil end
    if place == "INVTYPE_SHIELD" then return SHIELDS[class] == true end
    if RELIC[sort] then return RELIC[sort] == class end
    return place == "INVTYPE_CLOAK" or sort <= ARMOR[class][level < 40 and 2 or 1]
end
-- The word in the list for a place, and by the game's own word for where a piece is worn the places it can go in.
local GOES = { INVTYPE_HEAD = "1", INVTYPE_NECK = "2", INVTYPE_SHOULDER = "3", INVTYPE_CLOAK = "15", INVTYPE_CHEST = "5", INVTYPE_ROBE = "5",
    INVTYPE_WRIST = "9", INVTYPE_HAND = "10", INVTYPE_WAIST = "6", INVTYPE_LEGS = "7", INVTYPE_FEET = "8", INVTYPE_FINGER = "11 12",
    INVTYPE_TRINKET = "13 14", INVTYPE_2HWEAPON = "16", INVTYPE_WEAPONMAINHAND = "16", INVTYPE_WEAPONOFFHAND = "17", INVTYPE_SHIELD = "17",
    INVTYPE_HOLDABLE = "17", INVTYPE_RANGED = "18", INVTYPE_RANGEDRIGHT = "18", INVTYPE_THROWN = "18", INVTYPE_WEAPON = "16 17",
    INVTYPE_RELIC = "18" }
local function Fits(id, slot) return (" " .. GOES[THINGS.items[id][3]] .. " "):find(" " .. slot .. " ", 1, true) ~= nil end

-- How near a piece in a place's view is, by what stands there: 1, he can buy it now; 2, he can set out for it; 3, a raid's, a
-- later rank's or standing's than the next one, and what twelve of the arena's are traded for.
local STANDINGS = { Neutral = 4, Friendly = 5, Honored = 6, Revered = 7, Exalted = 8 }
local function Near(w, row)
    if row.glow.shown then return 1 end
    local from, who = row.from.shown and row.from.text or "", row.who.shown and row.who.text or ""
    if from:find("^Barrow Deeps") or from:find("^Hyjal Summit") or from:find("^Onyxia's Lair") then return 3 end
    if row.its.id == 19024 then return 3 end
    if who:find("^Quest: ") then return 2 end
    local place, word = from:match("^(.-), (%a+)$")
    if word and STANDINGS[word] then
        if place == "The Watchers" then return STANDINGS[word] > 6 and 3 or 2 end
        local now = w.ns.Game.Reputation(row.its.key)
        return STANDINGS[word] > (now and now.level or 0) + 1 and 3 or 2
    end
    local rank = tonumber(Read.Price(w, row.price):match("rank (%d+)"))
    return rank and rank > w.ns.Game.Rank().rank + 1 and 3 or 2
end
-- What the trades make for the last levels: one of them alone can be worn.
local function Made(id) return id >= 273884 and id <= 273951 or id >= 276538 and id <= 276541 end

-- The next steps of a page as they should be, whoever he is: each a piece of the game's that he can use, for the place it
-- stands at, none of them twice nor one he has; told where it is from or what it takes; the best of what is nearest, or of what
-- is far the least; and in the place's own view, which a click on it opens with that piece on him, all that is better, the
-- best last.
local function Steps(w, what, class, level)
    local parts, seen, made, rows = Parts(w), {}, 0, {}
    check(not Read.Gear(w):find("wrong color", 1, true) and not Read.Gear(w):find("and a price", 1, true), what .. ": as it should be written")
    same(Stands(w, what), "", what .. ": nothing cut")
    same(w.shown_error or "", "", what .. ": no error")
    for _, row in ipairs(parts.rows) do if row:IsVisible() then rows[#rows + 1] = row.its end end
    for i, its in ipairs(rows) do
        local id, row = its.its.id, parts.rows[i]
        local where = what .. ", place " .. its.slot .. ", " .. id
        check(THINGS.items[id] ~= nil and CanUse(class, level, id), where .. ": one he can use, " .. tostring(THINGS.items[id] and Name(id)))
        check(Fits(id, its.slot), where .. ": for that place")
        check(row.thing.icon.file == THINGS.items[id][2] and row.name.text == Short(id), where .. ": its picture and its name")
        check(not seen[id] and not w.ns.Character.Has(id), where .. ": once, and not his")
        check(row.from.shown and row.from.text ~= "" or Read.Price(w, row.price) ~= "", where .. ": where it is from, or what it takes")
        made, seen[id] = made + (Made(id) and 1 or 0), true
    end
    -- And no place without one that has something better, but for what is told for another one; none for the left hand where
    -- what is told for the right one takes both, or what he holds.
    local both = select(2, w.ns.Upgrades.Way(16)) == "twohand"
    for _, one in ipairs(SLOTS) do
        local two = one >= 11 and one <= 14 and (one % 2 == 1 and one + 1 or one - 1) or one
        local has, left = false, nil
        for _, its in ipairs(rows) do has = has or its.slot == one or its.slot == two end
        for _, its in ipairs(has and {} or (w.ns.Upgrades.Way(one))) do
            if its.mine then left = nil elseif not seen[its.id] and not Made(its.id) then left = its.id end
        end
        if one == 17 and both then
            check(not has, what .. ": nothing for the left hand beside what takes both")
        else
            check(not left or has, what .. ", place " .. one .. ": a step there, " .. tostring(left))
        end
    end
    check(made <= 1, what .. ": one of the trades' for this level, " .. made)
    for i, its in ipairs(rows) do
        local id = its.its.id
        local where = what .. ", place " .. its.slot
        Click(w, parts.rows[i], where)
        same(w.ns.GearPage.Picked(), its.slot, where .. ": its own view")
        same(w.ns.GearPage.On(its.slot), id, where .. ": and that on him")
        local own, pane = w.ns.SlotView.Parts(), w.ns.SlotView.Parts().pane
        local best, near, before, base = nil, nil, nil, its.its.worth - its.more
        -- Where one of the trades' would have been the step, how much more another gives is not told.
        for _, row in ipairs(own.rows) do if row:IsVisible() and Made(row.its.id) and not Made(id) then base = 0 end end
        for _, row in ipairs(own.rows) do
            if row:IsVisible() and not row.worn then
                local one = row.its
                check(CanUse(class, level, one.id) and Fits(one.id, its.slot), where .. ": one he can use, " .. one.id)
                check(one.worth > base * 1.04 and (not before or one.worth >= before), where .. ": better, and the best last, " .. one.id)
                before = one.worth
                check(row.from.shown and row.from.text ~= "" or Read.Price(w, row.price) ~= "", where .. ": where from, or what it takes, " .. one.id)
                if one.mine then
                    best, near = nil, nil
                elseif not (Made(one.id) and not Made(id) and made > 0) and not (its.slot == 17 and seen[one.id] and one.id ~= id) then
                    local how = Near(w, row)
                    if not near or how < near or how == near and how < 3 then best, near = one.id, how end
                end
            end
        end
        same(id, best, where .. ": the step up")
        for _ = 1, 40 do
            local at = pane.offset
            same(Stands(w, where .. " at " .. at), "", where .. ": nothing cut")
            pane.Move(200)
            if pane.offset == at then break end
        end
        Back(w)
        check(Parts(w).list:IsVisible(), where .. ": back")
    end
    return #rows
end

-- Every class, for both sides, in each of its roles: eight pieces of either set, none twice, what they give in words, nothing
-- wrong in how any of it stands; all there is from each vendor, once, with who sells it, the place it goes in told; and the
-- next steps, with nothing on, with the rare set, with the epic one, with all he could spend, and on the way up.
do
    local ROLES = { PRIEST = "Shadow Healing", PALADIN = "Holy Retribution", SHAMAN = "Enhancement Elemental Restoration",
        DRUID = "Feral Balance Restoration" }
    local SEALS = { "Head", "Shoulder", "Chest", "Wrist", "Hand", "Belt", "Leg", "Foot" }
    local WORN = { head = 1, shoulders = 3, chest = 5, wrist = 9, hands = 10, waist = 6, legs = 7, feet = 8 }
    for _, class in ipairs(CLASSES) do                                                                              -- in parts
        for _, side in ipairs({ "Horde", "Alliance" }) do
            local w = Open({ class = class, faction = side })
            local names = {}
            for _, chip in ipairs(Parts(w).roles.choices) do names[#names + 1] = chip.text.text end
            same(table.concat(names, " "), ROLES[class] or "", class .. "'s roles")
            for i = 1, math.max(1, #names) do
                local what = class .. ", " .. side .. ", " .. (names[i] or "its one set")
                if names[i] then
                    Click(w, Parts(w).roles.choices[i], "a role")
                    same(Read.Choices(Parts(w).roles, ", "), (table.concat(names, ", "):gsub(names[i], "[%0]")), what .. ": lit")
                    same(Char(w).set, names[i], what .. ": kept")
                    same(Tip(w, Parts(w).roles.choices[i]), "Set and upgrades for " .. names[i], what .. ": what it is")
                end
                local many = 0
                for line in (Bonus(w) .. "; "):gmatch("(.-); ") do
                    many = many + 1
                    check(line:find("^%(%d%) %S") ~= nil, what .. ": a word for what they give: " .. line)
                end
                check(many > 0, what .. ": what they give")
                -- All there is from each vendor.
                local seen, sets = {}, { blue = 0, epic = 0 }
                for n, key in ipairs(VENDORS) do
                    From(w, key)
                    local own = w.ns.SlotView.Parts()
                    same(own.name.text, n == 1 and "Honor" or ({ "Warsong Gulch", "Arathi Basin", "Alterac Valley", "Darkspear Islands" })[n - 1],
                        what .. ": its name over it")
                    local rows = 0
                    for _, row in ipairs(own.rows) do
                        if row:IsVisible() then
                            local id, its = row.its.id, THINGS.items[row.its.id]
                            rows = rows + 1
                            check(its ~= nil and not seen[id], what .. ": a piece of the game's, once: " .. id)
                            check(CanUse(class, 60, id), what .. ": one he can use, " .. Name(id))
                            same(row.thing.icon.file, its[2], what .. ": with its picture")
                            same(row.name.text, Short(id), what .. ": its name")
                            check(row.its.seller ~= nil and row.its.place ~= nil, what .. ": and who sells it, " .. id)
                            check(Fits(id, row.slot), what .. ": in its place, " .. Name(id))
                            check(n > 1 or Read.Price(w, row.price) ~= "", what .. ": and what honor it takes, " .. id)
                            seen[id] = true
                            if sets[row.its.key] then sets[row.its.key] = sets[row.its.key] + 1 end
                        end
                    end
                    check(rows > 0, what .. ": something from " .. key)
                    while true do
                        local at = own.pane.offset
                        same(Stands(w, what .. ", " .. key), "", what .. ": nothing cut from " .. key)
                        own.pane.Move(300)
                        if own.pane.offset == at then break end
                    end
                    Back(w)
                end
                same(sets.blue .. " " .. sets.epic, "8 8", what .. ": eight of each")
                local set, blue, epic = w.ns.HonorGear.Sets(class)[i], {}, {}
                for n, its in ipairs(set) do
                    same(Name(its.seal), "Premier Emboldened " .. SEALS[n] .. " Seal", what .. ": the seal for " .. its.slot)
                    blue[WORN[its.slot]], epic[WORN[its.slot]] = its.blue, its.epic
                end
                -- With nothing on there is one for every place but the left hand of who fights with weapons and has no shield.
                local steps = Steps(w, what .. ", nothing on", class, 60)
                check(steps >= 13, what .. ": so many steps, " .. steps)
                if side == "Horde" then
                    local function Next_(name, game, level)
                        game.class = class
                        Steps(Open(game, { set = names[i] }), what .. ", " .. name, class, level or 60)
                    end
                    Next_("the rare set", { worn = blue })
                    Next_("the epic set", { worn = epic, honor = 0 })
                    Next_("all to spend", { honor = 25000, total = 24750, items = { [20558] = 100, [20559] = 100, [20560] = 100 },
                        reputation = { [889] = { 42500, 8, 42000, 42999 }, [510] = { 42500, 8, 42000, 42999 }, [729] = { 42500, 8, 42000, 42999 } } })
                    Next_("at 30", { level = 30 }, 30)
                    Next_("at 50", { level = 50, reputation = { [889] = { 22000, 7, 21000, 42000 } } }, 50)
                end
            end
        end
    end
end

------------------------------------------------------------------ a place's own view

local AXE, SWORD, SHIELD, REAPER, KROL, DEFLECTOR = 272592, 272604, 272591, 12784, 2244, 12602
do
    -- What each gives more and less than what he wears there, by the figures of the items: what stands in both cancels out,
    -- what is the same is not told; armor and the armor beyond it are one, a weapon's damage to a tenth.
    local w = Open({ worn = { [1] = 272480, [16] = REAPER }, gold = 40, reputation = { [729] = { 22000, 7, 21000, 42000 }, [510] = { 42500, 8, 42000,
        42999 } } })
    Click(w, Square(w, 1), "the head")
    same(View(w), Lines("Head", "  272480+ | Equipped | 509 Armor",
        "  280019 | Shaper's Terrace, Thunderhoof | +17 Agility, +24 Stamina, +14 Crit, -208 Armor",
        "  12587 | Upper Blackrock Spire, Warchief Rend Blackhand | +15 Strength, +17 Stamina, +21 Crit, +5 Hit, -366 Armor",
        "  13359 | Stratholme, Balnazzar | +25 Stamina, +40 Attack Power, +14 Crit, -208 Armor",
        "  279253 | Leatherworking, Crafted | +21 Agility, +31 Stamina, +21 Crit, -349 Armor",
        "  278972 | Barrow Deeps | +22 Strength, +20 Agility, +17 Stamina, +17 Hit, -334 Armor",
        "  272507 | rank 13, honor 2,650 | +18 Strength, +35 Stamina, +14 Crit, +188 Armor",
        "  278488 | Hyjal Summit, The Wild King | +28 Strength, +20 Agility, +15 Stamina, +21 Crit, +10 Expertise, -329 Armor",
        "  280904 | Onyxia's Lair, Onyxia | +30 Strength, +21 Stamina, +15 Crit, +10 Haste, +134 Armor"),
        "what he wears first, then all that is better, the best last; the epic one takes the rare one he has, which is not told again")
    same(Tip(w, w.ns.SlotView.Parts().rows[1]), Name(272480) .. " | Durability", "of what he wears there that very one's tooltip")
    Click(w, w.ns.SlotView.Parts().rows[1], "what he wears")
    same(Wears(w), "", "which does nothing")
    local epic = Open({ worn = { [1] = 272507 } })
    Click(epic, Square(epic, 1), "the head")
    same(View(epic):match("\n([^\n]+)"), "  272507+ | Equipped | +18 Strength, +35 Stamina, +14 Crit, 697 Armor", "both sorts of armor in one")
    Click(w, Square(w, 16), "the right hand")
    same(View(w):match("^[^\n]+\n[^\n]+"), "Two-hand\n  12784+ | Equipped | 59.5 DPS", "a weapon's damage, by itself without a sign")
    -- All that honor buys, and all the quartermasters have, is held against what he wears as well.
    From(w, "honor")
    same(Line(w, SWORD), "272604 | rank 14, marks of Alterac 20?, honor 22,500? | +5.3 DPS, +19 Strength, +36 Stamina, +14 Crit",
        "one for both hands")
    same(Line(w, AXE), "272592 | rank 14, marks of Darkspear 10?, honor 12,000? | -9.7 DPS, +14 Stamina, +21 Attack Power, +7 Crit",
        "one for one hand")
    From(w, "bg:30")
    same(View(w):match("^[^\n]+"), "Alterac Valley, Revered, 20,000 to Exalted", "how well they think of him there")
    same(Tip(w, w.ns.SlotView.Parts().page.over), "Alterac Valley | Jekyll Flandring: Alterac Mountains", "who has it, and where")
    same(Line(w, 19103):match("| ([^|]+)$"), "-16.7 DPS, +15 Strength", "a weapon of the quartermaster's")
    same(Line(w, 19106):match("| ([^|]+)$"), "-5.6 DPS", "from a quest")
    local heads = {}
    for head in View(w):gmatch("== ([^\n]+)") do heads[#heads + 1] = head end
    same(table.concat(heads, "; "), "Honored; Revered; Exalted; Quest: The Eye of Command; Quest: Hero of the Frostwolf",
        "by how well they must think of him, or the quest")
    From(w, "bg:2997")
    same(View(w):match("^[^\n]+") .. "; " .. Line(w, 272079):match("| ([^|]+)$"), "Darkspear Islands; -5.6 DPS, +33 Strength, +8 Stamina",
        "who does not know him")
    From(w, "bg:529")
    same(View(w):match("^[^\n]+"), "Arathi Basin, Exalted", "the last there is")

    -- Against what it would take the place of: a weapon for one hand and a shield, for one that takes both.
    w = Open({ worn = { [16] = KROL, [17] = DEFLECTOR, [11] = 19510, [12] = 272064 }, strange = { [19578] = true } })
    From(w, "honor")
    same(Line(w, SWORD):match("| ([^|]+)$"), "+24.0 DPS, +12 Strength, +24 Stamina, -2,153 Armor", "both of his hands")
    same(Line(w, AXE):match("| ([^|]+)$"), "+9.0 DPS, -7 Strength, +9 Stamina, +21 Attack Power, -7 Crit", "the one hand")
    same(Line(w, SHIELD):match("| ([^|]+)$"), "+11 Strength, +12 Stamina, +422 Armor", "a shield and a shield")
    Click(w, Square(w, 16), "the right hand")
    same(View(w):match("^[^\n]+"), "Main hand", "as he is armed with one for one hand")
    Click(w, Square(w, 17), "the left hand")
    same(View(w):match("^[^\n]+") .. " " .. tostring(Line(w, SHIELD) ~= nil) .. " " .. tostring(Line(w, AXE)), "Off hand true nil",
        "shields for a shield")
    w.game.worn[17] = 272592
    w.game.worn[16] = KROL
    w.ns.Redraw()
    check(Line(w, SHIELD) == nil, "a weapon for a weapon")
    -- Two rings, each place by itself.
    Click(w, Square(w, 11), "the first ring")
    same(Line(w, 19325), "19325 | Alterac, Exalted, Jekyll Flandring | -12 Strength, -11 Agility, +2 Stamina, "
        .. "+14 Attack Power, +14 Crit, +10 Hit", "the first one")
    same(View(w):match("\n([^\n]+)"), "  19510+ | Equipped | +12 Strength, +11 Agility, +8 Stamina", "the one he wears there")
    same(Line(w, 272064), nil, "not the one he wears on the other hand")
    Click(w, Square(w, 12), "the second ring")
    same(Line(w, 19325), "19325 | Alterac, Exalted, Jekyll Flandring | -6 Stamina, -3 Attack Power, +14 Crit, +10 Hit", "the second one")
    -- One the game has yet to tell of: no figures until it does, not wrong ones.
    From(w, "bg:489")
    same(Line(w, 19578), "19578 | ", "not yet")
    w.named()
    w.pass(0.1)
    same(Line(w, 19578), "19578 |  | +323 Armor", "as it comes")
    w = Open({ worn = { [16] = REAPER }, strange = { [REAPER] = true } })
    From(w, "honor")
    same(Line(w, SWORD), "272604 | rank 14, marks of Alterac 20?, honor 22,500?", "not against the unknown")
    w.named()
    w.pass(0.1)
    same(Line(w, SWORD):match("| ([^|]+)$"), "+5.3 DPS, +19 Strength, +36 Stamina, +14 Crit", "and once it is told of")

    -- His own with an enchantment: held against by what it is without one, as the next can have that too.
    for _, charm in ipairs({ false, 2543 }) do
        w = Open({ worn = { [16] = KROL }, charms = { [16] = charm or nil } })
        Click(w, Square(w, 16), "the right hand")
        same(View(w):match("\n([^\n]+)"), "  2244+ | Equipped | 40.8 DPS, +7 Strength, +5 Stamina, +14 Crit",
            "what it gives by itself, " .. tostring(charm))
        From(w, "honor")
        same(Line(w, AXE):match("| ([^|]+)$"), "+9.0 DPS, -7 Strength, +9 Stamina, +21 Attack Power, -7 Crit", "held against")
    end
    -- A weapon for both hands, and nothing for the left one: a shield is held against that one; the list has none for it, and its
    -- place is not shown.
    w = Open({ worn = { [16] = SWORD } })
    check(not Square(w, 17):IsVisible() and Step(w, 17) == nil, "no left hand")
    From(w, "honor")
    same(Line(w, SHIELD):match("| ([^|]+)$"), "-64.8 DPS, -8 Strength, -17 Stamina, -14 Crit, +2,575 Armor", "it goes for that")
    same(Line(w, 272594):match("| ([^|]+)$"), "+38.9 DPS, +32 Stamina, +64 Attack Power", "nothing there to shoot with")

    -- From a place with much for it to one with little and back: all of it is there again.
    Click(w, Square(w, 7), "the legs")
    local much = View(w)
    Click(w, Square(w, 2), "the neck")
    check(#View(w) < #much, "less for the neck")
    Click(w, Square(w, 7), "the legs")
    same(View(w), much, "as it was before")

    -- The arena's, one of a rank of the quartermaster's by a quest, the marks he has some of.
    w = Open({ items = { [20560] = 6, [18706] = 7 }, worn = { [13] = 19024 }, reputation = { [729] = { 4000, 5, 3000, 9000 }, [510] = { 42500, 8,
        42000, 42999 } } })
    Click(w, Square(w, 14), "a trinket")
    same(Line(w, 18706) .. "; " .. Line(w, 20072) .. "; " .. Line(w, 274444), "18706+ | Owned | +7 Stamina, "
        .. "Less damage taken in the arena; 20072! | Arathi, Friendly, Rutherford Twing | +12 Stamina, Shield against physical damage; "
        .. "274444! | honor 5,250 | Breaks crowd control", "a trinket's")
    same(Line(w, 19024), nil, "not the one he wears in the other place")
    Click(w, Square(w, 13), "the other one")
    same(View(w), Lines("Trinket", "  19024+ | Equipped | Damage shield", "  274444! | honor 5,250 | Breaks crowd control"),
        "what he wears there, and what is better")
    From(w, "honor")
    same(Line(w, 272480), "272480 | marks of Alterac 15?, honor 9,000? | +509 Armor", "some of the marks")
    -- What a tooltip says of each: the game's own, and how much he has of each thing it takes, and who sells it; what a click
    -- does.
    same(Tip(w, Block(w, 272480)), Name(272480) .. " |   | Honor: 8,177 of 9,000 | Alterac Valley marks: 6 of 15 | Lady Palanseer: Hall of "
        .. "Legends | Click: try it on", "a rare one")
    same(Tip(w, Block(w, 272507)), Name(272507) .. " |   | Needs the rare piece and its seal | Honor: 8,177 of 11,650 | Alterac Valley marks: "
        .. "6 of 15 | Rank: 6 of 13 | Lady Palanseer: Hall of Legends | Click: try it on", "an epic one")
    same(Tip(w, Block(w, 272578)), Name(272578) .. " |   | Honor: 8,177 of 4,500 | Arathi Basin marks: 0 of 10 | Rank: 6 of 3 | Brave "
        .. "Stonehide: Hall of Legends | Click: try it on", "a cloak")
    same(Tip(w, Block(w, SHIELD)):match("| ([^|]+) | [^|]+$"), "Sergeant Thunderhorn: Hall of Legends", "a weapon")
    From(w, "bg:30")
    same(Tip(w, Block(w, 19087)), Name(19087) .. " |   | Alterac Valley: Friendly, 1,000 of 6,000 | Jekyll Flandring: Alterac Mountains | "
        .. "Click: try it on", "a belt, and how well they think of him")
    same(Tip(w, Block(w, 17909)), Name(17909) .. " |   | Alterac Valley: Friendly, 1,000 of 6,000 | Quest: The Eye of Command | "
        .. "Jekyll Flandring: Alterac Mountains | Click: try it on", "one from a quest")
    w.game.worn[13] = nil
    w.game.items[18706] = 12
    Told(w)
    Click(w, Square(w, 14), "a trinket")
    same(Tip(w, Block(w, 19024)) .. "; " .. Tip(w, Block(w, 18706)), Name(19024) .. " |   | Arena Master: 12 of 12 | Short John Mithril: "
        .. "Gurubashi Arena | Click: try it on; " .. Name(18706) .. " | Click: try it on", "twelve of them; of what is his the game's own alone")
    check(Line(w, 19024):find("^19024! ") ~= nil, "a light around it with the twelve")
    -- Of a drop who has it and where, of a token what it is and who trades it; of a made one its trade.
    Click(w, Square(w, 1), "the head")
    local function Rest_(id) return (Tip(w, Block(w, id)):gsub("^.- |   | ", ""):gsub(" | Click: try it on$", "")) end
    same(Rest_(12587) .. "; " .. Rest_(279253), "Upper Blackrock Spire: Warchief Rend Blackhand; Leatherworking: Crafted", "a drop, and a made one")
    same(Rest_(280904), "Onyxia's Lair: Onyxia | Token: Corrupted Helm | Traded by: Loren Ravenlock", "one for a token")
    -- With nothing better there are words for that, under what he wears.
    w = Open({ worn = { [13] = 274444, [14] = 19024 } })
    Click(w, Square(w, 13), "a trinket")
    same(Read.Slot(w), Lines("Trinket", "  274444+ | Equipped | Breaks crowd control", "Nothing better for PVP at your level."), "nothing better")
    same(Stands(w, "nothing better"), "", "nothing cut")
end

-- The list is seen from its top as a place is opened, stays where it is as something changes, and leaves room for its bar.
do
    local w = Open({ worn = { [16] = REAPER } })
    local pane = w.ns.SlotView.Parts().pane
    From(w, "honor")
    check(pane.line.shown and pane.offset == 0, "longer than the page")
    pane.Move(130)
    w.honor(50)
    w.pass(1)
    same(pane.offset, 130, "still there")
    for _ = 1, 30 do pane.Move(60) end
    same(Stands(w, "its end"), "", "nothing cut")
    local at = Places(w)
    local last = Block(w, SHIELD)
    check(last.shown and at.Rect(last)[4] <= at.Rect(pane.scroll)[4], "all of the last one")
    Click(w, Square(w, 1), "the head")
    same(pane.offset, 0, "another place: from its top")
    w.game.worn[13], w.game.worn[14] = 274444, 19024
    Click(w, Square(w, 13), "a trinket")
    check(not pane.line.shown and not pane.knob.shown, "no bar where there is room for all")
    -- No names longer than there is room for, whatever it takes.
    w = Open({ faction = "Alliance", class = "ROGUE", worn = { [10] = 272706 } })
    Click(w, Square(w, 10), "the hands")
    local at_ = Places(w)
    local name, price = at_.Rect(Block(w, 272763).name), math.huge
    for _, part in ipairs(Block(w, 272763).price.parts) do if part.icon.shown then price = math.min(price, at_.Rect(part.icon)[1]) end end
    check(Block(w, 272763).name.text == "Lieutenant Commander's Leather Handgrips" and name[3] < price, "room for so long a name before its price")
end

------------------------------------------------------------------ what is tried on

do
    -- The whole of the set at a click, and off again; a step of the list leads to its place's view, and is on him there.
    local ALL = "272507, 272509, 272506, 272512, 272508, 272510, 272511, 272513"
    local w = Open({ worn = { [1] = 272480 }, bags = { 272508 } })
    same(Wears(w), "", "his own at first")
    check(not Parts(w).off.shown, "nothing to take off")
    Click(w, Parts(w).set, "the set")
    same(Wears(w) .. " / " .. Read.Feet(w), ALL .. " / 1 of 8 epic set | 8,177 honor | - - - - | Take off",
        "the whole set, and the way to take it off")
    same(Tip(w, Parts(w).set):match("[^|]+$"), " Click: take it off", "what a click does now")
    same(Read.Doll(w), "head 272507*, neck -, shoulders 272509*, cloak -, chest 272506*, wrist 272511*, main -, off -, ranged -, hands 272513*, "
        .. "waist 272512*, legs 272508*, feet 272510*, ring -, ring -, trinket -, trinket -", "and in the places around him")
    same(Stands(w, "with the set on"), "", "nothing cut")
    Click(w, Parts(w).set, "it again")
    same(Wears(w) .. " / " .. Read.Feet(w), " / 1 of 8 epic set | 8,177 honor | - - - -", "and off")
    w = Open({ worn = { [1] = 272480 } })
    Click(w, Parts(w).set, "the rare set")
    same(Wears(w), "272480, 272637, 272479, 273324, 272481, 272477, 272579, 272478", "the rare one of who has none of the other")
    Click(w, Parts(w).off, "Take off")
    same(Wears(w), "", "all of it off")
    local step = Step(w, 3)
    local id = step.its.its.id
    Click(w, step, "the step for the shoulders")
    same(View(w):match("^[^\n]+") .. " / " .. Wears(w), "Shoulders / " .. id, "their place's view, and on him")
    check(Line(w, id):find("^" .. id .. "%*") ~= nil and Block(w, id).lit, "lit in the list: " .. Line(w, id))
    same(Tip(w, Block(w, id)):match("[^|]+$") .. " / " .. Tip(w, Block(w, 272509)):match("[^|]+$"), " Click: take it off /  Click: try it on",
        "what a click on each does")
    Click(w, Block(w, id), "its line")
    same(Wears(w) .. " / " .. View(w):match("^[^\n]+"), " / Shoulders", "off again")
    Click(w, Block(w, 272509), "one")
    Click(w, Block(w, 272637), "another one")
    same(Wears(w), "272637", "one at a time there")
    -- One on him stays on him as another place is opened, and with it back at the whole page.
    Click(w, Square(w, 5), "the chest")
    Click(w, Block(w, 272506), "an epic chest")
    same(Wears(w), "272637, 272506", "both")
    Back(w)
    check(Parts(w).list:IsVisible() and Wears(w) == "272637, 272506" and Parts(w).off.shown, "still on him, back at the list")
    Click(w, Parts(w).off, "Take off")
    same(Wears(w) .. " " .. tostring(Parts(w).off.shown), " false", "all of it off")

    -- Weapons: into their hands, what can not be held with it put away.
    local function Put(slot, id_, what)
        if w.ns.GearPage.Picked() ~= slot and Square(w, slot):IsVisible() then Click(w, Square(w, slot), "its place") end
        -- What is no better than what he has there is not in the list: that is tried on by its place in the code alone.
        if w.ns.GearPage.Picked() == slot and Block(w, id_) then Click(w, Block(w, id_), what) else w.ns.GearPage.Try(slot, id_) end
    end
    for _, its in ipairs({ { 15, 272589, "272589", "a cloak" }, { 16, 272592, "272589, 272592 MAINHANDSLOT", "an axe" },
        { 17, 272591, "272589, 272592 MAINHANDSLOT, 272591 SECONDARYHANDSLOT", "and a shield" },
        { 16, 272452, "272589, 272452 MAINHANDSLOT, 272591 SECONDARYHANDSLOT", "another weapon to the shield" },
        { 16, 272593, "-17, 272589, 272593 MAINHANDSLOT", "one for both hands alone, his own left hand empty" },
        { 17, 272591, "272589, 272591 SECONDARYHANDSLOT", "a shield in place of it" },
        { 18, 272594, "-16, -17, 272589, 272594", "a bow alone, where the game puts it" },
        { 17, 272598, "272589, 272598 SECONDARYHANDSLOT", "the fist weapon for the left hand" },
        { 16, 272602, "-17, 272589, 272602 MAINHANDSLOT", "a polearm in its place" },
        { 18, 272599, "-16, -17, 272589, 272599", "a gun" },
        { 17, 272592, "272589, 272592 SECONDARYHANDSLOT", "an axe in the left hand" },
        { 16, 272592, "272589, 272592 MAINHANDSLOT, 272592 SECONDARYHANDSLOT", "and the same in the right" },
        { 15, 272578, "272578, 272592 MAINHANDSLOT, 272592 SECONDARYHANDSLOT", "one cloak at a time" } }) do
        Put(its[1], its[2], its[4])
        same(Wears(w), its[3], its[4])
        same(w.ns.GearPage.On(its[1]), its[2], "told of there: " .. its[4])
    end
    -- A trinket, a ring and a necklace can not be seen on him: they show in their square alone.
    for _, its in ipairs({ { 13, 274444 }, { 12, 272064 }, { 2, 19095 } }) do
        local slot, one = its[1], its[2]
        local before = Wears(w)
        Put(slot, one, "it")
        same(Wears(w) .. " " .. tostring(Square(w, slot).its.id) .. " " .. tostring(Square(w, slot).lit), before .. " " .. one .. " true",
            "in its square: " .. Name(one))
        Put(slot, one, "it again")
        same(tostring(Square(w, slot).its.id), "nil", "and out of it")
    end
    -- All else is lit under the pointer, as far as it reaches.
    Click(w, Square(w, 5), "the chest")
    local function Light(piece, what)
        check(not piece.light or not piece.light.shown, "not lit yet: " .. what)
        w.enterFrame(piece)
        local lit = piece.light and piece.light.shown
        local at = Places(w)
        same(table.concat(at.Rect(piece.light), " "), table.concat(at.Rect(piece), " "), "as far as it reaches: " .. what)
        w.leaveFrame(piece)
        check(lit and not piece.light.shown, "lit under the pointer, and not without it: " .. what)
    end
    for _, slot in ipairs({ 1, 5, 14 }) do Light(Square(w, slot), "the place " .. slot) end

    -- What he changes meanwhile leaves on what is tried on; leaving the page gives him his own again, and shows the list as he
    -- comes back.
    Click(w, Square(w, 6), "the waist")
    w.fire("UNIT_MODEL_CHANGED", "player")
    same(Wears(w), "272578, 272592 MAINHANDSLOT, 272592 SECONDARYHANDSLOT", "still on as he puts on something else")
    Click(w, TabOf(w, "summary"), "Summary")
    same(Wears(w) .. Read.Doll(w), "no places", "his own on the other pages, and nothing around him")
    Click(w, TabOf(w, "gear"), "Gear")
    check(Wears(w) == "" and Parts(w).list:IsVisible(), "and the list as he comes back")
    Click(w, Step(w, 1), "a step")
    w.ns.Toggle()
    w.ns.Toggle()
    Click(w, TabOf(w, "gear"), "Gear: the window opens on Summary")
    check(Wears(w) == "" and Parts(w).list:IsVisible(), "nor after the window was closed")
end

-- The places around him: a click opens one's view; a click on it again, on "Back" or on the menu's word leads back.
do
    local w = Open({ worn = { [1] = 272480, [13] = 274444, [16] = AXE } })
    same(Read.Doll(w), "head 272480, neck -, shoulders -, cloak -, chest -, wrist -, main 272592, off -, ranged -, hands -, waist -, legs -, feet -, "
        .. "ring -, ring -, trinket 274444, trinket -", "what he wears")
    for _, its in ipairs({ { 1, 272480 }, { 13, 274444 }, { 16, AXE } }) do
        same(Square(w, its[1]).icon.file, THINGS.items[its[2]][2], "its picture")
        same(Tip(w, Square(w, its[1])), Name(its[2]) .. " | Durability | Click: every upgrade for this slot", "the very one he wears")
    end
    local EMPTY = { [2] = 136519, [3] = 136526, [15] = 136512, [5] = 136512, [9] = 136530, [17] = 136524, [18] = 136520, [10] = 136515, [6] = 136529,
        [7] = 136517, [8] = 136513, [11] = 136514, [12] = 136514, [14] = 136528 }
    local WORDS = { [2] = "Neck", [3] = "Shoulders", [15] = "Cloak", [5] = "Chest", [9] = "Wrist", [17] = "Off hand", [18] = "Ranged", [10] = "Hands",
        [6] = "Waist", [7] = "Legs", [8] = "Feet", [11] = "Ring", [12] = "Ring", [14] = "Trinket" }
    for slot, file in pairs(EMPTY) do
        same(Square(w, slot).icon.file, file, "the game's own picture of an empty place: " .. slot)
        same(Tip(w, Square(w, slot)), WORDS[slot] .. " | Click: every upgrade for this slot", "and its name")
    end
    local many = #w.sounds
    Click(w, Square(w, 1), "the head")
    same(#w.sounds, many + 1, "with a sound")
    check(Read.Doll(w):find("^%[head 272480%], neck %-,") ~= nil, "the one that is open stands out")
    same(View(w):match("^[^\n]+") .. " " .. tostring(Parts(w).list:IsVisible()), "Head false", "its view, in place of the list")
    Click(w, Square(w, 1), "it again")
    same(tostring(Parts(w).list:IsVisible()) .. " " .. Read.Slot(w), "true no slot", "and back")
    same(Read.Button(w.ns.SlotView.Parts().plate), "Back", "the way back")
    for what, Leave in pairs({ ["the menu's word"] = function() Click(w, TabOf(w, "gear"), "the menu's word") end, Back = function() Back(w) end }) do
        for _, Go in ipairs({ function() Click(w, Square(w, 8), "the feet") end, function() From(w, "honor") end,
            function() From(w, "bg:30") end }) do
            Go()
            check(not Parts(w).list:IsVisible(), "a view")
            same(Tip(w, w.ns.SlotView.Parts().plate), "Click: back to Gear", "what it does")
            Leave()
            check(Parts(w).list:IsVisible() and Read.Slot(w) == "no slot" and w.ns.GearPage.Picked() == nil, "back at a click on " .. what)
            w.ns.Redraw()
        end
    end
    -- Something tried on stands in its place, with its own tooltip.
    Click(w, Parts(w).set, "the set")
    same(Tip(w, Square(w, 3)), Name(272637) .. " | Click: every upgrade for this slot", "what is tried on")
    same(Square(w, 3).icon.file, THINGS.items[272637][2], "its picture")
    -- Of two rings the first place is the one a ring is held against, or the empty one, or the one that has it.
    for _, its in ipairs({ { {}, 11 }, { { [11] = 19325 }, 12 }, { { [11] = 19325, [12] = 19510 }, 11 }, { { [12] = 272064 }, 12 },
        { { [11] = 272064 }, 11 } }) do
        w = Open({ worn = its[1] })
        From(w, "bg:2997")
        same(Block(w, 272064).slot, its[2], "which place a ring goes in")
    end
    w = Open({ worn = { [13] = 19024 } })
    From(w, "honor")
    same(Block(w, 274444).slot, 14, "the empty place for a trinket")
    Click(w, Block(w, AXE), "an axe")
    same(tostring(w.ns.GearPage.Picked()) .. " " .. Wears(w) .. " " .. tostring(Block(w, AXE).lit), "nil 272592 MAINHANDSLOT true",
        "into the right hand, lit, the list still in view")
    -- Where the game has no pictures for empty places, or no call for them.
    for _, its in ipairs({ { GetInventorySlotInfo = function() end }, {}, false }) do
        w = Scenes.week(addonDir, {})
        w.env.C_PaperDollInfo = its or nil
        Char(w).tab = "gear"
        w.ns.Toggle()
        same(Square(w, 1).icon.file, 134400, "the game's question mark")
    end
end

-- Of his own he puts away what he could not hold beside it: a weapon for both hands for a shield, not for another weapon.
for _, its in ipairs({
    { SWORD, nil, 17, SHIELD, "-16, 272591 SECONDARYHANDSLOT", 16, AXE, "272592 MAINHANDSLOT, 272591 SECONDARYHANDSLOT" },
    { SWORD, nil, 16, AXE, "272592 MAINHANDSLOT", 17, 272598, "272592 MAINHANDSLOT, 272598 SECONDARYHANDSLOT" },
    { AXE, SHIELD, 17, 278469, "278469 SECONDARYHANDSLOT", 16, 272601, "-17, 272601 MAINHANDSLOT" },
    { SWORD, nil, 16, 272601, "-17, 272601 MAINHANDSLOT", 15, 272578, "-17, 272578, 272601 MAINHANDSLOT" },
    { AXE, SHIELD, 18, 272594, "-16, -17, 272594", 17, SHIELD, "272591 SECONDARYHANDSLOT" },
    { nil, nil, 17, 272845, "272845 SECONDARYHANDSLOT", 17, 272838, "272838 SECONDARYHANDSLOT", side = "Alliance" } }) do
    local w = Open({ worn = { [16] = its[1], [17] = its[2] }, bags = { SHIELD, AXE }, faction = its.side })
    for n = 3, 6, 3 do
        w.ns.GearPage.Try(its[n], its[n + 1])
        same(Wears(w), its[n + 2], ("over %s and %s: %s"):format(tostring(its[1]), tostring(its[2]), Name(its[n + 1])))
    end
end

-- What the game will not put on him is noted, and he stands there all the same; one it has yet to ask for comes on as it does.
do
    local w = Open({ tryOn = { [272507] = 1, [272509] = "error" } })
    w.ns.GearPage.Try(1, 272507)
    same(Wears(w) .. " / " .. tostring(Char(w).tried), " / 272507: 1", "not for his race")
    w.ns.GearPage.Try(3, 272509)
    check(Wears(w) == "" and Char(w).tried:find("^272509: .*not for an addon to do") ~= nil, "a call that fails: " .. tostring(Char(w).tried))
    w.ns.GearPage.Try(5, 272506)
    same(Wears(w), "272506", "the next one all the same")
    check(w.ns.Figure.Scene() ~= nil and w.ns.Figure.Scene().shown, "he still stands there")

    w = Open({ strange = { [272507] = true, [272508] = true } })
    local actor = w.ns.Figure.Scene().actor
    local asked = #(w.wanted or {})
    w.ns.GearPage.Try(3, 272509)
    same(tostring(actor.given):match("|H(item:%d+)") .. " " .. #(w.wanted or {}) - asked .. " " .. tostring(Char(w).tried), "item:272509 0 nil",
        "by the game's own link; nothing to ask for, nothing to note")
    w.ns.GearPage.Off()
    w.ns.Redraw()
    w.ns.GearPage.Try(1, 272507)
    same(Wears(w) .. " " .. tostring(actor.given), " item:272507", "not there yet, by its number")
    check(w.named() >= 1, "asked for")
    same(Wears(w), "272507", "on him as it comes")
    w.ns.GearPage.Try(7, 272508)
    w.ns.GearPage.Try(7, 272508)
    w.named()
    same(Wears(w), "272507", "not one that was taken off meanwhile")
    w.game.strange[272511] = true
    w.ns.GearPage.Try(9, 272511)
    w.quiet = true
    w.named()
    same(Wears(w), "272507, 272507, 272511", "nor forgotten where the other event tells of it")
end

-- As long as the game has yet to tell of the pieces there is no list, and no word that there is nothing; it comes with the
-- last of them, or without those the game does not tell of at all.
do
    local w = Open({ strange = { [17044] = true, [279253] = true } })
    same(Read.Gear(w), "", "not yet")
    check(not Parts(w).none.shown and not Parts(w).rows[1], "and no word of nothing")
    w.named()
    w.pass(0.5)
    check(Step(w, 1) and Step(w, 1).its.its.id == 279253 and Step(w, 2).its.its.id == 17044, "as they come: " .. Read.Gear(w))
    w = Open({ strange = { [17044] = true } })
    w.pass(4)
    local neck = Step(w, 2)
    check(neck and neck.its.its.id ~= 17044, "without the one that never comes: " .. Read.Gear(w))
    same(Stands(w, "without it"), "", "nothing cut")
end

-- A role picked takes off what was tried on, and is kept for the next time; another class's is none of his.
do
    local w = Open({ class = "SHAMAN" })
    Click(w, Parts(w).set, "the set")
    check(Wears(w) ~= "", "on him")
    Click(w, Parts(w).roles.choices[3], "the third role")
    same(Wears(w) .. " / " .. Read.Choices(Parts(w).roles, ", "), " / Enhancement, Elemental, [Restoration]", "his own again, the other set")
    local restoration = w.ns.HonorGear.Mine()[1].epic
    w = w.again().ready()
    w.ns.Toggle()
    Click(w, TabOf(w, "gear"), "Gear: the window opens on Summary")
    same(Read.Choices(Parts(w).roles, ", ") .. " " .. w.ns.HonorGear.Mine()[1].epic, "Enhancement, Elemental, [Restoration] " .. restoration,
        "kept for the next time")
    Click(w, Square(w, 1), "the head")
    check(Block(w, restoration) ~= nil and Read.Choices(Parts(w).roles) == "", "its pieces in the places' views, and no roles over them")
    Back(w)
    Char(w).set = "Shadow"
    w.ns.Redraw()
    same(Read.Choices(Parts(w).roles, ", "), "[Enhancement], Elemental, Restoration", "another class's: the first one")
    for i, tones in pairs({ { "ffdf9a", "ffdf9a" }, { "cfc6d8", "ffffff" } }) do
        local lit = tones[1]
        local chip = Parts(w).roles.choices[i]
        same(Read.Tone(chip.text), lit, "how it is written")
        w.enterFrame(chip)
        same(Read.Tone(chip.text), tones[2], "white under the pointer, but for the one in use")
        w.leaveFrame(chip)
        same(Read.Tone(chip.text), lit, "and back")
    end
    -- A class nobody tells: no way up, and what there is for all; and no figure to put anything on.
    w = Open({ class = "NOBODY" })
    check(not Parts(w).set.shown and not Parts(w).rows[1] and Parts(w).none.shown, "no set and no step")
    same(Items(w, "honor") .. "; " .. Items(w, "bg:489") .. "; " .. Items(w, "bg:529") .. "; " .. Items(w, "bg:30"),
        "272578 272589 274444!; ; 20072; 17909", "what there is for all")
    same(Stands(w, "nobody's"), "", "nothing cut")
    for _, slot in ipairs(SLOTS) do Click(w, Square(w, slot), "a place") end
    same(Stands(w, "nobody's place"), "", "nothing cut")
    w = Open({ figure = false })
    Click(w, Step(w, 1), "a step")
    check(Block(w, 279253).lit, "lit all the same")
end

------------------------------------------------------------------ by his level

-- Each family of the quartermasters' pieces: one name, one place, each asking for the level it stands under, the higher one
-- first; and each of the lists' pieces for the last levels heads one, but for those there is but one of.
do
    local w = Open({})
    local ReputationGear, game = w.ns.ReputationGear, w.game
    local seen, alone = 0, {}
    for _, side in ipairs({ "Horde", "Alliance" }) do
        game.faction = side
        for _, class in ipairs(CLASSES) do
            for _, key in ipairs({ "bg:489", "bg:529", "bg:30", "bg:2997" }) do
                game.level = 60
                for i, top in ipairs(ReputationGear.Of(key, class)) do
                    if not top.level then alone[top.id] = true end
                    local before = top.id
                    for level = 59, 10, -1 do
                        game.level = level
                        local its = ReputationGear.Of(key, class)[i]
                        local thing, most = THINGS.items[its.id], THINGS.items[top.id]
                        if thing[1] ~= most[1] or thing[3] ~= most[3] or its.standing ~= top.standing or its.quest ~= top.quest then
                            check(false, ("%s at %d is another thing than %s"):format(thing[1], level, most[1]))
                        end
                        check(its.quest or w.ns.Prices.Kept(its.id, true), "what a quartermaster asks for it is kept: " .. its.id)
                        if its.level then
                            check(thing[6] == its.level, "the level it is told to ask for is the client's: " .. its.id)
                            if its.id ~= before then
                                seen = seen + 1
                                check(its.level <= level and its.level < THINGS.items[before][6], "the best one he can use: " .. its.id)
                            elseif its.level > level then
                                same(ReputationGear.Version(its.id), its.id, "the lowest there is, as long as he can use none")
                            end
                        end
                        before = its.id
                    end
                end
            end
        end
    end
    same(seen, 842, "so many steps there are on the way down, for all classes of both sides")
    local many = 0
    for _ in pairs(alone) do many = many + 1 end
    same(many, 85, "so many pieces there are but one of")
    check(not w.ns.Prices.Kept(14530, true), "nor is the price of anything else kept that a vendor sells for gold")
end

-- What the page shows on the way up: which level any piece asks for that he can not use yet, and the pieces for his level.
do
    local w = Open({ level = 20, class = "PALADIN", faction = "Alliance", reputation = { [890] = { 21500, 7, 21000, 42000 } } })
    From(w, "honor")
    check(Line(w, 272480 + 0) == nil, "a paladin's, not a warrior's")
    local set = w.ns.HonorGear.Mine()
    check(Line(w, set[1].blue):find("Level 55?", 1, true) ~= nil and Line(w, set[1].epic):find("Level 60?", 1, true) ~= nil,
        "the level a set asks for: " .. Line(w, set[1].blue) .. "; " .. Line(w, set[1].epic))
    same(Rest(w):match("^[^|]+| [^|]+"), "For the missing pieces | Honor: 8,177 of 59,200 ", "all that it takes")
    From(w, "bg:489")
    check(Line(w, 20439):find("^20439! ") ~= nil, "the ring for level 18, which he can buy: " .. View(w))
    same(Tip(w, Block(w, 20439)):match("| (Warsong Gulch: [^|]+)"), "Warsong Gulch: Revered, 500 of 21,000 ", "as well as they think of him")
    check(Line(w, 22672):find("^22672 | Level 60%?") ~= nil, "what is for the last level alone: " .. Line(w, 22672))
    same(Stands(w, "at 20"), "", "nothing cut")
    for _, its in ipairs({ { 28, 19517 }, { 37, 19517 }, { 38, 19516 }, { 48, 19515 }, { 58, 19514 }, { 60, 19514 } }) do
        w.game.level = its[1]
        w.ns.Redraw()
        check(Block(w, its[2]) ~= nil, ("at %d the one numbered %d"):format(its[1], its[2]))
    end
    -- A level the game does not tell: the last ones, and no level asked for.
    w.game.level = 0
    w.ns.Redraw()
    check(Block(w, 19514) ~= nil and not Read.Slot(w):find("Level", 1, true), "no level told")
    -- A ring of theirs is the step for one so low, by the one he can use.
    w = Open({ level = 20, class = "PALADIN", faction = "Alliance", reputation = { [890] = { 21500, 7, 21000, 42000 } },
        gains = { [20439] = { ITEM_MOD_STAMINA_SHORT = 5 } } })
    check(Read.Gear(w):find("\nRing: 20439 | Warsong, Honored", 1, true) ~= nil, "a step on the way up: " .. Read.Gear(w))
end

------------------------------------------------------------------ what he is after

do
    local w = Open({ worn = { [16] = REAPER }, items = { [20558] = 9 } })
    local function Goal() return Read.Goal(w) end
    same(Goal(), "", "none at first")
    Click(w, Square(w, 1), "the head")
    Click(w, Block(w, 272507), "the epic helmet")
    same(Line(w, 272507), "272507* | rank 13, marks of Alterac 15?, honor 11,650? | +18 Strength, +35 Stamina, +14 Crit, +697 Armor | [Set as goal]",
        "a button on what is on him")
    check(not Line(w, 272480):find("[", 1, true), "on no other")
    local chip = Block(w, 272507).aim
    same(Tip(w, chip), "Set as goal | What you still need for it stays in view beside your character.", "what it does")
    same(Stands(w, "with the button"), "", "nothing cut")
    Click(w, chip, "Set as goal")
    same(Char(w).goal, 272507, "kept")
    same(Wears(w), "272507", "still on him")
    check(Line(w, 272507):find("[Remove goal]", 1, true) and Tip(w, Block(w, 272507).aim) == "Remove goal", "the way back")
    same(Goal(), "272507 | honor 3,473, marks of Alterac 15, rank 13", "at his feet, what he lacks, that of the rare one with it")
    same(Stands(w, "with a goal"), "", "nothing cut")
    Click(w, Block(w, 272507), "its line")
    check(Line(w, 272507):find(" | Goal", 1, true) and not Line(w, 272507):find("[", 1, true), "off him it is told which one it is")
    Click(w, Block(w, 272507), "its line")
    Click(w, Block(w, 272507).aim, "Remove goal")
    same(Goal() .. tostring(Char(w).goal), "nil", "gone")
    Click(w, Block(w, 272507).aim, "Set as goal")
    -- It stands on this page alone, whichever view is open.
    From(w, "bg:30")
    check(Goal() ~= "", "beside a vendor's too")
    Back(w)
    check(Goal() ~= "", "and beside the list")
    local room = w.ns.GearGoal.Parts().room
    for _, page in ipairs({ "summary", "history", "ranks", "career", "macros", "groups", "people", "settings" }) do
        Click(w, TabOf(w, page), page)
        check(not room:IsVisible(), "not on " .. page)
    end
    Click(w, TabOf(w, "gear"), "Gear")
    same(Tip(w, room), Name(272507) .. " |   | Your goal | Needs the rare piece and its seal | Honor: 8,177 of 11,650 | Alterac Valley marks: "
        .. "0 of 15 | Rank: 6 of 13 | Lady Palanseer: Hall of Legends", "all of it in the tooltip")
    Click(w, room, "it")
    same(View(w):match("^[^\n]+") .. " / " .. Wears(w), "Head / 272507", "a click leads to it")
    -- The rare one his: the rest is what comes on top; and once he has all of it a word for that.
    w.game.bags[#w.game.bags + 1] = 272480
    Told(w)
    same(Goal(), "272507 | rank 13", "the rare one is his")
    w.game.total = 21750
    w.ns.Changed()
    same(Goal(), "272507 | You can buy it now", "nothing more")
    same(Stands(w, "all he needs"), "", "nothing cut")
    -- His, it is none any more.
    w.game.bags[#w.game.bags + 1] = 272507
    Told(w)
    same(Goal() .. tostring(Char(w).goal), "nil", "gone as it is his")
end

-- For a class with several sets a click on the goal brings the one it is of; what is of the one shown, or of none, leaves it.
do
    local w = Open({ class = "SHAMAN" })
    local sets = w.ns.HonorGear.Sets("SHAMAN")
    same(#sets, 3, "three sets")
    local function Go(id, want, what)
        w.ns.GearGoal.Set(id)
        Click(w, w.ns.GearGoal.Parts().room, "the goal")
        same(w.ns.GearPage.On(w.ns.GearPage.Picked()), id, what .. ": on him")
        same(Char(w).set, want, what)
        Back(w)
        same(Read.Choices(Parts(w).roles):match("%[(.-)%]"), want or w.ns.W.SETS[sets[1].role], what .. ", in view")
    end
    Go(sets[1][1].blue, nil, "of the first one: that is in view")
    Go(sets[3][1].epic, sets[3].role, "an epic one of the third")
    Go(274444, sets[3].role, "of no set")
    Go(sets[3][2].blue, sets[3].role, "another of the third")
    Go(sets[2][8].blue, sets[2].role, "a rare one of the second")
end

-- Of every other kind: with whom, what for gold, marks; one alone is one; kept for the next time; taken back.
do
    local w = Open({ items = { [20560] = 14 }, reputation = { [729] = { 4000, 5, 3000, 9000 } } })
    local function Aim(id, want)
        w.ns.GearGoal.Set(id)
        same(Read.Goal(w), id .. " | " .. want, "after " .. Name(id))
        same(Stands(w, "after " .. Name(id)), "", "nothing cut")
    end
    Aim(272480, "honor 823, marks of Alterac 1")
    Aim(19325, "Alterac, Exalted, gold 76")
    Aim(272592, "honor 3,823, marks of Darkspear 10, rank 14")
    Aim(17909, "Alterac, Exalted, Quest")
    Aim(18706, "Arena chest")
    Aim(19024, "item " .. THINGS.items[18706][2] .. " 12")
    Aim(272589, "marks of Arathi 10")
    Aim(274444, "You can buy it now")
    -- One no vendor of PVP has: who has it, and where.
    Aim(12587, "Upper Blackrock Spire, Warchief Rend Blackhand")
    Aim(279253, "Leatherworking, Crafted")
    Aim(278972, "Barrow Deeps")
    Aim(275981, "The Watchers, Exalted, Nelanna Keeneye")
    Aim(272414, "Booty Bay, Pix Xizzix, 75 Reals")
    w = w.again().ready()
    w.ns.Toggle()
    Click(w, TabOf(w, "gear"), "Gear: the window opens on Summary")
    same(Read.Goal(w), "272414 | Booty Bay, Pix Xizzix, 75 Reals", "kept")
    w.ns.GearGoal.Set(nil)
    same(Read.Goal(w) .. tostring(Char(w).goal), "nil", "none")
    -- What is not for him, or no piece at all, is shown nowhere.
    for _, id in ipairs({ 272706, 14530, 999999 }) do
        Char(w).goal = id
        w.ns.Redraw()
        same(Read.Goal(w), "", "no piece of his: " .. id)
    end
    -- A quartermaster's grows with him; what he has bought of it for a lower level is gone with that level.
    w = Open({ level = 30, reputation = { [889] = { 100, 4, 0, 3000 } } })
    w.ns.GearGoal.Set(19513)
    same(Read.Goal(w), "19513 | Warsong, Honored", "at 30")
    w.game.level = 40
    w.ns.Redraw()
    same(Read.Goal(w), "19512 | Warsong, Honored", "at 40")
    check(w.ns.GearGoal.Is(19512) and not w.ns.GearGoal.Is(19513), "the one it is by now")
    w.game.level = 12
    w.ns.Redraw()
    same(Read.Goal(w), "20429 | Warsong, Honored, Level 18", "and at 12")
end

------------------------------------------------------------------ one weapon in each hand, two insignias, another role

-- The step up for a place, by its number: nil for none.
local function Next(w, slot)
    for _, row in ipairs(w.ns.Upgrades.List() or {}) do if row.slot == slot then return row.its.id end end
end

-- The weapon in the right hand is none for the left one, however much better it would be there; nor does it take away what
-- comes before it.
do
    local SMALL = 19542
    for _, case in ipairs({ { "ROGUE", 278220, 279261 }, { "WARRIOR", 278220, 279259 }, { "WARRIOR", 279259, 280029 },
        { "HUNTER", 278220, 279259 } }) do
        local w = Open({ class = case[1], total = 3000, worn = { [16] = case[2], [17] = SMALL } })
        local how = (" (%s with %s)"):format(case[1], Name(case[2]))
        same(Next(w, 17), case[3], "the next one for the left hand" .. how)
        for _, its in ipairs((w.ns.Upgrades.Way(17))) do check(its.id ~= case[2], "never the one in the right hand" .. how) end
    end
end

-- One of the last rank's weapons gives what the one he wears does: its row has nothing to tell but its name, which is in the
-- middle beside its picture; any other name stands over what the piece gives.
do
    local w = Open({ class = "WARRIOR", total = 24750, limit = 14, worn = { [16] = 272604 } })
    w.ns.GearPage.From("honor")
    local at, plain, over = Places(w), 0, 0
    for _, row in ipairs(w.ns.SlotView.Parts().rows) do
        if row:IsVisible() then
            local its, thing, some = at.Rect(row.name), at.Rect(row.thing.icon), false
            for _, text in ipairs(row.gains.texts) do some = some or text:IsVisible() end
            local up = (thing[2] + thing[4]) / 2 - (its[2] + its[4]) / 2
            if some then over = over + 1 else plain = plain + 1 end
            check(some and up > 5 or not some and math.abs(up) < 1, "the name's place: " .. row.name.text)
        end
    end
    check(plain > 0 and over > 5, ("rows of both kinds: %d and %d"):format(plain, over))
    same(Stands(w, "rows with nothing to tell"), "", "nothing cut")
end

-- Each figure a piece gives has a word for it: one without would be left out in silence.
do
    local w, without = Open({ class = "WARRIOR" }), {}
    for id in pairs(THINGS.items) do
        for key in pairs(w.ns.Character.Gives(id) or {}) do
            if type(w.ns.W.STATS[key] or w.env[key]) ~= "string" then without[key] = true end
        end
    end
    same(next(without), nil, "a figure without a word")
end

-- Every step up tells of something that is better than what he wears: more of what it gives, or, of a trinket and a relic,
-- what it does. An insignia frees him.
do
    for _, class in ipairs(CLASSES) do
        local w = Open({ class = class, total = 19150, honor = 9000, worn = { [13] = 20072, [14] = 11815, [16] = 278220, [17] = 19542 } })
        for i = 1, #(w.ns.HonorGear.Sets(class) or {}) do
            Char(w).set = w.ns.HonorGear.Sets(class)[i].role
            w.ns.Redraw()
            for slot in pairs(Parts(w).doll.squares) do
                w.ns.GearPage.Open(slot)
                for _, row in ipairs(w.ns.SlotView.Parts().rows) do
                    local good = not row:IsVisible() or row.worn
                    for _, text in ipairs(row.gains.texts) do good = good or text:IsVisible() and not text.text:find("^%-") end
                    check(good, ("%s, place %d: what is better of %s"):format(class, slot, row.name.text))
                end
            end
        end
    end
    local w = Open({ class = "WARRIOR", total = 19150, worn = { [13] = 18834, [14] = 20072, [16] = 647 } })
    local function Tells(slot, id)
        w.ns.GearPage.Open(slot)
        for _, row in ipairs(w.ns.SlotView.Parts().rows) do
            local words = {}
            for _, text in ipairs(row.gains.texts) do if text:IsVisible() then words[#words + 1] = text.text end end
            if row:IsVisible() and row.its.id == id then return table.concat(words, " | ") end
        end
    end
    same(Tells(13, 18834), "Breaks crowd control", "an insignia")
    same(Tells(14, 20072), "+12 Stamina | Shield against physical damage", "the trinket he wears")
    same(Tells(14, 13515), "-12 Stamina | Stuns the target", "one that is better")
    w = Open({ class = "DRUID", total = 19150, worn = { [14] = 18537 } })
    Char(w).set = "Restoration"
    w.ns.Redraw()
    same(Tells(18, 279250), "Swiftmend sooner", "a relic")
    same(Tells(14, 18537), "+30 Attack Power, disarms an attacker", "a trinket without any figure")
end

-- Who casts or heals is offered nothing of a fighter's, and who fights nothing that is a caster's alone, whoever has it; each
-- has a weapon from elsewhere than the battlegrounds, and of the last rank's the best one for the role: for the right hand,
-- the left one and the ranged one, with nothing in any of them.
do
    local BLOWS = { STRENGTH = true, AGILITY = true, ATTACK_POWER = true, RANGED_ATTACK_POWER = true }
    local POWER = { SPELL_POWER = true, SPELL_DAMAGE_DONE = true, SPELL_HEALING_DONE = true }
    local SPELLS = { INTELLECT = true, SPIRIT = true, MANA_REGENERATION = true, SPELL_PENETRATION = true }
    local LAST = { WARRIOR = "272593 272452 272594", ROGUE = "272452 272452 272594", HUNTER = "272593 272452 272594",
        Retribution = "272593 272591 -", Enhancement = "272593 272591 -", Feral = "272601 - -", Holy = "272681 278469 -",
        Elemental = "272683 278469 -", Balance = "272683 272685 -", Shadow = "272683 272685 -", Healing = "272681 272685 -",
        MAGE = "272683 272685 -", WARLOCK = "272683 272685 -", ["SHAMAN Restoration"] = "272681 278469 -",
        ["DRUID Restoration"] = "272681 272685 -" }
    local FIGHTS = { WARRIOR = true, ROGUE = true, HUNTER = true, Retribution = true, Enhancement = true, Feral = true }
    local many = 0
    for _, class in ipairs(CLASSES) do
        local w = Open({ class = class, total = 24750, limit = 14 })
        for i = 1, #w.ns.HonorGear.Sets(class) do
            local role = w.ns.HonorGear.Sets(class)[i].role or class
            Char(w).set = w.ns.HonorGear.Sets(class)[i].role
            w.ns.Redraw()
            local last, else_ = {}, 0
            for _, slot in ipairs({ 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 11, 16, 17, 18 }) do
                for _, its in ipairs((w.ns.Upgrades.Way(slot))) do
                    local blows, power, spells
                    for word in pairs(w.ns.Character.Gives(its.id) or {}) do
                        word = word:match("^ITEM_MOD_(.+)_SHORT$") or word
                        blows, power, spells = blows or BLOWS[word], power or POWER[word], spells or SPELLS[word]
                    end
                    many = many + 1
                    check(FIGHTS[role] and (blows or not power and not spells) or not FIGHTS[role] and (power or not blows),
                        ("%s %s, place %d: %d is not for him"):format(class, role, slot, its.id))
                    if slot >= 16 and its.key == "rank" then last[slot] = its.id end
                    if slot == 16 and its.from then else_ = else_ + 1 end
                end
            end
            same(("%s %s %s"):format(last[16] or "-", last[17] or "-", last[18] or "-"), LAST[class .. " " .. role] or LAST[role],
                "the last rank's for " .. class .. " " .. role)
            check(else_ >= 3, ("weapons from elsewhere for %s %s: %d"):format(class, role, else_))
        end
    end
    check(many > 800, "pieces looked at: " .. many)
    -- What says nothing to one of his class is not told in a row: who has no mana hears of no spells, who only casts of no
    -- blows; one who does both hears of all.
    local SPEAKS = { WARRIOR = "blows", ROGUE = "blows", MAGE = "spells", WARLOCK = "spells", PRIEST = "spells", HUNTER = "both",
        DRUID = "both", PALADIN = "both", SHAMAN = "both" }
    local KIND = { Strength = "blows", Agility = "blows", ["Attack Power"] = "blows", Intellect = "spells", Spirit = "spells",
        ["Spell Power"] = "spells", ["Spell Damage"] = "spells", Healing = "spells", ["Spell Piercing"] = "spells",
        ["Mana per 5 sec"] = "spells" }
    for class, speaks in pairs(SPEAKS) do
        -- What he wears gives of both.
        local w = Open({ class = class, total = 24750, limit = 14, worn = { [1] = 278972, [7] = 272608, [11] = 21563, [16] = 279260 } })
        local heard = {}
        for slot in pairs(Parts(w).doll.squares) do
            w.ns.GearPage.Open(slot)
            for _, row in ipairs(w.ns.SlotView.Parts().rows) do
                for _, text in ipairs(row.gains.texts) do
                    if row:IsVisible() and text:IsVisible() then
                        local kind = KIND[text.text:match("^[+-]?[%d,.]+ (.+)$") or ""]
                        if kind then heard[kind] = true end
                    end
                end
            end
        end
        local said = heard.blows and heard.spells and "both" or heard.blows and "blows" or heard.spells and "spells" or "nothing"
        same(said, speaks, "what the rows of a " .. class .. " speak of")
    end
    -- One he has already that is less than the best of them stays on the list, and the best one is there as well.
    local w = Open({ class = "PALADIN", total = 24750, limit = 14, bags = { 272682 } })
    Char(w).set = "Retribution"
    w.ns.Redraw()
    local there = {}
    for _, its in ipairs((w.ns.Upgrades.Way(16))) do
        if its.key == "rank" then there[#there + 1] = its.id .. (its.mine and "+" or "") end
    end
    same(table.concat(there, " "), "272682+ 272593", "his own of the last rank and the best one")
end

-- Beside an insignia no second one, be it the older kind or the new one, whichever place it is in.
for _, case in ipairs({ { "WARRIOR", "Horde", 18834 }, { "WARRIOR", "Horde", 274444 }, { "MAGE", "Horde", 18850 },
    { "PALADIN", "Alliance", 18864 }, { "PRIEST", "Alliance", 274445 } }) do
    for _, slot in ipairs({ 13, 14 }) do
        local w = Open({ class = case[1], faction = case[2], total = 3000, honor = 9000, worn = { [slot] = case[3], [27 - slot] = 11815 } })
        for _, place in ipairs({ 13, 14 }) do
            for _, its in ipairs((w.ns.Upgrades.Way(place))) do
                check(place == slot or not Name(its.id):find("Insignia", 1, true),
                    ("%s, %s in %d: no insignia for %d"):format(case[1], Name(case[3]), slot, place))
            end
        end
        check(not Name(Next(w, 27 - slot) or 11815):find("Insignia", 1, true), "nor as the next one: " .. case[1] .. slot)
    end
end

-- A goal of one role is there in the others too, with where it is from.
do
    local w = Open({ class = "SHAMAN", total = 3000 })
    local sets = w.ns.HonorGear.Sets("SHAMAN")
    for _, set in ipairs(sets) do
        Char(w).set = set.role
        w.ns.Redraw()
        local id
        for _, row in ipairs(w.ns.Upgrades.List()) do if row.its.from then id = id or row.its.id end end
        check(id, "one from elsewhere: " .. set.role)
        w.ns.GearGoal.Set(id)
        for _, other in ipairs(sets) do
            Char(w).set = other.role
            w.ns.Redraw()
            local parts = w.ns.GearGoal.Parts()
            check(parts.room.shown and parts.piece.id == id and parts.where.shown, ("%s's goal as %s"):format(set.role, other.role))
        end
    end
end

-- One of the last rank's weapons in his bags: no other of them, which gives the same, is a step up.
do
    local w = Open({ class = "WARRIOR", total = 24750, limit = 14, honor = 25000, worn = { [16] = 19550 }, bags = { 272600 } })
    for _, slot in ipairs({ 16, 17 }) do
        local list, many = w.ns.Upgrades.Way(slot), 0
        for _, its in ipairs(list) do
            if its.key == "rank" then
                many = many + 1
                same(its.id, 272600, "the one he has stands for them, in place " .. slot)
            end
        end
        same(many, 1, "one of them, in place " .. slot)
        local id = Next(w, slot)
        check(id and id ~= 272600 and not (Name(id):find("High Warlord", 1, true)), "none of them as the next one: " .. tostring(id))
    end
end

------------------------------------------------------------------ the vendors' prices

do
    local w = Open({ items = { [20558] = 30 }, goods = {
        { 272480, { "currency", 1792, 8000 }, { "item", 20560, 12 } }, { 275241, { "currency", 1792, 2000 } },
        { 272592, { "currency", 1792, 11111 }, { "item", 274895, 9 } }, { 274444, { "item", 20558, 40 } },
        { 18834, { "currency", 1792, 77 } }, { 272578, { "currency", 1792, 4000 }, { "currency", 1792, 500 }, { "item", 29024, 3 } } } })
    -- What a piece takes, in its tooltip among all that honor buys, and in its line there.
    local function Price(id)
        From(w, "honor")
        local list = {}
        for part in (Tip(w, Block(w, id)) .. " | "):gmatch("(.-) | ") do
            if part:find("^Honor: ") or part:find(" marks: ") or part:find("^Rank: ") then list[#list + 1] = part end
        end
        Back(w)
        return table.concat(list, ", ")
    end
    local function Asks(id)
        From(w, "honor")
        local words = Line(w, id)
        Back(w)
        return words and words:match("| ([^|]+)"):gsub(" $", "") or "not there"
    end
    local FIRST = "Honor: 8,177 of 9,000, Alterac Valley marks: 0 of 15"
    same(Price(272480), FIRST, "as they were on the first day")
    w.fire("GET_ITEM_INFO_RECEIVED", 14530, true)
    w.pass(0.1)
    same(Price(272480), FIRST, "as long as he is at none")
    w.trade(true)
    same(Price(272480) .. "; " .. Price(272507), "Honor: 8,177 of 8,000, Alterac Valley marks: 0 of 12; Honor: 8,177 of 10,000, "
        .. "Alterac Valley marks: 0 of 12, Rank: 6 of 13",
        "as the vendor has them, the rank as ever")
    same(Asks(272600) .. "; " .. Asks(272598), "rank 14, marks of Darkspear 9?, honor 11,111?; rank 14, marks of Darkspear 9?, honor 11,111?",
        "the weapons' by the first of them")
    same(Asks(274444), "honor 5,250", "one that takes no honor is another vendor's")
    same(Asks(272589), "honor 4,500", "two sums of honor are one; marks it does not know are left out")
    local kept = {}
    for id in pairs(Char(w).prices) do kept[#kept + 1] = id end
    table.sort(kept)
    same(table.concat(kept, " "), "272480 272578 272592 275241", "only those of this page are kept")
    same(Asks(272999), "not there", "no necklace told of")

    -- The necklaces: learned at the vendor, with their price.
    local Calls = w.env.C_Item
    local Instant, Icon = Calls.GetItemInfoInstant, Calls.GetItemIconByID
    local function IsNeck(id) return id and id >= 272990 and id <= 272999 end
    for id = 272990, 272999 do check(THINGS.items[id] == nil, "a number no other has") end
    function Calls.GetItemInfoInstant(id) if IsNeck(id) then return id, "Armor", "Misc", "INVTYPE_NECK", 133294, 4, 0 end return Instant(id) end
    function Calls.GetItemIconByID(id) if IsNeck(id) then return 133294 end return Icon(id) end
    w.game.goods = { { 272999, { "currency", 1792, 7500 }, { "item", 274895, 10 } } }
    w.trade(true)
    -- Those between the sets and the weapons.
    local function Few() return Read.Slot(w):match("== Accessories\n(.-)\n== "):gsub("  (%d+!?)[^\n]*", "%1"):gsub("\n", " ") end
    From(w, "honor")
    same(Few(), "272578! 272589! 272999 274444!", "the necklace, between the cloaks and the trinket")
    same(Asks(272999), "marks of Darkspear 10?, honor 7,500", "what it takes")
    From(w, "honor")
    same(Stands(w, "with a necklace"), "", "nothing cut, and room for it")
    w.game.goods = {}
    for i, id in ipairs({ 272995, 272998, 272991, 272993 }) do w.game.goods[i] = { id, { "currency", 1792, 7600 } } end
    w.fire("MERCHANT_UPDATE")
    w.pass(0.1)
    same(Few(), "272578! 272589! 272991! 272993! 272995! 272998! 272999! 274444!", "more of them in their order")
    -- A vendor with nothing for honor leaves them as they were.
    w.game.goods = { { 272480, { "item", 20560, 1 } } }
    w.trade(true)
    same(Char(w).prices[272480].honor, 8000, "kept")

    -- A price the game has yet to ask for a part of is kept once it is all there.
    for _, late in ipairs({ true, "all" }) do
        local its = { "item", 20560, 12, late = late }
        w = Open({ goods = { { 272480, { "currency", 1792, 8000 }, its } } })
        w.trade(true)
        same(Price(272480), FIRST, "not without its marks")
        its.late = nil
        w.fire("GET_ITEM_INFO_RECEIVED", 20560, true)
        w.pass(0.1)
        same(Price(272480), "Honor: 8,177 of 8,000, Alterac Valley marks: 0 of 12", "with them")
    end
    -- Nor where the game counts fewer parts than it shows.
    w = Open({ goods = { { 272480, { "currency", 1792, 8000 }, { "item", 20560, 12, late = true } } } })
    for _, many in ipairs({ 1, 0, false }) do
        w.env.GetMerchantItemCostInfo = function() return many or nil end
        w.trade(true)
        same(Price(272480), FIRST, "a part seen, though not counted: " .. tostring(many))
    end
    -- The Alliance's, and what the other classes wear: kept as well; a set's epic piece, which no one sells, is not.
    w = Open({ faction = "Alliance", goods = { { 272738, { "currency", 1792, 1 } }, { 272737, { "currency", 1792, 2 } },
        { 272698, { "currency", 1792, 3 } }, { 272699, { "currency", 1792, 4 } }, { 274445, { "currency", 1792, 5 } },
        { 272839, { "currency", 1792, 6 } }, { 272787, { "currency", 1792, 7 } } } })
    w.trade(true)
    local told = {}
    for id, its in pairs(Char(w).prices) do told[#told + 1] = id .. " " .. its.honor end
    table.sort(told)
    same(table.concat(told, ", "), "272698 3, 272699 4, 272737 2, 272738 1, 272839 6, 274445 5", "each of them that is sold for honor")

    -- A quartermaster's price in gold: about what the game says he would give for it until one was there, then his own.
    local REP = { [729] = { 42500, 8, 42000, 42999 }, [2798] = { 22000, 7, 21000, 42000 } }
    w = Open({ gold = 0, reputation = REP, goods = { { 19103, gold = 288000 }, { 19099, gold = 4000 }, { 19106, gold = 5000 }, { 14530,
        gold = 7000 },
        { 19325, gold = 900000 } } })
    -- It is told of what he is after, as he has none.
    local function Gold(id)
        w.ns.GearGoal.Set(id)
        return Read.Goal(w):match("gold [%d,]+")
    end
    same(Gold(19103) .. "; " .. Gold(19325) .. "; " .. Gold(272079), "gold 32; gold 76; gold 37",
        "five times what he gives, four times for an old ring")
    w.trade(true)
    same(Gold(19103) .. "; " .. Gold(19099) .. "; " .. Gold(19325), "gold 29; gold 1; gold 90",
        "as he has them, to the nearest whole one, one at least")
    same(tostring(Char(w).prices[14530]), "nil", "not of any other thing")
    w.game.goods = { { 19103, { "item", 20560, 3 } } }
    w.trade(true)
    same(Gold(19103), "gold 29", "one he would give for marks alone has no price in gold by that")
    -- Its light comes with the last of it.
    for gold, lit in pairs({ [28] = false, [29] = true }) do
        w.game.gold = gold
        From(w, "bg:30")
        same(Line(w, 19103):find("^19103!") ~= nil, lit, "with so much of it: " .. gold)
        Back(w)
    end
    w.game.gold = 0
    w = w.again().ready()
    w.ns.Toggle()
    Click(w, TabOf(w, "gear"), "Gear: the window opens on Summary")
    same(Gold(19103), "gold 29", "kept")
    -- What is held in the left hand is an old ring's kind, a shield is not.
    local Info = w.env.C_Item.GetItemInfo
    w.env.C_Item.GetItemInfo = function(id)
        local its = table.pack(Info(id))
        its[11] = 50000
        return table.unpack(its, 1, its.n)
    end
    same(w.ns.Character.Gold(19311) .. " " .. w.ns.Character.Gold(19321) .. " " .. w.ns.Character.Gold(272087), "20 25 25",
        "a tome, a shield, a new tome")
    -- What a machine's reckoning leaves over of two that are alike is no difference.
    local DPS = { [19103] = 0.3, [19099] = 0.1, [19104] = 0.2 }
    w.env.C_Item.GetItemStats = function(link) return { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = DPS[tonumber(link:match("item:(%d+)"))] or 0 } end
    same(#w.ns.ItemValues.Compare({ { id = 19103 } }, { { id = 19099 }, { id = 19104 } }), 0, "0.3 against 0.1 and 0.2")
end

-- What is still to get of a set, in its tooltip: gone with the last piece of it, and there again should he lack one.
do
    local w = Open({ bags = {} })
    local set = w.ns.HonorGear.Sets("WARRIOR")[1]
    check(Rest(w) ~= nil, "much still to get")
    for i, its in ipairs(set) do w.game.bags[i] = its.epic end
    Told(w)
    check(Rest(w) == nil and Read.Feet(w):find("^8 of 8 epic set"), "nothing more: " .. Read.Feet(w))
    w.game.bags[8] = 14530
    Told(w)
    check(Rest(w) ~= nil and Read.Feet(w):find("^7 of 8 epic set"), "one is gone: " .. Read.Feet(w))
end

-- The first day: all of it is told, with nothing of his.
do
    local w = Scenes.empty(addonDir, {})
    Char(w).tab = "gear"
    w.ns.Toggle()
    same(Rest(w), "For the missing pieces | Honor: 0 of 59,200 | Alterac Valley marks: 0 of 15 | Arathi Basin marks: 0 of 35 | "
        .. "Warsong Gulch marks: 0 of 35 | Darkspear Islands marks: 0 of 10", "all of the rare set")
    same(Stands(w, "the first day"), "", "nothing cut")
end

------------------------------------------------------------------ everything on screen, as it was drawn and looked at

-- What there is for every class of either side, the way up of each of its roles, and every piece of the page Gear (shape.lua),
-- compared with tests/gear_shape.txt, which is written anew by "write".
do
    local shape = dofile("tests/shape.lua")()
    for _, class in ipairs(CLASSES) do
        for _, side in ipairs({ "Horde", "Alliance" }) do
            local w = Open({ class = class, faction = side })
            local who = class .. ", " .. side .. ", "
            for n, set in ipairs(w.ns.HonorGear.Sets(class)) do
                local words = {}
                for i, its in ipairs(set) do words[i] = its.blue .. ">" .. its.epic end
                local role = who .. (set.role or "its one set")
                shape.Say(role .. ": " .. table.concat(words, " "))
                if n > 1 then Click(w, Parts(w).roles.choices[n], "a role") end
                for i, its in ipairs(w.ns.Upgrades.List()) do words[i] = its.its.id end
                shape.Say(role .. ", next: " .. table.concat(words, " ", 1, #w.ns.Upgrades.List()))
            end
            for _, its in ipairs(w.ns.HonorGear.Arms(class)) do shape.Say(who .. its.kind .. ": " .. table.concat(its.ids, " ")) end
            for _, key in ipairs(FIELDS) do
                local words = {}
                for i, its in ipairs(w.ns.ReputationGear.Of(key, class)) do words[i] = its.id end
                shape.Say(who .. key .. ": " .. table.concat(words, " "))
            end
        end
    end

    local function His()
        return Open({ worn = { [3] = 272637, [5] = 272479, [6] = 272512, [10] = 272478, [16] = 272604 }, bags = { 275242 },
            items = { [20558] = 9, [20559] = 15, [20560] = 1 } })
    end
    local w = His()
    shape.Add("a warrior with some of it", w)
    Click(w, Square(w, 1), "the head")
    Click(w, Block(w, 272507), "the epic helmet")
    Click(w, Block(w, 272507).aim, "Set as goal")
    w.watch(1)
    shape.Add("the head's view, the helmet on him and his goal", w)
    Back(w)
    shape.Add("back, the helmet on him still", w)
    for _, slot in ipairs({ 16, 11 }) do
        w = His()
        Click(w, Square(w, slot), "a place")
        shape.Add("the view of the place " .. slot, w)
    end
    for _, key in ipairs({ "honor", "bg:489" }) do
        w = His()
        From(w, key)
        shape.Add("all there is from " .. key, w)
    end
    w = Open({ class = "SHAMAN", faction = "Alliance" })
    Click(w, Parts(w).roles.choices[2], "the second role")
    shape.Add("an Alliance shaman, the second of three roles", w)
    w = Open({ class = "DRUID", worn = { [5] = 273413 } })
    Click(w, Square(w, 5), "the chest")
    shape.Add("a druid's chest", w)
    w = Open({ class = "MAGE", level = 30 })
    shape.Add("a mage at 30", w)
    w = Open({ class = "NOBODY" })
    shape.Add("a class nobody tells", w)
    shape.Compare(same, "tests/gear_shape.txt", arg[2] == "write")
end

if failed > 0 then
    print(("pvp gear: %d of %d FAILED"):format(failed, count))
    os.exit(1)
end
print(("pvp gear: ok (%d checks)"):format(count))
