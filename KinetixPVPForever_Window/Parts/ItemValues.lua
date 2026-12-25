local _, ns = ...
if not ns.NAME then return end

-- What a piece of gear takes, and what it gives, as the page Gear and the pages with things to buy show it.

local ItemValues = {}
ns.ItemValues = ItemValues
local Look, Art, Game, Character = ns.Look, ns.Art, ns.Game, ns.Character
local GREEN, RED = Look.GREEN, Look.RED

------------------------------------------------------------------ what it takes

-- A part's picture, as a piece of the game's art or a file, and its figure or word, or what the part itself says it is;
-- full: how much of it he has, too; bare: honor by its figure alone.
local function Shown(part, full, bare)
    if not part.need then return nil end
    local figure = ns.Thousands(part.need)
    local both = full and not part.enough and ("%s/%s"):format(ns.Thousands(part.have), figure) or figure
    if part.what == "honor" then return not bare and Art.Side().crest or nil, nil, figure end
    if part.what == "marks" then return nil, Art.Face(part.key).marks, both end
    if part.what == "rank" then return Art.Emblem(part.need), nil, figure end
    if part.what == "gold" then return nil, nil, Look.Gold(part.need * 10000) end
    if part.what == "item" then return nil, Character.ItemIcon(part.id) or Look.UNKNOWN, part.need > 1 and both or nil end
    if part.what == "standing" then return nil, nil, Game.StandingName(part.need) or "" end
    if part.what == "level" then return nil, nil, ns.W.AT_LEVEL:format(part.need) end
    return nil, nil, part.what == "quest" and ns.W.QUEST or ns.W.CHEST
end
local function Face(part, full, bare)
    local crest, file, words = Shown(part, full, bare)
    return crest, file, part.say or words
end

-- What a piece takes, in one line: each part's picture and its figure, bright where he has that much; the rank always. Put(
-- takes, side, x, y, full): from its left or its right end on, or about its middle. How wide it is.
function ItemValues.Price(parent, size, bare)
    local price, parts = {}, {}
    price.parts = parts
    local half, apart = size * 0.56, size * 0.75
    local function Part(i)
        parts[i] = parts[i] or { icon = Look.Picture(parent, nil, "ARTWORK"), figure = Look.Write(parent, size, Look.CREAM) }
        return parts[i]
    end
    function price.Put(takes, side, x, y, full)
        local long, at = {}, x
        local whole = 0
        for i, its in ipairs(takes) do
            local part, crest, file, words = Part(i), Face(its, full, bare)
            part.figure:SetShown(words ~= nil)
            long[i] = (words and Look.Say(part.figure, words, "LEFT", 0, 0) or 0) + ((crest or file) and 2 * half or 0)
                + (words and (crest or file) and 3 or 0)
            whole = whole + long[i] + (i > 1 and apart or 0)
        end
        if side ~= "LEFT" then at = x - (side == "RIGHT" and whole or whole / 2) end
        for i, its in ipairs(takes) do
            local part, crest, file, words = parts[i], Face(its, full, bare)
            local bright = its.enough or its.what == "rank"
            local tone = bright and Look.CREAM or Look.GRAY
            part.icon:Hide()
            if crest then Look.Cut(part.icon, crest) elseif file then Look.Icon(part.icon, file) end
            Look.Around(part.icon, at + half, y, crest and half * 1.12 or half)
            Look.Tint(part.icon, Look.WHITE, bright and 1 or 0.7)
            if words then
                Look.Say(part.figure, words, "LEFT", at + ((crest or file) and 2 * half + 3 or 0), y)
                part.figure:SetTextColor(tone[1], tone[2], tone[3])
            end
            at = at + long[i] + apart
        end
        for i = #takes + 1, #parts do
            parts[i].icon:Hide()
            parts[i].figure:Hide()
        end
        return whole
    end
    function price.Hide() price.Put(ns.EMPTY, "LEFT", 0, 0) end
    return price
end

------------------------------------------------------------------ what it gives

-- The order of what an item gives: the damage of a weapon, then these, all else by its name, and its armor last.
local DAMAGE, ARMOR = "ITEM_MOD_DAMAGE_PER_SECOND_SHORT", "RESISTANCE0_NAME"
local FIRST = { DAMAGE, "ITEM_MOD_STRENGTH_SHORT", "ITEM_MOD_AGILITY_SHORT", "ITEM_MOD_INTELLECT_SHORT",
    "ITEM_MOD_STAMINA_SHORT", "ITEM_MOD_SPIRIT_SHORT", "ITEM_MOD_ATTACK_POWER_SHORT", "ITEM_MOD_SPELL_POWER_SHORT",
    "ITEM_MOD_CRIT_RATING_SHORT", "ITEM_MOD_HIT_RATING_SHORT" }
local LAST = 99
local PLACE = { [ARMOR] = LAST, ITEM_MOD_EXTRA_ARMOR_SHORT = LAST }
for i, key in ipairs(FIRST) do PLACE[key] = i end

-- What one item, or several, give more or less than others: { word, more (below nothing for less) } each, the first ones
-- first. Each list: items as { id, slot (where he wears it) }. nil where the game has yet to tell of one of them.
function ItemValues.Compare(list, with)
    local sum = {}
    for sign, items in pairs({ [1] = list, [-1] = with }) do
        for _, its in ipairs(items) do
            local gives = Character.Gives(its.id, its.slot)
            if not gives then return nil end
            for key, many in pairs(gives) do
                many = ns.Number(many)
                local word = type(key) == "string" and (ns.W.STATS[key] or _G[key])
                if many and type(word) == "string" then
                    sum[word] = sum[word] or { key = key, word = word, more = 0 }
                    sum[word].more = sum[word].more + sign * many
                end
            end
        end
    end
    local found = {}
    for _, its in pairs(sum) do
        local parts = its.key == DAMAGE and 10 or 1
        its.more = math.floor(its.more * parts + 0.5) / parts
        if its.more ~= 0 then found[#found + 1] = its end
    end
    table.sort(found, function(a, b)
        local one, other = PLACE[a.key] or 50, PLACE[b.key] or 50
        if one ~= other then return one < other end
        return a.word < b.word
    end)
    return found
end

-- Such a list beside each other: "+4 Strength  -7 Crit", what is more green, what is less red; plain: of an item by itself,
-- all in one color; text: what stands there of one as it is. Put(found, x, y, wide, plain): a little smaller if one line is
-- enough then, else on as many as it takes; how many.
local GAP, LINE = 9, 14
function ItemValues.Gains(parent, size, least)
    local gains, texts = {}, {}
    gains.texts = texts
    function gains.Put(found, x, y, wide, plain)
        local long, room = {}, wide - GAP * (#found - 1)
        -- All of them at one size, and how wide they are together.
        local function Write(now)
            local whole = 0
            for i, its in ipairs(found) do
                texts[i].size = now
                long[i] = Look.Say(texts[i], its.text, "LEFT", 0, 0)
                whole = whole + long[i]
            end
            return whole
        end
        for i, its in ipairs(found) do
            texts[i] = texts[i] or Look.Write(parent, size, Look.CREAM)
            -- Of a weapon's damage and a piece's armor the game tells the figure alone.
            local sign = plain and (its.key == DAMAGE or PLACE[its.key] == LAST) and "" or its.more > 0 and "+" or "-"
            its.text = its.text or ("%s%s %s"):format(sign, its.key == DAMAGE and ("%.1f"):format(math.abs(its.more))
                or ns.Thousands(math.abs(its.more)), its.word)
        end
        if Look.Fit(size, Write(size), room, least, Write) > room then Write(size) end
        local at, line = x, 0
        for i, text in ipairs(texts) do
            local its = found[i]
            text:SetShown(its ~= nil)
            if its then
                if at > x and at + long[i] > x + wide + 1 then at, line = x, line + 1 end
                local tone = plain and Look.PALE or its.more > 0 and GREEN or RED
                at = at + Look.Say(text, its.text, "LEFT", at, y + line * LINE) + GAP
                text:SetTextColor(tone[1], tone[2], tone[3])
            end
        end
        return line + 1
    end
    return gains
end
