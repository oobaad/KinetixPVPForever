local _, ns = ...

-- When the screen for a new rank comes, which is the window's to draw (NewRankPage.lua). It comes once for each rank of a
-- season, as its news does (News.lua), in place of the card after the game that brought it (ResultCard.lua): not before he
-- is out of the battleground, back in the world and through with a fight. The rank whose screen is still to come is kept
-- with the character (char.rise): neither a reload nor a lost connection takes it from him. It has a switch of its own
-- (Switches.lua: "rise").

local NewRank = {}
ns.NewRank = NewRank
local Game = ns.Game

NewRank.SOUND = "UI_PVP_HONOR_PRESTIGE_RANK_UP"     -- the game's own for a new rank in PVP
local PAUSE = 1                                     -- so long after a loading screen or a fight it comes

-- Whether he wants one; and not in the minimal view.
local function Wants() return ns.Wants("rise") and not ns.Minimal() end
-- The rank he has by the log.
local function Now() return Game.RankAt(ns.char.total or 0) or 0 end

-- Whether one is still to come.
function NewRank.Waits() return ns.char ~= nil and ns.char.rise ~= nil and Wants() and ns.char.rise <= Now() end

local function Free()
    return not (ns.Loading() or ns.InFight() or ns.char.match) and UIParent:IsShown()
end

local function Due()
    local rank, now, game = ns.char.rise, Now(), Game.Rank()
    -- He is lower by the game than by the log: the season may be over, which the log believes a while later (Recorder.lua).
    if not (rank and game and Free()) or game.rank < math.min(rank, now) then return end
    ns.char.rise = nil
    -- One he has no longer, the season being over since, or wants no screen of.
    if rank > now or not Wants() then return end
    ns.ResultCard.Off()
    ns.OpenRank(rank)
end
local function Soon() ns.After(PAUSE, Due) end

-- He has come to a new rank. The card of the game that brought it does not come before this, or goes.
function NewRank.Put(rank)
    if not Wants() then return end
    ns.char.rise = rank
    ns.ResultCard.Off()
    Soon()
end

-- One that waits comes now: after a loading screen, a fight, and once the figures have settled after logging in (News.lua).
function NewRank.Come() if ns.char and ns.char.rise then Soon() end end
ns.On({ "LOADING_SCREEN_DISABLED", "PLAYER_REGEN_ENABLED" }, NewRank.Come)
