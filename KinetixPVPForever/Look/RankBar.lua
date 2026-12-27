local _, ns = ...

-- The bar of a rank's points on the card after a game: from red to orange as far as they go, with a light at its end, how
-- far that is written on it, and what the game gave drawn brighter (ResultCard.lua). And the bar of the time that is left to
-- enter a battleground (ReadyTime.lua).

local RankBar = {}
ns.RankBar = RankBar
local Look = ns.Look
local RED, ORANGE, NEW, END = { 0.56, 0.11, 0.07 }, { 1, 0.54, 0.17 }, { 1, 0.80, 0.45 }, { 1, 0.86, 0.60 }
local FOOT, SIDE = { 0.365, 0.271, 0.169 }, { 0.459, 0.349, 0.227 }     -- its lower edge, and those at its ends

-- One in a frame, from x on so wide, its top at y, so high; moved, all of it goes. Put(share, from, words): filled so
-- far, from 0 to 1; from: what is new begins there, nil for none; words: written in its middle, nil for none.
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
