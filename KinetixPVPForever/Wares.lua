local _, ns = ...

-- What honor buys, by the items' numbers: for every class and either side the blue set and the epic one that is made of
-- it, and what else there is for all. The numbers are the client's own (read out of its tables on 2026-12-19). What a piece
-- takes is the game's vendors' to say: until the player has stood at one, what is known of their prices stands here.

local Wares = {}
ns.Wares = Wares
local Game, Kit = ns.Game, ns.Kit

Wares.SLOTS = { "head", "shoulders", "chest", "wrist", "hands", "waist", "legs", "feet" }

-- A class's sets, the Horde's and the Alliance's, each with its pieces in the order of the slots.
local SETS = {
    WARRIOR = {
        {
            { blue = "272480 272637 272479 272579 272478 273324 272481 272477",
                epic = "272507 272509 272506 272511 272513 272512 272508 272510" },
            { blue = "272738 272741 272739 272828 272717 273325 272740 272716",
                epic = "272787 272789 272786 272790 272793 272791 272788 272792" },
        },
    },
    HUNTER = {
        {
            { blue = "272491 272640 272490 272483 272495 272494 272492 272496",
                epic = "272531 272533 272530 272535 272536 272537 272532 272534" },
            { blue = "272737 272736 272734 272830 272715 272712 272735 272713",
                epic = "272774 272777 272775 272770 272772 272773 272776 272771" },
        },
    },
    MAGE = {
        {
            { blue = "272457 272680 272459 272454 272455 272456 272458 272453",
                epic = "272498 272501 272500 272503 272505 272502 272499 272504" },
            { blue = "272725 272724 272722 272702 272703 272700 272723 272701",
                epic = "272750 272753 272752 272747 272749 272748 272751 272746" },
        },
    },
    WARLOCK = {
        {
            { blue = "272643 272549 272548 272551 272553 272550 272630 272552",
                epic = "272559 272558 272560 272555 272556 272557 272561 272554" },
            { blue = "272671 272801 272800 272795 272796 272797 272657 272794",
                epic = "272802 272804 272805 272806 272808 272809 272803 272807" },
        },
    },
    ROGUE = {
        {
            { blue = "272474 272475 272473 272465 272467 272468 272476 272608",
                epic = "272526 272527 272528 272524 272525 272522 272529 272523" },
            { blue = "272727 272729 272726 272706 272708 272710 272728 272704",
                epic = "272764 272766 272762 272769 272763 272767 272765 272755" },
        },
    },
    PRIEST = {
        { role = "Shadow",
            { blue = "272562 272565 272564 272567 272569 272566 272563 272568",
                epic = "272575 272574 272576 272571 272572 272573 272577 272570" },
            { blue = "272814 272817 272816 272811 272812 272813 272815 272810",
                epic = "272818 272820 272821 272822 272824 272825 272819 272823" },
        },
        { role = "Healing",
            { blue = "272649 272650 272634 273450 272619 275437 272663 272611",
                epic = "273434 273433 273435 273430 273431 273432 273436 273429" },
            { blue = "272677 272678 273448 273444 273445 273449 273447 273443",
                epic = "273421 273423 273424 273425 273427 273428 273422 273426" },
        },
    },
    PALADIN = {
        { role = "Holy",
            { blue = "274246 274247 274244 274257 274256 274259 274245 274258",
                epic = "274253 274255 274252 274248 274250 274249 274254 274251" },
            { blue = "272854 272855 272852 273364 273363 273366 272853 273365",
                epic = "273332 273334 273331 273327 273329 273328 273333 273330" },
        },
        { role = "Retribution",
            { blue = "274231 274233 274230 274229 274227 274228 274232 274226",
                epic = "274239 274241 274238 274234 274236 274235 274240 274237" },
            { blue = "272743 272745 272742 272721 272719 272720 272744 272718",
                epic = "272783 272785 272782 272778 272780 272779 272784 272781" },
        },
    },
    SHAMAN = {
        { role = "Enhancement",
            { blue = "272647 272489 272625 272497 272485 273352 272488 272609",
                epic = "272543 272545 272542 272541 272539 272540 272544 272538" },
            { blue = "274196 274181 274194 274182 274177 274214 274180 274192",
                epic = "274188 274190 274187 274186 274184 274185 274189 274183" },
        },
        { role = "Elemental",
            { blue = "272486 272648 272487 273353 272617 273372 272636 272484",
                epic = "273341 273343 273340 273339 273337 273338 273342 273336" },
            { blue = "274178 274197 274179 274215 274193 274225 274195 274176",
                epic = "274203 274205 274202 274201 274199 274200 274204 274198" },
        },
        { role = "Restoration",
            { blue = "273356 273360 273357 273361 273358 273362 273359 273355",
                epic = "273349 273351 273348 273347 273345 273346 273350 273344" },
            { blue = "274218 274222 274219 274223 274220 274224 274221 274217",
                epic = "274211 274213 274210 274209 274207 274208 274212 274206" },
        },
    },
    DRUID = {
        { role = "Feral",
            { blue = "272471 272469 272472 272582 272614 272463 272470 272462",
                epic = "272515 272516 272514 272518 272520 272521 272517 272519" },
            { blue = "272733 272732 272730 272707 272709 272711 272731 272705",
                epic = "272760 272758 272761 272754 272757 272756 272759 272768" },
        },
        { role = "Balance",
            { blue = "273386 273387 273384 273381 273382 273388 273385 273383",
                epic = "273406 273407 273405 273409 273411 273412 273408 273410" },
            { blue = "272669 272670 273371 272835 273368 273369 272656 273370",
                epic = "273394 273392 273395 273389 273391 273390 273393 273396" },
        },
        { role = "Restoration",
            { blue = "272641 272642 272626 272461 272464 273367 272627 272606",
                epic = "273414 273415 273413 273417 273419 273420 273416 273418" },
            { blue = "273374 273375 273380 272834 273377 273378 273373 273379",
                epic = "273402 273400 273403 273397 273399 273398 273401 273404" },
        },
    },
}

-- The levels these ask for; what the epic ones and the weapons of the last rank do, too.
Wares.LEVELS = { blue = 55, epic = 60 }

local WARSONG, ARATHI, ALTERAC, DARKSPEAR = "bg:489", "bg:529", "bg:30", "bg:2997"
-- The price of a blue piece of a slot: the honor, and whose marks of honor and how many. And that of the seal which makes it
-- epic: its number, the honor and the rank it wants; the blue piece and the seal are gone after that.
local BLUE = { head = { 9000, ALTERAC, 15 }, shoulders = { 6350, ARATHI, 10 }, chest = { 9350, ARATHI, 15 },
    wrist = { 4500, WARSONG, 10 }, hands = { 7500, WARSONG, 10 }, waist = { 6000, ARATHI, 10 }, legs = { 9000, WARSONG, 15 },
    feet = { 7500, DARKSPEAR, 10 } }
local SEALS = { head = { 275241, 2650, 13 }, shoulders = { 275229, 2250, 12 }, chest = { 275238, 2650, 13 },
    wrist = { 275240, 1200, 8 }, hands = { 275239, 2250, 10 }, waist = { 275244, 1500, 8 }, legs = { 275242, 2650, 12 },
    feet = { 275243, 1500, 9 } }

-- What else there is, the Horde's and the Alliance's: the cloaks, the trinket that frees him, and the weapons of the last
-- rank, each with its price and rank. The necklaces' numbers and their price are learned at the vendor, but for their rank.
local CLOAK, NECK, TRINKET = { 4500, ARATHI, 10, 3 }, { nil, nil, nil, 4 }, { 5250, nil, nil, 2 }
local CLOAKS, INSIGNIA = { { 272578, 272589 }, { 272698, 272699 } }, { 274444, 274445 }
local ONEHAND, TWOHAND, OFFHAND = { 12000, DARKSPEAR, 10, 14 }, { 22500, ALTERAC, 20, 14 }, { 10500, DARKSPEAR, 10, 14 }
local ARMS = {
    axe = { 272592, 272839 }, sword = { 272452, 272693 }, quick = { 272684, 272859 }, mace = { 272600, 272847 },
    dagger = { 272596, 272843 }, right = { 272597, 272844 }, left = { 272598, 272845 }, spellblade = { 272683, 272856 },
    scepter = { 272681, 272857 }, axes = { 272593, 272840 }, hammer = { 272601, 272848 }, maul = { 272682, 272858 },
    claymore = { 272604, 272851 }, polearm = { 272602, 272849 }, staff = { 272603, 272850 }, bow = { 272594, 272841 },
    crossbow = { 272595, 272842 }, gun = { 272599, 272846 }, shield = { 272591, 272838 }, barricade = { 278469, 278468 },
    power = { 272685, 278158 }, mending = { 272686, 278157 },
}
-- Those a class can use and has a use for, and the hand each is tried on in: a warrior can lift the maul and the barricade,
-- but what they give is for casters. The one for the left hand is for who can hold a weapon in it (Kit.HasBoth).
local KINDS = { { "onehand", ONEHAND }, { "twohand", TWOHAND }, { "ranged", ONEHAND }, { "offhand", OFFHAND } }
local USES = {
    WARRIOR = { onehand = "axe sword quick mace dagger right left", twohand = "axes hammer claymore polearm",
        ranged = "bow crossbow gun", offhand = "shield" },
    PALADIN = { onehand = "axe sword quick mace scepter", twohand = "axes hammer maul claymore polearm",
        offhand = "shield barricade mending" },
    HUNTER = { onehand = "axe sword quick dagger right left", twohand = "axes claymore polearm",
        ranged = "bow crossbow gun" },
    ROGUE = { onehand = "sword quick mace dagger right left", ranged = "bow crossbow gun" },
    PRIEST = { onehand = "scepter spellblade", twohand = "staff", offhand = "power mending" },
    SHAMAN = { onehand = "axe mace dagger right left scepter spellblade", twohand = "axes hammer maul staff",
        offhand = "shield barricade power mending" },
    MAGE = { onehand = "spellblade", twohand = "staff", offhand = "power" },
    WARLOCK = { onehand = "spellblade", twohand = "staff", offhand = "power" },
    DRUID = { onehand = "mace dagger right scepter spellblade", twohand = "hammer maul staff",
        offhand = "power mending" },
}

-- What the six pieces of a set that count for it give beside: what the class gets, and the strength of its kind, for each
-- role where there are several, by the numbers of the game's abilities. The blue set gives that strength for two of them and
-- stamina for all six, the epic one the other way around.
local STAMINA, ATTACK, AGILITY, SPELLS, HEALING = 14467, 14049, 14384, 14047, 467550
local GIVES = { WARRIOR = { 22738, ATTACK }, HUNTER = { 23158, AGILITY }, ROGUE = { 23048, ATTACK },
    MAGE = { 23025, SPELLS }, WARLOCK = { 23047, SPELLS }, PRIEST = { 23044, Shadow = SPELLS, Healing = HEALING },
    PALADIN = { 23302, Holy = HEALING, Retribution = SPELLS },
    SHAMAN = { 22804, Enhancement = ATTACK, Elemental = SPELLS, Restoration = HEALING },
    DRUID = { 23218, Feral = ATTACK, Balance = SPELLS, Restoration = HEALING } }
local COUNTS = { head = true, shoulders = true, chest = true, hands = true, legs = true, feet = true }
Wares.COUNTS = COUNTS

-- Who sells them, the Horde's and the Alliance's: the armor and its seals, the weapons, the rest; and where they stand.
local SELLERS = {
    { armor = "Lady Palanseer", arms = "Sergeant Thunderhorn", rest = "Brave Stonehide", place = "Hall of Legends" },
    { armor = "Captain Dirgehammer", arms = "Captain O'Neal", rest = "Master Sergeant Biggins", place = "Champion's Hall" },
}
local HAS = { main = "arms", off = "arms", ranged = "arms", cloak = "rest", neck = "rest", trinket = "rest" }

local function Side() return Game.Alliance() and 2 or 1 end

-- Who sells what goes into a place ("head"), and where.
function Wares.Seller(kind)
    local its = SELLERS[Side()]
    return its[HAS[kind] or "armor"], its.place
end

-- What an item takes: { honor, marks (the battleground's key), many, rank }, as the vendor said, else as it stands here.
local function Price(id, known)
    local told = ns.char.prices[id]
    if not told then return { honor = known[1], marks = known[2], many = known[3], rank = known[4] } end
    local marks
    for key, item in pairs(Game.MARKS) do
        if item == told.marks then marks = Game.Field(key) end
    end
    return { honor = told.honor, marks = marks, many = told.many, rank = known[4] }
end

-- The sets of a class for the player's side: { role (nil where there is one only), gives = { blue, epic }: what it gives
-- beside, { for so many pieces, the ability's number } each; and a piece for each slot: { slot, blue, epic, seal (their
-- numbers), price (the blue one's), more (the seal's) } }.
function Wares.Sets(class)
    local sets = {}
    for i, its in ipairs(SETS[class] or ns.EMPTY) do
        local mine, set = its[Side()], { role = its.role }
        local own, strength = GIVES[class][1], GIVES[class][its.role or 2]
        set.gives = { blue = { { 2, strength }, { 4, own }, { 6, STAMINA } },
            epic = { { 2, STAMINA }, { 3, own }, { 6, strength } } }
        local epic = mine.epic:gmatch("%d+")
        local number = 0
        for blue in mine.blue:gmatch("%d+") do
            number = number + 1
            local slot, id = Wares.SLOTS[number], tonumber(blue)
            local seal = SEALS[slot]
            set[number] = { slot = slot, blue = id, epic = tonumber(epic()), seal = seal[1], price = Price(id, BLUE[slot]),
                more = Price(seal[1], { seal[2], nil, nil, seal[3] }) }
        end
        sets[i] = set
    end
    return sets
end

-- Of the player's class: the set shown, that of the role he picked on the page Gear, else the first; all of them; and the
-- class.
function Wares.Mine()
    local class = Kit.Class()
    local list = Wares.Sets(class)
    for _, set in ipairs(list) do
        if set.role == ns.char.set then return set, list, class end
    end
    return list[1], list, class
end

-- How many of a set's pieces that count for it he wears; key: "blue" or "epic".
function Wares.Worn(set, key)
    local many = 0
    for _, piece in ipairs(set) do
        if COUNTS[piece.slot] and Kit.Wears(piece[key]) then many = many + 1 end
    end
    return many
end

-- What else there is for all: { kind, ids, price, level (nil where it is not told here) } each; a necklace once its number
-- is known.
function Wares.Others()
    local side, neck = Side(), {}
    for id in pairs(ns.char.neck) do neck[#neck + 1] = id end
    table.sort(neck)
    local others = { { kind = "cloak", ids = CLOAKS[side], price = Price(CLOAKS[side][1], CLOAK),
        level = Wares.LEVELS.blue } }
    if neck[1] then others[2] = { kind = "neck", ids = neck, price = Price(neck[1], NECK) } end
    others[#others + 1] = { kind = "trinket", ids = { INSIGNIA[side] }, price = Price(INSIGNIA[side], TRINKET) }
    return others
end

-- The weapons of the last rank a class can use: { kind, ids, price, level } each kind.
function Wares.Arms(class)
    local arms, uses = {}, USES[class] or ns.EMPTY
    for _, kind in ipairs(KINDS) do
        local ids = {}
        for word in (uses[kind[1]] or ""):gmatch("%a+") do
            if word ~= "left" or Kit.HasBoth(class) then ids[#ids + 1] = ARMS[word][Side()] end
        end
        if ids[1] then
            arms[#arms + 1] = { kind = kind[1], ids = ids, price = Price(ids[1], kind[2]), level = Wares.LEVELS.epic }
        end
    end
    return arms
end

-- Every item here that is sold for honor, whosever it is: for those a vendor's price is kept.
local every
function Wares.Sold(id)
    if not every then
        every = {}
        for _, sets in pairs(SETS) do
            for _, its in ipairs(sets) do
                for _, side in ipairs(its) do
                    for number in side.blue:gmatch("%d+") do every[tonumber(number)] = true end
                end
            end
        end
        for _, list in ipairs({ CLOAKS[1], CLOAKS[2], INSIGNIA }) do
            for _, its in ipairs(list) do every[its] = true end
        end
        for _, its in pairs(ARMS) do every[its[1]], every[its[2]] = true, true end
        for _, its in pairs(SEALS) do every[its[1]] = true end
    end
    return every[id] == true
end

-- Whether an item is a piece of any class's set, of either side: "blue" for the rare one, "epic" for the epic one; nil for
-- anything else.
local kinds
function Wares.Kind(id)
    if not kinds then
        kinds = {}
        for _, sets in pairs(SETS) do
            for _, its in ipairs(sets) do
                for _, side in ipairs(its) do
                    for number in side.blue:gmatch("%d+") do kinds[tonumber(number)] = "blue" end
                    for number in side.epic:gmatch("%d+") do kinds[tonumber(number)] = "epic" end
                end
            end
        end
    end
    return kinds[id]
end

-- At a vendor's: the prices he has for these are kept, and the numbers of his necklaces; at a quartermaster's what he takes
-- in gold. What the game has yet to ask for comes a little later.
local function Read()
    local char, goods = ns.char, Kit.Goods()
    if not (char and goods[1]) then return end
    for _, its in ipairs(goods) do
        local neck = its.honor > 0 and Kit.IsNeck(its.id)
        if neck then char.neck[its.id] = true end
        if its.honor > 0 and (neck or Wares.Sold(its.id)) then
            char.prices[its.id] = { honor = its.honor, marks = its.marks, many = its.many }
        elseif its.honor == 0 and ns.Rewards.Sold(its.id) then
            char.prices[its.id] = { gold = its.gold }
        end
    end
    ns.Changed()
end
ns.On({ "MERCHANT_SHOW", "MERCHANT_UPDATE", "GET_ITEM_INFO_RECEIVED", "ITEM_DATA_LOAD_RESULT" }, function()
    ns.Soon(Read)
end)
