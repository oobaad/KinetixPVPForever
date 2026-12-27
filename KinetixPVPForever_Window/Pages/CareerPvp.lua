local _, ns = ...
if not ns.NAME then return end

-- The Career of the tab PVP: at the left the player himself with all the battlegrounds he has won and lost, and how the last
-- twenty of them went, the newest at the right; at the right what he did in all of them together, in one of them on average,
-- or the most there was in a single one, as is picked (here.view: "all", "each", "best"). It is by the game's own count,
-- which goes on whether or not this log does, and by the log where the game has none (CareerTotals.lua). What each
-- battleground has of a figure stands under the pointer; a click on a best leads to the game it was in.

local CareerPvp = {}
ns.CareerPvp = CareerPvp
local W, Game, Look, Style, Totals, Dates, Rows = ns.W, ns.Game, ns.Look, ns.Style, ns.Totals, ns.Dates, ns.Rows
local PageTotals, CareerTotals, Stage = ns.PageTotals, ns.CareerTotals, ns.Stage

local BIG, LAST, STEP, BLOCK, HIGH = 503, 20, 17, 13, 11    -- the middle of the large figure; so many games, from one to the
local WON, LOST, WORD = 550, 561, 352               -- next, and how large one is; the tops of one won and of one lost, and
                                                    -- where the word behind them begins
local HE = { 257, 448, 310 }                        -- where he stands, and how tall
local ROW, GAP = 44, 6                              -- a row of the list, and from one to the next
local BEST = { "kills", "blows", "honor", "damage", "healing", "row" }

local function Since() return W.SINCE:format(ns.PlaceRows.Began()) end
local function Name(entry) return ns.char.names[entry.key] or W.UNKNOWN end
local function When(entry) return W.AT_CLOCK:format(Dates.DayName(entry.day), Dates.Clock(ns.History.When(entry))) end

------------------------------------------------------------------ at the left

-- The numbers of the last games that are over, the newest first.
local function Last()
    local log, now, list = ns.char.log, ns.char.match and ns.char.match.entry, {}
    for number = #log, 1, -1 do
        if #list >= LAST then break end
        if log[number].result and Game.IsField(log[number].key) and number ~= now then list[#list + 1] = number end
    end
    return list
end

local function Blocks(pen, list, up)
    for i, number in ipairs(list) do
        local entry, x = ns.char.log[number], Style.LEFT + (#list - i) * STEP
        local won = entry.result == "won"
        pen:Flat(x, (won and WON or LOST) - up, BLOCK, HIGH, won and Style.WON or Style.BEATEN)
        pen:Spot(x - (STEP - BLOCK) / 2, WON - 4 - up, STEP, 2 * HIGH + 8, { Click = function() ns.OpenGame(number) end,
            Tip = function()
                local score = entry.score and Totals.Score(entry.score[1], entry.score[2]) or ""
                return { Name(entry), { (W.RESULTS[entry.result] or "%s"):format(score):gsub("^ *(.-) *$", "%1"), "" },
                    When(entry), { W.SHOW_IT, tone = Look.GRAY } }
            end })
    end
    pen:Text(W.LAST_SO:format(#list), "LEFT", Style.LEFT + #list * STEP + WORD - LAST * STEP, WON + HIGH - up, Style.LINE,
        Style.DIM)
end

-- What each battleground has of the games, and how much of everything the game counts in one of them alone.
local LOCAL = { "flags", "returned", "bases", "held", "towers", "guarded" }
local function TellRecord(all)
    local lines = { { W.GAMES, ns.Thousands(all.won + all.lost) } }
    for _, field in ipairs(all.fields) do lines[#lines + 1] = { field.name, Style.Record(field.won, field.lost) } end
    for _, what in ipairs(LOCAL) do
        if all.sum[what] then lines[#lines + 1] = { W.CAREER[what], ns.Thousands(all.sum[what]) } end
    end
    lines[#lines + 1], lines.long = W.REST_LOST, true
    return lines
end

function CareerPvp.Left()
    local all, last = CareerTotals.All(), Last()
    return { x = HE[1], y = HE[2], high = HE[3], pose = "ready", Draw = function(pen)
        local up = ns.Standing.Rise()
        if all.won + all.lost > 0 then
            Stage.Big(pen, { big = Style.Record(all.won, all.lost),
                after = W.SO_WON:format(Look.Signed(Style.Share(all.won, all.lost), Style.CREAM)),
                Tip = function() return TellRecord(all) end }, BIG - up)
        end
        if last[1] then Blocks(pen, last, up) end
    end }
end

------------------------------------------------------------------ the list

local function Row(words, figure, its)
    its = its or {}
    its.words, its.figure, its.high, its.gap = words, figure, ROW, GAP
    return Rows.Plain(its)
end

-- One figure in all, and what of it is from where: parts, { name, figure } each; note: what else there is to say.
local function Parted(words, sum, parts, note)
    if sum <= 0 then return nil end
    return Row(words, sum, { Tip = function()
        local lines = { words, long = true }
        for _, part in ipairs(parts) do
            if part[2] > 0 then lines[#lines + 1] = { part[1], ns.Thousands(part[2]) } end
        end
        lines[#lines + 1] = note
        return lines
    end })
end

local LOGGED = { damage = true, healing = true }
local function All(all)
    local list, fields, rest = {}, PageTotals.Summary()
    local _, kills, blows = CareerTotals.Kills()
    local world = { kills = kills, blows = blows, deaths = 0 }
    for _, its in ipairs(rest) do if its.key == Game.WORLD then world.deaths = its.deaths end end
    for _, what in ipairs({ "kills", "blows", "deaths", "honor", "damage", "healing" }) do
        local parts, sum = {}, 0
        if what == "honor" then
            for _, some in ipairs({ fields, rest }) do
                for _, its in ipairs(some) do parts[#parts + 1], sum = { its.name, its.honor }, sum + its.honor end
            end
        else
            for _, field in ipairs(all.fields) do
                parts[#parts + 1], sum = { field.name, field.sum[what] or 0 }, sum + (field.sum[what] or 0)
            end
            parts[#parts + 1], sum = { W.WORLD, world[what] or 0 }, sum + (world[what] or 0)
        end
        -- All the kills there ever were, by the game: more than it has of these places together.
        local every = what == "kills" and Game.Kills() or 0
        if every > sum then parts[#parts + 1], sum = { W.OTHER, every - sum }, every end
        list[#list + 1] = Parted(W.CAREER[what], sum, parts, (LOGGED[what] or what == "honor") and Since() or nil)
    end
    local won, lost = CareerTotals.Duels()
    if won + lost > 0 then
        list[#list + 1] = Row(W.DUELS, Style.Record(won, lost), {
            Click = function() ns.Go("history", { only = "duel" }) end,
            Tip = function()
                return { W.DUELS_EVER, { W.CAREER.won, ns.Thousands(won) }, { W.LOST, ns.Thousands(lost) } }
            end })
    end
    return list
end

local function Each(all)
    local list, fields = {}, PageTotals.Summary()
    for _, what in ipairs({ "kills", "blows", "deaths", "honor", "damage", "healing" }) do
        local parts, sum, games = {}, 0, 0
        local function Add(name, many, of)
            local one = CareerTotals.Each(many, of)
            if one then parts[#parts + 1] = { name, one } end
            sum, games = sum + (many or 0), games + (of or 0)
        end
        if what == "honor" then
            for _, its in ipairs(fields) do Add(its.name, its.honor, its.games) end
        else
            for _, field in ipairs(all.fields) do Add(field.name, field.sum[what], field.games[what]) end
        end
        local one = CareerTotals.Each(sum, games)
        if one then
            list[#list + 1] = Row(W.CAREER[what], one, { Tip = function()
                local lines = { { W.CAREER[what], W.A_GAME } }
                for _, part in ipairs(parts) do lines[#lines + 1] = part end
                lines[#lines + 1] = (LOGGED[what] or what == "honor") and Since() or nil
                return lines
            end })
        end
    end
    return list
end

local function Best()
    local list, most = {}, PageTotals.Records()
    for _, what in ipairs(BEST) do
        local number = most[what]
        local entry = what ~= "row" and number and ns.char.log[number]
        if entry then
            list[#list + 1] = Row(W.CAREER[what], entry[what], { Click = function() ns.OpenGame(number) end,
                Tip = function() return { Name(entry), When(entry), { W.SHOW_IT, tone = Look.GRAY } } end })
        elseif what == "row" and number > 0 then
            list[#list + 1] = Row(W.WIN_STREAK, number, { Tip = function() return { W.ROW, Since() } end })
        end
    end
    return list
end

local VIEWS = { { "all", W.IN_ALL }, { "each", W.A_GAME }, { "best", W.THE_BEST } }
local TIPS = { all = W.IN_ALL_TIP, each = W.A_GAME_TIP, best = W.THE_BEST_TIP }
function CareerPvp.Right(here)
    local view = here.view or "all"
    local list = view == "best" and Best() or (view == "each" and Each or All)(CareerTotals.All())
    if not list[1] then
        list = { Rows.Plain({ words = W.SMALL:format(view == "all" and W.NOTHING_BY.career or W.NONE_YET), bare = true }) }
    end
    list.choices, list.picked, list.Pick = VIEWS, view, function(key) here.view = key end
    list.Tip = function(key) return { TIPS[key], long = true } end
    return list
end

ns.Pages.Add(CareerPvp, { key = "career", side = "pvp", menu = 40 })
