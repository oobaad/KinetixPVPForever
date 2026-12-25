local _, ns = ...
if not ns.NAME then return end

-- A place as a small picture to be clicked, as on the pages Groups and Attunements: its painting, and at its foot its name,
-- in two lines where it is too long for one, as in other languages; in the middle of one that is low. One that is lit has a
-- rim of gold; any other a click does something with is a little darker, and gets lighter under the pointer; one with which
-- a click does nothing is gray.

local PlaceTile = {}
ns.PlaceTile = PlaceTile
local Look = ns.Look

local LONG, HIGH, FADES = 96, 56, 0.7               -- its size, and from where the painting fades
local LOW, SMALLER = 40, 13                         -- up to this high it is a low one; its name's letters
local INSET, CORNER = 7, 8                          -- so far from its corner is what stands there; a low one's check
local ALIVE, GRAY = 0.8, 0.45                       -- how bright the painting is that can be clicked, and one that can not
PlaceTile.SIZE = { LONG, HIGH }

-- Click(tile): nothing comes of it where Put said that none can be. Put(key, name, x, y, its): the painting's key, where its
-- left top corner is, and of its what there is: lit; can, a click does something; word, a few letters at its right top;
-- done, a check there instead; high, how high it is, where that is another.
function PlaceTile.New(parent, Tip, Click)
    local tile = CreateFrame("Button", nil, parent)
    tile.painting = Look.Painting(tile, "BACKGROUND", -7, FADES)
    tile.dark = Look.Glow(tile, "BACKGROUND", -4, Look.NIGHT, 0.95)
    tile.shade = Look.Glow(tile, "BACKGROUND", -4, Look.NIGHT, 0.95)
    tile.light = Look.Flat(tile, "BACKGROUND", -3, Look.WHITE, 0.08)
    tile.light:SetBlendMode("ADD")
    tile.rim = Look.Rim(tile, "BORDER", Look.GOLD)
    tile.name, tile.rest = Look.Write(tile, Look.PLAIN, Look.CREAM), Look.Write(tile, Look.SMALL, Look.CREAM)
    tile.word, tile.check = Look.Write(tile, Look.SMALL, Look.CREAM), Look.Picture(tile, ns.Art.CHECK, "ARTWORK")
    Look.Tip(tile, function() return Tip(tile) end)
    function tile.Light(over)
        tile.light:SetShown(over and tile.can)
        tile.rim.Put(LONG, tile.high, tile.lit and 0.85 or over and tile.can and 0.4 or ns.Minimal() and 0.2 or 0)
    end
    tile:RegisterForClicks("LeftButtonUp")
    ns.Script(tile, "OnClick", function() if tile.can then Click(tile) end end)

    function tile.Put(key, name, x, y, its)
        local high = its.high or HIGH
        local low, word = high <= LOW, its.word ~= nil and not its.done
        local over = word or its.done == true
        tile.key, tile.lit, tile.can, tile.high = key, its.lit == true, its.can == true, high
        Look.Place(tile, x, y, LONG, high)
        Look.Place(tile.light, 0, 0, LONG, high)
        tile.painting.Put(key, "line", 0, 0, LONG, high, tile.lit and 1 or tile.can and ALIVE or GRAY)
        -- Letters at its top move the name of a low one down. A check does not: the name would jump at a click.
        local middle, wide = (low or ns.Minimal()) and high / 2 + (low and word and 7 or 0) or high - 11, LONG - 12
        -- Those of low ones begin smaller, so that nearly all of a page have one size.
        tile.name.size = low and SMALLER or Look.PLAIN
        local long, cut = Look.Say(tile.name, name, "CENTER", LONG / 2, middle, wide, 11)
        local first, rest = name:match("^(.*%S)%s+(%S+)$")
        tile.rest:SetShown(cut and rest ~= nil)
        if tile.rest:IsShown() then
            local lift = (low or ns.Minimal()) and 7 or 14
            long = Look.Say(tile.name, first, "CENTER", LONG / 2, middle - lift, wide, 10)
            long = math.max(long, (Look.Say(tile.rest, rest, "CENTER", LONG / 2, middle - lift + 14, wide, 10)))
        end
        tile.dark:SetShown(not ns.Minimal())
        for _, text in ipairs({ tile.name, tile.rest }) do
            Look.Tone(text, tile.lit and Look.BRIGHT or tile.can and Look.CREAM or Look.GRAY)
        end
        Look.Around(tile.dark, LONG / 2, low and middle or tile.rest:IsShown() and high - 16 or high - 9, long / 2 + 22,
            tile.rest:IsShown() and 28 or 20)
        tile.word:SetShown(word)
        tile.check:SetShown(its.done == true)
        tile.shade:SetShown(over and not ns.Minimal())
        long = tile.word:IsShown() and Look.Say(tile.word, its.word, "RIGHT", LONG - INSET, INSET + 5) or 12
        Look.Tone(tile.word, tile.lit and Look.CREAM or Look.PALE)
        local far = low and CORNER or INSET + 6
        Look.Around(tile.check, LONG - far, far, low and 5.5 or 7)
        Look.Around(tile.shade, LONG - INSET - long / 2, INSET + 5, long / 2 + 16, 17)
        tile.Light(tile:IsMouseOver())
        tile:Show()
    end
    return tile
end
