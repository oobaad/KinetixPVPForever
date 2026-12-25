-- What the tests of getting together share (fellows_test.lua, members_test.lua, wins_test.lua): the checks, how time goes by in
-- several made-up games at once, a made-up guild, its history, and a match played together. Every name in it is made up.
-- usage: local C = dofile("tests/company.lua")("pvp members"), the name being the test's; the addon's folder and "stop"
-- are the test's own first two arguments. It ends with C.Done().
return function(title)

local addonDir = arg[1] or "KinetixPVPForever"
local World = dofile("tests/madeup_game.lua")
local Network = dofile("tests/network.lua")(World, addonDir)
local Places = dofile("tests/places.lua")
local Read = dofile("tests/read_window.lua")
local Turn = dofile("tests/boxes.lua").Turn

local count, failed = 0, 0
local function check(ok, what)
    count = count + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. what)
        if arg[2] == "stop" then os.exit(1) end
    end
end
-- Nearly everyone here has the surname Madeup: where a test does not write it, it is left out of what was got.
local function Plain(words) return (words:gsub(" Madeup", "")) end
local function same(got, want, what)
    if type(got) == "string" and not tostring(want):find("Madeup", 1, true) then got = Plain(got) end
    check(got == want, ("%s: got [%s], wanted [%s]"):format(what, tostring(got), tostring(want)))
end

local DAY = 86400
local MAPS = { ["Warsong Gulch"] = 489, ["Arathi Basin"] = 529, ["Alterac Valley"] = 30, ["Darkspear Islands"] = 2997 }

local function Card(w) return w.ns.Alerts.Parts().frame end
local function Pass(net, seconds)
    local step = seconds > 100 and 1 or 0.1
    for _ = 1, math.floor(seconds / step + 0.5) do
        for _, w in ipairs(net.worlds) do
            w.pass(step)
            for _, card in pairs({ call = Card(w), game = (w.ns.ResultCard.Frame()) }) do
                for _ = 1, step * 10 do
                    if card:IsVisible() then card.scripts.OnUpdate(card, 0.1) end
                end
            end
        end
        net.carry()
    end
end
-- The page comes into view, and all who stand on its stage, in no time of the game's.
local function Come(w)
    for _ = 1, 30 do
        for i = 1, #w.frames do
            local frame = w.frames[i]
            if frame.scripts.OnUpdate and frame:IsVisible() and frame ~= Card(w) then frame.scripts.OnUpdate(frame, 0.05) end
        end
    end
end
local function Tip(w, piece)
    w.enterFrame(piece)
    local words = {}
    for i, line in ipairs(w.tooltip.shown and w.tooltip.lines or {}) do
        words[i] = line.text .. (line.right and ": " .. line.right or "")
    end
    w.leaveFrame(piece)
    return Plain(table.concat(words, " | "))
end

local function Fine(net, what)
    local many = 0
    for _, w in ipairs(net.worlds) do many = many + #w.errors end
    same(many, 0, "nothing red: " .. what)
end

-- His guild: Grimtusk a rogue in some gear, Zulgar a shaman, a troll, in some too, Mortis a mage who tells no gear; all with
-- the addon. And by the guild's list alone, without it: Velka, a priest, online, and Skarn, a hunter, who is not.
local GEAR = { [1] = 272491, [5] = 272490, [7] = 272532 }
local function Guild(more)
    local net = Network()
    local odoba = net.add("Odoba", { total = 11210, class = "WARRIOR", raceID = 2 })
    net.add("Grimtusk", { total = 12500, class = "ROGUE", raceID = 2, worn = GEAR })
    net.add("Zulgar", { total = 1500, class = "SHAMAN", raceID = 8, worn = GEAR })
    net.add("Mortis", { total = 0, class = "MAGE", raceID = 5 })
    local members = odoba.game.members
    members[#members + 1] = { name = "Velka Madeup", class = "PRIEST", online = true, level = 60, guid = "Player-7-Velka" }
    members[#members + 1] = { name = "Skarn Madeup", class = "HUNTER", online = false, level = 60, guid = "Player-7-Skarn" }
    if more then more(net, odoba) end
    for _, w in ipairs(net.worlds) do net.login(w) end
    Pass(net, 20)
    odoba.ns.Page("groups")
    Come(odoba)
    return net, odoba, net.worlds[2], net.worlds[3], net.worlds[4]
end
-- A game in his history that ended so many seconds ago: the battleground's number, how, with whom, { name, facts } each or
-- the name alone ("Drozz", of no list of his); of all of them what they did in it.
local CLASSES = { Velka = "PRIEST", Skarn = "HUNTER", Drozz = "MAGE", Ulgra = "WARLOCK", Hexla = "DRUID", Moktar = "WARRIOR",
    Brugg = "ROGUE", Gorm = "SHAMAN" }
local function Played(w, ago, field, result, names, did)
    local with, met = {}, w.ns.KnownPlayers
    for name in (names or ""):gmatch("%S+") do
        local full = name .. " Madeup"
        with[#with + 1] = met.Keep(full, met.Of(full) and met.Of(full).guid or "Player-7-" .. name,
            { class = CLASSES[name] }, true)
    end
    local at = math.floor(w.server) - ago
    for name, map in pairs(MAPS) do
        if map == field then w.ns.char.names["bg:" .. field] = name end
    end
    w.ns.char.log[#w.ns.char.log + 1] = { key = "bg:" .. field, at = at, day = 20000 - math.floor(ago / DAY), games = 1,
        result = result, won = result == "won" and 1 or nil, secs = 600, with = with[1] and with or nil, group = #with + 1 }
    for _, n in ipairs(with) do
        local its = w.ns.char.met[n]
        its.of = (its.of or 0) + 1
        for i, key in ipairs({ "blows", "damage", "healing" }) do its[key] = (its[key] or 0) + (did or { 3, 20000, 0 })[i] end
    end
end

-- A match for those of a list from their queue to the way out, each side by side; how it ends for them. All stand on the
-- scoreboard, with those named besides ({ name, guid } each).
local function Play(net, list, field, result, more, stay)
    for _, w in ipairs(list) do w.queue(field, "confirm") end
    Pass(net, 5)
    for _, w in ipairs(list) do
        w.game.over = false
        w.travel(MAPS[field])
        w.queue(field, "active")
    end
    Pass(net, 300)
    for _, w in ipairs(list) do
        local side, lines = w.game.side or 0, {}
        for _, other in ipairs(list) do
            if other ~= w then
                lines[#lines + 1] = { side, 100, 0, name = other.full, guid = other.game.guid, class = other.game.class, race = 2,
                    sex = 2, rank = 1 }
            end
        end
        for _, its in ipairs(more or {}) do lines[#lines + 1] = { side, 100, 0, name = its[1], guid = its[2], class = "WARRIOR", race = 2 } end
        lines[#lines + 1] = { 1 - side, 500, 10 }
        w.game.score = { blows = 3, deaths = 2, kills = 20, honor = 200, damage = 9000, healing = 0, others = lines }
        w.matchOver(result == "won" and side or 1 - side, 600)
        w.scored(w.game.score)
        w.points(100, nil, "faction")
    end
    Pass(net, 5)
    for _, w in ipairs(list) do
        if not (stay and stay[w]) then
            w.leaves(field)
            w.travel(1446)
        end
    end
end

local function Done()
    print(failed == 0 and ("%s: ok (%d checks)"):format(title, count) or ("%s: %d of %d FAILED"):format(title, failed, count))
    if failed > 0 then os.exit(1) end
end

return { World = World, Network = Network, Places = Places, Read = Read, Turn = Turn, addonDir = addonDir, check = check, same = same,
    Plain = Plain, Card = Card, Pass = Pass, Come = Come, Tip = Tip, Fine = Fine, Guild = Guild, GEAR = GEAR, Played = Played, Play = Play,
    Failed = function() return failed end, Done = Done }

end
