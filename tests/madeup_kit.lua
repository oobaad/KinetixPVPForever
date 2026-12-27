-- What the made-up game (madeup_game.lua) tells of what the character fights with: his class, the abilities he knows, what
-- he wears and carries, the game's own macros, a vendor's goods, its statistics and the week's Call to Arms. The names and
-- pictures are the client's own (things.lua).
-- In the made-up game's figures (w.game): class; knows: { [an ability's number] = true }, all of them by default, but
-- for what belongs to other races; forms: a druid's, by the abilities' numbers, in the game's order; words: { [the number of
-- a rank] = the game's word for that }, rankword: its word for ranks; worn: {
-- [slot] = item }; bags: the items in the backpack, a list; pockets: those in the bags beside it, { [bag] = a list }, the
-- fifth the bank's first; useless: { [item] = true }, what he can not use; macros: { general = { ... }, own = { ... } }, each {
-- name, icon, body }; goods: what the vendor has, { id, { currency or item, its number, how many }, ... } each, late = true in
-- a part whose link the game has yet to ask for, "all": nor has it its picture; stats: { [number] = what the game's page of
-- statistics shows }; call: the number one queues for, of the battleground the game says has the week's Call to Arms (the
-- game in Forever never does); realm: how many hours the realm's clock is from London's (madeup_game.lua's calendar; none
-- by default); topNeed: the threshold the game tells at the highest rank (none by default); strange: { [item] =
-- true }, items whose names the game has yet to ask for; shields: its word for them; tryOn: what a try of an item comes to (0
-- by default, "error": the call fails), or { [item] = that }; says: { [an ability's number] = what the game says it does };
-- mumbles: it has those words only some time after it was asked for them (w.spoken()); gold: his own; gains: { [item] = { [the
-- game's word for a stat] = how much } } over what gear_things.lua has, false for an item the game has nothing on; charms: {
-- [slot] = the number of an enchantment on what he wears there }; suffixes: { [slot] = the number of its random suffix }.
-- It notes: w.held (the macro in the pointer's hand), w.gone (the names of the macros deleted), w.errors (the red lines) and
-- w.red (the last one's color), w.chat (what was put into the chat box), actor.wears (what the figure was given, in order,
-- "-17" a hand emptied) and actor.given (the last of it, as it was asked for).

local THINGS = dofile("tests/things.lua")
local GEAR = dofile("tests/gear_things.lua")
for _, its in pairs(GEAR) do
    local gives = {}
    for word, many in pairs(its[5]) do
        gives[word == "ARMOR" and "RESISTANCE0_NAME" or "ITEM_MOD_" .. word .. "_SHORT"] = many
    end
    its[5] = gives
end
-- And the pieces the ways up on that page name (path_things.lua), and what dungeons and raids have (drop_things.lua), where
-- these two have not got them.
for _, file in ipairs({ "path", "drop" }) do
    for id, its in pairs(dofile("tests/" .. file .. "_things.lua")) do
        local gives = {}
        for word, many in pairs(its[10]) do gives[word == "ARMOR" and "RESISTANCE0_NAME" or "ITEM_MOD_" .. word .. "_SHORT"] = many end
        THINGS.items[id] = THINGS.items[id] or { its[1], its[2], its[3], its[4], its[5], its[6], its[7] }
        GEAR[id] = GEAR[id] or { its[7], its[6], its[8], its[9], gives }
    end
end
local CLASSES = { WARRIOR = "Warrior", ROGUE = "Rogue", MAGE = "Mage", WARLOCK = "Warlock", HUNTER = "Hunter", PRIEST = "Priest",
    DRUID = "Druid", PALADIN = "Paladin", SHAMAN = "Shaman" }
local QUEUES = { { 1, "Alterac Valley" }, { 2, "Warsong Gulch" }, { 3, "Arathi Basin" }, { 1157, "Darkspear Islands" } }
local GENERAL, OWN = 120, 30

return function(w, env, g, actors)
    g.class, g.worn, g.bags = g.class or "WARRIOR", g.worn or {}, g.bags or {}
    g.macros, g.stats = g.macros or { general = {}, own = {} }, g.stats or {}
    g.strange, g.goods, g.useless, g.pockets = g.strange or {}, g.goods or {}, g.useless or {}, g.pockets or {}
    g.says, w.saying = g.says or {}, {}
    w.errors, w.chat = {}, {}

    env.UnitClass = function(unit) if unit == "player" then return CLASSES[g.class], g.class, 1 end end
    -- Whether he can hold a weapon in either hand (both): else as those classes learn it, by his level.
    local EITHER = { WARRIOR = 20, HUNTER = 20, ROGUE = 10 }
    env.CanDualWield = function()
        if g.both ~= nil then return g.both end
        return EITHER[g.class] ~= nil and (g.level or 60) >= EITHER[g.class]
    end

    ------------------------------------------------------------------ abilities

    -- Other ranks of an ability, by their numbers: the number things.lua has it under. low: those lower than his highest, or
    -- not learned yet.
    g.ranks, g.low = g.ranks or {}, g.low or {}
    local function Spell(id) return THINGS.spells[g.ranks[id] or id] end
    local byName = {}
    for id, its in pairs(THINGS.spells) do
        byName[its[1]] = byName[its[1]] or {}
        table.insert(byName[its[1]], id)
    end
    for _, ids in pairs(byName) do table.sort(ids) end
    local function Highest(name)
        for id in pairs(g.ranks) do if Spell(id)[1] == name and not g.low[id] then return id end end
        for _, id in ipairs(byName[name] or {}) do if not g.low[id] then return id end end
    end
    -- What belongs to a race nobody else has, though he knows all else.
    local RACES = { Orc = { 20572, 1299026 }, Troll = { 20554, 1260270 }, Scourge = { 7744, 20577 }, Tauren = { 20549, 20552 },
        Human = { 20600, 1259718 }, Dwarf = { 20594 }, NightElf = { 20580, 1259799 }, Gnome = { 20589, 1259812 },
        Skyborne = { 1259416, 1259686, 1259705 } }
    local races = {}
    for race, ids in pairs(RACES) do
        for _, id in ipairs(ids) do races[id] = race end
    end
    local function Knows(id)
        if g.knows and rawget(g.knows, id) then return true end
        return (races[id] or g.race) == g.race and (g.knows == nil or g.knows[id] == true)
    end
    env.C_Spell = {
        GetSpellName = function(id)
            if type(id) ~= "number" then error("an ability is asked for by its number") end
            return Spell(id) and Spell(id)[1] or nil
        end,
        -- The word for its rank, in the game's language; none before it has it at hand.
        GetSpellSubtext = function(id)
            local rank = g.words and g.words[id]
            return rank or ""
        end,
        GetSpellTexture = function(id) return Spell(id) and Spell(id)[2] or nil end,
        -- What it does, in the game's words: nothing until it has them at hand, which it tells of.
        GetSpellDescription = function(id)
            if g.mumbles and not w.saying[id] then
                w.saying[id] = false
                return ""
            end
            return g.says[id] or ""
        end,
        -- By its name only what he has learned.
        GetSpellInfo = function(which)
            local id = type(which) == "string" and Highest(which) or which
            if type(which) == "string" and not (id and Knows(id)) then return nil end
            return Spell(id) and { name = Spell(id)[1], spellID = id, iconID = Spell(id)[2] } or nil
        end,
    }
    -- The forms he has, as the game numbers them (g.forms, by the abilities' numbers).
    env.GetNumShapeshiftForms = function() return #(g.forms or {}) end
    env.GetShapeshiftFormInfo = function(number)
        local id = (g.forms or {})[number]
        if id then return 136116, false, true, id end
    end

    env.RANK = g.rankword or "Rank"
    env.C_SpellBook = { IsSpellKnown = function(id) return Knows(id) end }
    -- The words asked for come; how many.
    function w.spoken()
        local many = 0
        for id, there in pairs(w.saying) do
            if not there then
                w.saying[id], many = true, many + 1
                w.fire("SPELL_TEXT_UPDATE", id)
            end
        end
        return many
    end

    ------------------------------------------------------------------ items

    local Items = env.C_Item
    local function Item(which) return tonumber(which) or tonumber(tostring(which):match("item:(%d+)")) end
    local function Link(id) return THINGS.items[id] and ("|cffffffff|Hitem:%d::::::::60:::::|h[%s]|h|r"):format(id, THINGS.items[id][1]) end
    function Items.GetItemNameByID(id) return not g.strange[id] and THINGS.items[id] and THINGS.items[id][1] or nil end
    function Items.GetItemIconByID(id) return THINGS.items[id] and THINGS.items[id][2] or nil end
    function Items.GetItemInfoInstant(which)
        local id = Item(which)
        local its = THINGS.items[id]
        if its then return id, "Armor", "Plate", its[3], its[2], its[4], its[5] end
    end
    -- Its level by its number here, so that a later one is a better one.
    function Items.GetItemInfo(which)
        local id = Item(which)
        local its, gear = not g.strange[id] and THINGS.items[id], GEAR[id]
        if its then
            return its[1], Link(id), gear and gear[1] or its[7], id % 1000, its[6] or 0, "Armor", "Plate", 1, its[3], its[2], gear and gear[4] or 0,
                its[4], its[5]
        end
    end
    function Items.GetItemQualityByID(which)
        local id = Item(which)
        return not g.strange[id] and THINGS.items[id] and (GEAR[id] and GEAR[id][1] or THINGS.items[id][7]) or nil
    end
    -- What one gives, by its link, nothing at all of one that gives nothing; an enchantment on it would count as well.
    function Items.GetItemStats(link)
        if type(link) ~= "string" or not link:find("item:%d+") then error("an item's link is asked for") end
        local id = Item(link)
        local its = g.gains and g.gains[id]
        if g.strange[id] or not THINGS.items[id] then return nil end
        local gives = {}
        for key, many in pairs(its or GEAR[id] and GEAR[id][5] or {}) do gives[key] = many end
        if link:match("item:%d+:(%d+)") then gives.ITEM_MOD_STRENGTH_SHORT = (gives.ITEM_MOD_STRENGTH_SHORT or 0) + 1000 end
        if next(gives) == nil then return end
        return gives
    end
    env.GetInventoryItemLink = function(unit, slot)
        local id = unit == "player" and g.worn[slot]
        if not id or g.strange[id] then return nil end
        local link = Link(id):gsub("(item:%d+):", "%1:" .. (g.charms and g.charms[slot] or ""), 1)
        -- A random suffix ("of the Bear") stands in the seventh place after the item's number.
        local suffix = g.suffixes and g.suffixes[slot]
        if suffix then link = link:gsub("(item:%d+:[^:]*:[^:]*:[^:]*:[^:]*:[^:]*:)", "%1" .. suffix, 1) end
        return link
    end
    -- The places he wears things in, and the pictures of the empty ones.
    local PLACES = { HEADSLOT = { 1, 136516 }, NECKSLOT = { 2, 136519 }, SHOULDERSLOT = { 3, 136526 }, BACKSLOT = { 15, 136512 },
        CHESTSLOT = { 5, 136512 }, WRISTSLOT = { 9, 136530 }, MAINHANDSLOT = { 16, 136518 }, SECONDARYHANDSLOT = { 17, 136524 },
        RANGEDSLOT = { 18, 136520 }, HANDSSLOT = { 10, 136515 }, WAISTSLOT = { 6, 136529 }, LEGSSLOT = { 7, 136517 },
        FEETSLOT = { 8, 136513 }, FINGER0SLOT = { 11, 136514 }, FINGER1SLOT = { 12, 136514 }, TRINKET0SLOT = { 13, 136528 },
        TRINKET1SLOT = { 14, 136528 } }
    env.C_PaperDollInfo = { GetInventorySlotInfo = function(word)
        local its = PLACES[word] or error("no such place: " .. tostring(word))
        return its[1], its[2], false
    end }
    env.GetMoney = function() return math.floor((g.gold or 0) * 10000 + 0.5) end
    for key, word in pairs({ ITEM_MOD_STRENGTH_SHORT = "Strength", ITEM_MOD_AGILITY_SHORT = "Agility",
        ITEM_MOD_INTELLECT_SHORT = "Intellect", ITEM_MOD_SPIRIT_SHORT = "Spirit", ITEM_MOD_STAMINA_SHORT = "Stamina",
        ITEM_MOD_HIT_RATING_SHORT = "Hit", ITEM_MOD_CRIT_RATING_SHORT = "Critical Strike", ITEM_MOD_DODGE_RATING_SHORT = "Dodge",
        ITEM_MOD_EXPERTISE_RATING_SHORT = "Expertise", ITEM_MOD_HASTE_RATING_SHORT = "Haste",
        ITEM_MOD_ATTACK_POWER_SHORT = "Attack Power", ITEM_MOD_SPELL_POWER_SHORT = "Spell Power", RESISTANCE0_NAME = "Armor",
        ITEM_MOD_SPELL_HEALING_DONE_SHORT = "Spell Healing", ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = "Spell Damage",
        ITEM_MOD_MANA_REGENERATION_SHORT = "Mana Regeneration per 5 sec", ITEM_MOD_EXTRA_ARMOR_SHORT = "Bonus Armor",
        ITEM_MOD_SPELL_PENETRATION_SHORT = "Spell Piercing", ITEM_MOD_DAMAGE_PER_SECOND_SHORT = "damage per second",
        ITEM_MOD_DEFENSE_SKILL_RATING_SHORT = "Defense", ITEM_MOD_PARRY_RATING_SHORT = "Parry", ITEM_MOD_BLOCK_RATING_SHORT = "Block",
        ITEM_MOD_BLOCK_VALUE_SHORT = "Block Value", ITEM_MOD_HEALTH_REGENERATION_SHORT = "Health Regeneration",
        ITEM_MOD_RANGED_ATTACK_POWER_SHORT = "Ranged Attack Power", ITEM_MOD_FERAL_ATTACK_POWER_SHORT = "Attack Power In Forms",
        ITEM_MOD_HOLY_DAMAGE_DONE_SHORT = "Holy Damage", ITEM_MOD_FIRE_DAMAGE_DONE_SHORT = "Fire Damage",
        ITEM_MOD_NATURE_DAMAGE_DONE_SHORT = "Nature Damage", ITEM_MOD_FROST_DAMAGE_DONE_SHORT = "Frost Damage",
        ITEM_MOD_SHADOW_DAMAGE_DONE_SHORT = "Shadow Damage", ITEM_MOD_ARCANE_DAMAGE_DONE_SHORT = "Arcane Damage" }) do
        env[key] = word
    end
    function Items.GetItemSubClassInfo(class, sub)
        if g.shields == false then error("no such kinds") end
        return class == 4 and sub == 6 and (g.shields or "Shields") or nil
    end
    function Items.RequestLoadItemDataByID(id)
        w.wanted = w.wanted or {}
        w.wanted[#w.wanted + 1] = id
    end
    -- The names asked for come.
    function w.named()
        local wanted = w.wanted or {}
        w.wanted = {}
        for _, id in ipairs(wanted) do
            g.strange[id] = nil
            w.fire(w.quiet and "ITEM_DATA_LOAD_RESULT" or "GET_ITEM_INFO_RECEIVED", id, true)
        end
        return #wanted
    end
    local Counted = Items.GetItemCount
    function Items.GetItemCount(id, bank)
        local many = Counted(id, bank)
        for _, its in ipairs(g.bags) do many = many + (its == id and 1 or 0) end
        for bag, list in pairs(g.pockets) do
            for _, its in ipairs((bag < 5 or bank) and list or {}) do many = many + (its == id and 1 or 0) end
        end
        for _, its in pairs(g.worn) do many = many + (its == id and 1 or 0) end
        return many
    end
    env.C_PlayerInfo = env.C_PlayerInfo or {}
    function env.C_PlayerInfo.CanUseItem(id) return not g.useless[id] end
    -- An item's own tooltip begins with its name.
    local tip = env.GameTooltip
    local Item_ = tip.SetItemByID
    function tip.SetItemByID(self, id)
        Item_(self, id)
        self:AddLine(Items.GetItemNameByID(id) or "Retrieving item information", 1, 1, 1)
    end
    -- That of what he wears in one of his places, which has more to tell of it.
    function tip.SetInventoryItem(self, unit, slot)
        if unit ~= "player" or not g.worn[slot] then error("nothing is worn there") end
        self:SetItemByID(g.worn[slot])
        self:AddLine("Durability", 1, 1, 1)
    end
    env.GetInventoryItemID = function(unit, slot) return unit == "player" and g.worn[slot] or nil end
    env.C_Container = {
        GetContainerNumSlots = function(bag) return bag == 0 and 16 or #(g.pockets[bag] or {}) end,
        GetContainerItemID = function(bag, slot) return (bag == 0 and g.bags or g.pockets[bag] or {})[slot] end,
    }

    ------------------------------------------------------------------ macros

    -- Kept by their names; a new one or a new name moves those after it. In a fight the game refuses all of it.
    local function Both(number)
        if number > GENERAL then return g.macros.own, number - GENERAL, GENERAL end
        return g.macros.general, number, 0
    end
    local function Free() if env.InCombatLockdown() then error("blocked in a fight") end end
    local function Sorted(list, its, first)
        table.sort(list, function(a, b) return a.name:lower() < b.name:lower() end)
        for i, one in ipairs(list) do if one == its then return first + i end end
    end
    -- unread: the game has not got its list of macros at hand (yet).
    env.GetNumMacros = function() return g.unread and 0 or #g.macros.general, g.unread and 0 or #g.macros.own end
    env.GetMacroInfo = function(number)
        local list, at = Both(number)
        local its = list[at]
        if its then return its.name, its.icon, its.body end
    end
    env.CreateMacro = function(name, icon, body, own)
        Free()
        if type(name) ~= "string" or name == "" then error("no name specified") end
        if #name > 16 then error("the game would cut this name: " .. name) end
        if type(icon) ~= "number" then error("no picture") end
        if #body > 255 then error("too long a macro") end
        local list, most = own and g.macros.own or g.macros.general, own and OWN or GENERAL
        if #list >= most then error("already have " .. most .. " macros") end
        local its = { name = name, icon = icon, body = body }
        list[#list + 1] = its
        local number = Sorted(list, its, own and GENERAL or 0)
        w.fire("UPDATE_MACROS")
        return number
    end
    env.EditMacro = function(number, name, icon, body)
        Free()
        local list, at, first = Both(number)
        local its = list[at] or error("no such macro: " .. tostring(number))
        its.name, its.icon, its.body = name or its.name, icon or its.icon, body or its.body
        local now = Sorted(list, its, first)
        w.fire("UPDATE_MACROS")
        return now
    end
    env.DeleteMacro = function(number)
        Free()
        local list, at = Both(number)
        if not list[at] then error("no such macro: " .. tostring(number)) end
        w.gone = w.gone or {}
        w.gone[#w.gone + 1] = table.remove(list, at).name
        w.fire("UPDATE_MACROS")
    end
    env.PickupMacro = function(number)
        Free()
        local list, at = Both(number)
        w.held = list[at] or error("no such macro: " .. tostring(number))
    end
    env.UIErrorsFrame = { AddMessage = function(_, words, ...) w.errors[#w.errors + 1], w.red = words, table.concat({ ... }, " ") end }
    env.ERR_NOT_IN_COMBAT = "You can't do that while in combat"
    env.HideUIPanel = function(frame) frame:Hide() end

    ------------------------------------------------------------------ the chat

    w.typing = false
    env.IsModifiedClick = function(what) return what == "CHATLINK" and w.shift == true end
    env.ChatFrameUtil = {
        GetActiveWindow = function()
            return w.typing and { Insert = function(_, words) w.chat[#w.chat + 1] = words end } or nil
        end,
        OpenChat = function(words)
            w.typing = true
            w.chat[#w.chat + 1] = "opened: " .. words
        end,
        SendTell = function(name)
            w.typing = true
            w.chat[#w.chat + 1] = "opened: /w " .. name .. ": "
        end,
        SendTellWithMessage = function(name, words)
            w.typing = true
            w.chat[#w.chat + 1] = "opened: /w " .. name .. ": " .. words
        end,
    }
    -- The small menu at the pointer: w.menu, { owner, title, buttons: { words, Do, on } each } while it is open; its words,
    -- "Zulgar Madeup: Whisper, Invite", one that can not be clicked in brackets; and a click on one of them.
    env.MenuUtil = {
        CreateContextMenu = function(owner, Fill)
            if type(owner) ~= "table" or not owner.kind then error("a menu belongs to a frame") end
            local menu = { owner = owner, buttons = {} }
            Fill(owner, {
                CreateTitle = function(_, words) menu.title = words end,
                CreateButton = function(_, words, Do)
                    local button = { words = words, Do = Do, on = true }
                    menu.buttons[#menu.buttons + 1] = button
                    function button.SetEnabled(its, on) its.on = on == true end
                    return button
                end,
            })
            w.menu = menu
        end,
    }
    function w.menuWords()
        if not w.menu then return "none" end
        local words = {}
        for i, its in ipairs(w.menu.buttons) do words[i] = its.on and its.words or "(" .. its.words .. ")" end
        return w.menu.title .. ": " .. table.concat(words, ", ")
    end
    function w.chooses(words)
        for _, its in ipairs(w.menu and w.menu.buttons or {}) do
            if its.words == words and its.on then
                w.menu = nil
                its.Do()
                return true
            end
        end
        return false
    end

    ------------------------------------------------------------------ a vendor

    local function Cost(number, part) return (g.goods[number] or error("no such goods"))[part + 1] end
    env.GetMerchantNumItems = function() return w.shop and #g.goods or 0 end
    -- He stands at the vendor, or no longer.
    function w.trade(on)
        w.shop = on
        w.fire(on and "MERCHANT_SHOW" or "MERCHANT_CLOSED")
        w.pass(0.1)
    end
    env.GetMerchantItemID = function(number) return g.goods[number] and g.goods[number][1] end
    env.GetMerchantItemCostInfo = function(number) return #(g.goods[number] or {}) - 1 end
    -- What one takes in coin (goods with gold = so much copper).
    env.C_MerchantFrame = { GetItemInfo = function(number)
        local its = w.shop and g.goods[number]
        return its and { name = "", price = its.gold or 0, stackCount = 1, numAvailable = -1, isPurchasable = true } or nil
    end }
    env.GetMerchantItemCostItem = function(number, part)
        local its = Cost(number, part)
        if not its or its.late == "all" then return nil, 0 end
        if its[1] == "currency" then return 1, its[3], ("|cffffffff|Hcurrency:%d:0|h[Honor]|h|r"):format(its[2]), "Honor" end
        return 1, its[3], not its.late and ("|cffffffff|Hitem:%d::::::::60:::::|h[Mark of Honor]|h|r"):format(its[2]) or nil, nil
    end

    ------------------------------------------------------------------ the statistics and the Call to Arms

    local Played = env.GetStatistic
    env.GetStatistic = function(id)
        local words = Played(id)
        return words ~= "--" and words or g.stats[id] or "--"
    end
    env.GetNumBattlegroundTypes = function() return #QUEUES end
    env.C_PvP.GetBattlegroundInfo = function(number)
        local its = QUEUES[number]
        if not its then return nil end
        return { name = its[2], battlegroundID = its[1], isHoliday = g.call == its[1], isRandom = false, canEnter = true,
            hasRandomWinToday = false, icon = 136000 }
    end

    ------------------------------------------------------------------ what is tried on

    env.Enum.ItemTryOnReason = { Success = 0, WrongRace = 1, NotEquippable = 2, DataPending = 3 }
    local Model = actors.SetModelByUnit
    function actors.SetModelByUnit(self, ...)
        self.wears = {}
        return Model(self, ...)
    end
    local Other = actors.SetModelByCreatureDisplayID
    function actors.SetModelByCreatureDisplayID(self, ...)
        self.wears = {}
        return Other(self, ...)
    end
    function actors.UndressSlot(self, slot) self.wears[#self.wears + 1] = "-" .. slot end
    function actors.TryOn(self, which, hand)
        local id = Item(which) or error("nothing to try on")
        self.given = which
        if hand ~= nil and hand ~= "MAINHANDSLOT" and hand ~= "SECONDARYHANDSLOT" then error("no such hand: " .. tostring(hand)) end
        if g.strange[id] then return 3 end
        local told = type(g.tryOn) == "table" and g.tryOn[id] or type(g.tryOn) ~= "table" and g.tryOn or 0
        if told == "error" then error("not for an addon to do") end
        if told == 0 then self.wears[#self.wears + 1] = id .. (hand and " " .. hand or "") end
        return told
    end
end
