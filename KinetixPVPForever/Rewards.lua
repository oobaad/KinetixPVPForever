local _, ns = ...

-- What the battlegrounds' quartermasters sell to whoever they think well enough of, of every piece the one for his level;
-- what Alterac Valley gives for its quests; and the trinkets of the Gurubashi Arena. The numbers are the client's own,
-- read on 2026-12-20 and 21; the standings are those in its record of items and in what players have written down.
-- Whether a piece is made for who fights with weapons or with spells is told here; what it is and where it is worn says
-- the game.

local Rewards = {}
ns.Rewards = Rewards
local Game, Kit = ns.Game, ns.Kit

-- How well they think of him, by the game's numbers.
local FRIENDLY, HONORED, REVERED, EXALTED = 5, 6, 7, 8
local HEALERS = "PRIEST PALADIN SHAMAN DRUID"
-- For each battleground who sells them and where, the Horde's and the Alliance's; then the pieces: from which standing on,
-- for whom (fighter, caster, all, or some classes by name), their numbers on either side, and the quest they come from.
local FORCES = {
    ["bg:489"] = {
        sellers = { { "Kelm Hargunth", "Mor'shan Base Camp" }, { "Illiyana Moonblaze", "Silverwing Grove" } },
        { HONORED, "fighter", "19510 19534", "19514 19538" },
        { HONORED, "caster", "19518 19526", "19522 19530" },
        { REVERED, "fighter", "19550 19542 19558", "19554 19546 19562" },
        { REVERED, "caster", "19566", "19570" },
        { EXALTED, "all", "19578 19582 19587 19595", "19578 19582 19587 19595" },
        { EXALTED, "fighter", "22651 22673 22740", "22672 22748 22749" },
        { EXALTED, "caster", "22676 22741 22747", "22753 22750 22752" },
    },
    ["bg:529"] = {
        sellers = { { "Rutherford Twing", "Hammerfall" }, { "Samuel Hawke", "Refuge Pointe" } },
        { FRIENDLY, "all", "20072", "20071" },
        { HONORED, "fighter", "20204 20150 20190", "20041 20043 20045" },
        { HONORED, "caster", "20177 20195 20171 20163", "20042 20044 20046 20047" },
        { REVERED, "fighter", "20208 20154 20186", "20048 20050 20052" },
        { REVERED, "caster", "20181 20199 20167 20159", "20049 20051 20053 20054" },
        { EXALTED, "fighter", "20212 20158 20194 20068", "20057 20055 20059 20073" },
        { EXALTED, "caster", "20184 20203 20175 20176 20214 20220", "20058 20056 20060 20061 20070 20069" },
    },
    ["bg:30"] = {
        sellers = { { "Jekyll Flandring", "Alterac Mountains" }, { "Thanthaldis Snowgleam", "Alterac Mountains" } },
        { HONORED, "all", "19087 19088 19089 19090", "19091 19092 19093 19094" },
        { HONORED, "fighter", "19083 19095", "19084 19097" },
        { HONORED, "caster", "19085 19096", "19086 19098" },
        { REVERED, "fighter", "19103 19099", "19104 19100" },
        { REVERED, "caster", "19101", "19102" },
        { EXALTED, "fighter", "19325 19323 19321 19324", "19325 19323 19321 19324" },
        { EXALTED, "caster", "21563", "21563" },
        { EXALTED, HEALERS, "19312", "19312" },
        { EXALTED, "SHAMAN DRUID", "19315", "19315" },
        { EXALTED, "MAGE", "19308 19310", "19308 19310" },
        { EXALTED, "MAGE WARLOCK", "19311", "19311" },
        { EXALTED, "WARLOCK PRIEST", "19309", "19309" },
        { EXALTED, "all", "17909", "17904", "The Eye of Command" },
        { nil, "fighter", "19106 20648 19107", "19106 20648 19107", "Hero of the Frostwolf", "Hero of the Stormpike" },
        { nil, "caster", "19108", "19108", "Hero of the Frostwolf", "Hero of the Stormpike" },
    },
    ["bg:2997"] = {
        sellers = { { "Creeg Bothunk", "Merchant Coast" }, { "Bryanna Embreeze", "Northwatch Hold" } },
        { HONORED, "fighter", "272064", "271908" },
        { HONORED, "caster", "272063 272068 272072", "271907 271913 271917" },
        { REVERED, "fighter", "272079 272091", "271924 271936" },
        { REVERED, "caster", "272083 272087", "271928 271932" },
        { EXALTED, "fighter", "272095 272099 272108 272105 272106", "271940 271948 271959 271955 271956" },
        { EXALTED, "caster", "272097 272101 272103 272104 272107 272958", "271945 271950 271953 271954 271957 272957" },
    },
}
-- Most of them there are for lower levels too, of the same name and at the same standing: the levels they ask for, and under
-- those the numbers of each, the one above first.
local LEVELS = {
    { "58 48 38 28 18",
        "19510 19511 19512 19513 20429", "19514 19515 19516 19517 20439", "19518 19519 19520 19521 20426",
        "19522 19523 19524 19525 20431", "19526 19527 19528 19529 20427", "19530 19531 19532 19533 20428",
        "19534 19535 19536 19537 20442", "19538 19539 19540 19541 20444", "19542 19543 19544 19545 20441",
        "19546 19547 19548 19549 20443", "19550 19551 19552 19553 20430", "19554 19555 19556 19557 20440",
        "19558 19559 19560 19561 20437", "19562 19563 19564 19565 20438", "19566 19567 19568 19569 20425",
        "19570 19571 19572 19573 20434" },
    { "60 50 40", "19578 19580 19581", "19582 19583 19584", "19587 19589 19590", "19595 19596 19597" },
    { "58 48 38 28",
        "20072 21115 21116 21120", "20071 21117 21118 21119", "20190 20193 20192 20191", "20045 20115 20116 20117",
        "20171 20174 20173 20172", "20163 20165 20166 20164", "20046 20103 20104 20105", "20047 20097 20098 20099",
        "20186 20189 20187 20188", "20052 20112 20113 20114", "20167 20170 20168 20169", "20159 20160 20161 20162",
        "20053 20100 20101 20102", "20054 20094 20095 20096",
        "272064 272065 272066 272067", "272063 272076 272077 272078", "272068 272069 272070 272071",
        "272072 272073 272074 272075", "272079 272080 272081 272082", "272083 272084 272085 272086",
        "272087 272088 272089 272090", "272091 272092 272093 272094", "271908 271909 271910 271911",
        "271907 271921 271922 271923", "271913 271914 271915 271916", "271917 271918 271919 271920",
        "271924 271925 271926 271927", "271928 271929 271930 271931", "271932 271933 271934 271935",
        "271936 271937 271938 271939" },
    -- Whoever wears plate or mail from level 40 on wears mail or leather before.
    { "58 48 40 28",
        "20204 20205 20206 20207", "20150 20151 20153 20152", "20041 20124 20125 20126", "20043 20088 20089 20090",
        "20177 20179 20180 20178", "20195 20196 20198 20197", "20042 20106 20107 20108", "20044 20118 20119 20120",
        "20208 20211 20209 20210", "20154 20155 20156 20157", "20048 20127 20128 20129", "20050 20091 20092 20093",
        "20181 20185 20183 20182", "20199 20202 20200 20201", "20049 20109 20110 20111", "20051 20121 20122 20123" },
    { "60 50", "272095 272096", "272097 272098", "272099 272100", "272101 272102", "271940 271941", "271945 271946",
        "271948 271949", "271950 271951" },
}
-- The arena's: so many of the first, each out of its chest, make the second.
local MASTER, GRAND, TWELVE = 18706, 19024, 12
Rewards.ARENA = { sellers = { { "Short John Mithril", "Gurubashi Arena" }, { "Short John Mithril", "Gurubashi Arena" } } }

------------------------------------------------------------------ who can use what

local FIGHTERS = { WARRIOR = true, PALADIN = true, HUNTER = true, ROGUE = true, SHAMAN = true, DRUID = true }
local CASTERS = { PALADIN = true, PRIEST = true, SHAMAN = true, MAGE = true, WARLOCK = true, DRUID = true }
-- The armor a class wears, and the weapons it can hold, by the game's numbers for their kinds.
local ARMOR = { WARRIOR = 4, PALADIN = 4, HUNTER = 3, SHAMAN = 3, ROGUE = 2, DRUID = 2, PRIEST = 1, MAGE = 1, WARLOCK = 1 }
local WEAPONS = { WARRIOR = "0 1 2 3 4 5 6 7 8 10 13 15 16 18", PALADIN = "0 1 4 5 6 7 8",
    HUNTER = "0 1 2 3 6 7 8 10 13 15 16 18", ROGUE = "2 3 4 7 13 15 16 18", PRIEST = "4 10 15 19",
    SHAMAN = "0 1 4 5 10 13 15", MAGE = "7 10 15 19", WARLOCK = "7 10 15 19", DRUID = "4 5 10 13 15" }
local SHIELDS = { WARRIOR = true, PALADIN = true, SHAMAN = true }
local BODY = { head = true, shoulders = true, chest = true, wrist = true, hands = true, waist = true, legs = true,
    feet = true }

local function Meant(class, whom)
    if whom == "all" then return true end
    if whom == "fighter" then return FIGHTERS[class] == true end
    if whom == "caster" then return CASTERS[class] == true end
    return whom:find(class, 1, true) ~= nil
end

-- Whether one of a class can hold a weapon or a shield; what is neither anyone can wear.
function Rewards.Holds(class, id)
    local kind, its = Kit.Place(id), Kit.Sort(id)
    if kind == "off" and Kit.IsShield(id) then return SHIELDS[class] == true end
    if (kind == "main" or kind == "ranged" or Kit.Into(id) == "INVTYPE_WEAPONOFFHAND") and its then
        return (" " .. WEAPONS[class] .. " "):find(" " .. its .. " ", 1, true) ~= nil
    end
    return kind ~= nil
end
local function Fits(class, id)
    if BODY[Kit.Place(id)] then return Kit.Sort(id) == ARMOR[class] end
    return Rewards.Holds(class, id)
end

------------------------------------------------------------------ of what level

-- Those of a piece's name, by the number of any of them: { id, level } each, the highest first; nil for one that is alone.
local kin
local function Kin(id)
    if not kin then
        kin = {}
        for _, group in ipairs(LEVELS) do
            for i = 2, #group do
                local family, number = {}, 0
                for one in group[i]:gmatch("%d+") do family[#family + 1] = { id = tonumber(one) } end
                for level in group[1]:gmatch("%d+") do
                    number = number + 1
                    family[number].level = tonumber(level)
                end
                for _, its in ipairs(family) do kin[its.id] = family end
            end
        end
    end
    return kin[id]
end

-- The one of a piece's name for his level: the highest he can use, or the lowest where he can use none yet; and the level it
-- asks for, nil for a piece that is alone.
function Rewards.Version(id)
    local family, level = Kin(id), Kit.Level()
    if not family then return id end
    for _, its in ipairs(family) do
        if its.level <= level or level == 0 then return its.id, its.level end
    end
    return family[#family].id, family[#family].level
end

------------------------------------------------------------------ all of them

-- What a battleground has for a class and his level: { id, level (nil where it is not told here), standing (nil for none),
-- quest (its name, nil where it is bought) } each, what comes first before the rest.
function Rewards.Of(key, class)
    local pieces, side = {}, Game.Alliance() and 2 or 1
    for _, its in ipairs(FORCES[key] or ns.EMPTY) do
        if class and Meant(class, its[2]) then
            for number in its[2 + side]:gmatch("%d+") do
                local id = tonumber(number)
                if Fits(class, id) then
                    local own, level = Rewards.Version(id)
                    pieces[#pieces + 1] = { id = own, level = level, standing = its[1], quest = its[4 + side] or its[5] }
                end
            end
        end
    end
    return pieces
end

-- The arena's two trinkets: the one out of the chest, and the one that so many of those make.
function Rewards.Arena() return { { id = MASTER, chest = true }, { id = GRAND, of = MASTER, many = TWELVE } } end

-- Who sells them on his side, and where.
function Rewards.Seller(key)
    local its = key == "arena" and Rewards.ARENA or FORCES[key]
    local seller = its and its.sellers[Game.Alliance() and 2 or 1]
    if seller then return seller[1], seller[2] end
end

-- Whether a quartermaster sells an item: then the price he names for it is kept (Wares.lua).
local every
function Rewards.Sold(id)
    if not every then
        every = {}
        for _, force in pairs(FORCES) do
            for _, its in ipairs(force) do
                for _, list in ipairs({ its[3], its[4] }) do
                    for number in list:gmatch("%d+") do
                        every[tonumber(number)] = its[5] == nil
                        for _, one in ipairs(Kin(tonumber(number)) or ns.EMPTY) do every[one.id] = true end
                    end
                end
            end
        end
    end
    return every[id] == true
end
