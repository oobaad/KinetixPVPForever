local _, ns = ...

-- What to send when something is wrong with the addon: a text to copy, which tells what it runs in, what he has it set to,
-- its own last errors (Core.lua) and the log's last entries. It names no one, nor the character himself. It is in English
-- whatever the game speaks: whoever mends the addon reads it.

local Report = {}
ns.Report = Report
local Game, Kit, Own = ns.Game, ns.Kit, ns.Own
local Ask, Text, Number = Game.Ask, Game.Text, ns.Number

local ENTRIES = 8                                   -- so many of the log's last entries
local RESULTS = { "honor", "points", "kills", "deaths", "result", "won", "games", "limit" }

-- Whether it is a Mac, where other keys copy.
function Report.Mac() return IsMacClient ~= nil and Ask(IsMacClient) == true end

local function When(at) return at and date("!%Y-%m-%d %H:%M", at) or "?" end
local function Word(value) return value == nil and "none" or tostring(value) end

-- What the game is: its version, its build, its language, and whether it runs on a Mac.
local function Client()
    local ok, version, build, _, number = pcall(GetBuildInfo)
    if not ok then version, build, number = nil, nil, nil end
    return ("Game %s (%s), %s, %s%s"):format(Word(Text(version)), Word(Text(build)), Word(Number(number)),
        Word(Text(Ask(GetLocale))), Report.Mac() and ", Mac" or "")
end

local function Player()
    local rank, _, race, number = Game.Rank(), Ask(UnitRace, "player")
    local standing = rank and ("%d, %s points, highest this week %s"):format(rank.rank, Word(rank.total), Word(rank.limit))
    return ("Level %d %s (%s) %s, %s, rank %s"):format(Kit.Level(), Word(Text(race)), Word(Number(number)),
        Word(Kit.Class()), Game.Alliance() and "Alliance" or "Horde", standing or "not told")
end

local function Screen()
    local ok, wide, high = pcall(GetPhysicalScreenSize)
    if not ok then wide, high = nil, nil end
    return ("Screen %sx%s, interface %.0fx%.0f at %.2f, window %.0f%%"):format(Word(Number(wide)), Word(Number(high)),
        UIParent:GetWidth(), UIParent:GetHeight(), UIParent:GetEffectiveScale(), Own.Size() * 100)
end

-- The options turned off, and whether he has the minimal view; of the communities only how many, as their names and numbers
-- are his.
local function Options()
    local off, clubs, seen = {}, 0, {}
    for _, group in ipairs(Own.Groups(true)) do
        for _, key in ipairs(group) do
            local again = seen[key]
            seen[key] = true
            if again or key == "minimal" or Own.On(key) then
                key = nil
            elseif key:find("^club:") then
                clubs, key = clubs + 1, nil
            end
            off[#off + 1] = key
        end
    end
    if clubs > 0 then off[#off + 1] = clubs == 1 and "1 community" or clubs .. " communities" end
    return "Turned off: " .. (off[1] and table.concat(off, ", ") or "nothing") .. (ns.Minimal() and "; minimal view" or "")
end

-- The last entries of the log: what each was and what it brought.
local function Entry(entry)
    local words = { When(entry.at), Word(entry.key) }
    for _, key in ipairs(RESULTS) do
        if entry[key] ~= nil then words[#words + 1] = key .. " " .. tostring(entry[key]) end
    end
    return table.concat(words, ", ")
end

-- All of it, line by line.
function Report.Words()
    local char, lines = ns.char, { ns.NAME .. " " .. ns.VERSION, Client(), Player(), Screen(), Options() }
    local function Add(...) lines[#lines + 1] = string.format(...) end
    Add("Page %s, figure %s, tried %s", Word(char.tab), Word(char.figure), Word(char.tried))
    local errors = ns.Errors()
    Add("")
    Add("Errors: %s", errors[1] and #errors or "none")
    for i = #errors, 1, -1 do
        local its = errors[i]
        Add("%dx, last %s: %s", its.many, When(its.at), its.words)
        if its.from then lines[#lines + 1] = its.from end
    end
    Add("")
    Add("Log: %d entries since %s, now %s (UTC)", #char.log, When(char.since), When(Game.Time()))
    for i = #char.log, math.max(1, #char.log - ENTRIES + 1), -1 do lines[#lines + 1] = Entry(char.log[i]) end
    return table.concat(lines, "\n")
end
