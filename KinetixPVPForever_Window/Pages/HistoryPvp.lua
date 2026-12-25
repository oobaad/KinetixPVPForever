local _, ns = ...
if not ns.NAME then return end

-- The page History: all PVP there was, day by day: every battleground game, the quests handed in, what a place in the world
-- gave, the duels (HistoryList.lua). The words at its top pick what of that is in view: all of it, one battleground,
-- World PVP, the duels or the quests; only those there is something of. From the page Groups it opens on the games with
-- one group or one player (HistoryPvp.With), told by a plate that a click takes away. The row picked, the newest game by
-- itself, stands on the stage with all there is to it (HistoryDetail.lua). The list's last group is what there was before
-- the log.

local HistoryPvp = {}
ns.HistoryPvp = HistoryPvp
local W, Game, Look, Controls, Totals, PageTotals = ns.W, ns.Game, ns.Look, ns.Controls, ns.Totals, ns.PageTotals

local OWN = { world = true, duel = true, quest = true }     -- the words that are no battleground
local page, nothing, list, match, switch, plate
local picked, shown                                 -- the entry picked, by its number; and the row that stands on the stage
local only, with                                    -- what is in view, by its key, nil for all; those he was with, by name

-- The words there are now, each with its key.
local function Words()
    local list_, some = { { "all", W.KINDS.all } }, PageTotals.Has()
    for _, key in ipairs(Game.FIELDS) do
        if some[key] then list_[#list_ + 1] = { key, Totals.Short(Game.FieldName(key) or key, key) } end
    end
    for _, key in ipairs({ "world", "duel", "quest" }) do
        if some[key] then list_[#list_ + 1] = { key, W.KINDS[key] } end
    end
    return list_
end

-- Of the games with some others: whether one is among them, by its number in the log. One other: every game with him; more:
-- those of the group they are.
local function Fits()
    if not with then return nil end
    if with[2] then
        local group = ns.Teammates.Known(with)
        return function(_, number) return group ~= nil and ns.Teammates.In(number) == group end
    end
    local n = ns.KnownPlayers.Number(with[1])
    return function(entry)
        for _, its in ipairs(entry.with or ns.EMPTY) do if its == n then return true end end
        return false
    end
end

function HistoryPvp.Make(window)
    page = ns.Stage.Page(window)
    nothing = Look.Write(page, Look.PLAIN, Look.GRAY)
    Look.Say(nothing, W.NOTHING_BY.history, "CENTER", (Look.LEFT + Look.RIGHT) / 2, 300)
    list = ns.HistoryList.New(page, function(row)
        Look.Sound("IG_CHARACTER_INFO_TAB")
        picked = row.number
        ns.Figure.Act(ns.Moves.Of(row.entry.result))
        ns.Redraw()
    end)
    switch = Controls.Switch(page, Look.PLAIN, function(key)
        Look.Sound("IG_CHARACTER_INFO_TAB")
        only, picked = key ~= "all" and key or nil, nil
        list.Reset()
        ns.Redraw()
    end, function(key) return { W.KIND_TIPS[key] or W.KIND_TIPS.bg:format(Game.FieldName(key) or "") } end)
    plate = Look.Chip(page, function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        with, picked = nil, nil
        list.Reset()
        ns.Redraw()
    end, function()
        local lines = { W.ONLY_WITH }
        for _, name in ipairs(with or ns.EMPTY) do lines[#lines + 1] = { name,
            tone = ns.Share.Tone(ns.KnownPlayers.Facts(name)) } end
        lines[#lines + 1] = { W.ALL_AGAIN, tone = Look.GRAY }
        return lines
    end)
    match = ns.HistoryDetail.Make(page.caption)
end

function HistoryPvp.Draw()
    local words = Words()
    local known = false
    for _, its in ipairs(words) do known = known or its[1] == only end
    if not known then only = nil end
    local days = PageTotals.History(only, Fits())
    shown = PageTotals.Row(days, picked) or PageTotals.Row(days)
    switch.Put(#words > 2 and words or ns.EMPTY, only or "all", "LEFT", Look.LEFT, Look.FIRST, Look.RIGHT - Look.LEFT)
    list.Fill(days, OWN[only] and only or only and "bg" or "all", shown and shown.number)
    plate:SetShown(with ~= nil)
    if with then
        list.since:Hide()
        plate.Put(W.CLOSE_IT:format(W.WITH_THEM:format(ns.GroupUp.Names(with, true))), "LEFT", list.begins, Look.FIRST + 46,
            { most = 210, least = 40, lit = true })
    end
    match.Put(shown)
    nothing:SetShown(list.items[1] == nil)
end

function HistoryPvp.Stage()
    if shown then return ns.HistoryDetail.Stage(shown) end
    return ns.SummaryPvp.Stage()
end
function HistoryPvp.Show(on) page.Turn(on) end
function HistoryPvp.Off() list.Empty() end

-- The list from its top, all of it, the newest game picked; a game picked by its number and brought into view, he moving for
-- how it ended; what there is of one kind alone, by its key; and the games with some others, by their names.
function HistoryPvp.Reset()
    picked, only, with = nil, nil, nil
    list.Reset()
end
function HistoryPvp.Find(number)
    local entry = ns.char.log[number]
    picked, only, with = number, nil, nil
    list.Find()
    if entry then ns.Figure.Act(ns.Moves.Of(entry.result)) end
end
function HistoryPvp.Only(key)
    HistoryPvp.Reset()
    only = key
end
function HistoryPvp.With(names)
    HistoryPvp.Reset()
    with = names
end
-- A word of the menu was clicked: whatever the list was narrowed down to, all of it is there again. Whether it was.
function HistoryPvp.All()
    if not (only or with) then return false end
    only, with = nil, nil
    list.Reset()
    return true
end

ns.Pages.Add(HistoryPvp, { key = "history", side = "pvp", menu = 20 })

-- Its pieces, for the tests.
function HistoryPvp.Parts()
    return { page = page, nothing = nothing, list = list, match = match, pane = list.pane, heads = list.heads,
        days = list.days, rows = list.rows, items = list.items, switch = switch, plate = plate, only = only, with = with }
end
