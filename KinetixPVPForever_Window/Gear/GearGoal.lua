local _, ns = ...
if not ns.NAME then return end

-- The piece of gear he is after: one, picked on the page Gear, where it stays in view with what he still lacks for it. Once
-- it is his it is no goal any more.

local GearGoal = {}
ns.GearGoal = GearGoal
local W, Game, Character, PvpGear, Upgrades = ns.W, ns.Game, ns.Character, ns.PvpGear, ns.Upgrades

-- The one picked, for the level he has by now: a quartermaster's piece has others of its name for higher ones.
local function Its() return ns.char and ns.char.goal and ns.ReputationGear.Version(ns.char.goal) end

function GearGoal.Is(id) return id ~= nil and Its() == id end
-- A piece by its number; nil: none any more.
function GearGoal.Set(id) ns.char.goal = id end
-- The piece itself, as the lists have it (Upgrades.lua); nil where there is none, or it is his.
function GearGoal.Piece()
    local id = Its()
    return id and not Character.Has(id) and Upgrades.Find(id) or nil
end

-- Bought, it is none; it may have been before the window was there.
local function Bought()
    local id = Its()
    if id and Character.Has(id) then ns.char.goal = nil end
end
Bought()
ns.On({ "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED" }, Bought)

-- What he lacks for a piece: so much more of each thing, but which rank, which standing and with whom, which level; none for
-- what is only to be found somewhere.
local ONE = { rank = true, standing = true, level = true }
local function With(part)
    if part.what ~= "standing" then return nil end
    return W.STANDS:format(ns.Totals.Short(Game.FieldName(part.key) or "", part.key), Game.StandingName(part.need) or "")
end
function GearGoal.Lacks(piece)
    local list = {}
    for _, part in ipairs(piece.from and ns.EMPTY or PvpGear.Whole(piece)) do
        if not part.enough then
            local need = ONE[part.what] and part.need or part.need - part.have
            list[#list + 1] = { what = part.what, key = part.key, id = part.id, need = need, say = With(part),
                enough = true }
        end
    end
    return list
end
