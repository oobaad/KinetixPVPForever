local _, ns = ...
if not ns.NAME then return end

-- What the page Guild says of each in the half for dungeons and raids (GuildPage.lua): what he plays, or his class where
-- he has not said it, and his level below the highest; what his gear is worth, how many raid bosses he has ever killed,
-- and how many of the attunements and keys he has (SharePve.lua), and in how many challenges he has come to a Legendary
-- step; and in which dungeon he is. At his feet on the stage stand his class with his level, his gear and what he plays,
-- what he cleared together with the player, and how far he is in each raid.

local GuildPagePve = {}
ns.GuildPagePve = GuildPagePve
local W, Look, Art, Share = ns.W, ns.Look, ns.Art, ns.Share
local Dungeons, SharePve, Attunements, Roles, Dates, GroupCaption = ns.Dungeons, ns.SharePve, ns.Attunements, ns.Roles,
    ns.Dates, ns.GroupCaption

-- On the stage: the raids' figures; as wide as for so many of them at the least, and no more than so many.
local LEFT, CELLS, LINE, FEW, MOST = 152, 551, 23, 3, 4
local TOP = 60                                      -- the highest level: it is worth no word

-- What GuildPage.lua asks for of both halves: the columns, where each ends, their words, and the one the list goes by first.
GuildPagePve.COLUMNS = { "worth", "bosses", "keys", "legends" }
GuildPagePve.ENDS = { worth = 246, bosses = 303, keys = 362, legends = 397 }
GuildPagePve.HEADS, GuildPagePve.TIPS, GuildPagePve.FIRST = W.RAIDER_HEADS, W.RAIDER_TIPS, "worth"

------------------------------------------------------------------ what is known of one

local function Of(one) return SharePve.Of(one.name) or ns.EMPTY end
local function Level(one, there)
    if one.me then return ns.Character.Level() end
    return (there and there[one.name] or ns.EMPTY).level or ns.Queue.Heard(one.name).level
end

-- The raids he has killed something in; the latest of them, where there are more than there is room for.
local function Raids(one)
    local list, raids = {}, Of(one).raids or ns.EMPTY
    for _, its in ipairs(Dungeons.LIST) do
        local killed = (raids[its.key] or ns.EMPTY).killed or 0
        if killed > 0 then list[#list + 1] = { its = its, killed = killed } end
    end
    while #list > MOST do table.remove(list, 1) end
    return list
end

local function Had(one)
    local names = {}
    for place, its in ipairs(Attunements.LIST) do
        if (Of(one).keys or ns.EMPTY)[place] == true then names[#names + 1] = Attunements.Name(its, true) end
    end
    return names
end

-- The figures of his row, by the columns.
function GuildPagePve.Figures(one)
    local bosses = 0
    for _, raid in pairs(Of(one).raids or ns.EMPTY) do bosses = bosses + raid.killed end
    return { worth = Of(one).level or 0, bosses = bosses, keys = #Had(one),
        legends = #ns.Challenges.Legends(one.its, one.me) }
end
-- To begin with who has the best gear is first, and of those who have told nothing of it the highest level.
function GuildPagePve.Sort(list, there)
    local at = {}
    for _, one in ipairs(list) do at[one] = { Of(one).level or 0, Level(one, there) or 0 } end
    table.sort(list, function(a, b)
        for i = 1, 2 do if at[a][i] ~= at[b][i] then return at[a][i] > at[b][i] end end
        return a.name < b.name
    end)
end

-- The dungeon he is in, by the zone the game's lists have of him; the whole map's name where several share it; nil: none.
function GuildPagePve.Inside(one, there)
    local area = (there[one.name] or ns.EMPTY).area or ""
    return Dungeons.Named(area) and Dungeons.Brief(area) or nil
end

------------------------------------------------------------------ his row

-- What he plays, or the ring of his class.
function GuildPagePve.Sign(row, one, middle)
    row.signs = row.signs or { row.emblem }
    ns.GroupRows.Signs(row, Of(one).plays or "", one.its.class, middle)
end
-- His level behind his name, below the highest.
function GuildPagePve.Level(one, there)
    local level = Level(one, there)
    return level and level < TOP and tostring(level) or nil
end

-- The Legendary steps he has reached, of the half in view: a line for each.
function GuildPagePve.Legends(one, lines)
    for _, its in ipairs(ns.Challenges.Legends(one.its, one.me)) do
        lines[#lines + 1] = { ns.Challenges.Did(its.feat, its.step), tone = Look.LEGENDARY }
    end
end

-- What his row has no room for.
function GuildPagePve.Tell(one, there, lines)
    local pve, level, plays = Of(one), Level(one, there), Of(one).plays or ""
    if level then lines[#lines + 1] = { W.LEVEL, tostring(level) } end
    if (pve.level or 0) > 0 then lines[#lines + 1] = { W.ITEM_LEVEL_TIP[1], tostring(pve.level) } end
    if plays ~= "" then lines[#lines + 1] = { W.PLAYS, Roles.Words(plays, W.ROLES, W.OR) } end
    for _, raid in ipairs(Raids(one)) do
        lines[#lines + 1] = { Dungeons.Name(raid.its.key), W.OF:format(raid.killed, raid.its.usual) }
    end
    local had = Had(one)
    if had[1] then lines[#lines + 1] = { W.ATTUNED_TO:format(table.concat(had, ", ")), long = true } end
    GuildPagePve.Legends(one, lines)
end

------------------------------------------------------------------ on the stage

-- What the block at his feet has (RankCaption.lua). sum: what he cleared together with the player.
function GuildPagePve.Block(one, there, sum, Tell)
    local pve, level, plays = Of(one), Level(one, there), Of(one).plays or ""
    local its = { rank = level or 0, sign = one.its.class and Art.Class(one.its.class), size = Look.BIG,
        name = one.name:match("^%S+") or one.name, tone = Share.Tone(one.its), facts = {}, Tell = Tell }
    if (pve.level or 0) > 0 then
        its.facts[1] = { icon = Art.ARMOR, words = W.ITEM_LEVEL:format(pve.level),
            Tell = function() return W.ITEM_LEVEL_TIP end }
    end
    if plays ~= "" then
        local words = Roles.Words(plays, W.ROLES, W.OR)
        words = words:sub(1, 1):upper() .. words:sub(2)
        its.facts[#its.facts + 1] = { words = words,
            Tell = function() return { words, W.PLAYS_TIP[one.me and 2 or 1], long = true } end }
    end
    if sum and sum.won > 0 then
        its.with = { words = GroupCaption.Record(sum, true), word = one.me and W.WITH_GUILD or W.WITH_HIM, Tell = function()
            return { one.me and W.GUILD_GAMES or W.WITH_YOU, one.me and W.GUILD_RUNS_TIP or W.TOGETHER_TIP,
                { W.RUNS_HEADS.last, Dates.When(sum.last) }, long = true }
        end }
    end
    return its
end

-- How far he is in each raid: his bosses, and what is dead for him this week.
function GuildPagePve.Make(parent)
    local raids = { facts = ns.Stage.Facts(parent) }
    function raids.Put(one, sum) GuildPagePve.Put(raids.facts, one, sum) end
    return raids
end
-- Where the line of what they did together is missing they stand higher by it.
function GuildPagePve.Put(facts, one, sum)
    local cells = {}
    for i, raid in ipairs(one and Raids(one) or ns.EMPTY) do
        local its = raid.its
        cells[i] = { figure = W.OF:format(raid.killed, its.usual), word = Dungeons.Name(its.key, true),
            Click = function() ns.OpenPlace(its.key) end, Tell = function()
                local lines, dead = { Dungeons.Name(its.key) }, SharePve.Dead(Of(one), its.key)
                lines[2] = { W.BOSSES_KILLED, W.OF:format(raid.killed, its.usual) }
                if dead > 0 then
                    lines[3] = { W.DEAD_WEEK, W.OF:format(dead, its.usual) }
                    lines[4] = { W.RESETS_ON, ns.SummaryPve.Resets({ reset = Of(one).raids[its.key].reset }) }
                end
                lines[#lines + 1] = W.ITS_PAGE
                return lines
            end }
    end
    local y = sum and sum.won > 0 and CELLS or CELLS - LINE
    facts.Put(cells, LEFT, y, { each = MOST, wide = (Look.END - LEFT) / math.max(FEW, #cells), high = 46,
        size = Look.PLAIN })
end
