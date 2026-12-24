local _, ns = ...

-- What of the raids is dead for him this week, as the game has it for its own list of them ("Raid Info"): which he is saved
-- to, until when, and which of its bosses are dead. It tells that once it is asked, a moment later: as he logs in, as he
-- opens the window (Window.lua), and as a boss falls. A dungeon keeps nobody: it can be reset.

local Locks = {}
ns.Locks = Locks
local Game, Dungeons, Number = ns.Game, ns.Dungeons, ns.Number
local Ask, Text = Game.Ask, Game.Text

local LATER = { 2, 8 }                  -- seconds after a boss died it is asked again

local list = {}                         -- { map, name, many, reset (when), id, dead, of, bosses: { name, dead } each } each

-- true where he is saved to any, or was.
local function Read()
    local had = list[1] ~= nil
    list = {}
    for i = 1, Number((Ask(GetNumSavedInstances))) or 0 do
        local name, id, left, _, locked, extended, _, _, many, _, of, dead, _, map = Game.All(GetSavedInstanceInfo, i)
        left, of, dead = Number(left) or 0, Number(of) or 0, Number(dead) or 0
        if (locked == true or extended == true) and left > 0 and Number(map) then
            local lock = { map = map, name = Text(name), many = Number(many), reset = Game.Time() + left, id = Number(id),
                dead = dead, of = of, bosses = {} }
            for k = 1, of do
                local boss, _, killed = Ask(GetSavedInstanceEncounterInfo, i, k)
                lock.bosses[k] = { name = Text(boss) or ns.W.UNKNOWN, dead = killed == true }
            end
            list[#list + 1] = lock
        end
    end
    return had or list[1] ~= nil
end

function Locks.Ask() Ask(RequestRaidInfo) end

-- The one of a dungeon or raid by its key; nil where he is not saved to it. All of them.
function Locks.Of(key)
    local its = Dungeons.Get(key)
    for _, lock in ipairs(list) do
        if its and lock.map == its.map and lock.reset > Game.Time() then return lock end
    end
end
function Locks.All() return list end

-- Which of its bosses are dead for him this week, { [the boss's place in Dungeons.lua] = true }: by their names, and by
-- their order where none of those is known, as in another tongue. nil where he is not saved to it.
function Locks.Dead(key)
    local lock, its, dead, known = Locks.Of(key), Dungeons.Get(key), {}, false
    if not lock then return nil end
    for _, one in ipairs(lock.bosses) do
        local boss = Dungeons.Called(its.map, one.name)
        known = known or boss ~= nil
        if boss and one.dead then dead[boss.place] = true end
    end
    if not known then
        for i, one in ipairs(lock.bosses) do dead[i] = one.dead or nil end
        for i = 1, lock.bosses[1] and 0 or lock.dead do dead[i] = true end
    end
    return dead
end

ns.On({ "UPDATE_INSTANCE_INFO" }, function()
    if ns.char and Read() then ns.Changed() end
end)
ns.On({ "PLAYER_ENTERING_WORLD" }, function() Locks.Ask() end)
ns.Runs.Hear(function(what)
    if what ~= "kill" then return end
    for _, seconds in ipairs(LATER) do ns.After(seconds, Locks.Ask) end
end)
