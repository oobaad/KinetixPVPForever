local _, ns = ...

-- What a rank is drawn with. The bar of its points: from red to orange as far as they go, with a light at its end, and how
-- far that is written on it: under the character on the Summary (RankCaption.lua), for the next rank on the page Ranks,
-- for each of his guild and friends (GuildPage.lua), and on the card after a game, with what the game gave drawn brighter
-- (ResultCard.lua). And its medal: the insignia on the cloth of his side in a golden ring, and the rank's number at its
-- lower right.

local RankBar = {}
ns.RankBar = RankBar
local Look, Art = ns.Look, ns.Art
local RED, ORANGE, NEW, END = { 0.56, 0.11, 0.07 }, { 1, 0.54, 0.17 }, { 1, 0.80, 0.45 }, { 1, 0.86, 0.60 }
local FOOT, SIDE = { 0.365, 0.271, 0.169 }, { 0.459, 0.349, 0.227 }     -- its lower edge, and those at its ends

-- One in a frame, from x on so wide, its top at y, so high; moved, all of it goes. Put(share, from, words): filled so
-- far, from 0 to 1; from: what is new begins there, nil for none; words: written in its middle, nil for none. It stands
-- over the light of a medal beside it.
function RankBar.New(parent, x, y, wide, high)
    local bar = Look.Room(parent, 2)
    local across, down = wide - 2, high - 2
    Look.Place(Look.Flat(bar, "BACKGROUND", 0, Look.BLACK, 0.72), x, y, wide, high)
    bar.fill = Look.Shade(bar, "BACKGROUND", 1, "HORIZONTAL", RED, 1, ORANGE, 1)
    bar.part = Look.Shade(bar, "BACKGROUND", 2, "HORIZONTAL", ORANGE, 1, NEW, 1)
    bar.shine = Look.Shade(bar, "BACKGROUND", 3, "VERTICAL", Look.WHITE, 0, Look.WHITE, 0.28)
    bar.glow = Look.Glow(bar, "BACKGROUND", 4, END, 0.34)
    bar.edge = {}
    for i, its in ipairs({ { Look.BRONZE, x, y, wide, 1 }, { FOOT, x, y + high - 1, wide, 1 }, { SIDE, x, y, 1, high },
        { SIDE, x + wide - 1, y, 1, high } }) do
        bar.edge[i] = Look.Flat(bar, "BORDER", 0, its[1], 0.9)
        Look.Place(bar.edge[i], its[2], its[3], its[4], its[5])
    end
    bar.text = Look.Write(bar, high >= 19 and Look.PLAIN or Look.SMALL, Look.WHITE)

    function bar.Put(share, from, words)
        share = math.max(0, math.min(1, share))
        from = math.max(0, math.min(share, from or share))
        local some = share > 0
        for _, piece in ipairs({ bar.fill, bar.shine, bar.glow }) do piece:SetShown(some) end
        bar.part:SetShown(from < share)
        bar.text:SetShown(words ~= nil)
        if words then Look.Say(bar.text, words, "CENTER", x + wide / 2, y + high / 2 + 0.5, across - 8, 9) end
        if not some then return end
        local long = math.max(1, across * share)
        Look.Place(bar.fill, x + 1, y + 1, long, down)
        Look.Place(bar.shine, x + 1, y + 1, long, down * 0.42)
        if from < share then Look.Place(bar.part, x + 1 + across * from, y + 1, across * (share - from), down) end
        Look.Around(bar.glow, x + 1 + long, y + high / 2, high * 0.9, high)
    end
    return bar
end

-- The medal, so large; level: how far above the parent it stands. Put(rank, x, y, sign): where its middle is; where he has
-- no rank yet the crest of his side is in it, and no number; sign: another piece of the game's art in place of the rank's.
function RankBar.Medal(parent, size, level)
    local medal, k, side = Look.Room(parent, level), size / 100, Art.Side()
    medal.glow = Look.Glow(medal, "BACKGROUND", 0, side.shine, 0.42)
    medal.field = Look.Piece(medal, side.field, "BACKGROUND", 1)
    medal.ring = Look.Piece(medal, Art.MEDAL, "BORDER", 0)
    medal.sign = Look.Picture(medal, nil, "ARTWORK", 0)
    medal.rim, medal.disc = Look.Flat(medal, "ARTWORK", 6, Look.GOLD), Look.Flat(medal, "ARTWORK", 7, Look.NIGHT)
    medal.number = Look.Write(medal, Look.PLAIN, Look.GOLD)
    for _, piece in ipairs({ medal.field, medal.rim, medal.disc }) do Look.Round(piece) end
    function medal.Put(rank, x, y, sign)
        local ranked = (rank or 0) > 0
        Look.Around(medal.glow, x, y, 67 * k)
        Look.Around(medal.field, x, y, 39.4 * k)
        Look.Around(medal.ring, x, y, 96.3 * k, 84.1 * k)
        Look.Cut(medal.sign, sign or Art.Emblem(rank))
        Look.Around(medal.sign, x, y, (sign and 36 or 32.5) * k)
        Look.Around(medal.rim, x + 32 * k, y + 32 * k, 15 * k)
        Look.Around(medal.disc, x + 32 * k, y + 32 * k, 13 * k)
        for _, piece in ipairs({ medal.rim, medal.disc, medal.number }) do piece:SetShown(ranked) end
        if ranked then Look.Say(medal.number, tostring(rank), "CENTER", x + 32 * k + 0.5, y + 32 * k, 24 * k, 10) end
        medal:Show()
    end
    return medal
end
