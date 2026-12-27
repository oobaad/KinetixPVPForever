local _, ns = ...
if not ns.NAME then return end

-- All dungeons there are: how often he has cleared each, and how much better than what he wears there is in it; those he has
-- cleared most often first, then those for the highest levels. At the left the player himself, as on the Summary. The raids
-- stand under them where they are not on that one yet.

local DungeonsPage = {}
ns.DungeonsPage = DungeonsPage
local W, Style, Rows, PlaceRows, Dungeons, RunTotals = ns.W, ns.Style, ns.Rows, ns.PlaceRows, ns.Dungeons, ns.RunTotals

local HIGHEST = 60
local CLEARED, UPGRADES = 322, Style.WIDE - Style.INSET     -- the right ends of the words over the figures

function DungeonsPage.Left() return ns.SummaryPve.Left() end

function DungeonsPage.Right()
    PlaceRows.Fresh(true)
    local list, all, cleared = {}, {}, {}
    for _, its in ipairs(Dungeons.LIST) do
        if not its.raid then all[#all + 1], cleared[its] = its, RunTotals.Cleared(its.key) end
    end
    table.sort(all, function(a, b)
        if cleared[a] ~= cleared[b] then return cleared[a] > cleared[b] end
        if (a.high == HIGHEST) ~= (b.high == HIGHEST) then return a.high == HIGHEST end
        if a.low ~= b.low then return a.low > b.low end
        return a.key < b.key
    end)
    list[1] = Rows.Heading({ words = W.RUN_KINDS.now, columns = { { UPGRADES, W.FIGURES.gear },
        cleared[all[1]] > 0 and { CLEARED, W.FIGURES.cleared } or nil } })
    for _, its in ipairs(all) do list[#list + 1] = PlaceRows.Dungeon(its, true) end
    if not ns.SummaryPve.Raids() then
        list[#list + 1] = Rows.Heading({ words = W.RUN_KINDS.raid })
        local raids = Dungeons.For(ns.Character.Level(), RunTotals.Seen())
        for _, its in ipairs(raids) do list[#list + 1] = PlaceRows.Raid(its) end
    end
    return list
end

ns.Pages.Add(DungeonsPage, { key = "dungeons", side = "pve", under = "summary" })
