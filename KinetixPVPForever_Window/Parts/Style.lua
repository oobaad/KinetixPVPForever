local _, ns = ...
if not ns.NAME then return end

-- How the window looks: the places every page keeps to, the sizes of what is written, and the colors. A page has one
-- picture at its left, with its name and one large figure on it (Stage.lua), and one list at its right (Column.lua);
-- both are drawn by a pen (Pen.lua), with these.

local Style = {}
ns.Style = Style
local Look = ns.Look

local function Color(hex)
    local color = {}
    for part in hex:gmatch("%x%x") do color[#color + 1] = tonumber(part, 16) / 255 end
    return color
end
Style.Color = Color

-- Places, in the window's units: where the menu ends and the pictures begin; how wide the picture at the left is; where all
-- that is written on it begins, and where the lit button ends; the left, the right and the width of the list; and how far in
-- what is in a row of it begins and ends.
Style.TOP, Style.PART = Look.MENU, 640
Style.LEFT, Style.LAST = 40, 520
Style.FROM, Style.TO, Style.WIDE, Style.INSET = 560, 1012, 452, 14
-- Where the character stands, unless a page says otherwise: the middle of the light he stands in, and how tall he is,
-- without what his helmet has on top.
Style.STAND = { x = 254, y = 469.5, high = 319 }

-- The sizes: what stands under a name, or over a column; lines and the menu; a name; a figure; the name at the left; the
-- one large figure there.
Style.SMALL, Style.LINE, Style.NAME, Style.FIGURE, Style.TITLE, Style.GREAT = 15, 17, 20, 24, 28, 58

-- The colors: the window's ground, that of a row and of the one picked, as they are to the eye, for what fades into them;
-- the light on what the mouse can take; what is written, what matters less, and what can not be had; what is picked, or the
-- name of a part; a word of the menu; won and lost; the edge of all that has one.
Style.NIGHT, Style.ROW, Style.LIT = Color("0c0806"), Color("18130e"), Color("352919")
Style.GROUND, Style.PICKED, Style.LIGHT = Color("ffdea5"), Color("ffcd78"), Color("ffe2aa")
Style.CREAM, Style.DIM, Style.LOW = Look.CREAM, Color("bcae97"), Color("94876f")
Style.GOLD, Style.BRIGHT, Style.MENU = Look.GOLD, Color("ffe6b0"), Color("cfc2ab")
Style.WIN, Style.LOSS, Style.BETWEEN = Color("7ddf72"), Color("ff806a"), Color("b5a78f")
Style.WON, Style.BEATEN = Color("62c25c"), Color("d9604e")  -- the same as a flat ground
Style.EDGE, Style.BRONZE = Color("6b5232"), Color("c69a55")
Style.UNREACHED_LEGENDARY = Color("e07f1e")
Style.GREEN = Color("66e05c")
-- A bar, from its left end to its right: the rank's, and a standing's.
Style.RANK, Style.STANDING = { Color("8e1410"), Color("c8551d") }, { Color("24561f"), Color("4fae47") }

-- What an item is worth, by the game's number for that; a little lighter than the game has them, for this ground.
local WORTH = { Style.CREAM, Style.GREEN, Color("62aaff"), Color("cf93ff"), Color("ff9a2e") }
Style.RARE, Style.EPIC, Style.LEGENDARY = WORTH[3], WORTH[4], WORTH[5]
function Style.Worth(quality) return WORTH[quality or 1] or Style.LOW end
function Style.Item(id) return Style.Worth(ns.Character.Quality(id)) end

-- A class, by the game's word for it, in the game's own color for that, as it is on the cards too.
local classes = {}
function Style.Class(class)
    if not class then return Style.CREAM end
    classes[class] = classes[class] or ns.Share.Tone({ class = class })
    return classes[class]
end
-- The same color of one who is not there now.
local faint = {}
function Style.Faint(color)
    faint[color] = faint[color] or { color[1] * 0.6, color[2] * 0.6, color[3] * 0.6 }
    return faint[color]
end

-- So many won and lost, as every record is written: "29–24", in green and in red.
function Style.Record(won, lost)
    return Look.Signed(ns.Thousands(won), Style.WIN) .. Look.Signed("–", Style.BETWEEN)
        .. Look.Signed(ns.Thousands(lost), Style.LOSS)
end
-- How many of a hundred that were won.
function Style.Share(won, lost) return math.floor(100 * won / math.max(1, won + lost) + 0.5) .. "%" end
