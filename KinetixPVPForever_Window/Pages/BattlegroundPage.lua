local _, ns = ...
if not ns.NAME then return end

-- A battleground's own page: at the left it itself with the games won and lost there ever, what he does in one, and the way
-- to all his games there; at the right what a game gives, won and lost; how its side thinks of him, and how many wins it is
-- to the next standing; what its quartermaster has for his class, gray as long as he may not have it, and his marks; and who
-- of his guild, communities and friends is up for it now. here.place: which one.

local BattlegroundPage = {}
ns.BattlegroundPage = BattlegroundPage
local W, Game, Look, Style, Art, Totals, Rows = ns.W, ns.Game, ns.Look, ns.Style, ns.Art, ns.Totals, ns.Rows
local PageTotals, CareerTotals, PvpGear, PvpQuests, GroupRows = ns.PageTotals, ns.CareerTotals, ns.PvpGear, ns.PvpQuests,
    ns.GroupRows

local END = Style.WIDE - Style.INSET
local COLUMNS = { honor = 240, points = 350, rep = END }    -- the right ends of what a game gives
local POINTLESS = { honor = 330, rep = END }        -- and where that is no Rank Points
local LAST = 8                                      -- the last standing
-- How far it is from the beginning of a standing to that of the next one.
local TAKES = { 3000, 3000, 3000, 3000, 6000, 12000, 21000 }

local function Whole(figure)
    figure = figure and math.floor(figure + 0.5)
    return figure and figure > 0 and figure or nil
end

------------------------------------------------------------------ at the left

-- What PageTotals.Summary has of it.
local function Its(key)
    for _, list in ipairs({ PageTotals.Summary() }) do
        for _, its in ipairs(list) do if its.key == key then return its end end
    end
end

-- What he does in a game: what stands on the page, and what more there is under the pointer.
local SHOWN = { kills = W.KILLS_SO, deaths = W.DEATHS_SO, damage = { W.SO_DAMAGE, W.SO_DAMAGE } }
local SHIFT = { 0, -30, -80 }                       -- by its place in the line: the last word is a long one
local function Facts(key)
    local field, facts = CareerTotals.Field(key), {}
    local function Each(what) return field and CareerTotals.Each(field.sum[what], field.games[what]) end
    local function Tell()
        local lines = { W.A_GAME }
        for _, what in ipairs(CareerTotals.ORDER) do
            if Each(what) then lines[#lines + 1] = { W.CAREER[what], Each(what) } end
        end
        local queued = PageTotals.Queued(key)
        for _, part in ipairs({ "alone", "group" }) do
            local its = queued[part]
            if its then lines[#lines + 1] = { W.QUEUED_AS[part], Totals.Score(its.won, its.lost) } end
        end
        if queued.wait then lines[#lines + 1] = { W.USUAL_WAIT, Totals.Span(queued.wait) } end
        local row = PageTotals.Records(key).row
        if row > 1 then lines[#lines + 1] = { W.ROW, ns.Thousands(row) } end
        return lines
    end
    for _, what in ipairs({ "kills", "deaths", "damage" }) do
        local sum, games = field and field.sum[what], field and field.games[what]
        local one = sum and games and games > 0 and sum / games or 0
        if one > 0 then
            local round = one < 1 and Each(what) or math.floor(one + 0.5)
            facts[#facts + 1] = { round, SHOWN[what][round == 1 and 1 or 2], shift = SHIFT[#facts + 1], Tip = Tell }
        end
    end
    return facts
end

function BattlegroundPage.Left(here)
    local key = here.place
    local its = Its(key)
    local called = Game.CallToArms()[key]
    local left = { place = key, name = Game.FieldName(key) or its and its.name or "", sub = called and W.CALLED or nil,
        subtone = Style.GOLD, facts = Facts(key), button = GroupRows.Ready(key, ns.Queue.Mine()) }
    local won, lost = 0, 0
    if its then won, lost = CareerTotals.Games(its) end
    if won + lost > 0 then
        left.big, left.after = Style.Record(won, lost), W.SO_WON:format(Look.Signed(Style.Share(won, lost), Style.CREAM))
        left.Tip = function()
            local lines, room = ns.PlaceRows.TellField(its), Game.ROOMS[key]
            if room then
                lines[#lines + 1] = { W.LEVELS, room[2] < 60 and W.FROM_TO:format(room[2], 60) or "60" }
                lines[#lines + 1] = { W.TOGETHER, tostring(room[1]) }
            end
            return lines
        end
    elseif its and its.games > 0 and its.games == its.left then
        left.line = W.SMALL:format(W.MANY_LEFT:format(its.left))
    elseif not (its and its.games > 0 or left.facts[1]) then
        left.line = W.SMALL:format(W.UNPLAYED)
    end
    if its and its.games > 0 then
        left.link = { W.YOUR_GAMES[its.games == 1 and 1 or 2]:format(ns.Thousands(its.games)), function()
            ns.Go("history", { only = key })
        end }
    end
    return left
end

------------------------------------------------------------------ what a game gives

-- The words over the figures, and a row for a game won and one lost, each as far as anything is known of it.
local function Gives(list, key)
    local all, points = PageTotals.Averages(key), {}
    -- Of a battleground the game has brought since nobody here knows how many Rank Points it gives, nor whether it does.
    if Game.ROOMS[key] then points.won, points.lost = Game.PointsFor(key) end
    local at = points.won and COLUMNS or POINTLESS
    local gave, columns = {}, {}
    for _, result in ipairs({ "won", "lost" }) do
        local its = all[result]
        gave[result] = { honor = its and Whole(its.honor), points = points[result], rep = its and Whole(its.rep) }
    end
    for _, what in ipairs({ "honor", "points", "rep" }) do
        if gave.won[what] or gave.lost[what] then columns[#columns + 1] = { at[what], W.FIGURES[what] } end
    end
    if not columns[1] then return end
    list[1] = Rows.Heading({ words = W.GIVES, columns = columns })
    for _, result in ipairs({ "won", "lost" }) do
        local its, gives = all[result], gave[result]
        list[#list + 1] = next(gives) and { high = 34, gap = 4, Tip = its and function()
            local lines = { W.A_RESULT[result], { W.GAMES, ns.Thousands(its.games) }, long = true }
            if gives.honor then lines[3] = { W.HONOR_AVERAGE, ns.Thousands(gives.honor) } end
            if gives.points then
                lines[#lines + 1] = { W.POINTS_WEEK, ns.Thousands(gives.points) }
            elseif Game.ROOMS[key] then
                lines[#lines + 1] = W.NO_POINTS:format(Game.FieldName(key) or "")
            end
            if gives.rep then lines[#lines + 1] = { W.REPUTATION, W.GAINED:format(ns.Thousands(gives.rep)) } end
            if its.seconds then lines[#lines + 1] = { W.LENGTH, Totals.Span(its.seconds) } end
            return lines
        end, Draw = function(pen)
            pen:Text(result == "won" and W.A_WIN or W.A_LOSS, "LEFT", Style.INSET, 17, Style.LINE,
                result == "won" and Style.WIN or Style.LOSS)
            for what, x in pairs(at) do
                if gives[what] then pen:Text(gives[what], "RIGHT", x, 17, Style.NAME) end
            end
        end } or nil
    end
end

------------------------------------------------------------------ its side

-- How much reputation is still to come to a standing, and how many wins that is by what one has given him so far; nil where
-- the game does not tell, or there is no telling.
local function To(key, force, level)
    if force.level >= level then return nil end
    local left, won = math.max(0, force.of - force.have), PageTotals.Averages(key).won
    for i = force.level + 1, level - 1 do left = left + TAKES[i] end
    local each = won and won.rep
    return left, each and each > 0 and math.ceil(left / each) or nil
end

local function Side(list, key)
    local force = Game.Reputation(key)
    if not force then return end
    local left, wins = To(key, force, force.level + 1)
    if force.level >= LAST then left, wins = nil, nil end
    local figures = force.of > 0 and W.PART:format(ns.Thousands(force.have), ns.Thousands(force.of)) or nil
    list[#list + 1] = { high = 58, gap = 16, bare = true, Tip = function()
        local lines = { force.name or W.REPUTATION, figures and { force.word, figures } or force.word }
        if left and force.next then
            lines[3] = { W.TO_NEXT:format(force.next), ns.Thousands(left) }
            if wins then lines[4] = { W.WINS, ns.Thousands(wins) } end
            local _, all = To(key, force, LAST)
            if all and force.level + 1 < LAST then
                lines[#lines + 1] = { W.WINS_UNTIL:format(Game.StandingName(LAST) or ""), ns.Thousands(all) }
            end
        end
        return lines
    end, Draw = function(pen, wide)
        pen:Text(force.word, "LEFT", 0, 15.7, Style.LINE, Look.Standing(force.level))
        if left and force.next then
            local words = W.LEFT_TO:format(wins and Totals.WinsWord(wins) or ns.Thousands(left), force.next)
            pen:Text(words, "RIGHT", END, 15.6, Style.SMALL, Style.DIM)
        end
        pen:Bar(0, 31, wide, 22, force.of > 0 and force.have / force.of or 1, Style.STANDING, figures)
    end }
end

-- What its quartermaster has for his class, from the first standing on, with his marks at the end; and under that what its
-- quests give.
local ROOM, APART, MOST = 344, 10, 42               -- for the pieces: how wide, between two standings, how large at the most
local MARKS, MARK, DIGIT = 90, 30, 10               -- the room of the marks, with 999 of them at the most, how large their
                                                    -- picture is, and how wide a digit
local function Pieces(key)
    local class, sold, given, place = ns.Character.Class(), {}, {}, {}
    for i, its in ipairs(class and PvpGear.All(class, (ns.HonorGear.Mine())) or ns.EMPTY) do
        place[its] = i
        local list = its.key == key and (its.standing and sold or given)
        if list then list[#list + 1] = its end
    end
    table.sort(sold, function(a, b)
        if a.standing ~= b.standing then return a.standing < b.standing end
        return place[a] < place[b]
    end)
    return sold, given
end
local function TellMarks(key, many)
    local _, times, honor, gives = PvpQuests.Turn(key)
    local lines = { ns.Character.ItemName(Game.MARKS[key]) or W.MARKS, W.HAVE_MARKS:format(ns.Thousands(many)), long = true }
    if gives then lines[3] = W.TURN_TIP:format(PvpQuests.MARKS, gives) end
    if times > 0 then lines[#lines + 1] = { W.TURN_INS_NOW, ns.Thousands(times) } end
    if times > 0 then lines[#lines + 1] = { W.HONOR, ns.Thousands(honor) } end
    local all, sum, each = PvpQuests.Great()
    if all > 0 then
        lines[#lines + 1] = W.ALL_FOUR_TIP:format(PvpQuests.MARKS, ns.Thousands(each))
        lines[#lines + 1] = { W.TURN_INS_NOW, ns.Thousands(all) }
        lines[#lines + 1] = { W.HONOR, ns.Thousands(sum) }
    end
    return lines
end
local function Sells(list, key)
    local sold, given = Pieces(key)
    local many, force, breaks = Game.Marks(Game.MARKS[key]), Game.Reputation(key), 0
    for i = 2, #sold do breaks = breaks + (sold[i].standing ~= sold[i - 1].standing and 1 or 0) end
    local more = many and math.max(0, #ns.Thousands(many) - 3) * DIGIT or 0
    local size = math.min(MOST, math.floor((ROOM - more - APART * breaks) / math.max(1, #sold, #given) - 5))
    local function Shelf(pen, pieces, high)
        local x, top = 0, (high - size) / 2
        for i, its in ipairs(pieces) do
            if i > 1 and its.standing ~= pieces[i - 1].standing then x = x + APART end
            local open = its.mine or not its.standing or force ~= nil and force.level >= its.standing
            pen:Item(its.id, x, top, size, { gray = not open })
            if its.mine then pen:Tick(x + size * 0.76, top + size * 0.76, size * 0.48) end
            pen:Spot(x, top, size, size, { Click = function() ns.GearSlots.Open(its.id) end, Tip = function()
                return PvpGear.Tell(its, its.seller, its.place, ns.char.goal == its.id)
            end })
            x = x + size + 5
        end
    end
    if sold[1] or many then
        list[#list + 1] = { high = MOST, gap = 10, bare = true, Draw = function(pen, wide)
            Shelf(pen, sold, MOST)
            if not many then return end
            local long = pen:Text(many, "RIGHT", END, MOST / 2, Style.FIGURE)
            pen:Icon(Art.Face(key).marks, END - long - MARK - 8, (MOST - MARK) / 2, MARK)
            pen:Spot(wide - MARKS - more, 3, MARKS + more, MOST - 6, { Click = function() ns.Go("gear") end, Tip = function()
                return TellMarks(key, many)
            end })
        end }
    end
    if given[1] then
        list[#list + 1] = { high = size, gap = 4, bare = true, Draw = function(pen)
            Shelf(pen, given, size)
            pen:Text(W.BY_QUESTS, "RIGHT", END, size / 2, Style.SMALL, Style.DIM)
        end }
    end
end

------------------------------------------------------------------ the list

function BattlegroundPage.Right(here)
    local key, list = here.place, {}
    Gives(list, key)
    Side(list, key)
    Sells(list, key)
    GroupRows.Fresh()
    return GroupRows.Put(list, key, ns.Queue.Mine(), 28)
end

function BattlegroundPage.Name(here) return Game.FieldName(here.place) end

ns.Pages.Add(BattlegroundPage, { key = "field", side = "pvp", under = "summary" })
