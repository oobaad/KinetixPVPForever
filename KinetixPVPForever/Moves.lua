local _, ns = ...

-- What the character does as the window opens, once, by how his last battleground ended. Won: he cheers, flexes or roars;
-- lost: he cries, drops to his knees or shakes his head; each of them in its turn. For a game picked in the history it is
-- the first of these, and as he reaches a new rank he roars. The mount he is seen with has a move of its own for either.
-- In the half for dungeons and raids he does as for one won where his last run was cleared, and nothing else.
-- The same he does in the game itself, right as the battleground is over, or the last boss of a dungeon or raid is dead, for
-- all who are there to see, where he wants that
-- (db.emote): the next one's turn, which the window then shows again as it opens. Not where he is dead, nor where he is out
-- of it before; where the game does not let the addon do that, it is not tried again (ns.Attempt).

local Moves = {}
ns.Moves = Moves
local Game = ns.Game

-- The game's numbers for them, and where he has his weapon with each: in his hand, on his back, or nowhere, where it would
-- be in the way.
local TURNS = {
    won = { { 68, "hand" }, { 82, "back" }, { 74, "back" } },
    lost = { { 77, "back" }, { 79, "away" }, { 186, "back" } },
}
-- How long each of these takes, in hundredths of a second, in the same order: a man's of each race, then a woman's, by the
-- client's own models. A short one is done over and over, for as long as LEAST says.
local LONG = {
    Human = { "250 287 333 433 473 333", "233 287 300 40 453 200" },
    Dwarf = { "300 287 300 67 473 200", "200 287 330 100 473 200" },
    Gnome = { "200 233 233 410 367 100", "200 233 233 410 367 167" },
    NightElf = { "200 300 267 367 400 147", "80 253 207 280 250 167" },
    Orc = { "277 287 300 367 473 200", "133 287 330 133 433 147" },
    Scourge = { "233 457 340 53 467 200", "200 200 200 300 300 200" },
    Tauren = { "200 287 267 100 467 200", "200 287 330 80 467 200" },
    Troll = { "330 317 267 367 467 167", "217 250 233 133 333 200" },
}
local LEAST, ANY = 2, 2.5
-- The game's words for the same, as it has them for all to see.
local WORDS = { won = { "CHEER", "FLEX", "ROAR" }, lost = { "CRY", "KNEEL", "NO" } }
local AFTER, LOOK, LONG_AGO = 1, 0.5, 8             -- seconds: that comes so long after the end, is tried again after so
                                                    -- long while the game holds it back, and not at all after that
-- The mounts' moves: the one they make where their rider has them jump, and how they hang their heads, which not all can.
-- How long the first takes, by the number of their model, where it is not as long as most are; the other lasts as it likes.
local JUMP, HANG, MOST, HUNG = 94, 14, 2, 2.3
local JUMPS = { [123410] = 2.67, [123418] = 2.67, [125546] = 2.73, [124696] = 3.97, [124711] = 3.97, [7935081] = 3.97,
    [125715] = 4, [7958137] = 4.57, [7780798] = 4.57, [7704354] = 3.07, [7704356] = 3.07, [7704360] = 3.83,
    [7704362] = 3.83 }

-- How the last battleground ended: "won" or "lost"; nil after a draw, after one that was left or still goes on, and where
-- there was none.
local function Last()
    if ns.Pve() then
        local runs = ns.Count.Runs()
        return runs[1] and runs[#runs].cleared and "won" or nil
    end
    local log = ns.char.log
    for number = #log, 1, -1 do
        if log[number].key:sub(1, 3) == "bg:" then return TURNS[log[number].result] and log[number].result end
    end
end

-- One of those moves: { move (the game's number), seconds, weapon, result }.
local function Move(result, turn)
    local _, race = Game.Ask(UnitRace, "player")
    local mine, long = LONG[race] and LONG[race][Game.Ask(UnitSex, "player") == 3 and 2 or 1], nil
    local number = turn + (result == "lost" and #TURNS.won or 0)
    for word in (mine or ""):gmatch("%d+") do
        number = number - 1
        if number == 0 then long = tonumber(word) / 100 end
    end
    long = long or ANY
    local its = TURNS[result][turn]
    return { move = its[1], seconds = long * math.ceil(LEAST / long), weapon = its[2], result = result }
end

-- Whose turn it is, which is over with that.
local function Turn(result)
    local turn = (ns.char.moves[result] or 0) % #TURNS[result] + 1
    ns.char.moves[result] = turn
    return turn
end

-- What he does as the window opens; nil for nothing. What he did in the game itself (done) he does again.
function Moves.Next()
    local result, moves = Last(), ns.char.moves
    local done = moves.done
    moves.done = nil
    if not result or not ns.Wants("react") then return nil end
    return Move(result, done == result and moves[result] or Turn(result))
end

-- A battleground is over, with him in it; or, as won, something else, for as long as he is there: There().
function Moves.Ended(result, There)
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
        if ns.Attempt("emote", false, fn, WORDS[result][Turn(result)], "none", true) then ns.char.moves.done = result end
    end
    ns.After(AFTER, Do)
end

ns.Runs.Hear(function(what, run, id)
    local boss = what == "kill" and ns.Dungeons.Boss(id)
    if boss and boss.last then Moves.Ended("won", function() return ns.Runs.Now() == run end) end
end)

-- What he does for a game that ended so; nil for one that was neither won nor lost. And for a new rank.
function Moves.Of(result) return TURNS[result] and Move(result, 1) or nil end
local ROAR = 3
function Moves.Rank() return Move("won", ROAR) end

-- What the mount does with that, and for how long, by the number of its model.
function Moves.Mount(result, model)
    if result == "won" then return JUMP, JUMPS[model] or MOST end
    return HANG, HUNG
end
