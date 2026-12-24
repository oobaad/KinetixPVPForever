local _, ns = ...

-- What the game tells of what the character fights with: his class, the abilities he knows, what he wears and carries, the
-- game's own macros, and what its vendors ask. Asked as everything else is (Game.lua): what is missing or fails reads as
-- "not told".

local Kit = {}
ns.Kit = Kit
local Game, Number = ns.Game, ns.Number
local Ask, Text = Game.Ask, Game.Text

-- The game's places for macros: those of all characters, and this one's own, whose numbers begin after them.
local GENERAL, OWN = 120, 30
local BAGS = 4                           -- the bags beside the backpack, which is 0
local COSTS = 3                          -- so many kinds of things a vendor may ask for one

-- The class by the game's own word for it ("WARRIOR"), the same in every language; and its name.
function Kit.Class()
    local name, class = Ask(UnitClass, "player")
    return Text(class), Text(name)
end

function Kit.Level() return Number((Ask(UnitLevel, "player"))) or 0 end

-- The command that speaks to all of his group: in a battleground, in a raid, in a party.
function Kit.Speaks()
    if Ask(IsInGroup, LE_PARTY_CATEGORY_INSTANCE or 2) == true then return "/i" end
    return Ask(IsInRaid) == true and "/raid" or "/p"
end

------------------------------------------------------------------ abilities

function Kit.SpellName(id) return Text(Ask(C_Spell and C_Spell.GetSpellName, id)) end
function Kit.SpellIcon(id) return Number((Ask(C_Spell and C_Spell.GetSpellTexture, id))) end
-- What it does, in the game's words; nil as long as it has not got them at hand, which it may have to ask for.
function Kit.SpellWords(id) return Text(Ask(C_Spell and C_Spell.GetSpellDescription, id)) end

-- Whether he has learned an ability, whichever of its ranks: by its name the game knows only what he has.
function Kit.Knows(id)
    local name = Kit.SpellName(id)
    if name and type(Ask(C_Spell.GetSpellInfo, name)) == "table" then return true end
    return Ask(C_SpellBook and C_SpellBook.IsSpellKnown, id) == true
end

-- The number the game has an ability under as it is asked for by its name: the highest rank he has learned.
local function Learned(id)
    local name = Kit.SpellName(id)
    local its = name and Ask(C_Spell.GetSpellInfo, name)
    return type(its) == "table" and Number(its.spellID) or nil
end
local function Lower(id) return Ask(C_ActionBar and C_ActionBar.IsHighestSpellRank, id) == false end

-- Whether he has learned a higher rank of an ability than the one with this number: the game says so, and has another one
-- under its name. And the number of the highest he has, nil where the game does not tell.
function Kit.IsLower(id) return Lower(id) and Learned(id) ~= id end
function Kit.Highest(id)
    local highest = Learned(id)
    return highest and not Lower(highest) and highest or nil
end

-- What a macro calls a rank of an ability by, in the player's language: the game's own word for it, by the number of that
-- rank; else its word for ranks, with the number.
function Kit.Rank(id, rank)
    local word = Text(Ask(C_Spell and C_Spell.GetSpellSubtext, id))
    return word and word:find("%S") and word or (Text(RANK) or "Rank") .. " " .. rank
end

-- The forms he has, as the game numbers them: { its number, the ability's } each.
function Kit.Forms()
    local forms = {}
    for number = 1, Number((Ask(GetNumShapeshiftForms))) or 0 do
        local ok, _, _, _, id = pcall(GetShapeshiftFormInfo, number)
        if ok and Number(id) then forms[#forms + 1] = { number, id } end
    end
    return forms
end

------------------------------------------------------------------ items

-- What the game has yet to tell of an item it is asked for, once; it comes with GET_ITEM_INFO_RECEIVED.
local asked = {}
local function Load(id)
    if asked[id] then return end
    asked[id] = true
    Ask(C_Item and C_Item.RequestLoadItemDataByID, id)
end

-- Whether the game has all there is of an item at hand; if not it is asked for it.
function Kit.IsTold(id)
    local ok, name = pcall(C_Item and C_Item.GetItemInfo, id)
    if ok and Text(name) then return true end
    Load(id)
    return false
end

-- An item's name; nil until the game has it.
function Kit.ItemName(id)
    local name = Text(Ask(C_Item and C_Item.GetItemNameByID, id))
    if not name then Load(id) end
    return name
end
-- As the pages write it: nearly all that honor buys is a "Premier" something, and without that word there is room for the
-- others; the game's own tooltip has the whole name. Empty where the game has yet to tell it.
function Kit.Short(id) return ((Kit.ItemName(id) or ""):gsub("^Premier ", "")) end
-- And without the title that what a rank unlocks begins with, "Lieutenant Commander's Silk Gloves": where there is no room
-- for that; only of what honor buys, as others are named for whom they are taken from.
function Kit.Bare(id) return (Kit.Short(id):gsub("^.-'s ", "")) end
function Kit.ItemIcon(id) return Number((Ask(C_Item and C_Item.GetItemIconByID, id))) end

-- The level an item asks for; nil until the game has it, and for one that asks for none. And its own.
function Kit.Needs(id)
    local ok, name, _, _, own, level = pcall(C_Item and C_Item.GetItemInfo, id)
    if not (ok and name) then
        Load(id)
        return nil
    end
    level = Number(level) or 0
    return level > 0 and level or nil, Number(own) or 0
end

-- The level from which on it is for him: the one it asks for; of one that asks for none, what others as good ask for as a
-- rule, five less than its own; and what is heavier than his class wears to begin with not before he learns to wear it.
local HEAVY, LEARNT = { WARRIOR = 4, PALADIN = 4, HUNTER = 3, SHAMAN = 3 }, 40
local BODY = { head = true, shoulders = true, chest = true, wrist = true, hands = true, waist = true, legs = true,
    feet = true }
function Kit.Meant(id)
    local needs, own = Kit.Needs(id)
    if (needs or 1) < 2 then needs = math.min(60, (own or 0) - 5) end
    if BODY[Kit.Place(id) or ""] and Kit.Sort(id) == HEAVY[Kit.Class() or ""] then needs = math.max(needs, LEARNT) end
    return needs
end

-- How good it is by its color: 2 green, 3 blue, 4 purple; nil until the game knows.
function Kit.Quality(id) return Number((Ask(C_Item and C_Item.GetItemQualityByID, id))) end

-- What he wears in one of his places, by the game's numbers for them; and the picture of an empty one, by its word for it.
local function Worn(slot) return Number((Ask(GetInventoryItemID, "player", slot))) end
Kit.Worn = Worn
function Kit.Empty(word)
    local ok, _, picture = pcall(C_PaperDollInfo and C_PaperDollInfo.GetInventorySlotInfo, word)
    return ok and Number(picture) or nil
end

-- What an item gives: { [the game's word for it, as "ITEM_MOD_STRENGTH_SHORT"] = how much }; nil until the game has it at
-- hand. Of one he wears (slot) it is that very one, for there may be several of a name, without its enchantment: the next
-- one can have that too. Of one that gives nothing, as an insignia, the game may tell nothing.
function Kit.Gives(id, slot)
    local link = slot and Text(Ask(GetInventoryItemLink, "player", slot))
    if not link then
        local ok, _, its = pcall(C_Item and C_Item.GetItemInfo, id)
        link = ok and Text(its) or nil
    end
    local gives = link and Ask(C_Item.GetItemStats, (link:gsub("(item:%d+):%-?%d*", "%1:", 1)))
    if type(gives) == "table" then return gives end
    return link and Kit.IsTold(id) and {} or nil
end

-- Whether what he wears in a place is enchanted, by the second number in its link; nil where there is nothing.
function Kit.IsEnchanted(slot)
    local link = Text(Ask(GetInventoryItemLink, "player", slot))
    local its = link and link:match("item:%d+:(%-?%d*)")
    return its and its ~= "" and its ~= "0"
end

-- How well he withstands the schools of magic, by the game's numbers for them, fire to arcane: { school, how much } each, of
-- those he does.
function Kit.Resists()
    local list = {}
    for school = 2, 6 do
        local ok, _, _, many = pcall(UnitResistance, "player", school)
        many = ok and Number(many) or 0
        if many > 0 then list[#list + 1] = { school, many } end
    end
    return list
end

-- What a vendor gives for one, in copper, 0 for nothing; nil until the game has it.
function Kit.Sells(id)
    local told = { pcall(C_Item and C_Item.GetItemInfo, id) }
    if told[1] and Text(told[2]) then return Number(told[12]) or 0 end
    Load(id)
    return nil
end

-- What a vendor takes for one, in gold, about: the game tells what he would give for it, which is a fifth of that, a fourth
-- for the older rings, necklaces, trinkets and what is held in the left hand.
local OLDER, FOURTH = 100000, { neck = true, ring = true, trinket = true, off = true }
function Kit.Gold(id)
    local gives = Kit.Sells(id) or 0
    if gives <= 0 then return nil end
    local times = id < OLDER and FOURTH[Kit.Place(id)] and not Kit.IsShield(id) and 4 or 5
    return math.max(1, math.floor(gives * times / 10000 + 0.5))
end

-- Whether he wears an item; whether he has it with him, worn or in his bags; and whether it is his at all, in the bank too.
function Kit.Wears(id)
    for slot = 1, 19 do
        if Worn(slot) == id then return true end
    end
    return false
end
function Kit.Carries(id) return (Number((Ask(C_Item and C_Item.GetItemCount, id))) or 0) > 0 or Kit.Wears(id) end
function Kit.Has(id) return (Game.Marks(id) or 0) > 0 or Kit.Wears(id) end

-- Where an item is worn, by the game's word for it ("INVTYPE_SHIELD"), and its kind among those, by the game's number; and
-- how good it is, by its level.
local kinds = {}                        -- [an item's number] = both, once they are known: they never change
local function Kind(id)
    local known = kinds[id or 0]
    if known then return known[1], known[2] end
    local ok, _, _, _, place, _, _, kind = pcall(C_Item and C_Item.GetItemInfoInstant, id)
    if not ok then return nil end
    place, kind = Text(place), Number(kind)
    if place then kinds[id] = { place, kind } end
    return place, kind
end
local function Level(id)
    local ok, _, _, _, level = pcall(C_Item and C_Item.GetItemInfo, id)
    return ok and Number(level) or 0
end

-- The place an item goes into, in the window's own words for them (both rings are "ring"); its kind among those of its sort,
-- by the game's number; whether it is a shield, and whether it takes both hands.
local PLACES = { INVTYPE_HEAD = "head", INVTYPE_NECK = "neck", INVTYPE_SHOULDER = "shoulders", INVTYPE_CLOAK = "cloak",
    INVTYPE_CHEST = "chest", INVTYPE_ROBE = "chest", INVTYPE_WRIST = "wrist", INVTYPE_HAND = "hands",
    INVTYPE_WAIST = "waist", INVTYPE_LEGS = "legs", INVTYPE_FEET = "feet", INVTYPE_FINGER = "ring",
    INVTYPE_TRINKET = "trinket", INVTYPE_WEAPON = "main", INVTYPE_WEAPONMAINHAND = "main", INVTYPE_2HWEAPON = "main",
    INVTYPE_WEAPONOFFHAND = "off", INVTYPE_SHIELD = "off", INVTYPE_HOLDABLE = "off", INVTYPE_RANGED = "ranged",
    INVTYPE_RANGEDRIGHT = "ranged", INVTYPE_THROWN = "ranged", INVTYPE_RELIC = "relic" }
function Kit.Place(id) return PLACES[(Kind(id)) or ""] end
function Kit.Into(id) return (Kind(id)) end             -- the same in the game's own word, "INVTYPE_SHIELD"
function Kit.Sort(id) return (select(2, Kind(id))) end
function Kit.IsShield(id) return (Kind(id)) == "INVTYPE_SHIELD" end
function Kit.IsBoth(id) return (Kind(id)) == "INVTYPE_2HWEAPON" end
-- Whether it can go into either hand; and whether a class can hold a weapon in the left one: those that all learn it, and
-- his own where the game says he can.
function Kit.IsEither(id) return (Kind(id)) == "INVTYPE_WEAPON" end
local DUAL = { WARRIOR = true, ROGUE = true, HUNTER = true }
function Kit.HasBoth(class) return DUAL[class] == true or class == Kit.Class() and Ask(CanDualWield) == true end

-- The weapons and shields he has with him and can use: { onehand, twohand, shield }, a list each of their numbers: what he
-- holds now before what is in his bags, and of that the best first. What is held for a trade is no weapon: a pick, a hammer,
-- a fishing pole.
local HANDS = { INVTYPE_WEAPON = "onehand", INVTYPE_WEAPONMAINHAND = "onehand", INVTYPE_2HWEAPON = "twohand",
    INVTYPE_SHIELD = "shield" }
local TOOLS = { [14] = true, [20] = true }
local MAIN, OFF, BAG = 1, 2, 3
local function Hand(id)
    local place, kind = Kind(id)
    return place and not TOOLS[kind] and HANDS[place] or nil
end
function Kit.Arms()
    local arms, seen = { onehand = {}, twohand = {}, shield = {} }, {}
    local function Take(id, where)
        local hand = id and not seen[id] and Hand(id)
        if not hand or Ask(C_PlayerInfo and C_PlayerInfo.CanUseItem, id) == false then return end
        seen[id] = { where = where, level = Level(id) }
        table.insert(arms[hand], id)
    end
    Take(Worn(16), MAIN)
    Take(Worn(17), OFF)
    for bag = 0, BAGS do
        for slot = 1, Number((Ask(C_Container and C_Container.GetContainerNumSlots, bag))) or 0 do
            Take(Number((Ask(C_Container.GetContainerItemID, bag, slot))), BAG)
        end
    end
    for _, list in pairs(arms) do
        table.sort(list, function(a, b)
            local one, other = seen[a], seen[b]
            if one.where ~= other.where then return one.where < other.where end
            if one.level ~= other.level then return one.level > other.level end
            return a < b
        end)
    end
    return arms
end

-- What he holds now, by the same words: { [onehand, twohand] = in his right hand, shield = in his left }; and whether the
-- weapon takes both his hands.
function Kit.Holds()
    local right, left, holds = Worn(16), Worn(17), {}
    local hand = right and Hand(right)
    if hand then holds[hand] = right end
    if left and Hand(left) == "shield" then holds.shield = left end
    return holds
end
function Kit.BothHands() return Kit.Holds().twohand ~= nil end

-- What he wears in either of the places for trinkets: the first one, or the second.
function Kit.Trinket(number) return Worn(12 + number) end

-- The ability he shoots or throws with, for what he wears for that, by the game's kinds of weapons: a bow, a gun, a throwing
-- weapon, a crossbow; nil for none.
local SHOOTS = { [2] = 2480, [3] = 7918, [16] = 2764, [18] = 7919 }
function Kit.Shoots()
    local id = Worn(18)
    return id and SHOOTS[select(2, Kind(id)) or 0] or nil
end

-- The game's word for shields, as its macros ask for one worn: the sixth kind of its fourth, the armor.
function Kit.Shields() return Text(Ask(C_Item and C_Item.GetItemSubClassInfo, 4, 6)) or "Shields" end

------------------------------------------------------------------ macros

-- The macros there are: { number, name, body (its lines all ending alike, the last one not at all), own (this character's) }
-- each.
function Kit.Macros()
    local list, general, own = {}, Ask(GetNumMacros)
    for _, from in ipairs({ 0, GENERAL }) do
        for number = from + 1, from + (Number(from == 0 and general or own) or 0) do
            local name, _, body = Ask(GetMacroInfo, number)
            body = (Text(body) or ""):gsub("\r\n?", "\n"):gsub("\n+$", "")
            list[#list + 1] = { number = number, name = Text(name) or "", body = body, own = from > 0 }
        end
    end
    return list
end

-- The number of the one with a name and a text; where it has another text by now, of the only one with that name.
function Kit.Named(name, body)
    local number, many = nil, 0
    for _, its in ipairs(Kit.Macros()) do
        if its.name == name then
            if its.body == body then return its.number end
            number, many = its.number, many + 1
        end
    end
    return many == 1 and number or nil
end

-- How many more there is room for: in all, of this character's own, and of all characters.
function Kit.Room()
    local general, own = Ask(GetNumMacros)
    general, own = GENERAL - (Number(general) or 0), OWN - (Number(own) or 0)
    return own + general, own, general
end

-- A new one, of this character's own, or of all characters where he has no room left; its number, or nil and whether that is
-- because there is none for either. The game sorts them by name, so any other's may be another one after this.
function Kit.Make(name, icon, body)
    local room, own = Kit.Room()
    if room <= 0 then return nil, true end
    return Number((Ask(CreateMacro, name, icon, body, own > 0))), false
end
function Kit.IsOwn(number) return number > GENERAL end
function Kit.Change(number, body) return Number((Ask(EditMacro, number, nil, nil, body))) end
function Kit.Delete(number) Ask(DeleteMacro, number) end

-- Into the hand of the pointer, to be put on an action bar.
function Kit.Take(number) Ask(PickupMacro, number) end

-- A refusal, in the red line the game has for them.
function Kit.Refuse(words)
    if UIErrorsFrame then UIErrorsFrame:AddMessage(words, 1, 0.1, 0.1, 1) end
end

------------------------------------------------------------------ a vendor's prices

-- What the vendor the player stands at asks for his goods, those that cost honor: { id, honor, marks (the item's number),
-- many } each; none with a price the game has yet to ask for a part of. And those that cost gold alone: { id, honor = 0,
-- gold }, in copper.
function Kit.Goods()
    local goods = {}
    for number = 1, Number((Ask(GetMerchantNumItems))) or 0 do
        local its = { id = Number((Ask(GetMerchantItemID, number))), honor = 0 }
        -- The parts there are, by the game's count or their pictures, and those it has the link of.
        local there, seen, read = Number((Ask(GetMerchantItemCostInfo, number))) or 0, 0, 0
        for part = 1, COSTS do
            local picture, many, link = Ask(GetMerchantItemCostItem, number, part)
            many, link = Number(many) or 0, Text(link) or ""
            seen, read = seen + (picture and 1 or 0), read + (link ~= "" and 1 or 0)
            local currency, item = tonumber(link:match("currency:(%d+)")), tonumber(link:match("item:(%d+)"))
            if currency == Game.HONOR then
                its.honor = its.honor + many
            elseif item then
                its.marks, its.many = item, many
            end
        end
        if there == 0 and seen == 0 then
            local info = Ask(C_MerchantFrame and C_MerchantFrame.GetItemInfo, number)
            its.gold = type(info) == "table" and Number(info.price) or 0
        end
        local told = its.id and read >= math.max(there, seen)
        if told and (its.honor > 0 or (its.gold or 0) > 0) then goods[#goods + 1] = its end
    end
    return goods
end

-- What is looked for, on the pages that have a field for it. A text in small letters, with one space before each word and
-- nothing else between them; and whether each of the words is in a text, where a word of that begins: "sh" is in Shout and
-- not in Crush. In a language with other letters than these, which may write without spaces, it may be anywhere.
function Kit.Plain(text) return " " .. (text:lower():gsub("[%s%p]+", " ")) end
function Kit.HasWords(text, words)
    text = Kit.Plain(text)
    for word in Kit.Plain(words):gmatch("%S+") do
        if not text:find(word:find("[\128-\255]") and word or " " .. word, 1, true) then return false end
    end
    return true
end

-- Whether an item is a necklace.
function Kit.IsNeck(id) return (Kind(id)) == "INVTYPE_NECK" end
