local _, ns = ...
if not ns.NAME then return end

-- What the page History is made of on both tabs: a line for each day, a row for each game, run or whatever else there was,
-- over the painting of its place, and the words that lead to those it was with. Where the page was opened for some of it
-- alone, two words over the list bring all of it back, and that part again. For that a page is told here.only, the key of a
-- place, or here.with, the names of a group; here.all: all of it is in view all the same.

local HistoryRows = {}
ns.HistoryRows = HistoryRows
local W, Look, Rows = ns.W, ns.Look, ns.Rows

local MIDDLE = 268                                  -- where the figure in the middle of a row and of a day's line is
HistoryRows.TIMES = 339                             -- and "7 times", which leaves a quest's long name more room

-- A day's line: big: a figure for all of it.
function HistoryRows.Day(words, big, Tip)
    return Rows.Heading({ words = words, big = big, at = MIDDLE, high = 26, gap = 15, Tip = Tip })
end

-- its: { place, name, big: how it ended, right: what it gave, sign: the picture before that, lit, Click, Tip }. After a year
-- there are thousands of them, and few are in view: all but the last three may be what Of() gives, asked for as it is drawn.
function HistoryRows.Row(its, Of)
    its.wide, its.high, its.at, its.size = 70, 41, MIDDLE, ns.Style.LINE
    local row = Rows.Place(its)
    local Draw = row.Draw
    function row.Draw(pen, wide)
        for key, value in pairs(Of and Of() or ns.EMPTY) do row[key] = value end
        Draw(pen, wide)
    end
    return row
end

function HistoryRows.Narrowed(here) return (here.only or here.with) ~= nil and not here.all end
-- name: what the part is called.
function HistoryRows.Words(list, here, name)
    if not (here.only or here.with) then return end
    list.choices, list.picked = { { "all", W.ALL }, { "own", name } }, here.all and "all" or "own"
    function list.Pick(key) here.all, here.pick = key == "all", nil end
end

-- With whom one was, as a link of the window's left (Stage.lua), with all of them under the pointer; a click opens their
-- group on the page Groups. nil for one he was at alone. entry: of the log or of the runs; number: its number there.
function HistoryRows.With(entry, number, pve)
    if not (entry.with and entry.with[1]) then return nil end
    local book = ns.Teammates.Of(pve)
    local names, group = book.Names(entry.with), book.In(number)
    return { W.WITH_THEM:format(ns.GroupUp.Names(names, true)), group and function()
        ns.Go("groups", { list = "past", pick = group.first })
    end, function()
        local lines = { pve and W.WENT_WITH or W.QUEUED_WITH }
        for _, name in ipairs(names) do
            lines[#lines + 1] = { name, tone = ns.Share.Tone(ns.KnownPlayers.Facts(name)) }
        end
        if group then lines[#lines + 1] = { W.THEIR_GROUP, tone = Look.GRAY } end
        return lines
    end }
end
