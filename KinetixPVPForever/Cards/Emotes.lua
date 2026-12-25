local _, ns = ...

-- What the character does in the game itself, right as a battleground is over, or as the last boss of a dungeon or raid is
-- dead, for all who are there to see, where he wants that (Switches.lua: "emote:bg", "emote:run"). Won: he cheers, flexes or
-- roars; lost: he cries, drops to his knees or shakes his head; each of them in its turn. Not where he is dead, nor where he
-- is out of it before, nor after a dungeon that was too easy for them; where the game does not let the addon do that, it is
-- not tried again (ns.Attempt). As the window opens next he does the same there (Moves.lua).

local Emotes = {}
ns.Emotes = Emotes
local Game = ns.Game

-- The game's words for them.
local WORDS = { won = { "CHEER", "FLEX", "ROAR" }, lost = { "CRY", "KNEEL", "NO" } }
local AFTER, LOOK, LONG_AGO = 1, 0.5, 8             -- seconds: that comes so long after the end, is tried again after so
                                                    -- long while the game holds it back, and not at all after that

-- Whose turn it is of those for a result, by its place among them; it is over with that.
function Emotes.Turn(result)
    local turn = (ns.char.moves[result] or 0) % #WORDS[result] + 1
    ns.char.moves[result] = turn
    return turn
end

-- A battleground is over, with him in it; or, as won, something else, for as long as he is there: There().
function Emotes.Ended(result, There)
    if not WORDS[result] or not ns.Wants(There and "emote:run" or "emote:bg") then return end
    local from, fn = GetTime(), C_ChatInfo and C_ChatInfo.PerformEmote
    There = There or function() return ns.char.match ~= nil end
    local function Do()
        if not There() or GetTime() - from > LONG_AGO then return end
        if ns.Loading() or Game.Ask(C_ChatInfo and C_ChatInfo.InChatMessagingLockdown) == true then
            return ns.After(LOOK, Do)
        end
        if ns.Shut("emote") or Game.Ask(UnitIsDeadOrGhost, "player") == true then return end
        -- At nobody, whoever his target is, and without a word where he is running.
        if ns.Attempt("emote", false, fn, WORDS[result][Emotes.Turn(result)], "none", true) then
            ns.char.moves.done = result
        end
    end
    ns.After(AFTER, Do)
end

ns.Runs.Hear(function(what, run, id)
    local boss = what == "kill" and ns.Dungeons.Boss(id)
    if not (boss and boss.last) or ns.RunTotals.Trivial(run, boss.of.key) then return end
    Emotes.Ended("won", function() return ns.Runs.Now() == run end)
end)
