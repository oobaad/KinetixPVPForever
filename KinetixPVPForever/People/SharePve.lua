local _, ns = ...

-- What he tells his guild, communities and friends who run the addon of dungeons and raids, and they him
-- (SharedFigures.lua): what his gear is worth, what he plays, how far he is with each attunement, and of each raid how
-- many of its bosses he has ever killed, how many of them are dead for him this week, and until when.
-- A message: "R1;0;61;TD;14,0,x;838:1:0:0,3052:6:6:461535": 1 in place of the 0, it asks for theirs; his item level; what he
-- plays (Roles.lua); for each attunement, by its place in Attunements.lua, how many of its steps are done, "x" where he
-- has it; for each raid he has killed something in its number and those three, the last in hours since 1970; and after
-- that a figure for each challenge of dungeons and raids, in their order (ChallengesPve.lua).
-- What one told is kept with all else there is of him (char.people): pve = { level, plays, keys: { [place] = steps, or true
-- }, raids: { [key] = { killed, dead, reset (when) } }, feats: { [a challenge's key] = a figure } }.

local SharePve = {}
ns.SharePve = SharePve
local Game, Share, Roles, Attunements = ns.Game, ns.Share, ns.Roles, ns.Attunements
local Dungeons, RunTotals, Lockouts = ns.Dungeons, ns.RunTotals, ns.Lockouts

local FORM = "1"
local FROM = "2.0.0"                    -- the first version that hears them
local HOUR = 3600
local MOST = 300                        -- no item level is higher, nor any number of steps or bosses
local HIGHEST = 9999999                 -- nor any other figure
local FAR = 1e6                         -- nor any hour later

------------------------------------------------------------------ his own

-- Of a raid: how many of its bosses he has ever killed, as far as the log and the game's lists know.
function SharePve.Fell(its)
    local sum, dead, fell, many = RunTotals.Of(its.key), Lockouts.Dead(its.key) or ns.EMPTY, {}, 0
    local cleared = RunTotals.Cleared(its.key) > 0
    if not (sum or cleared or next(dead)) then return fell, many end
    for place, boss in ipairs(its.bosses) do
        if dead[place] or sum and sum.kills[place] or boss.last and cleared then
            fell[place], many = true, many + (boss.extra and 0 or 1)
        end
    end
    return fell, many
end
function SharePve.Killed(its) return (select(2, SharePve.Fell(its))) end

-- All of it, as one of the others has it.
function SharePve.Mine()
    local mine = { level = Game.GearLevel(), plays = (Roles.Mine()), keys = {}, raids = {} }
    for place, its in ipairs(Attunements.LIST) do
        local sum = Attunements.State(its)
        mine.keys[place] = sum.had or sum.done > 0 and sum.done or nil
    end
    for _, its in ipairs(Dungeons.LIST) do
        local lock, killed = its.raid and Lockouts.Of(its.key), its.raid and SharePve.Killed(its) or 0
        if killed > 0 then
            mine.raids[its.key] = { killed = killed, dead = lock and lock.dead or 0, reset = lock and lock.reset or nil }
        end
    end
    return mine
end

------------------------------------------------------------------ told to others

-- What he does not share of it stays empty: his item level, how far he is, the challenges. brief: without the raids' week,
-- where all of it is too long for one message.
local function Words(asks, brief)
    local mine, keys, raids = SharePve.Mine(), {}, {}
    if not Share.On("runs") then return "R" .. FORM .. (asks and ";1" or ";0") end
    for place in ipairs(Attunements.LIST) do
        local far = mine.keys[place]
        keys[place] = far == true and "x" or far and ("%d"):format(far) or ""
    end
    for _, its in ipairs(Dungeons.LIST) do
        local raid = mine.raids[its.key]
        if raid then
            raids[#raids + 1] = ("%d:%d"):format(its.number, raid.killed)
                .. (raid.reset and not brief and (":%d:%d"):format(raid.dead, math.floor(raid.reset / HOUR + 0.5)) or "")
        end
    end
    local words = { "R" .. FORM, asks and "1" or "0", Share.On("gear") and mine.level or "", mine.plays,
        (table.concat(keys, ","):gsub(",+$", "")), table.concat(raids, ",") }
    for _, feat in ipairs(Share.On("feats") and ns.Challenges.Trials() or ns.EMPTY) do
        local figure = ns.Challenges.Figure(feat.key)
        words[#words + 1] = figure > 0 and ("%d"):format(figure) or ""
    end
    local text = table.concat(words, ";"):gsub(";+$", "")
    if #text > Share.LONGEST and not brief then return Words(asks, true) end
    return text
end
local telling = ns.SharedFigures.New({ from = FROM, Words = Words, Has = function(its) return its.pve end })

Share.Hear("R", function(name, text, how, to)
    local asks, rest = text:match("^R" .. FORM .. ";([01])(.*)$")
    local its = asks and ns.char and ns.char.people[name]
    if not its then return end
    local fields = {}
    for word in rest:gmatch(";([^;]*)") do fields[#fields + 1] = word end
    local pve = { level = ns.SharedFigures.Bound(fields[1], MOST), plays = Roles.Sorted(fields[2] or ""), keys = {},
        raids = {} }
    local place = 0
    for word in ((fields[3] or "") .. ","):gmatch("([^,]*),") do
        place = place + 1
        if Attunements.LIST[place] then pve.keys[place] = word == "x" or ns.SharedFigures.Bound(word, MOST) end
    end
    for raid in (fields[4] or ""):gmatch("[^,]+") do
        local number, killed, week = raid:match("^(%d+):(%d+)(.*)$")
        local dead, reset = (week or ""):match("^:(%d+):(%d+)$")
        local key = number and Dungeons.Key(number)
        killed, dead, reset = ns.SharedFigures.Bound(killed, MOST), ns.SharedFigures.Bound(dead or 0, MOST),
            ns.SharedFigures.Bound(reset or 0, FAR)
        if key and killed and dead and reset and (Dungeons.Get(key) or ns.EMPTY).raid then
            pve.raids[key] = { killed = killed, dead = dead, reset = reset > 0 and reset * HOUR or nil }
        end
    end
    pve.feats = {}
    for i, feat in ipairs(ns.Challenges.Trials()) do pve.feats[feat.key] = ns.SharedFigures.Bound(fields[4 + i], HIGHEST) end
    its.pve = pve
    if asks == "1" then telling.Answer(name, how, to) end
    Share.Later()
end)

-- Something of it may have changed: it is looked at anew a while later, once.
local WAIT = 3
local waiting = false
function SharePve.Anew()
    if waiting then return end
    waiting = true
    ns.After(WAIT, function()
        waiting = false
        if ns.char and ns.Recorder.Calm() then telling.Tell() end
    end)
end
ns.OnChange(SharePve.Anew)
ns.On({ "PLAYER_EQUIPMENT_CHANGED", "QUEST_TURNED_IN", "BAG_UPDATE_DELAYED" },
    function() if ns.char then SharePve.Anew() end end)

------------------------------------------------------------------ for the pages

-- What is known of one: his own of the player himself; nil where he has told nothing.
function SharePve.Of(name)
    if name == Share.Me() then return SharePve.Mine() end
    return (ns.char.people[name] or ns.EMPTY).pve
end
-- How many of a raid's bosses are dead for one this week; 0 where none is, or the week is over.
function SharePve.Dead(pve, key)
    local raid = pve and pve.raids[key]
    return raid and raid.reset and raid.reset > Game.Time() and raid.dead or 0
end
