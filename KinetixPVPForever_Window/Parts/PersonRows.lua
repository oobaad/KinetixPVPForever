local _, ns = ...
if not ns.NAME then return end

-- One person, wherever a list has some: the row (Rows.lua: Member), and under the pointer all that is known of him. These
-- are the ones of the guild, the communities and among the friends who run this addon (Share.lua), and those the player has
-- met (KnownPlayers.lua). On the PVP tab it is about his rank, his kills and his sets; on the PVE tab about what he plays,
-- his gear, and how far he is in the raids and with the attunements (SharePve.lua). A click on a row opens him on the page
-- Guild, a right click a small menu (PlayerMenu.lua).

local PersonRows = {}
ns.PersonRows = PersonRows
local W, Game, Look, Style, Share, SharePve = ns.W, ns.Game, ns.Look, ns.Style, ns.Share, ns.SharePve
local Queue, Dates, Dungeons, Attunements, HonorGear, Roles = ns.Queue, ns.Dates, ns.Dungeons, ns.Attunements, ns.HonorGear,
    ns.Roles
local GroupRows = ns.GroupRows

local TOP = 60                                      -- the highest level: it is worth no word

local reach, states = nil, {}                       -- how it stands with everyone (Queue.Reach); and by the name what one is
                                                    -- up for, or where he is, { words, names }, as of the last drawing

local function Up(group)
    local words = group and (group.state == "queue" and W.QUEUED or group.state == "look" and W.UP_NOW)
    return words and { words, GroupRows.Names(group.fields) } or nil
end
-- How it all stands is looked at anew, once for each drawing of a page.
function PersonRows.Fresh()
    GroupRows.Fresh()
    reach, states = Queue.Reach(), {}
    for _, group in ipairs(reach.groups) do
        local up = Up(group)
        for _, name in ipairs(up and group.names or ns.EMPTY) do states[name] = up end
    end
    -- For dungeons and raids by the zone the game's lists have of one.
    for name, its in pairs(ns.Pve() and reach.there or ns.EMPTY) do
        if Dungeons.Named(its.area or "") then states[name] = { W.IN_FIELD:format(Dungeons.Brief(its.area)) } end
    end
    for _, its in ipairs(reach.playing) do
        for _, name in ipairs(its.names) do states[name] = { W.IN_FIELD:format(Game.FieldName(its.key) or W.WORLD) } end
    end
    return reach
end
-- The same of the other tab, which is told under the pointer alone: it says why he may not come. nil where he has that tab
-- off.
local function Other(name)
    if not ns.Menu.Both() then return nil end
    local pve, area = ns.Pve(), (reach.there[name] or ns.EMPTY).area or ""
    if pve and Queue.State(name) == "inside" then return { W.IN_FIELD:format(Queue.Names((Queue.Plays(name)))) } end
    if not pve and Dungeons.Named(area) then return { W.IN_FIELD:format(Dungeons.Brief(area)) } end
    return Up(Queue.Group(name, not pve))
end

-- One by his name, as Share.List has them all: { name, its: what is kept of him, online, me, met: he does not run the
-- addon }.
function PersonRows.One(name)
    local me = name == Share.Me()
    return { name = name, its = me and Share.Mine() or GroupRows.Its(name), online = me or reach.there[name] ~= nil, me = me,
        met = not me and ns.char.people[name] == nil }
end

------------------------------------------------------------------ what is known of one

local function Of(one) return SharePve.Of(one.name) or ns.EMPTY end
PersonRows.Of = Of
function PersonRows.Level(one)
    if one.me then return ns.Character.Level() end
    return (reach.there[one.name] or ns.EMPTY).level or Queue.Heard(one.name).level
end

-- The raids he has killed something in: { its, killed } each; and how many bosses that is.
function PersonRows.Raids(one)
    local list, sum, raids = {}, 0, Of(one).raids or ns.EMPTY
    for _, its in ipairs(Dungeons.LIST) do
        local killed = (raids[its.key] or ns.EMPTY).killed or 0
        if killed > 0 then list[#list + 1], sum = { its = its, killed = killed }, sum + killed end
    end
    return list, sum
end
-- The attunements and keys he has, by their names.
function PersonRows.Keys(one)
    local names, keys = {}, Of(one).keys or ns.EMPTY
    for place, its in ipairs(Attunements.LIST) do
        if keys[place] == true then names[#names + 1] = Attunements.Name(its, true) end
    end
    return names
end
-- How many pieces of an epic set he wears, and of a rare one; an epic one counts for the rare too, as it is made of that.
function PersonRows.Sets(its)
    local rare, epic = 0, 0
    for _, id in pairs(its.items or ns.EMPTY) do
        local kind = HonorGear.Kind(id)
        if kind then rare = rare + 1 end
        if kind == "epic" then epic = epic + 1 end
    end
    return epic, rare
end
-- His games with the player, or of the player himself those with groups of the guild; nil for none.
function PersonRows.With(one)
    local book = ns.Teammates.Of(ns.Pve())
    local sum = one.me and book.Guild() or not one.me and book.With(one.name)
    return sum and sum.won + (ns.Pve() and 0 or sum.lost) > 0 and sum or nil
end
-- The Legendary steps he has reached, a line for each.
function PersonRows.Legends(one, lines)
    for _, its in ipairs(ns.Challenges.Legends(one.its, one.me)) do
        lines[#lines + 1] = { ns.Challenges.Did(its.feat, its.step), tone = Look.LEGENDARY }
    end
end

------------------------------------------------------------------ under the pointer

local function Rank(one, Add)
    local its = one.its
    local rank = its.rank and its.rank > 0 and Game.RankName(its.rank, Share.Alliance(its))
    local week, epic, rare = Share.Week(its) or 0, PersonRows.Sets(its)
    if rank then Add(W.A_RANK, W.RANK_TITLE:format(its.rank, rank)) end
    if its.points then Add(W.POINTS, ns.Thousands(its.points)) end
    if week > 0 then Add(W.THIS_WEEK, W.GAINED:format(ns.Thousands(week))) end
    if (its.kills or 0) > 0 then Add(W.PEOPLE_TIPS.kills[1], ns.Thousands(its.kills)) end
    if rare > 0 then Add(W.RARE_SET, W.OF:format(rare, #HonorGear.SLOTS)) end
    if epic > 0 then Add(W.EPIC_SET, W.OF:format(epic, #HonorGear.SLOTS)) end
end
local function Raider(one, Add)
    local pve, level, plays = Of(one), PersonRows.Level(one), Of(one).plays or ""
    if level and level < TOP then Add(W.LEVEL, tostring(level)) end
    if (pve.level or 0) > 0 then Add(W.ITEM_LEVEL_TIP[1], tostring(pve.level)) end
    if plays ~= "" then Add(W.PLAYS, Roles.Words(plays, W.ROLES, W.OR)) end
    for _, raid in ipairs((PersonRows.Raids(one))) do
        Add(Dungeons.Name(raid.its.key), W.OF:format(raid.killed, raid.its.usual))
    end
end

-- row: it is said of his row, which hears a right click too.
function PersonRows.Tell(one, row)
    local lines = { { one.name, tone = Style.Class(one.its.class) }, Share.Who(one.its) }
    local function Add(word, figure) lines[#lines + 1] = { word, figure } end
    local from = not one.me and Share.From(one.name)
    if from then lines[#lines + 1] = { from, long = true } end
    if ns.Pve() then
        Raider(one, Add)
        local had = PersonRows.Keys(one)
        if had[1] then lines[#lines + 1] = { W.ATTUNED_TO:format(table.concat(had, ", ")), long = true } end
    else
        Rank(one, Add)
        if ns.KnownPlayers.Heals(one.name) then Add(W.ROLE, W.HEALER) end
    end
    PersonRows.Legends(one, lines)
    local with = PersonRows.With(one)
    if with then Add(one.me and W.GUILD_GAMES or W.WITH_YOU, GroupRows.Record(with, ns.Pve())) end
    local state = not one.me and (states[one.name] or Other(one.name))
    if state then
        lines[#lines + 1] = { state[1], state[2], tone = Look.BRIGHT }
    elseif one.met and one.its.seen then
        Add(W.AS_OF, Dates.When(one.its.seen))
    elseif not one.online and one.its.seen then
        Add(W.SEEN, Dates.When(one.its.seen))
    end
    if row and one.me then lines[#lines + 1] = W.TO_GEAR end
    if row and ns.PlayerMenu.Can(one.name, reach) then lines[#lines + 1] = W.MENU_TIP end
    return lines
end

------------------------------------------------------------------ the row

-- What he is known by, for a row: his rank, or what he plays; "" where that is not known.
function PersonRows.Sign(one, row)
    if ns.Pve() then row.roles = Of(one).plays or "" else row.rank = one.its.rank or 0 end
    row.name, row.class = GroupRows.Short(one.name), one.its.class
    return row
end

-- row: what is to be in it besides: figure, state (where it is not when he was seen last), lit, Click.
function PersonRows.Row(one, row)
    PersonRows.Sign(one, row or {})
    row.on = one.online
    if one.me then
        row.state, row.statetone = W.YOU, Style.GOLD
    elseif not one.online and not one.met then
        row.state = row.state or Dates.Ago(one.its.seen)
    end
    row.Click = row.Click or function() ns.Go("people", { pick = one.name }) end
    row.Tip = function() return PersonRows.Tell(one, true) end
    row.Menu = not one.me and function(piece) ns.PlayerMenu.Open(piece, one.name) end or nil
    return ns.Rows.Member(row)
end
