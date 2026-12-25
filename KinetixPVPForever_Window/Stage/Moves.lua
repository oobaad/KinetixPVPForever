local _, ns = ...
if not ns.NAME then return end

-- What the character does as the window opens, once, by how his last battleground ended. Won: he cheers, flexes or roars;
-- lost: he cries, drops to his knees or shakes his head; each of them in its turn. For a game picked in the history it is
-- the first of these, and as he reaches a new rank he roars. The mount he is seen with has a move of its own for either.
-- In the half for dungeons and raids he does as for one won where his last run was cleared, and nothing else.
-- What he has just done in the game itself (Emotes.lua) the window shows again as it opens.

local Moves = {}
ns.Moves = Moves
local Game = ns.Game

-- The game's numbers for them, in the order of Emotes.lua, and where he has his weapon with each: in his hand, on his back,
-- or nowhere, where it would be in the way.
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
-- The mounts' moves: the one they make where their rider has them jump, and how they hang their heads, which not all can.
-- How long the first takes, by the number of their model, where it is not as long as most are; the other lasts as it likes.
local JUMP, HANG, MOST, HUNG = 94, 14, 2, 2.3
local JUMPS = { [123410] = 2.67, [123418] = 2.67, [125546] = 2.73, [124696] = 3.97, [124711] = 3.97, [7935081] = 3.97,
    [125715] = 4, [7958137] = 4.57, [7780798] = 4.57, [7704354] = 3.07, [7704356] = 3.07, [7704360] = 3.83,
    [7704362] = 3.83 }

-- What a run through a dungeon or raid was, one of RunTotals.Runs: "won" where it was cleared and not too easy; else nil.
local function Ran(one) return one.cleared and not ns.RunTotals.Trivial(one.run, one.key) and "won" or nil end
-- How the last battleground ended: "won" or "lost"; nil after a draw, after one that was left or still goes on, and where
-- there was none.
local function Last()
    if ns.Pve() then
        local runs = ns.RunTotals.Runs()
        return runs[1] and Ran(runs[#runs])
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

-- What he does as the window opens; nil for nothing. What he did in the game itself (done) he does again.
function Moves.Next()
    local result, moves = Last(), ns.char.moves
    local done = moves.done
    moves.done = nil
    if not result or not ns.Wants("react") then return nil end
    return Move(result, done == result and moves[result] or ns.Emotes.Turn(result))
end

-- What he does for a game or a duel of the log, by how it ended; nil for one that was neither won nor lost, and for a duel
-- won against a lower level. For a run; and for a new rank.
function Moves.OfEntry(entry)
    local result = entry.result
    return TURNS[result] and not (entry.low and result == "won") and Move(result, 1) or nil
end
function Moves.OfRun(one) return Ran(one) and Move("won", 1) end
local ROAR = 3
function Moves.Rank() return Move("won", ROAR) end

-- What the mount does with that, and for how long, by the number of its model.
function Moves.Mount(result, model)
    if result == "won" then return JUMP, JUMPS[model] or MOST end
    return HANG, HUNG
end
