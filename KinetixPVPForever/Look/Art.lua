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

local function Icon(name) return "Interface\\Icons\\" .. name end
Art.POINTS = Icon("Achievement_RankedPvP_07")
Art.CHECK = "Interface\\Buttons\\UI-CheckBox-Check"
Art.QUEST = "questnormal"                              -- the mark over one who has a quest
Art.SORTED = "Interface\\Buttons\\UI-SortArrow"        -- the arrow the game's own lists have at the column they go by
Art.BOX = "checkbox-minimal-c60"                       -- the box it stands in, as Forever's own options have it
-- The game's own coins, the largest first.
local COIN = "Interface\\MoneyFrame\\UI-%sIcon"
Art.COINS = { COIN:format("Gold"), COIN:format("Silver"), COIN:format("Copper") }
Art.KILLS = Icon("INV_Misc_Bone_HumanSkull_02")
Art.ARMOR = Icon("INV_Chest_Plate16")
Art.HEALER = "UI-LFG-RoleIcon-Healer-Micro"            -- the sign the game's own lists have for who heals
-- The schools of magic, by the game's numbers for them, as its character window has them.
local SCHOOL = "UI-Character-Info-Resistance-"
Art.SCHOOLS = { [2] = SCHOOL .. "Fire", [3] = SCHOOL .. "Nature", [4] = SCHOOL .. "Frost", [5] = SCHOOL .. "Shadow",
    [6] = SCHOOL .. "Arcane" }
-- What a row of the history is, beside a battleground: the icon for it.
Art.KINDS = { quest = Icon("INV_Scroll_03"), world = Icon("Ability_DualWield"), other = Icon("INV_Misc_Coin_02"),
    earlier = Icon("INV_BannerPVP_01"), duel = Icon("Ability_DualWield") }

-- The player's side: the cloth behind the character, the light on it and on the floor, the crest, the field of the rank's
-- medal and the light around that.
local SIDES = {
    { cloth = "talenttree-horde-background", light = { 1, 0.67, 0.43 }, floor = { 1, 0.55, 0.27 },
        crest = "UI-Character-Info-Honor-Icon-Horde", field = "UI-Character-Info-Honor-Bar-BG-Horde",
        shine = { 1, 0.47, 0.16 } },
    { cloth = "talenttree-alliance-background", light = { 0.55, 0.74, 1 }, floor = { 0.45, 0.62, 1 },
        crest = "UI-Character-Info-Honor-Icon-Alliance", field = "UI-Character-Info-Honor-Bar-BG-Alliance",
        shine = { 0.35, 0.60, 1 } },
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

-- The window's edge: a corner, and the lines along the foot and the left side; the others are these turned over. The game
-- has an older edge under the same names, of another shape: where it tells of that one, the place of the right one stands
-- here, its file and the part of it.
Art.CORNER, Art.FOOT, Art.POST = "UI-Frame-Metal-CornerBottomLeft", "_UI-Frame-Metal-EdgeBottom", "!UI-Frame-Metal-EdgeLeft"
Art.KNOWN = {
    [Art.CORNER] = { file = 8069116, 1 / 1024, 191 / 1024, 1 / 512, 201 / 512, shape = 190 / 200 },
    [Art.FOOT] = { file = 8069118, 0, 1, 1 / 512, 201 / 512, shape = 256 / 200 },
    [Art.POST] = { file = 8069114, 1 / 512, 191 / 512, 0, 1, shape = 190 / 256 },
}

-- The battlegrounds' paintings: the file; shape, how wide it is to its height when it is seen right (the old loading
-- screens are kept squeezed into squares); the parts of it shown on the first page (line), in a row of the history (row) and
-- on the card after a game (wide), each by its middle across, its top and its foot, as shares; at: how far across the place
-- that middle stands, where it is not in its middle; flip: it is turned over, for all in a row look to their figures. stage:
-- the part behind the character, its left, right, top and foot. color, what it is tinted with, plain: its own colors taken
-- out before; light: how much of it is laid over itself; glow, the light around its row and on the floor before it; marks,
-- the icon of the battleground's marks of honor.
local OLD = 4 / 3
local WARSONG = { file = 131883, shape = OLD, line = { 0.235, 0.347, 0.558, at = 0.40 },
    row = { 0.235, 0.370, 0.535, at = 0.40 }, wide = { 0.5, 0.414, 0.814 }, stage = { 0.02, 0.505, 0.20, 0.998 },
    color = { 1, 0.74, 0.62 }, light = 0.9, glow = { 1, 0.376, 0.22 }, marks = 134420 }
local ARATHI = { file = 131820, shape = OLD, line = { 0.868, 0.170, 0.355, at = 0.335, flip = true },
    row = { 0.868, 0.190, 0.335, at = 0.335, flip = true }, wide = { 0.5, 0.36, 0.76 },
    stage = { 0.995, 0.51, 0.199, 0.998 },
    color = { 0.96, 0.86, 0.76 }, light = 0.55, glow = { 1, 0.745, 0.314 }, marks = 133282 }
local ALTERAC = { file = 131861, shape = OLD, line = { 0.715, 0.281, 0.466, at = 0.355, flip = true },
    row = { 0.715, 0.302, 0.445, at = 0.355, flip = true }, wide = { 0.5, 0.246, 0.646 },
    stage = { 0.985, 0.50, 0.16, 0.96 },
    color = { 0.95, 0.95, 0.95 }, light = 0.2, glow = { 0.588, 0.51, 1 }, marks = 133308 }
-- This painting ends at 0.84 of its file.
local DARKSPEAR = { file = 8423398, shape = 2992 / 1684, line = { 0.405, 0.412, 0.673, at = 0.335 },
    row = { 0.405, 0.441, 0.644, at = 0.335 }, wide = { 0.49, 0.277, 0.723 }, stage = { 0.357, 0.698, 0.10, 0.84 },
    color = { 0.44, 0.78, 0.78 }, light = 0.3, plain = true, glow = { 0.353, 0.902, 0.863 },
    marks = 237427 }
-- What else the first page has: the world, a continent of either side, whose painting ends as that does, at its top too, and
-- the quests, the parchment of the quest log.
local WORLD = { file = 7963779, shape = 2992 / 1684, line = { 0.36, 0.386, 0.634, at = 0.34 },
    row = { 0.36, 0.413, 0.607, at = 0.34 }, wide = { 0.5, 0.30, 0.62 }, stage = { 0.30, 0.613, 0.162, 0.838 },
    color = { 1, 0.9, 0.9 }, light = 0.25, glow = { 1, 0.376, 0.22 } }
local QUEST = { file = "Interface\\QuestFrame\\QuestBG", shape = 1, line = { 0.285, 0.202, 0.418 },
    row = { 0.285, 0.226, 0.394 }, stage = { 0.03, 0.52, 0.02, 0.62 }, color = { 0.78, 0.60, 0.42 }, light = 0,
    glow = { 1, 0.745, 0.314 } }
-- 2996 is Warsong Gulch in the snow. One the log knows no painting of has Alterac's.
local FACES = { ["bg:489"] = WARSONG, ["bg:2996"] = WARSONG, ["bg:529"] = ARATHI, ["bg:30"] = ALTERAC,
    ["bg:2997"] = DARKSPEAR, world = WORLD, quest = QUEST }
-- The first three show a fighter of either side. For the Alliance they are cut to theirs: night elf, human, dwarf.
local function Theirs(face, its) return setmetatable(its, { __index = face }) end
local ALLIANCE = {
    [WARSONG] = Theirs(WARSONG, { line = { 0.80, 0.244, 0.426, at = 0.36, flip = true },
        row = { 0.80, 0.264, 0.406, at = 0.36, flip = true }, stage = { 0.98, 0.495, 0.20, 0.998 },
        color = { 0.62, 0.72, 1 }, glow = { 0.50, 0.55, 1 } }),
    [ARATHI] = Theirs(ARATHI, { line = { 0.135, 0.190, 0.364, at = 0.36 }, row = { 0.135, 0.210, 0.345, at = 0.36 },
        stage = { 0.005, 0.49, 0.199, 0.998 } }),
    [ALTERAC] = Theirs(ALTERAC, { line = { 0.215, 0.224, 0.411, at = 0.37 }, row = { 0.215, 0.245, 0.390, at = 0.37 },
        stage = { 0.015, 0.50, 0.16, 0.96 } }),
    [WORLD] = Theirs(WORLD, { file = 7963776, line = { 0.35, 0.331, 0.629, at = 0.35 },
        row = { 0.35, 0.364, 0.596, at = 0.35 }, color = { 0.9, 0.95, 1 }, glow = { 0.35, 0.60, 1 } }),
}
-- Of a key that has none here: Art.Other (Dungeons.lua) has one, or nil.
function Art.Face(key)
    if key and not FACES[key] then FACES[key] = Art.Other(key) end
    local face = FACES[key] or ALTERAC
    return Game.Alliance() and ALLIANCE[face] or face
end
