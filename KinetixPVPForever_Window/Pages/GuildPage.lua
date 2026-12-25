local _, ns = ...
if not ns.NAME then return end

-- The page Guild: everyone of the guild, the communities and among the friends who runs this addon (Share.lua), the player
-- among them; and of those who do not the ones who have a rank, as far as the player has seen it, beside him in a
-- battleground or his group (KnownPlayers.lua). A row for each: the rank's emblem and number, the name in the class's
-- color, the Rank Points still to come to the next rank, the kills, how many pieces of an epic set are worn, in how many
-- challenges he has come to a Legendary step (Challenges.lua), and whether he is there now, in a queue or a battleground,
-- or when he was seen last; what is not known stays empty. In the half for dungeons and raids it is what he plays, his
-- item level, raid bosses, attunements and the same of its own challenges (GuildPagePve.lua), and those who do not run
-- the addon are left out. A click on a column's word sorts by it; to begin with the highest rank is first. A right click
-- on a row is for a whisper or an invitation (PlayerMenu.lua). Whoever is picked stands on the stage in what he wears,
-- his rank at his feet and the games won and lost with the player under it; before one is, that is the first of them. For
-- one the game can not show in his own gear a stand-in is there (StandIns.lua), or the emblem of his class. Over him is
-- what gets the player hold of him (ContactButtons.lua).

local GuildPage = {}
ns.GuildPage = GuildPage
local W, Game, Character, Look, Controls, Art, Share = ns.W, ns.Game, ns.Character, ns.Look, ns.Controls, ns.Art, ns.Share
local HonorGear, Queue, Totals, Dates, KnownPlayers, Teammates, GroupCaption = ns.HonorGear, ns.Queue, ns.Totals, ns.Dates,
    ns.KnownPlayers, ns.Teammates, ns.GroupCaption
local GuildPagePve = ns.GuildPagePve

local WIDE, HIGH = Look.RIGHT - Look.LEFT, Look.FOOT - Look.TOP     -- how large the part is that scrolls
local ROW, WHEEL = 36, 3 * 36                       -- how high a row is; how far a turn of the wheel goes
local EMBLEM, SIZE, NUMBER, NAME, PAD = 20, 14, 54, 64, 8           -- the emblem's middle and half its size; where the
                                                    -- number ends and the name begins; the room at the row's end
-- The columns, where each ends, their words, and the one the list goes by first; of the other half in GuildPagePve.lua.
local RANKS = { COLUMNS = { "rank", "kills", "epic", "legend" },
    ENDS = { rank = 270, kills = 330, epic = 366, legend = 397 }, HEADS = W.PEOPLE_HEADS, TIPS = W.PEOPLE_TIPS,
    FIRST = "rank" }
local TONES = { epic = Look.EPIC, legend = Look.LEGENDARY, legends = Look.LEGENDARY }
local MARKED = { legend = true, legends = true }    -- these have the orange plate for a word
local X, Y, TALL = 239, 400, 287                    -- where one stands on the stage, and how high
local CREST, WIDER, LIGHT = 262, 112, 190           -- the middle of a class's emblem there, half its size, and its light's
local MAIN, OFF = 16, 17                            -- the places of what one holds
local UNDER = 427                                   -- the middle of the buttons that get him hold of one, under his feet

local page, here, stage, pane, nobody, block, doll, crest, light, contact    -- here, stage: the rooms of the list, and of
                                                    -- what is on its stage
local raids                                         -- how far one is in each raid, at his feet
local heads, rows, list, states = {}, {}, {}, {}
local its_ = RANKS                                  -- what the half in view has of each
local reach                                         -- how it stands with everyone, for one drawing (Queue.Reach)
local shown                                         -- the one on the stage, of the list
local picked                                        -- his name; nil: none yet
local orders = {}                                   -- the column the list goes by, for each half; none: its first
local filled = {}                                   -- the columns in which anyone has a figure (Fill)

------------------------------------------------------------------ what is said of one

local function Order() return orders[its_] or its_.FIRST end

-- Whether he is there now, and the color of that word.
local function State(one)
    if one.me then return W.YOU, Look.GOLD end
    local state, inside = states[one.name], its_ == GuildPagePve and one.online and GuildPagePve.Inside(one, reach.there)
    if state == "queue" then return W.QUEUED, Look.BRIGHT end
    if state then return W.IN_FIELD:format(Totals.Short(Game.FieldName(state) or "", state)), Look.CREAM end
    if inside then return W.IN_FIELD:format(inside), Look.CREAM end
    if one.online then return W.ONLINE, Look.GREEN end
    return not one.met and Dates.Ago(one.its.seen) or "", Look.COLD
end

-- How many pieces of an epic set he wears, and of a rare one; an epic one counts for the rare too, as it is made of that.
local function Sets(its)
    local rare, epic = 0, 0
    for _, id in pairs(its.items or ns.EMPTY) do
        local kind = HonorGear.Kind(id)
        if kind then rare = rare + 1 end
        if kind == "epic" then epic = epic + 1 end
    end
    return epic, rare
end

local function Title(its) return its.rank and its.rank > 0 and Game.RankName(its.rank, Share.Alliance(its)) or nil end

-- What remains to the next rank: "940 to Centurion"; "Highest rank" at the top; nil where it is not known.
local function Rest(its)
    local into, need = Share.Progress(its)
    if into then return W.LEFT_TO:format(ns.Thousands(need - into), Game.RankName(its.rank + 1, Share.Alliance(its))) end
    return its.rank and its.rank >= Game.LAST and W.TOP or nil
end

-- His games won and lost with the player, and the player's own with groups of the guild, or what was cleared so; nil where
-- there are none.
local function With(one)
    local book = Teammates.Of(its_ == GuildPagePve)
    local sum = one.me and book.Guild() or not one.me and book.With(one.name)
    return sum and sum.won + (its_ == GuildPagePve and 0 or sum.lost) > 0 and sum or nil
end

function RANKS.Tell(one, _, lines)
    local its = one.its
    local title, week, epic, rare = Title(its), Share.Week(its) or 0, Sets(its)
    if title then lines[#lines + 1] = { W.A_RANK, W.RANK_TITLE:format(its.rank, title) } end
    if its.points then lines[#lines + 1] = { W.POINTS, ns.Thousands(its.points) } end
    if week > 0 then lines[#lines + 1] = { W.THIS_WEEK, W.GAINED:format(ns.Thousands(week)) } end
    if rare > 0 then lines[#lines + 1] = { W.RARE_SET, W.OF:format(rare, #HonorGear.SLOTS) } end
    if epic > 0 then lines[#lines + 1] = { W.EPIC_SET, W.OF:format(epic, #HonorGear.SLOTS) } end
    GuildPagePve.Legends(one, lines)
end

-- Who he is, where from, and what his row has no room for. row: it is his row, which hears a right click too.
local function Tell(one, row)
    if not one then return nil end
    local its = one.its
    local lines, from = { one.name, Share.Who(its) }, not one.me and Share.From(one.name)
    if from then lines[#lines + 1] = { from, long = true } end
    its_.Tell(one, reach.there, lines)
    local with = With(one)
    if with then
        lines[#lines + 1] = { one.me and W.GUILD_GAMES or W.WITH_YOU, GroupCaption.Record(with, its_ == GuildPagePve) }
    end
    if one.met then
        lines[#lines + 1] = { W.AS_OF, Dates.When(its.seen) }
    elseif not (one.me or one.online) and its.seen then
        lines[#lines + 1] = { W.SEEN, Dates.When(its.seen) }
    end
    if row and ns.PlayerMenu.Can(one.name, reach) then lines[#lines + 1] = W.MENU_TIP end
    return lines
end

------------------------------------------------------------------ the list

function RANKS.Sign(row, one, middle)
    local rank = one.its.rank or 0
    ns.GroupRows.Unsigned(row)
    Look.Cut(row.emblem, Art.Emblem(rank))
    Look.Around(row.emblem, EMBLEM, middle, SIZE)
    row.number:SetShown(rank > 0)
    if rank > 0 then Look.Say(row.number, tostring(rank), "RIGHT", NUMBER, middle) end
end
function RANKS.Figures(one)
    local into, need = Share.Progress(one.its)
    return { rank = into and need - into or 0, kills = one.its.kills or 0, epic = (Sets(one.its)),
        legend = #ns.Challenges.Legends(one.its, one.me) }
end
function RANKS.Level() return nil end

local function NewRow(content)
    local row = CreateFrame("Button", nil, content)
    Controls.Ground(row)
    row.emblem = Look.Picture(row, nil, "ARTWORK", 0)
    Look.Around(row.emblem, EMBLEM, ROW / 2, SIZE)
    row.number, row.name = Look.Write(row, Look.PLAIN, Look.COLD), Look.Write(row, Look.PLAIN, Look.CREAM)
    row.small = Look.Write(row, Look.SMALL, Look.COLD)
    for _, half in ipairs({ RANKS, GuildPagePve }) do
        for _, key in ipairs(half.COLUMNS) do
            row[key] = Look.Write(row, Look.PLAIN, TONES[key] or Look.CREAM)
            row[key]:Hide()
        end
    end
    row.state = Look.Write(row, Look.PLAIN, Look.COLD)
    Look.Tip(row, function() return Tell(row.one, true) end)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    ns.Script(row, "OnClick", function(_, button)
        if button == "RightButton" then return ns.PlayerMenu.Open(row, row.one.name) end
        GuildPage.Open(row.one.name)
    end)
    return row
end

local function PutRow(row, one, i)
    local its, middle = one.its, ROW / 2
    row.one = one
    row.Ground(WIDE, ROW, one == shown, i % 2 == 1, 0.16)
    its_.Sign(row, one, middle)
    local figures, level = its_.Figures(one), its_.Level(one, reach.there)
    local first, last = its_.ENDS[its_.COLUMNS[1]], its_.ENDS[its_.COLUMNS[#its_.COLUMNS]]
    local room, before = first, nil
    for _, key in ipairs(its_ == RANKS and GuildPagePve.COLUMNS or RANKS.COLUMNS) do row[key]:Hide() end
    for _, key in ipairs(its_.COLUMNS) do
        -- One of six figures is written smaller, so that it stands apart from that before it.
        local ends, long = its_.ENDS[key], 0
        row[key]:SetShown(figures[key] > 0)
        if figures[key] > 0 then
            long = Look.Say(row[key], ns.Thousands(figures[key]), "RIGHT", ends, middle, before and ends - before - 9, 10)
        end
        if not before then room = room - long end
        before = ends
    end
    room = room - NAME - 10
    row.small:SetShown(level ~= nil)
    local wide = level and Look.Say(row.small, level, "LEFT", NAME, middle) + 6 or 0
    local long = Look.Say(row.name, one.name, "LEFT", NAME, middle, room - wide, 11)
    if level then Look.Say(row.small, level, "LEFT", NAME + long + 6, middle + 1) end
    Look.Tone(row.name, Share.Tone(its))
    local words, tone = State(one)
    Look.Say(row.state, words, "RIGHT", WIDE - PAD, middle, WIDE - PAD - last - 8, 11)
    Look.Tone(row.state, tone)
end

-- The rows in view, put where they stand in the whole.
local function Draw(offset)
    local n = 0
    for i, one in ipairs(list) do
        local at = (i - 1) * ROW
        if at + ROW > offset and at < offset + HIGH then
            n = n + 1
            rows[n] = rows[n] or NewRow(pane.content)
            Look.Place(rows[n], 0, at, WIDE, ROW)
            PutRow(rows[n], one, i)
            rows[n]:Show()
        end
    end
    for i = n + 1, #rows do rows[i]:Hide() end
end

-- By the column picked, from the most on; who is even there stands as the first column has them: as Share.List gives them
-- all, by their ranks, or by their gear.
local function Sort()
    local order = Order()
    if its_ == GuildPagePve then GuildPagePve.Sort(list, reach.there) end
    if order == its_.FIRST then return end
    local at, by, also = {}, {}, {}
    for i, one in ipairs(list) do
        at[one], by[one] = i, its_.Figures(one)[order]
        also[one] = order == "epic" and select(2, Sets(one.its)) or 0
    end
    table.sort(list, function(a, b)
        if by[a] ~= by[b] then return by[a] > by[b] end
        if also[a] ~= also[b] then return also[a] > also[b] end
        return at[a] < at[b]
    end)
end

-- Which columns have a figure at all: an empty one has no head, and nothing is sorted by it.
local function Fill()
    filled = { [its_.FIRST] = list[1] ~= nil }
    for _, one in ipairs(list) do
        local figures, all = its_.Figures(one), true
        for _, key in ipairs(its_.COLUMNS) do
            filled[key] = filled[key] or figures[key] > 0
            all = all and filled[key]
        end
        if all then break end
    end
    if not filled[Order()] then orders[its_] = nil end
end

local function DrawHeads()
    for _, half in ipairs({ RANKS, GuildPagePve }) do
        for _, key in ipairs(half.COLUMNS) do
            local head, sorted, there = heads[key], Order() == key, half == its_ and filled[key] or false
            head:SetShown(there)
            if there then
                local right = Look.LEFT + half.ENDS[key]
                head.Put(half.HEADS[key], right, Look.FIRST, "RIGHT", sorted and Look.BRIGHT or Look.COLD)
                if head.mark then
                    Look.Place(head, right - Controls.MARK - 5, Look.FIRST - 10, Controls.MARK + 10, 20)
                    head.mark.Put(5, 10)
                end
            end
            head.arrow:SetShown(sorted)
        end
    end
end

------------------------------------------------------------------ on the stage

-- His rank with the bar of how far he is into it, what remains, his kills and how much of a set he wears; his games with
-- the player.
local function DrawBlock(one)
    local sum = With(one)
    raids.Put(its_ == GuildPagePve and one or nil, sum)
    -- In how many challenges he has come to a Legendary step; under the pointer which.
    local many = #ns.Challenges.Legends(one.its, one.me)
    local right = many > 0 and { words = W.LEGENDARY_MANY:format(many), tone = Look.LEGENDARY, Tell = function()
        local lines = { W.LEGENDARY }
        GuildPagePve.Legends(one, lines)
        return lines
    end } or nil
    if its_ == GuildPagePve then
        local its = GuildPagePve.Block(one, reach.there, sum, function() return Tell(one) end)
        its.right = right
        return block.Put(its)
    end
    local its = one.its
    local into, need = Share.Progress(its)
    local rest, kills, facts = Rest(its), its.kills or 0, {}
    if kills > 0 then
        facts[1] = { icon = Art.KILLS, words = kills == 1 and W.ONE_KILL or W.KILLS:format(ns.Thousands(kills)),
            Tell = function() return W.PEOPLE_TIPS.kills end }
    end
    local epic, rare = Sets(its)
    if rare > 0 then
        local key = epic > 0 and "epic" or "rare"
        facts[#facts + 1] = { words = W.OF:format(key == "epic" and epic or rare, #HonorGear.SLOTS), large = Look.PLAIN,
            note = key == "epic" and W.EPIC_OF or W.RARE_OF, tone = key == "epic" and Look.EPIC or Look.RARE,
            Tell = function() return W.PEOPLE_TIPS[key] end }
    end
    block.Put({ rank = its.rank or 0, title = Title(its), name = one.name:match("^%S+") or one.name, tone = Share.Tone(its),
        size = Look.BIG, share = rest and (into and into / need or 1) or nil, rest = rest, right = right,
        figures = into and W.PART:format(ns.Thousands(into), ns.Thousands(need)) or nil, facts = facts, with = sum and {
            won = sum.won, lost = sum.lost, word = one.me and W.WITH_GUILD or W.WITH_HIM, Tell = function()
                return { one.me and W.GUILD_GAMES or W.WITH_YOU, one.me and W.GUILD_GAMES_TIP or W.WITH_YOU_TIP,
                    { W.TIMES_HEADS.last, Dates.When(sum.last) }, long = true }
            end } or nil,
        Tell = function() return Tell(one) end })
end

local function DrawStage(one)
    local its = one.its
    local items = its.items or ns.EMPTY
    doll.Put(function(slot)
        local id = items[slot]
        -- Of one of whom the game told no gear nobody knows whether a place is empty.
        if one.met and not next(items) then return nil end
        if slot == OFF and not id and items[MAIN] and Character.IsBoth(items[MAIN]) then return nil end
        return { id = id, dead = true }
    end)
    DrawBlock(one)
    local known = one.me
    if one.me then contact.Hide() else
        -- Under his feet, in the middle: how wide they are is known once they are written.
        local long = contact.Put(one.name, reach, Look.SIDE, UNDER) - Look.SIDE
        if not ns.Minimal() then contact.Put(one.name, reach, X - long / 2, UNDER) end
        shown.race, shown.sex, shown.class, shown.extra, known = ns.Figure.Of(one.name, its, reach.there)
    end
    shown.bare = not known
    crest:SetShown(shown.bare and not ns.Minimal())
    light:SetShown(shown.bare and not ns.Minimal())
    if shown.bare then
        Look.Cut(crest, Art.Class(its.class))
        Look.Tint(light, Share.Tone(its), 0.32)
    end
end

-- The player himself stands there as he is; another one by what he told of himself.
function GuildPage.Stage()
    local its = { x = X, y = Y, high = TALL }
    if shown and not shown.me then
        its.none = shown.bare
        its.who = { name = shown.name, race = shown.race, sex = shown.sex, extra = shown.extra }
        its.wear = not shown.extra and ns.Dress.Worn(shown.its.items) or nil
    end
    return its
end

------------------------------------------------------------------ the page

local function Head(half, key)
    local head = Controls.Word(here, Look.SMALL, function()
        if Order() == key then return end
        Look.Sound("IG_CHARACTER_INFO_TAB")
        orders[half], pane.offset = key, 0
        ns.Redraw()
    end, function()
        local tip = half.TIPS[key]
        return { tip[1], tip[2], Order() ~= key and W.SORT_TIP or nil, long = true }
    end)
    head.mark = MARKED[key] and Controls.Mark(head) or nil
    head.arrow = Look.Picture(head, Art.SORTED, "ARTWORK")
    head.arrow:SetTexCoord(0, 0.5625, 0, 1)
    Look.Place(head.arrow, -8, 7, 9, 8)
    heads[key] = head
end

function GuildPage.Make(window)
    page = ns.Stage.Page(window)
    here, stage = Look.Room(page, 0), Look.Room(page.caption, 0)
    for _, half in ipairs({ RANKS, GuildPagePve }) do
        for _, key in ipairs(half.COLUMNS) do Head(half, key) end
    end
    pane = ns.ScrollPane.New(here, Look.LEFT, WIDE, WHEEL, Draw)
    pane.Put(Look.TOP, HIGH)
    nobody = ns.GroupsPage.Nobody(here, W.NOBODY, W.NOBODY_HOW)
    light = Look.Glow(stage, "BACKGROUND", 0, Look.WHITE, 0.32)
    Look.Around(light, X, CREST, LIGHT)
    crest = Look.Picture(stage, nil, "BACKGROUND", 1)
    Look.Around(crest, X, CREST, WIDER)
    block, contact, raids = ns.RankCaption.New(stage), ns.ContactButtons.New(stage), GuildPagePve.Make(stage)
    doll = ns.GearSlots.Make(stage, function(square)
        local link = shown and Share.Link(shown.its, square.slot)
        return link and { link = link } or { W.PLACES[square.place] }
    end, function() end)
end

-- Who of them is in a queue, or in which battleground.
local function DrawStates()
    states = {}
    local groups, playing = Queue.Groups()
    for _, group in ipairs(groups) do
        for _, name in ipairs(group.state == "queue" and group.names or ns.EMPTY) do states[name] = "queue" end
    end
    for _, its in ipairs(playing) do
        for _, name in ipairs(its.names) do states[name] = its.key end
    end
end

function GuildPage.Draw()
    its_ = ns.Pve() and GuildPagePve or RANKS
    list, reach = Share.List(its_ == RANKS and KnownPlayers.Others() or nil), Queue.Reach()
    local some = list[1] ~= nil
    DrawStates()
    Fill()
    Sort()
    shown = nil
    for _, one in ipairs(list) do
        if one.name == picked then shown = one end
    end
    shown = shown or list[1] or { name = Share.Me() or "", its = Share.Mine(), me = true }
    picked = some and shown.name or nil
    DrawStage(shown)
    DrawHeads()
    nobody.Show(not some)
    pane.Set(#list * ROW)
end

-- The game is asked for the guild anew as the page comes into view.
function GuildPage.Show(on)
    if on and not page:IsShown() then Share.Ask() end
    page.Turn(on)
end

-- One of them on the stage; whoever that was is forgotten as the window closes, and the members are in view again.
function GuildPage.Open(name)
    Look.Sound("IG_CHARACTER_INFO_TAB")
    picked = name
    ns.Redraw()
end
function GuildPage.Off() picked = nil end

ns.Pages.Add(GuildPage, { key = "people", menu = 60 })

-- Its pieces, for the tests.
function GuildPage.Parts()
    return { page = page, heads = heads, pane = pane, rows = rows, nobody = nobody.title,
        how = nobody.lines, block = block, doll = doll, crest = crest, contact = contact, shown = shown,
        raids = raids.facts }
end
