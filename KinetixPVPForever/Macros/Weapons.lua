local _, ns = ...

-- The weapons in the macros that take one in hand (MacroList.lua): for the main hand, the shield and the two-hander the one
-- he took in hand last, or picked on the page Macros. One he has no longer with him makes room for the best of those he has.

local Weapons = {}
ns.Weapons = Weapons
local Character = ns.Character

Weapons.KINDS = { "onehand", "shield", "twohand" }
-- The classes that can wear a shield: the macros of the others name no weapon.
local SHIELDS = { WARRIOR = true, PALADIN = true, SHAMAN = true }
function Weapons.Has() return SHIELDS[Character.Class()] == true end

-- { onehand, twohand, shield } by their numbers, as far as he has one with him; and how many of each he has.
function Weapons.Now()
    local now, many = {}, {}
    for kind, list in pairs(Character.Arms()) do
        now[kind], many[kind] = list[1], #list
        for _, id in ipairs(list) do
            if id == ns.char.hands[kind] then now[kind] = id end
        end
    end
    return now, many
end

-- The next one of those he has with him, from now on.
function Weapons.Next(kind)
    local list, now = Character.Arms()[kind], Weapons.Now()[kind]
    for i, id in ipairs(list) do
        if id == now then
            ns.char.hands[kind] = list[i % #list + 1]
            break
        end
    end
    ns.MacroMaker.Renew(true)
end

-- What he takes in hand from now on, by the slot it goes in; and to begin with what he holds as he comes into the world.
local MAIN, OFF = 16, 17
ns.On({ "PLAYER_EQUIPMENT_CHANGED" }, function(_, slot)
    if not ns.char or slot ~= MAIN and slot ~= OFF then return end
    local new = false
    for kind, id in pairs(Character.Holds()) do
        if (kind == "shield") == (slot == OFF) and ns.char.hands[kind] ~= id then
            ns.char.hands[kind], new = id, true
        end
    end
    if new and Weapons.Has() then ns.Soon(ns.MacroMaker.Renew) end
end)
ns.On({ "PLAYER_ENTERING_WORLD" }, function()
    for kind, id in pairs(ns.char and Character.Holds() or ns.EMPTY) do ns.char.hands[kind] = ns.char.hands[kind] or id end
end)
