local _, ns = ...

-- The game's action bars: what stands in each of their places, the key that presses it, and putting something there. The
-- game lets no one change them in a fight; who asks for it here has looked. It may break down altogether over a place it
-- has not got, so none but those below is ever named.

local ActionBars = {}
ns.ActionBars = ActionBars
local W, Character, Number = ns.W, ns.Character, ns.Number
local Ask, Text = ns.Game.Ask, ns.Game.Text

-- The bars, twelve places each: the first one's number, and what the game calls the keys of it. The main bar comes first:
-- it has places of their own for each stance or form, pressed by the same keys, then those without one, then its second
-- page, which has no keys of its own.
local EACH, MAIN = 12, "ACTIONBUTTON"
local BARS = { { 73, MAIN }, { 85, MAIN }, { 97, MAIN }, { 109, MAIN }, { 1, MAIN }, { 13 },
    { 61, "MULTIACTIONBAR1BUTTON" }, { 49, "MULTIACTIONBAR2BUTTON" }, { 25, "MULTIACTIONBAR3BUTTON" },
    { 37, "MULTIACTIONBAR4BUTTON" }, { 145, "MULTIACTIONBAR5BUTTON" }, { 157, "MULTIACTIONBAR6BUTTON" },
    { 169, "MULTIACTIONBAR7BUTTON" } }

-- fn(place, the key's name in the game) for every place, in that order.
local function Each(fn)
    for _, bar in ipairs(BARS) do
        for i = 1, EACH do fn(bar[1] + i - 1, bar[2] and bar[2] .. i) end
    end
end

------------------------------------------------------------------ what stands there

-- A macro in one word: its name and its text, as its number changes with every one that is made, and several may have one
-- name. And the name in such a word.
function ActionBars.Macro(its) return "macro:" .. its.name .. "\n" .. its.body end
function ActionBars.Called(word) return word:match("^macro:([^\n]*)\n") end

-- The macro in a place, one of these: the game tells its name, and either its number or the ability it shows now (sub):
-- that tells those of one name apart. nil where it does not. And whether there is any of that name.
local function Macro(macros, place, id, sub)
    local name, same, found = Text((Ask(C_ActionBar and C_ActionBar.GetActionText, place))), {}, nil
    for _, its in ipairs(macros) do
        if its.name == name then same[#same + 1] = its end
    end
    for _, its in ipairs(same) do
        local number = sub == "spell" and Number((Ask(GetMacroSpell, its.number))) or its.number
        if not same[2] or number == id then
            if found then return nil, true end
            found = its
        end
    end
    return found and ActionBars.Macro(found), same[1] ~= nil
end

-- What stands in a place, in one word that holds all it takes to put it there again: "spell:100" for an ability in his
-- highest rank, "rank:100" in a lower one, "item:14530", a macro's. nil for nothing, "?" for something the game does not
-- tell more of, or can not give again, as an ability of his pet's. A macro that is gone from the game's list leaves the
-- number 0 behind, which is nothing too; one that is in it by its name is there, whatever its number. some: the word for a
-- macro the game does not tell of, if not those two.
local function Word(place, macros, some)
    local kind, id, sub = Ask(GetActionInfo, place)
    if not kind then return Ask(C_ActionBar and C_ActionBar.HasAction, place) == true and "?" or nil end
    id, sub = Number(id) or Text(id), Text(sub)
    if kind == "macro" then
        local word, named = Macro(macros or Character.Macros(), place, id, sub)
        return word or some or (named or id ~= 0) and "?" or nil
    end
    if not id or kind == "spell" and sub == "pet" then return "?" end
    return (kind == "spell" and Character.IsLower(id) and "rank" or kind) .. ":" .. id
end

-- Whether the bars can not be changed now: in a fight, or while the game keeps from addons what stands on them; and the
-- words for why, nil where they can.
local function Hidden()
    local hidden = false
    Each(function(place) hidden = hidden or ns.Hidden((Ask(GetActionInfo, place))) end)
    return hidden
end
function ActionBars.Why()
    if ns.InFight() then return ERR_NOT_IN_COMBAT or W.IN_FIGHT end
    if Hidden() then return W.BARS_HIDDEN end
    return nil
end
function ActionBars.Shut() return ActionBars.Why() ~= nil end

-- Every place that has something in it, by its number; nil where none has, as then the game has told nothing. before: what
-- was read before this, given where the game may not have its list of macros at hand, as it may be when he comes into the
-- world or leaves it: one it does not tell of is then the macro that stood there, or just some macro.
local SOME = "macro:?"
function ActionBars.Read(before)
    if Hidden() then return nil end
    local places, macros = {}, Character.Macros()
    Each(function(place)
        local its = before and before[place]
        places[place] = Word(place, macros, before and (its and its:match("^macro:.*") or SOME))
    end)
    return next(places) and places
end

-- Whether two readings of a place say the same, as far as both tell: of some macro only that it is one. An ability's rank is
-- no difference: as he comes into the world, the game may not know yet which of them he has.
local function Same(its, to)
    if its == "?" or to == "?" then return true end
    if its == SOME or to == SOME then return its and to and its:match("^macro") == to:match("^macro") end
    return (its and its:gsub("^rank:", "spell:")) == (to and to:gsub("^rank:", "spell:"))
end

-- How many places two readings differ in.
function ActionBars.Apart(one, other)
    local many = 0
    Each(function(place) if not Same(one[place], other[place]) then many = many + 1 end end)
    return many
end

-- The name of a key, as the game has it (SHIFT-BUTTON3), in few letters: of the game's own words for it ("s-Middle Mouse")
-- those for what is held besides are short, and the name of the key itself is not.
local FEW = { MOUSEWHEELUP = "MwU", MOUSEWHEELDOWN = "MwD", PAGEUP = "PgU", PAGEDOWN = "PgD", INSERT = "Ins", DELETE = "Del",
    BACKSPACE = "Back", CAPSLOCK = "Caps", SPACE = "Space", NUMPADPLUS = "N+", NUMPADMINUS = "N-", NUMPADMULTIPLY = "N*",
    NUMPADDIVIDE = "N/", NUMPADDECIMAL = "N." }
local function Few(key, words)
    local plain = key:match("%u%u+%d*$") or ""
    local few = FEW[plain] or plain:match("^BUTTON%d+$") and plain:gsub("BUTTON", "M")
        or plain:match("^NUMPAD%d$") and plain:gsub("NUMPAD", "N")
    local whole = few and Text((Ask(GetBindingText, plain, 1)))
    return whole and words:sub(1, #words - #whole) .. few or words
end

-- The keys of these places, in the game's words, each once; and the first of them in few letters. nil for none. A warrior is
-- always in a stance: the places for who is in none are never in his main bar.
function ActionBars.Keys(places)
    local keys, seen, first = {}, {}, nil
    local stance = Character.Class() == "WARRIOR"
    Each(function(place, name)
        if not places[place] or not name or stance and place <= EACH then return end
        local key = Text((Ask(GetBindingKey, name)))
        local words = key and Text((Ask(GetBindingText, key, 1)))
        if words and words ~= "" and not seen[words] then
            seen[words], first = true, first or Few(key, words)
            keys[#keys + 1] = words
        end
    end)
    return keys[1] and table.concat(keys, ", "), first
end

------------------------------------------------------------------ put there

-- Into the pointer's hand, each kind in its own way. Any other kind can not be put back once it is gone. A mount is taken
-- from the place it has in the journal's list, as that is filtered now; one that is not in it, as an ability. The button
-- for one of his favorites has a number of its own, and is taken as the journal's own button does.
local FAVORITE = 268435455
local function Spell(id) Ask(C_Spell and C_Spell.PickupSpell, tonumber(id)) end
local function Mount(id)
    local Journal = C_MountJournal or ns.EMPTY
    id = tonumber(id)
    if id == FAVORITE then return Ask(Journal.Pickup, 0) end
    for i = 1, Number((Ask(Journal.GetNumDisplayedMounts))) or 0 do
        if Ask(Journal.GetDisplayedMountID, i) == id then return Ask(Journal.Pickup, i) end
    end
    local _, spell = Ask(Journal.GetMountInfoByID, id)
    Spell(spell)
end
local PICK = {
    spell = Spell,
    rank = Spell,
    item = function(id) Ask(C_Item and C_Item.PickupItem, tonumber(id)) end,
    summonmount = Mount,
    macro = function(its)
        local number = Character.Named(its:match("^([^\n]*)\n(.*)$"))
        if number then Character.Take(number) end
    end,
    equipmentset = function(name)
        local Sets = C_EquipmentSet or ns.EMPTY
        Ask(Sets.PickupEquipmentSet, Ask(Sets.GetEquipmentSetID, name))
    end,
}

-- An ability that was his highest rank as it was read: the highest he has now.
local function Newest(word)
    local id = tonumber(word and word:match("^spell:(%d+)$"))
    local now = id and Character.IsLower(id) and Character.Highest(id)
    return now and "spell:" .. now or word
end

-- Something in a place, by its word, or nothing (nil). What can not be had again is left standing, and so is what something
-- would take the place of that can not be had any more. Whether it was done.
function ActionBars.Put(place, word)
    word = Newest(word)
    local old = Word(place)
    if old == word then return true end
    if old and not PICK[old:match("^%a+") or ""] then return false end
    Ask(ClearCursor)
    if word then
        local kind, its = word:match("^(%a+):(.*)$")
        if PICK[kind or ""] then PICK[kind](its) end
        if not Ask(GetCursorInfo) then return false end
        -- What stood there is in the pointer's hand after this.
        Ask(PlaceAction, place)
    else
        Ask(PickupAction, place)
    end
    Ask(ClearCursor)
    return true
end

-- Everything as it was read once. Where something could not be put in its place: { [that place] = what stands there
-- instead, false for nothing }; nil where all could.
function ActionBars.Write(places)
    local left
    Each(function(place)
        if not ActionBars.Put(place, places[place]) then
            left = left or {}
            left[place] = Word(place) or false
        end
    end)
    return left
end

-- What a place's word stands for, by the name the game has for it; nil where it has none to tell.
function ActionBars.Name(word)
    local kind, its = (word or ""):match("^(%a+):(.*)$")
    local id = tonumber(its)
    if kind == "spell" or kind == "rank" then return Character.SpellName(id) end
    if kind == "item" then return Character.ItemName(id) end
    if kind == "macro" then return ActionBars.Called(word) end
    if kind == "equipmentset" then return its end
    if kind == "summonmount" then return Text((Ask(C_MountJournal and C_MountJournal.GetMountInfoByID, id))) end
    return nil
end
