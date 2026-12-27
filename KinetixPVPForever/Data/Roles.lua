local _, ns = ...

-- What somebody plays in a dungeon or raid: "T" keeps the bosses on him, "H" heals, "D" does damage; one may play several,
-- in this order: "TD". What he plays himself he says on the page Groups; as long as he has not, it is what the game had him
-- down for in his last run, or the only one there is for his class.

local Roles = {}
ns.Roles = Roles
local Character, Game = ns.Character, ns.Game

Roles.ALL = { "T", "H", "D" }
-- What a class can be; the game's own words for them, and its signs.
local CAN = { WARRIOR = "TD", PALADIN = "THD", HUNTER = "D", ROGUE = "D", PRIEST = "HD", SHAMAN = "THD", MAGE = "D",
    WARLOCK = "D", DRUID = "THD" }
local GAME = { TANK = "T", HEALER = "H", DAMAGER = "D" }
Roles.ART = { T = "UI-LFG-RoleIcon-Tank-Micro", H = "UI-LFG-RoleIcon-Healer-Micro", D = "UI-LFG-RoleIcon-DPS-Micro" }

-- Only those letters, each once, in their order.
local function Sorted(plays, class)
    local words = ""
    for _, role in ipairs(Roles.ALL) do
        if plays:find(role, 1, true) and (not class or (CAN[class] or ""):find(role, 1, true)) then words = words .. role end
    end
    return words
end
Roles.Sorted = Sorted
function Roles.Can(class) return CAN[class] or "D" end
function Roles.Of(word) return GAME[word] end
-- Those a group needs that are worth a word: "" where it needs all of them, which is to look for more.
function Roles.Needed(roles)
    roles = roles or ""
    return #roles < #Roles.ALL and roles or ""
end

-- Some of them in words, by those there are for each: "tank, healer"; with, where given, what joins the last one to the
-- others: "a tank and a healer".
function Roles.Words(roles, words, with)
    local list = {}
    for _, role in ipairs(Roles.ALL) do
        if roles:find(role, 1, true) then list[#list + 1] = words[role] end
    end
    local last = with and list[2] and table.remove(list)
    local all = table.concat(list, ", ")
    return last and with:format(all, last) or all
end

-- What he plays; "" where nothing tells. said: whether he has said it himself.
function Roles.Mine()
    local class, char = Character.Class(), ns.char
    if char.plays then return Sorted(char.plays, class), true end
    local can = Roles.Can(class)
    if #can == 1 then return can, false end
    for number = #char.runs, 1, -1 do
        local role = GAME[char.runs[number].role or ""]
        if role then return Sorted(role, class), false end
    end
    return "", false
end

-- What he has ticked in the game's own group finder, which goes for who is listed there by himself; nil for nothing his
-- class can be.
function Roles.Listed()
    local its = Game.Ask(C_LFGListRoles and C_LFGListRoles.GetRoles)
    if ns.Hidden(its) or type(its) ~= "table" then return nil end
    local plays = Sorted((its.tank == true and "T" or "") .. (its.healer == true and "H" or "")
        .. (its.dps == true and "D" or ""), Character.Class())
    return plays ~= "" and plays or nil
end

-- He plays one from now on, or no longer.
function Roles.Turn(role)
    local mine = Roles.Mine()
    local plays = mine:find(role, 1, true) and mine:gsub(role, "") or mine .. role
    ns.char.plays = Sorted(plays, Character.Class())
    ns.Changed()
end
