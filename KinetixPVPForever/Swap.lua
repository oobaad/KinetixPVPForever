local _, ns = ...

-- The macros onto the keys in one go: on the action bars every ability that one of them can stand for (MacroMake.lua) makes
-- room for that, wherever it is; the keys stay as they are. What was there is kept with the profile in use, to be put back,
-- and so are the names of the macros that were made for it, to be taken away again.

local Swap = {}
ns.Swap = Swap
local W, Kit, Bars, MacroMake, Profiles = ns.W, ns.Kit, ns.Bars, ns.MacroMake, ns.Profiles

-- What there is to change: { its, the macro; places, { [a place] = what stands there (Bars.lua) } } each, in the order of
-- the list; no two of them stand for one ability. A macro uses the highest rank there is: a lower one is left where it is,
-- as who casts with mana has it there on purpose. Nothing while those may not be his bars yet that stand there.
local ROUGH = { WARRIOR = true, ROGUE = true }
function Swap.Open(all)
    local places, open, rough = {}, {}, ROUGH[Kit.Class()]
    for place, word in pairs(Profiles.Mine() and Bars.Read() or ns.EMPTY) do
        local kind, id = word:match("^(%a+):(%d+)$")
        local name = (kind == "spell" or rough and kind == "rank") and Kit.SpellName(tonumber(id))
        if name then
            places[name] = places[name] or {}
            places[name][place] = word
        end
    end
    for _, its in ipairs(all) do
        if its.known and its.ability and places[its.ability] then
            open[#open + 1] = { its = its, places = places[its.ability] }
        end
    end
    return open
end

-- How many macros have to be made for that, each of which takes room in the game's list.
function Swap.New(open)
    local new = 0
    for _, one in ipairs(open) do new = new + (MacroMake.IsNew(one.its) and 1 or 0) end
    return new
end

-- What was changed and still stands as it was: { [a place] = { what stood there before, the macro's name } }.
function Swap.Done()
    local done, places = {}, Bars.Read() or ns.EMPTY
    for place, its in pairs((Profiles.Mine() or ns.EMPTY).swapped or ns.EMPTY) do
        if places[place] and Bars.Called(places[place]) == its[2] then done[place] = its end
    end
    return done
end

-- The abilities that were changed, each with the keys it is on: lines for a tooltip.
function Swap.Lines(done)
    local by, names, lines = {}, {}, {}
    for place, its in pairs(done) do
        local name = Kit.SpellName(tonumber(its[1]:match("%d+"))) or its[2]
        if not by[name] then by[name], names[#names + 1] = {}, name end
        by[name][place] = its[1]
    end
    table.sort(names)
    for i, name in ipairs(names) do lines[i] = { name, (Bars.Keys(by[name])) or W.NO_KEY } end
    return lines
end

-- All of it. First the macros that are missing are made, where there is room for every one of them: as each new one moves
-- the numbers of others, the list is asked for again before any is put on a bar.
function Swap.All()
    local shut = Bars.Why()
    if shut then return Kit.Refuse(shut) end
    local mine, all = Profiles.Mine(), MacroMake.List()
    if not mine then return Kit.Refuse(W.NOT_YET) end
    if Swap.New(Swap.Open(all)) > Kit.Room() then return Kit.Refuse(W.FULL_MACROS) end
    mine.made = mine.made or {}
    for _, one in ipairs(Swap.Open(all)) do
        local number, why, name = MacroMake.Ready(one.its)
        if not number then Kit.Refuse(why) end
        if name then mine.made[one.its.name] = name end
    end
    local done = Swap.Done()
    for _, one in ipairs(Swap.Open((MacroMake.List()))) do
        local made = one.its.made
        for place, word in pairs(made and one.places or ns.EMPTY) do
            if Bars.Put(place, Bars.Macro(made)) then done[place] = { word, made.name } end
        end
    end
    mine.swapped = done
    ns.Redraw()
end

-- Whether a macro stands on a bar, on those there are now or those of any of his profiles.
local function Used(name)
    local all = { Bars.Read() or ns.EMPTY }
    for _, its in pairs(ns.char.profiles) do
        for spec = 1, 2 do
            -- Those of the one in use are read above: what is kept of them is older.
            local mine = its[spec]
            if mine and mine.bars and mine ~= Profiles.Mine() then all[#all + 1] = mine.bars end
        end
    end
    for _, places in ipairs(all) do
        for _, word in pairs(places) do
            if Bars.Called(word) == name then return true end
        end
    end
    return false
end

-- The abilities back in their places, but where something else stands by now. The macros that were made for it go out of the
-- game's list again, but for those the player has changed, or has on a bar. An ability the game will not give back, as one
-- that is no longer known, stays to be put back later, and its macro with it; the red line tells how many there are.
function Swap.Back()
    local why = Bars.Why()
    if why then return Kit.Refuse(why) end
    local mine = Profiles.Mine()
    if not mine then return Kit.Refuse(W.NOT_YET) end
    local left, still, made, many = {}, {}, {}, 0
    for place, its in pairs(Swap.Done()) do
        if not Bars.Put(place, its[1]) then
            left[place], still[its[2]], many = its, true, many + 1
        end
    end
    for name, called in pairs(mine.made or ns.EMPTY) do
        if still[called] then made[name] = called elseif not Used(called) then MacroMake.Drop(name, called) end
    end
    mine.swapped, mine.made = left, made
    if many > 0 then Kit.Refuse(many == 1 and W.NOT_BACK_ONE or W.NOT_BACK:format(many)) end
    ns.Redraw()
end

-- One of those of all characters may have come to his bars by the player's own hand: as he leaves, it is kept that he uses
-- it.
ns.On({ "PLAYER_LOGOUT" }, function()
    for called in pairs(ns.char and ns.db.common or ns.EMPTY) do
        if Used(called) then MacroMake.Uses(called) end
    end
end)
