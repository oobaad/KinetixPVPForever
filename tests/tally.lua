-- The tests' own reckoning of what the log of KinetixPVPForever holds, apart from that of its pages: what each source brought
-- today, this week or in all, and row by row what there was, the newest first. For the tests of the recording, and to
-- compare the pages with (PageTotals.lua).
-- usage: local Tally = dofile("tests/tally.lua"); local found = Tally(w, "today"[, pick])   -- or "week", "all"
--   found.sources   { key ("bg:<name>", "world", "quest", "other", "earlier"), kind, name } and figures each, the most honor
--                   first; found.honor, found.points: the sums of all of them; found.sum: of the rows
--   found.rows      { kind, name, entry, number, on, within (its day: "Today", "Yesterday", the day's number, "Before") } and
--                   its figures; pick: those of the source with that key alone

local WORDS = { world = "World PVP", quest = "Quests", other = "Other", earlier = "Earlier Games" }
local OTHER = { loot = "Loot", item = "Items used", trade = "Trade", vendor = "Vendors", unknown = "Unknown" }
local FIELDS = { "honor", "points", "kills", "killHonor", "games", "won", "times", "rep", "deaths" }

local function Begin(its, figures)
    for _, field in ipairs(FIELDS) do its[field] = figures and figures[field] or 0 end
    return its
end
local function Reckon(sum, its)
    for _, field in ipairs(FIELDS) do sum[field] = sum[field] + its[field] end
end
local function Some(sum) return sum.honor + sum.points + sum.kills + sum.games + sum.times + sum.rep + sum.deaths > 0 end

-- A name as it is sorted: its numbers by their size, Week 2 before Week 10.
local function Sortable(name)
    return (name:lower():gsub("%d+", function(digits) return ("%08d"):format(tonumber(digits)) end))
end
local function Ahead(a, b)
    if (a.kind == "earlier") ~= (b.kind == "earlier") then return b.kind == "earlier" end
    if a.honor ~= b.honor then return a.honor > b.honor end
    if a.points ~= b.points then return a.points > b.points end
    return Sortable(a.name) < Sortable(b.name)
end

return function(w, tab, pick)
    tab = tab or "all"
    local ns = w.ns
    local char, Game = ns.char, ns.Game
    local today, week = Game.DayOf(Game.Time()), Game.Week()
    local rows = {}

    local function Row(key, figures)
        local word, rest = key:match("^(%a+):?(.*)$")
        local kind = (word == "bg" or word == "quest" or word == "other") and word or "world"
        local name = kind == "other" and (OTHER[rest] or OTHER.unknown) or char.names[key]
            or kind == "quest" and rest ~= "0" and ("Quest %d"):format(tonumber(rest) or 0) or OTHER.unknown
        return Begin({ kind = kind, name = name, source = kind == "bg" and "bg:" .. name or kind }, figures)
    end
    for number, entry in ipairs(char.log) do
        local at = ns.History.When(entry)
        if tab == "all" or tab == "today" and entry.day == today or tab == "week" and at >= week then
            local row = Row(entry.key, entry)
            row.entry, row.number, row.at, row.first = entry, number, at, entry.at
            row.on = char.match ~= nil and char.match.entry == number and not char.match.over
            row.within = entry.day == today and "Today" or entry.day == today - 1 and "Yesterday" or tostring(entry.day)
            if row.kind == "bg" or Some(row) then rows[#rows + 1] = row end
        end
    end
    table.sort(rows, function(a, b)
        if a.at ~= b.at then return a.at > b.at end
        return a.number > b.number
    end)
    if tab == "all" then
        local series, past = {}, {}
        for id, quest in pairs(char.done) do
            local name = Row("quest:" .. id).name
            local word = name:match("^(.-): ") or name
            series[word] = series[word] or { times = 0, honor = 0, points = 0, names = {} }
            local its = series[word]
            its.times, its.honor, its.points, its.names[name] = its.times + 1, its.honor + quest.honor, its.points + quest.points, true
        end
        for word, its in pairs(series) do
            local one = next(its.names)
            past[#past + 1] = Begin({ kind = "quest", source = "quest", name = next(its.names, one) and word or one }, its)
        end
        table.sort(past, Ahead)
        local recorded = 0
        for _, row in ipairs(rows) do recorded = recorded + row.points end
        for _, row in ipairs(past) do recorded = recorded + row.points end
        local before = ns.Recorder.Before(char.total, recorded)
        if before > 0 then
            table.insert(past, 1, Begin({ kind = "earlier", source = "earlier", name = WORDS.earlier }, { points = before }))
        end
        for _, row in ipairs(past) do
            row.past, row.within = true, "Before"
            rows[#rows + 1] = row
        end
    end

    local found, by = { sources = {}, rows = {}, honor = 0, points = 0, sum = Begin({}) }, {}
    for _, row in ipairs(rows) do
        if Some(row) then
            local its = by[row.source]
            if not its then
                its = Begin({ key = row.source, kind = row.kind, name = WORDS[row.kind] or row.name })
                by[row.source], found.sources[#found.sources + 1] = its, its
            end
            Reckon(its, row)
        end
        if not pick or row.source == pick then
            found.rows[#found.rows + 1] = row
            Reckon(found.sum, row)
        end
    end
    table.sort(found.sources, Ahead)
    for _, its in ipairs(found.sources) do found.honor, found.points = found.honor + its.honor, found.points + its.points end
    return found
end
