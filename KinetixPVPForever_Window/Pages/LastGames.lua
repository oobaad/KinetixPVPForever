local _, ns = ...
if not ns.NAME then return end

-- The last battlegrounds, a line for each: how it ended, and the honor, the Rank Points and the reputation it gave. They
-- stand on the Summary under the player's rank in the minimal view, where he does not stand himself. A click on one opens
-- it on the page History.

local LastGames = {}
ns.LastGames = LastGames
local W, Game, Look, Controls, Totals, Dates = ns.W, ns.Game, ns.Look, ns.Controls, ns.Totals, ns.Dates
local ROW, INSET, HEAD = ns.Stage.ROW, 8, 16        -- a line's height, the room at its ends, from the heads to the first one
local X, WIDE = Look.SIDE - INSET, Look.END - Look.SIDE + 2 * INSET
local SCORE = 104                                   -- where the score begins; the right ends of the figures
local ENDS = { { "honor", 266 }, { "points", 356 }, { "rep", WIDE - INSET } }

local function Tell(entry)
    if not entry then return nil end
    return { ns.char.names[entry.key] or W.UNKNOWN,
        W.AT_CLOCK:format(Dates.DayName(entry.day), Dates.Clock(ns.History.When(entry))), { W.SHOW_IT, tone = Look.GRAY } }
end

-- Put(y, foot): from there down to there. Hide().
function LastGames.New(parent)
    local latest = { rows = {}, heads = {}, title = Look.Write(parent, Look.PLAIN, Look.GOLD) }
    for _, its in ipairs(ENDS) do latest.heads[its[1]] = Look.Write(parent, Look.SMALL, Look.COLD) end

    local function Row(i)
        local row = CreateFrame("Button", nil, parent)
        Controls.Ground(row)
        row.name, row.score = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Write(row, Look.PLAIN, Look.CREAM)
        row.figures, row.cap = {}, Look.Write(row, Look.SMALL, Look.GRAY)
        for _, its in ipairs(ENDS) do row.figures[its[1]] = Look.Write(row, Look.PLAIN, Look.CREAM) end
        Look.Tip(row, function() return Tell(row.entry) end)
        row:RegisterForClicks("LeftButtonUp")
        ns.Script(row, "OnClick", function() ns.OpenGame(row.number) end)
        latest.rows[i] = row
        return row
    end
    local function Put(row, number, y, faint)
        local entry, middle = ns.char.log[number], ROW / 2
        row.entry, row.number = entry, number
        Look.Place(row, X, y, WIDE, ROW)
        row.Ground(WIDE, ROW, false, faint)
        Look.Say(row.name, Totals.Short(ns.char.names[entry.key] or W.UNKNOWN, entry.key), "LEFT", INSET, middle,
            SCORE - INSET - 8, 11)
        local score = entry.score and entry.result ~= "left" and Totals.Score(entry.score[1], entry.score[2])
        Look.Tone(row.score, entry.result == "won" and Look.GREEN or entry.result == "lost" and Look.RED or Look.COLD)
        Look.Say(row.score, score or W.ENDS[entry.result] or W.OVER, "LEFT", SCORE, middle, 100, 11)
        for _, its in ipairs(ENDS) do
            local figure = entry[its[1]] or 0
            Controls.Count(row.figures[its[1]], figure > 0 and figure or nil, "RIGHT", its[2], middle)
        end
        local full = entry.full and (entry.honor or 0) == 0 and entry.result ~= "left"
        row.cap:SetShown(full == true)
        if full then Look.Say(row.cap, W.AT_CAP, "RIGHT", ENDS[1][2], middle) end
        row:Show()
    end

    function latest.Put(y, foot)
        local log, many, now = ns.char.log, 0, ns.char.match and ns.char.match.entry
        local most, first = math.floor((foot - y - HEAD) / ROW), y + HEAD
        for number = #log, 1, -1 do
            if many >= most then break end
            local entry = log[number]
            if entry.result and Game.IsField(entry.key) and number ~= now then
                many = many + 1
                Put(latest.rows[many] or Row(many), number, first + (many - 1) * ROW, many % 2 == 1)
            end
        end
        for i = many + 1, #latest.rows do latest.rows[i]:Hide() end
        latest.title:SetShown(many > 0)
        for _, its in ipairs(ENDS) do latest.heads[its[1]]:SetShown(many > 0) end
        if many == 0 then return end
        Look.Say(latest.title, W.LAST_GAMES, "LEFT", Look.SIDE, y)
        for _, its in ipairs(ENDS) do Look.Say(latest.heads[its[1]], W.HEADS[its[1]], "RIGHT", X + its[2], y + 1) end
    end
    function latest.Hide()
        for _, row in ipairs(latest.rows) do row:Hide() end
        latest.title:Hide()
        for _, head in pairs(latest.heads) do head:Hide() end
    end
    return latest
end
