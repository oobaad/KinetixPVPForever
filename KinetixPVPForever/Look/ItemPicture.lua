local _, ns = ...

-- The picture of an item, with a rim in the color of its quality.

local ItemPicture = {}
ns.ItemPicture = ItemPicture
local Look, Character = ns.Look, ns.Character
local RIM = 1.5
local UNCOMMON = { 0.36, 0.86, 0.30 }               -- the game's green, a little lighter on this ground

-- The color of an item's quality, as the game has them, a little lighter on this ground; cream for what it has yet to tell.
function ItemPicture.Tone(id)
    local quality = id and Character.Quality(id)
    return quality == 4 and Look.EPIC or quality == 3 and Look.RARE or quality == 2 and UNCOMMON or Look.CREAM
end

-- A piece's picture. Put(icon, x, y, size, its): where, and of its what there is: tone, the color of its rim; lit, tried on
-- him, the rim white; dim, not his yet, gray and darker; ready, he has all it takes: a light around it; dead, a click does
-- nothing.
function ItemPicture.New(parent, Tip, Click)
    local piece = CreateFrame("Button", nil, parent)
    piece.glow = Look.Glow(piece, "BACKGROUND", -2, Look.WARM, 0.9)
    piece.rim, piece.ground = Look.Flat(piece, "BACKGROUND", 0, Look.GOLD), Look.Flat(piece, "BACKGROUND", 1, Look.NIGHT)
    piece.icon = Look.Picture(piece, nil, "ARTWORK")
    piece.light = Look.Flat(piece, "ARTWORK", 1, Look.WHITE, 0.18)
    piece.light:SetBlendMode("ADD")
    piece.light:Hide()
    Look.Tip(piece, function() return Tip(piece) end)
    function piece.Light(over) piece.light:SetShown(over and not piece.dead) end
    piece:RegisterForClicks("LeftButtonUp")
    ns.Script(piece, "OnClick", function() if not piece.dead then Click(piece) end end)

    function piece.Put(icon, x, y, size, its)
        piece.dead, piece.lit, piece.ready = its.dead, its.lit, its.ready
        Look.Place(piece, x, y, size, size)
        Look.Place(piece.rim, -RIM, -RIM, size + 2 * RIM, size + 2 * RIM)
        Look.Tint(piece.rim, its.lit and Look.WHITE or its.tone or Look.BLACK, (its.lit or not its.dim) and 1 or 0.55)
        for _, part in ipairs({ piece.ground, piece.light }) do Look.Place(part, 0, 0, size, size) end
        Look.Icon(piece.icon, icon or Look.UNKNOWN)
        Look.Place(piece.icon, 0, 0, size, size)
        local dim = its.dim and not its.lit
        piece.icon:SetDesaturation(dim and 1 or 0)
        Look.Tint(piece.icon, Look.WHITE, dim and 0.6 or 1)
        piece.glow:SetShown(its.ready == true)
        Look.Around(piece.glow, size / 2, size / 2, size * 0.95)
        piece.Light(piece:IsMouseOver())
        piece:Show()
    end
    return piece
end
