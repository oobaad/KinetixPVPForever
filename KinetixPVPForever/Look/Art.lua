local ADDON, ns = ...

-- The pictures the window is made of. Nearly all are the game's own, which the addon only names: an icon by its file, a
-- painting by the number the game keeps it under, a piece of its newer art by its name there (Look.Piece). It brings three
-- small ones along, white, colored where they are used: a round light, the cross that closes the window, and a week of the
-- Field of Honor.

local Art = {}
ns.Art = Art
local Game = ns.Game

local OWN = "Interface\\AddOns\\" .. ADDON .. "\\"
Art.GLOW, Art.CROSS, Art.WEEK = OWN .. "Glow.tga", OWN .. "Cross.tga", OWN .. "Diamond.tga"

Art.CHECK = "checkmark-minimal"
Art.QUEST = "questnormal"                              -- the mark over one who has a quest
Art.BETTER = "bags-greenarrow"                          -- the game's own sign, in the bags, at what is better than his
-- The game's own coins, the largest first.
local COIN = "Interface\\MoneyFrame\\UI-%sIcon"
Art.COINS = { COIN:format("Gold"), COIN:format("Silver"), COIN:format("Copper") }

-- The player's side: the cloth behind the character as he comes to a new rank, the light on it and on the floor, the light
-- around the medal there; and the crest.
local SIDES = {
    { cloth = "talenttree-horde-background", light = { 1, 0.67, 0.43 }, floor = { 1, 0.55, 0.27 },
        shine = { 1, 0.47, 0.16 }, crest = "UI-Character-Info-Honor-Icon-Horde" },
    { cloth = "talenttree-alliance-background", light = { 0.55, 0.74, 1 }, floor = { 0.45, 0.62, 1 },
        shine = { 0.35, 0.60, 1 }, crest = "UI-Character-Info-Honor-Icon-Alliance" },
}
function Art.Side() return SIDES[Game.Alliance() and 2 or 1] end

-- A rank's emblem; the side's crest for none.
function Art.Emblem(rank)
    if not rank or rank < 1 then return Art.Side().crest end
    return "UI-Character-Info-Honor-Icon-" .. math.min(rank, Game.LAST)
end
Art.MEDAL = "UI-Character-Info-Honor-Bar-BG"
-- A class's own, in a ring of stone, by the game's word for it ("WARRIOR").
function Art.Class(class) return ("ClassTrial-%s-Ring"):format(class:sub(1, 1):upper() .. class:sub(2):lower()) end
-- The same small, in the class's own color, as in the game's group finder.
function Art.ClassSign(class) return "groupfinder-icon-class-" .. class:lower() end

-- The window's edge, a square of bronze: its corners, and between them its sides, which are drawn out.
Art.EDGE = "heavybronze-frame-basic"

-- The land his people come from, as the game shows it where a character is made. One of a people it has none of stands in
-- that of his side.
local LANDS = { Human = "human", Dwarf = "dwarf", Gnome = "gnome", NightElf = "nightelf", Orc = "orc", Scourge = "undead",
    Tauren = "tauren", Troll = "troll" }
function Art.Land()
    local _, race = Game.Ask(UnitRace, "player")
    return "charactercreate-startingzone-" .. (LANDS[race] or Game.Alliance() and "human" or "orc")
end

-- The battlegrounds' paintings: the file; shape, how wide it is to its height when it is seen right (the old loading
-- screens are kept squeezed into squares); then, as shares of it: cut, what a small picture of it shows: its middle across
-- and down, how much of its height, and between which two places across that has to stay, where the crest in its middle is
-- not to be seen; open, from where to where down there is no crest either, for the picture at the window's left; wide, the
-- card after a game: its middle across, its top and its foot. flip: it is turned over, for all look to their figures. color,
-- what it is tinted with, plain: its own colors taken out before; light: how much of it is laid over itself; glow, the light
-- on a card; marks, the icon of the battleground's marks of honor.
local OLD, NEW = 4 / 3, 2992 / 1684
Art.OPEN = { [true] = { 0.232, 0.79 }, [false] = { 0.165, 0.835 } }     -- of an old one, and of a new one, as most are
local WARSONG = { file = 131883, shape = OLD, cut = { 0.235, 0.45, 0.36, 0.02, 0.455 }, open = { 0.235, 0.94 },
    wide = { 0.5, 0.414, 0.814 }, color = { 1, 0.74, 0.62 }, light = 0.9, glow = { 1, 0.376, 0.22 }, marks = 134420 }
local ARATHI = { file = 131820, shape = OLD, cut = { 0.868, 0.31, 0.27, 0.69, 0.995 }, open = { 0.232, 0.84 }, flip = true,
    wide = { 0.5, 0.36, 0.76 }, color = { 0.96, 0.86, 0.76 }, light = 0.55, glow = { 1, 0.745, 0.314 }, marks = 133282 }
local ALTERAC = { file = 131861, shape = OLD, cut = { 0.715, 0.375, 0.3, 0.5, 0.985 }, open = { 0.235, 0.985 }, flip = true,
    wide = { 0.5, 0.246, 0.646 }, color = { 0.95, 0.95, 0.95 }, light = 0.2, glow = { 0.588, 0.51, 1 }, marks = 133308 }
local DARKSPEAR = { file = 8423398, shape = NEW, cut = { 0.405, 0.54, 0.42 }, open = Art.OPEN[false],
    wide = { 0.49, 0.277, 0.723 }, color = { 0.44, 0.78, 0.78 }, light = 0.3, plain = true, glow = { 0.353, 0.902, 0.863 },
    marks = 237427 }
-- What else there is of PVP: the world, a continent of either side, and the quests: a town to begin them in.
local WORLD = { file = 7963779, shape = NEW, cut = { 0.36, 0.5, 0.42 }, open = Art.OPEN[false], wide = { 0.5, 0.30, 0.62 },
    color = { 1, 0.9, 0.9 }, light = 0.25, glow = { 1, 0.376, 0.22 } }
local QUEST = { file = 7963777, shape = NEW, cut = { 0.42, 0.44, 0.5 }, open = Art.OPEN[false], wide = { 0.42, 0.24, 0.64 },
    color = { 1, 0.84, 0.59 }, light = 0.1, glow = { 1, 0.745, 0.314 } }
-- 2996 is Warsong Gulch in the snow. One the log knows no painting of has Alterac's.
local FACES = { ["bg:489"] = WARSONG, ["bg:2996"] = WARSONG, ["bg:529"] = ARATHI, ["bg:30"] = ALTERAC,
    ["bg:2997"] = DARKSPEAR, world = WORLD, quest = QUEST }
-- The first three show a fighter of either side. For the Alliance they are cut to theirs: night elf, human, dwarf.
local function Theirs(face, its) return setmetatable(its, { __index = face }) end
local ALLIANCE = {
    [WARSONG] = Theirs(WARSONG, { cut = { 0.80, 0.415, 0.36, 0.545, 0.98 }, flip = true, color = { 0.62, 0.72, 1 },
        glow = { 0.50, 0.55, 1 } }),
    [ARATHI] = Theirs(ARATHI, { cut = { 0.135, 0.28, 0.27, 0.005, 0.31 }, open = { 0.155, 0.585 }, flip = false }),
    [ALTERAC] = Theirs(ALTERAC, { cut = { 0.215, 0.385, 0.30, 0.015, 0.50 }, flip = false }),
    [WORLD] = Theirs(WORLD, { file = 7963776, cut = { 0.35, 0.48, 0.42 }, color = { 0.9, 0.95, 1 },
        glow = { 0.35, 0.60, 1 } }),
}
-- Of a key that has none here: Art.Other (Dungeons.lua) has one, or nil.
function Art.Face(key)
    if Game.QuestWeek(key) then key = "quest" end
    if key and not FACES[key] then FACES[key] = Art.Other(key) end
    local face = FACES[key] or ALTERAC
    return Game.Alliance() and ALLIANCE[face] or face
end
