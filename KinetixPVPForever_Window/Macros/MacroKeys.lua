local _, ns = ...
if not ns.NAME then return end

-- The macros onto the keys in one go: on the action bars every ability that one of them can stand for (MacroMaker.lua) makes
-- room for that, wherever it is; the keys stay as they are. What was there is kept with the profile in use, to be put back,
-- and so are the names of the macros that were made for it, to be taken away again.

local MacroKeys = {}
ns.MacroKeys = MacroKeys
local W, Character, ActionBars, MacroMaker, Profiles = ns.W, ns.Character, ns.ActionBars, ns.MacroMaker, ns.Profiles

-- What there is to change: { its, the macro; places, { [a place] = what stands there (ActionBars.lua) } } each, in the
-- order of the list; no two of them stand for one ability. A macro uses the highest rank there is: a lower one is left
-- where it is, as who casts with mana has it there on purpose. Nothing while those may not be his bars yet that stand
-- there.
local ROUGH = { WARRIOR = true, ROGUE = true }
function MacroKeys.Open(all)
    local places, open, rough = {}, {}, ROUGH[Character.Class()]
    for place, word in pairs(Profiles.Mine() and ActionBars.Read() or ns.EMPTY) do
        local kind, id = word:match("^(%a+):(%d+)$")
        local name = (kind == "spell" or rough and kind == "rank") and Character.SpellName(tonumber(id))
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
function MacroKeys.New(open)
    local new = 0
    for _, one in ipairs(open) do new = new + (MacroMaker.IsNew(one.its) and 1 or 0) end
    return new
end

-- What was changed and still stands as it was: { [a place] = { what stood there before, the macro's name } }.
function MacroKeys.Done()
    local done, places = {}, ActionBars.Read() or ns.EMPTY
    for place, its in pairs((Profiles.Mine() or ns.EMPTY).swapped or ns.EMPTY) do
        if places[place] and ActionBars.Called(places[place]) == its[2] then done[place] = its end
    end
    return done
end

-- The abilities that were changed, each with the keys it is on: lines for a tooltip.
function MacroKeys.Lines(done)
    local by, names, lines = {}, {}, {}
    for place, its in pairs(done) do
        local name = Character.SpellName(tonumber(its[1]:match("%d+"))) or its[2]
        if not by[name] then by[name], names[#names + 1] = {}, name end
        by[name][place] = its[1]
    end
    table.sort(names)
    for i, name in ipairs(names) do lines[i] = { name, (ActionBars.Keys(by[name])) or W.NO_KEY } end
    return lines
end

-- All of it. First the macros that are missing are made, where there is room for every one of them: as each new one moves
-- the numbers of others, the list is asked for again before any is put on a bar.
function MacroKeys.All()
    local shut = ActionBars.Why()
    if shut then return Character.Refuse(shut) end
    local mine, all = Profiles.Mine(), MacroMaker.List()
    if not mine then return Character.Refuse(W.NOT_YET) end
    if MacroKeys.New(MacroKeys.Open(all)) > Character.Room() then return Character.Refuse(W.FULL_MACROS) end
    mine.made = mine.made or {}
    for _, one in ipairs(MacroKeys.Open(all)) do
        local number, why, name = MacroMaker.Ready(one.its)
        if not number then Character.Refuse(why) end
        if name then mine.made[one.its.name] = name end
    end
    local done = MacroKeys.Done()
    for _, one in ipairs(MacroKeys.Open((MacroMaker.List()))) do
        local made = one.its.made
        for place, word in pairs(made and one.places or ns.EMPTY) do
            if ActionBars.Put(place, ActionBars.Macro(made)) then done[place] = { word, made.name } end
        end
    end
    mine.swapped = done
    ns.Redraw()
end

-- The abilities back in their places, but where something else stands by now. The macros that were made for it go out of the
-- game's list again, but for those the player has changed, or has on a bar. An ability the game will not give back, as one
-- that is no longer known, stays to be put back later, and its macro with it; the red line tells how many there are.
function MacroKeys.Back()
    local why = ActionBars.Why()
    if why then return Character.Refuse(why) end
    local mine = Profiles.Mine()
    if not mine then return Character.Refuse(W.NOT_YET) end
    local left, still, made, many = {}, {}, {}, 0
    for place, its in pairs(MacroKeys.Done()) do
        if not ActionBars.Put(place, its[1]) then
            left[place], still[its[2]], many = its, true, many + 1
        end
    end
    for name, called in pairs(mine.made or ns.EMPTY) do
        if still[called] then made[name] = called elseif not MacroMaker.OnBars(called) then MacroMaker.Drop(name, called) end
    end
    mine.swapped, mine.made = left, made
    if many > 0 then Character.Refuse(many == 1 and W.NOT_BACK_ONE or W.NOT_BACK:format(many)) end
    ns.Redraw()
end
