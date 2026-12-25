local ADDON, ns = ...

-- The profiles: each holds the settings of the page Settings, which all characters have in common, and this character's
-- action bars, those of either of his two specializations, as the game has bars of their own for each. One is in use; what
-- is changed in the game while it is belongs to it, and is kept as another one is switched to, or as the interface closes.
-- None is ever switched to but by a click, and no bars are written over but as one is: where another character has deleted
-- the one this character is in, he keeps the bars he has, and the chat tells him where he is now. A name another character
-- gave one is followed here too. What can not be put on a bar is told of, and still wanted there until something else is.

local Profiles = {}
ns.Profiles = Profiles
local W, Character, GameSettings, ActionBars = ns.W, ns.Character, ns.GameSettings, ns.ActionBars
local Ask, Number = ns.Game.Ask, ns.Number

local FIRST = { "PVE", "PVP" }                      -- those there are to begin with
Profiles.LONGEST = 12                               -- so many letters a name may have

-- A profile by its name: what all characters have in common of it, { name, id, settings }, and its place in the list; and
-- this character's part, { id, settings, [1], [2] }: the settings the game keeps for each character alone, and for the
-- specialization of that number { bars, held, swapped, made }: the bars, those of them that could not be put in their
-- places (Held), what stood on them before the macros took its place, and the names of those that were made for it
-- (MacroKeys.lua). Each profile has a number no other one ever had (Id), and so has what a character has of it: where the
-- two differ, his is of one deleted since that had the same name.
local function Find(name)
    for i, its in ipairs(ns.db.profiles) do
        if its.name == name then return its, i end
    end
end
local function Id(its)
    if not its.id then
        ns.db.made = (ns.db.made or 0) + 1
        its.id = ns.db.made
    end
    return its.id
end
local function Mine(name, spec)
    local all, its = ns.char.profiles, Find(name)
    all[name] = all[name] or { id = its and Id(its) }
    all[name][spec] = all[name][spec] or {}
    return all[name][spec], all[name]
end
-- What this character has of a profile that is no more, or begins anew, is forgotten. Only of the bars that still stand in
-- one of his specializations (char.whose) it stays known what is on them, and what the macros there took the place of: under
-- a name no profile can have.
local GONE = ""
local function Forget(name)
    local all, whose = ns.char.profiles, ns.char.whose
    local its = all[name] or ns.EMPTY
    all[name] = nil
    for spec = 1, 2 do
        if whose[spec] == name then
            whose[spec], all[GONE] = GONE, all[GONE] or {}
            all[GONE][spec] = its[spec]
        end
    end
end

-- What this character has of one, under the name it has now: what he is in, had it as he left it in it, or took back.
local function Move(old, new)
    local char, all = ns.char, ns.char.profiles
    if all[old] then all[new], all[old] = all[old], nil end
    for _, key in ipairs({ "profile", "own" }) do
        if char[key] == old then char[key] = new end
    end
    for spec = 1, 2 do
        if char.whose[spec] == old then char.whose[spec] = new end
    end
    if char.undo and char.undo[1] == old then char.undo[1] = new end
end

-- The name one has now that had this one once, on another character (db.renamed: { [old name] = the new one }).
local function Renamed(name)
    local renamed, seen = ns.db.renamed or ns.EMPTY, {}
    while renamed[name] and not seen[name] do
        seen[name] = true
        name = renamed[name]
    end
    return name
end

-- A line in the chat.
local function Say(words)
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage(ns.NAME .. ": " .. words) end
end

------------------------------------------------------------------ what stands there

-- settled: the specialization in which the bars there are known to be those of the profile in use (Settle); latest: as they
-- were read last in it; wanted: the profile picked while that was not known yet.
local settled, latest, wanted

-- The specialization he is in, or was in where the game does not tell.
local function Spec()
    return Number((Ask(C_SpecializationInfo and C_SpecializationInfo.GetActiveSpecGroup))) or settled or 1
end

function Profiles.List() return ns.db.profiles end
function Profiles.Used() return ns.char.profile end
-- The one to show as in use: the one picked, where that is still to be done.
function Profiles.Shown() return wanted or Profiles.Used() end
-- What this character has of the one in use where he is now: { bars, held, swapped, made }; nil while those bars may not be
-- there yet.
function Profiles.Mine() return settled == Spec() and Mine(Profiles.Used(), settled) or nil end
-- Whether he has used one in the specialization he is in: then its bars come back as he left them, else those there stay.
function Profiles.Known(name)
    local its = (ns.char.profiles[name] or ns.EMPTY)[Spec()]
    return its ~= nil and its.bars ~= nil
end

-- A moment after each change of the bars, but after a fight that is on, they are read: the game may tell less of them at the
-- very end, or at the beginning. And the bars of his other specialization may come a little later than he is in it.
local MOMENT = 2
local waiting, Settle
local function Passing() return ActionBars.Read(latest or ns.EMPTY) or latest end
local function Wait()
    if waiting then return end
    waiting = true
    local spec = Spec()
    ns.After(MOMENT, function()
        waiting = false
        if Spec() ~= spec then return Wait() end
        if ActionBars.Shut() then return end
        if settled ~= spec then Settle(spec) end
        latest = Passing()
    end)
end

------------------------------------------------------------------ kept, and in use

-- Where a button could not be put in its place and what stood there instead still does, it is still wanted there; where
-- something else stands there by now, that. bars: as they were read.
local function Held(its, bars)
    if not (its.held and bars and bars ~= its.bars) then return bars end
    local kept, before = {}, its.bars or ns.EMPTY
    for place, word in pairs(bars) do kept[place] = word end
    for place, instead in pairs(its.held) do
        if (bars[place] or false) == instead then kept[place] = before[place] else its.held[place] = nil end
    end
    if next(its.held) == nil then its.held = nil end
    return kept
end

-- What there is now, kept with the one in use; leaving: as the interface closes. Of the specialization he has just left the
-- bars as they were read last.
local function Keep(leaving)
    local name = Profiles.Used()
    local its, all = Mine(name, settled)
    Find(name).settings, all.settings = GameSettings.Read()
    its.bars = Held(its, Profiles.Mine() and (leaving and Passing() or ActionBars.Read()) or latest or its.bars)
end

-- In words, those of its buttons that could not be put in their places: their names, as many as there are room for. Nil
-- where all of them are places that were to be emptied, and what stands there can not be had again once taken away.
local NAMED = 3
local function Missing(its)
    local names, many = {}, 0
    for place in pairs(its.held) do
        local word = (its.bars or ns.EMPTY)[place]
        if word then
            many = many + 1
            names[#names + 1] = ActionBars.Name(word)
        end
    end
    if many == 0 then return nil end
    table.sort(names)
    if #names == 0 then return many == 1 and W.ONE_BUTTON or W.BUTTONS:format(many) end
    if #names == many and many <= NAMED then
        return many == 1 and names[1] or W.AND:format(table.concat(names, ", ", 1, many - 1), names[many])
    end
    local told = math.min(#names, NAMED - 1)
    return W.AND_MORE:format(table.concat(names, ", ", 1, told), many - told)
end

-- One in use from now on. Its settings go into the game, where those there are another one's: those all characters have in
-- common, as another character was in that one last, or his own (char.own). from: the one whose bars are there now, which
-- make room for its own; keep: they stay, now its own. If it has none yet, it takes those, with what the macros on them took
-- the place of.
local function Use(name, from, keep)
    local db, char, spec = ns.db, ns.char, Spec()
    local its, all = Mine(name, spec)
    local same = db.last == name and (char.own or name) == name
    char.profile, char.own, char.whose[spec], db.last = name, name, name, name
    settled, latest = spec, nil
    if not same then GameSettings.Write(Find(name).settings or ns.EMPTY, all.settings or ns.EMPTY) end
    if name ~= from and its.bars and not keep then
        its.held = ActionBars.Write(its.bars)
        local missing = its.held and Missing(its)
        if missing then Say(W.NOT_PLACED:format(name, missing)) end
    elseif name ~= from then
        its.bars, its.held = nil, nil
        for _, key in ipairs({ "swapped", "made" }) do
            its[key] = {}
            for one, old in pairs(Mine(from, spec)[key] or ns.EMPTY) do its[key][one] = old end
        end
    end
    Wait()
    ns.Again()
end

-- Whether none can be switched to now, and the words for why.
local function Shut()
    local why = ActionBars.Why()
    if why then Character.Refuse(why) end
    return why ~= nil
end

-- Whether it is done, or will be in a moment, as soon as the bars there are known.
function Profiles.Switch(name)
    wanted = nil
    if name == Profiles.Used() or not Find(name) or Shut() then return false end
    if not Profiles.Mine() then
        wanted = name
        Wait()
        return true
    end
    Keep()
    Use(name, Profiles.Used())
    return true
end

-- A name given anew, to a new one or by renaming: what had that name before, or was renamed to it, is none of its.
local function Fresh(name)
    local renamed = ns.db.renamed
    if not renamed then return end
    renamed[name] = nil
    for from, to in pairs(renamed) do
        if to == name then renamed[from] = nil end
    end
end

-- A name as it is kept: without spaces at its ends, nor the sign the game begins its codes with.
function Profiles.Clean(name) return (name:gsub("|", ""):gsub("^%s+", ""):gsub("%s+$", "")) end

-- Whether another one has this name, in capitals or not; but: the one that is to have it.
function Profiles.Taken(name, but)
    for _, its in ipairs(ns.db.profiles) do
        if its.name:lower() == name:lower() and its.name ~= but then return true end
    end
    return false
end

-- A new one, with everything as it is now, in use from now on. Whether that was done: no two may have one name.
function Profiles.Add(name)
    name = Profiles.Clean(name)
    if name == "" then return false end
    if Profiles.Taken(name) then
        Character.Refuse(W.TAKEN)
        return false
    end
    if Shut() then return false end
    local its = { name = name }
    ns.db.profiles[#ns.db.profiles + 1] = its
    Id(its)
    Fresh(name)
    Forget(name)
    Profiles.Switch(name)
    ns.Redraw()
    return true
end

-- Another name for one, on all characters: those that are in it, or have bars of it, find them under that name as they come
-- into the world. Whether that was done; no name at all is none.
function Profiles.Rename(old, new)
    new = Profiles.Clean(new)
    local its, db = Find(old), ns.db
    if not its or new == "" then return false end
    if new == old then return true end
    if Profiles.Taken(new, old) then
        Character.Refuse(W.TAKEN)
        return false
    end
    its.name = new
    if db.last == old then db.last = new end
    Fresh(new)
    db.renamed = db.renamed or {}
    for from, to in pairs(db.renamed) do
        if to == old then db.renamed[from] = new end
    end
    db.renamed[old], db.renamed[new] = new, nil
    Move(old, new)
    if wanted == old then wanted = new end
    ns.Redraw()
    return true
end

-- One less, on all characters; the one in use stays. What it was called before stays known, for a character that was in it
-- to be told of it by the name it had last.
function Profiles.Drop(name)
    local _, i = Find(name)
    if not i or name == Profiles.Used() then return end
    table.remove(ns.db.profiles, i)
    if wanted == name then wanted = nil end
    Forget(name)
    ns.Redraw()
end

------------------------------------------------------------------ on the way in and out, and between the specializations

-- The character is in the profile he was left in, under the name it has now. Where he had none yet, or another character has
-- deleted it since, it is the one whose settings the game has now; and that it was deleted is kept until he is told of it,
-- should he leave before that (char.lost).
ns.On({ "ADDON_LOADED" }, function(_, name)
    if name ~= ADDON then return end
    local db, char = ns.db, ns.char
    if #db.profiles == 0 then
        for i, first in ipairs(FIRST) do db.profiles[i] = { name = first } end
    end
    local named = {}
    for _, its in ipairs(db.profiles) do
        if type(its.id) ~= "number" then its.id = nil end
        named[Id(its)] = its.name
    end
    -- What he has of one renamed on another character goes with it: found by its number, or where he has it from before
    -- there were numbers, by the names it was given since. What he has of one by the name of another one is of one deleted
    -- since, and is forgotten; where he has it from before there were numbers, it is that one's.
    local moves, stale = {}, {}
    for old, its in pairs(char.profiles) do
        if type(its) == "table" and not Find(old) then
            local new = Renamed(old)
            if its.id then new = named[its.id] elseif not Find(new) then new = nil end
            if new then moves[#moves + 1] = { old, new } end
        end
    end
    for _, its in ipairs(moves) do Move(its[1], its[2]) end
    local now = Renamed(char.profile)
    if not Find(char.profile) and Find(now) then Move(char.profile, now) end
    for old, its in pairs(char.profiles) do
        local profile = Find(old)
        if profile and type(its) == "table" then
            if its.id == nil then its.id = profile.id elseif its.id ~= profile.id then stale[#stale + 1] = old end
        end
    end
    for _, old in ipairs(stale) do Forget(old) end
    if not Find(db.last) then db.last = db.profiles[1].name end
    if not Find(char.profile) then
        char.lost = char.lost or Renamed(char.profile)
        char.profile = db.last
    end
end)

-- Whose bars come nearest to those there are, which are from's as far as is known: of some that come as near, used's count
-- before from's, and those before the others'. Where none of from's are kept, there is nothing to tell it by.
local function Nearest(used, from, spec)
    local now, name, least = ActionBars.Read(ns.EMPTY), from, math.huge
    local function Try(one)
        local its = (ns.char.profiles[one] or ns.EMPTY)[spec]
        local apart = now and its and its.bars and ActionBars.Apart(now, its.bars)
        if apart and apart < least then name, least = one, apart end
        return apart
    end
    Try(used)
    if not Try(from) then return from end
    for _, its in ipairs(ns.db.profiles) do Try(its.name) end
    return name
end

-- He has come into the world, or into his other specialization, and the bars the game has there may not be those of the
-- profile he is in: he may have been in another one as he was there last (char.whose), and that may be deleted since. Or the
-- game broke down before it wrote down what he switched to. Then he is in the one whose bars come nearest to those there
-- are, and so he is where he left in the other specialization (char.spec), as far as was written down. The first time, the
-- chat tells where he is, where that is not where he left; where the one he was in was deleted, the bars there stay his.
function Settle(spec)
    local used, first = Profiles.Used(), not settled
    local lost = first and ns.char.lost
    local from = ns.char.whose[spec] or used
    if settled then
        Keep()
    else
        local near = Nearest(used, from, spec)
        if Find(near) and (near ~= from or spec ~= ns.char.spec) then used, from = near, near end
    end
    -- Those that make room were kept as he left them there, which may be more than the game has of them by now.
    local its = (ns.char.profiles[from] or ns.EMPTY)[spec]
    if from ~= used and its then its.bars = its.bars or ActionBars.Read() end
    local before = Profiles.Used()
    Use(used, from, lost and true)
    local gone = {}
    for name in pairs(ns.char.profiles) do
        if not Find(name) then gone[#gone + 1] = name end
    end
    for _, name in ipairs(gone) do Forget(name) end
    if lost then
        Say(W.PROFILE_GONE:format(lost, used) .. " " .. W.BARS_STAY)
    elseif first and used ~= before then
        Say(W.PROFILE_MOVED:format(used))
    end
    if first then ns.char.lost = nil end
    if wanted then Profiles.Switch(wanted) end
end

local entered = false
ns.On({ "PLAYER_ENTERING_WORLD", "ACTIONBAR_SLOT_CHANGED", "UPDATE_MACROS", "PLAYER_REGEN_ENABLED",
    "ACTIVE_TALENT_GROUP_CHANGED" }, function(event)
    entered = entered or event == "PLAYER_ENTERING_WORLD" and ns.char ~= nil
    if entered then Wait() end
end)
ns.On({ "PLAYER_LOGOUT" }, function()
    if not settled then return end
    Keep(true)
    ns.char.spec = Spec()
end)
