local _, ns = ...
if not ns.NAME then return end

-- What to send when something is wrong with the addon: a text to copy, which tells what it runs in, what he has it set to,
-- who around him runs it too, its own last errors (Core.lua) and the log's last entries. It names no one, nor the character
-- himself. It is in English whatever the game speaks: whoever mends the addon reads it.

local Report = {}
ns.Report = Report
local Game, Character, Switches, Share = ns.Game, ns.Character, ns.Switches, ns.Share
local Ask, Text, Number = Game.Ask, Game.Text, ns.Number

local ENTRIES = 8                                   -- so many of the log's last entries
local HEARD = 15                                    -- and of those who run the addon too
local TIES = { guild = "guild", friend = "friend", club = "community" }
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
    return ("Level %d %s (%s) %s, %s, rank %s"):format(Character.Level(), Word(Text(race)), Word(Number(number)),
        Word(Character.Class()), Game.Alliance() and "Alliance" or "Horde", standing or "not told")
end

local function Screen()
    local ok, wide, high = pcall(GetPhysicalScreenSize)
    if not ok then wide, high = nil, nil end
    return ("Screen %sx%s, interface %.0fx%.0f at %.2f, window %.0f%%"):format(Word(Number(wide)), Word(Number(high)),
        UIParent:GetWidth(), UIParent:GetHeight(), UIParent:GetEffectiveScale(), ns.Window.Size() * 100)
end

-- What he has turned off, by its key, and whether he has the minimal view; of the communities only how many, as their names
-- and numbers are his.
local function Options()
    local off, clubs = {}, 0
    for _, key in ipairs(Switches.Changed()) do
        if key:find("^club:") then
            clubs = clubs + 1
        elseif Switches.Is(key) and key ~= "minimal" then
            off[#off + 1] = key
        end
    end
    if clubs > 0 then off[#off + 1] = clubs == 1 and "1 community" or clubs .. " communities" end
    return "Turned off: " .. (off[1] and table.concat(off, ", ") or "nothing") .. (ns.Minimal() and "; minimal view" or "")
end

-- Whom he could share with; what waits to be told; whether the game tells of a friend's queue who does not run the addon;
-- and who does: what he is to him, whether he is in the game, his version, and how long ago he was heard, the last first.
local function Sharing()
    local around, waiting = Share.Stands()
    local people = {}
    for i, its in ipairs(around) do around[i] = ("%s %d (%d online)"):format(its[1], its[2], its[3]) end
    for _, one in ipairs(Share.List()) do
        if not one.me then people[#people + 1] = one end
    end
    table.sort(people, function(a, b)
        local x, y = a.its.heard or 0, b.its.heard or 0
        return x > y or x == y and a.name < b.name
    end)
    local held = Game.Held() and ", held back" or ""
    local lines = { ("Sharing: %s; %d waiting%s"):format(table.concat(around, ", "), waiting, held),
        "Friends' queues told by the game: " .. tostring(Ask(C_SocialQueue and C_SocialQueue.IsSystemSupported)),
        "Run the addon: " .. #people }
    for i = 1, math.min(HEARD, #people) do
        local one = people[i]
        lines[#lines + 1] = ("%s, %s, %s, heard %s"):format(TIES[Share.Tie(one.name)] or "?", one.online and "online"
            or "offline", Word(one.its.version), ns.Dates.Ago(one.its.heard) or "?")
    end
    return lines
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
    local at = ns.Menu.At()
    local function Add(...) lines[#lines + 1] = string.format(...) end
    Add("Page %s %s, figure %s, tried %s", at.side, at.key, Word(char.figure), Word(char.tried))
    local errors = ns.Errors()
    Add("")
    for _, words in ipairs(Sharing()) do lines[#lines + 1] = words end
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
