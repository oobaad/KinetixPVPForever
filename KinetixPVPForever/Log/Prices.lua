local _, ns = ...

-- What the vendors ask for their goods, kept as he stands at one, for the page Gear to tell (char.prices, char.neck): for
-- the gear that is sold for honor, and for what the battlegrounds' quartermasters sell for gold. Until then the page has
-- what is known of their prices from elsewhere (HonorGear.lua).

local Prices = {}
ns.Prices = Prices
local Game, Character = ns.Game, ns.Character
local Ask, Text, Number = Game.Ask, Game.Text, ns.Number

local COSTS = 3                                     -- so many kinds of things a vendor may ask for one
-- Those goods lie between these numbers, the first and the last of each lot. Which of them there are for whom is told in the
-- window's lists (HonorGear.lua, ReputationGear.lua): a piece that is new there needs its number to be in one of these.
local HONOR = { { 272452, 272497 }, { 272548, 272745 }, { 272794, 272859 }, { 273324, 273388 }, { 273443, 273450 },
    { 274176, 274259 }, { 274444, 274445 }, { 275229, 275244 }, { 275437, 275437 }, { 278157, 278158 }, { 278468, 278469 } }
local GOLD = { { 19083, 19108 }, { 19308, 19325 }, { 19510, 19597 }, { 20041, 20220 }, { 20425, 20444 }, { 21115, 21120 },
    { 21563, 21563 }, { 22651, 22753 }, { 271907, 271959 }, { 272063, 272108 }, { 272957, 272958 } }
-- Whether the price of a thing is kept; gold: where a vendor asks for gold alone.
function Prices.Kept(id, gold)
    for _, lot in ipairs(gold and GOLD or HONOR) do
        if id >= lot[1] and id <= lot[2] then return true end
    end
    return false
end

-- What the vendor he stands at asks for his goods, those that cost honor: { id, honor, marks (the item's number), many }
-- each; none with a price the game has yet to ask for a part of. And those that cost gold alone: { id, honor = 0, gold }, in
-- copper.
local function Goods()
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

local function Read()
    local char, goods = ns.char, Goods()
    if not (char and goods[1]) then return end
    for _, its in ipairs(goods) do
        -- The necklaces' numbers are not known beforehand.
        local neck = its.honor > 0 and Character.Into(its.id) == "INVTYPE_NECK"
        if neck then char.neck[its.id] = true end
        if its.honor > 0 and (neck or Prices.Kept(its.id)) then
            char.prices[its.id] = { honor = its.honor, marks = its.marks, many = its.many }
        elseif its.honor == 0 and Prices.Kept(its.id, true) then
            char.prices[its.id] = { gold = its.gold }
        end
    end
    ns.Changed()
end

-- What the game has yet to ask for comes a little later, as long as he stands there.
local at = false
ns.On({ "MERCHANT_SHOW", "MERCHANT_UPDATE", "MERCHANT_CLOSED", "GET_ITEM_INFO_RECEIVED", "ITEM_DATA_LOAD_RESULT" },
    function(event)
        if event == "MERCHANT_SHOW" or event == "MERCHANT_CLOSED" then at = event == "MERCHANT_SHOW" end
        if at then ns.Soon(Read) end
    end)
