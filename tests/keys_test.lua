-- KinetixPVPForever's page Settings and the profiles: what a click changes in the game, what it leaves alone, and that every
-- profile gives back what was left in it, the macros that took the place of abilities too. At the end players at random, each
-- with two characters, over many sessions.
-- usage (from the project's folder): lua tests/keys_test.lua KinetixPVPForever [stop | go] [how many players at random]
--     [the first one's number]
local addonDir = arg[1] or "KinetixPVPForever"
local World = dofile("tests/madeup_game.lua")
local Places = dofile("tests/places.lua")
local Read = dofile("tests/read_cards.lua")
local Boxes = dofile("tests/boxes.lua")
local Seen = Read.Seen
local THINGS = dofile("tests/things.lua")

local count, failed = 0, 0
local function check(ok, what)
    count = count + 1
    if not ok then
        failed = failed + 1
        if failed <= 40 then print("FAIL " .. what) end
        if arg[2] == "stop" then os.exit(1) end
    end
end
local function same(got, want, what)
    check(got == want, ("%s: got [%s], wanted [%s]"):format(what, tostring(got), tostring(want)))
end

local RED = "You can't do that while in combat"
local function Char(w) return w.env.KinetixPVPForeverChar end
local function Copy(value)
    if type(value) ~= "table" then return value end
    local copy = {}
    for key, inner in pairs(value) do copy[key] = Copy(inner) end
    return copy
end
-- A character at the door of the world, with the saved tables as they were written down.
local function New(opt)
    opt.saved, opt.shared = Copy(opt.saved), Copy(opt.shared)
    return World(addonDir, opt).load()
end
-- A character in the world, the window open on a page; game: the made-up game's figures.
local function Enter(page, game, opt)
    opt = opt or {}
    opt.game = game
    local w = New(opt)
    w.ready()
    w.ns.Page(page)
    return w
end
-- The same one after the next login, or with another build's saved tables.
local function Again(w, page, change, gap)
    local next = w.again(change, gap).ready()
    next.ns.Page(page)
    return next
end
local function Page(w, key) w.ns.Page(key) end
local function Click(w, piece, what) check(piece and w.click(piece), "a click on " .. what) end
local function Tip(w, piece)
    w.point(piece)
    local words = {}
    for i, line in ipairs(w.tooltip.shown and w.tooltip.lines or {}) do
        words[i] = line.right and line.text .. ": " .. line.right or line.text
    end
    w.point(nil)
    check(not w.tooltip.shown, "the tooltip goes with the pointer")
    return table.concat(words, " | ")
end
local function Stands(w, what)
    local at = Places(w)
    for _, wrong in ipairs(at.wrong) do check(false, what .. ": " .. wrong) end
    count = count + 1
    return table.concat(at.cut, ", ")
end
local function Lines(...) return table.concat({ ... }, "\n") end

------------------------------------------------------------------ the settings

local function Side(w) return w.ns.Pve() and "pve" or "pvp" end
-- A part of the page, and a group in it, in view, on this tab or that: without a sound. What is written goes on.
local function Go(w, part, group, side)
    if side then w.ns.Menu.Turned(side) end
    local here = w.ns.Menu.At().here
    if (here.part or "addon") ~= part then here.writing = nil end
    here.part, here.group, here.sought = part, group or here.group, nil
    w.ns.Redraw()
end
-- The row of one of the game's settings, by its name: it is led to, on the tab in front or else on the other one; nil where
-- the page has none of that name. Whether it is ticked.
local function Row(w, name)
    local side = Side(w)
    for _, tab in ipairs({ side, side == "pvp" and "pve" or "pvp" }) do
        for _, group in ipairs(w.ns.GameSettings.Groups(tab)) do
            for _, one in ipairs(group.list) do
                if w.ns.W.OPTIONS[one[1]][1] == name then
                    Go(w, "game", group.key, tab)
                    return Seen(w).Row(name)
                end
            end
        end
    end
end
local function On(w, name) return Row(w, name) and Seen(w).Box(name) == "on" end
-- All that are on the tab in front, a line each group: "Camera: Max distance, [Never adjust]".
local function Ticks(w)
    local lines = {}
    for i, group in ipairs(w.ns.GameSettings.Groups(Side(w))) do
        Go(w, "game", group.key)
        lines[i] = w.ns.W.OPTION_GROUPS[group.key][1] .. ": " .. Boxes.List(w)
    end
    return table.concat(lines, "\n")
end
-- The button beside the groups: what is written on it, nil where there is none; and what a click on it goes to.
local function Button(w)
    Go(w, "game")
    local at = Seen(w)
    return at.Has("Turn all on") and "Turn all on" or at.Has("Undo") and "Undo" or nil
end
local function Foot(w)
    local words = Button(w)
    return words and Seen(w).On(words)
end
-- The groups, from their boxes, with how many of each are on where some are, the one in view with a star, and the button:
-- "Nameplates 2 of 6*, [Alerts], (Camera) | Turn all on".
local function Groups(w)
    Go(w, "game")
    local at, words = Seen(w), {}
    for i, group in ipairs(w.ns.GameSettings.Groups(Side(w))) do
        local name = w.ns.W.OPTION_GROUPS[group.key][1]
        local state = at.Box(name)
        words[i] = (state == "on" and "[" .. name .. "]" or state == "off" and "(" .. name .. ")"
            or name .. " " .. at.Tip(name):match("(%d+ of %d+) on$")) .. (Read.Tone(at.Find(name).r) == "ffd27d" and "*" or "")
    end
    w.point(nil)
    return table.concat(words, ", ") .. " | " .. (Button(w) or "-")
end
-- What takes the mouse at a button, by the words on it, in a row.
local function Plate(at, frame, words)
    local rect = at.Rect(frame)
    for _, p in ipairs(at.pieces) do
        local r = p.kind == 2 and p.seen and p.r.text == words and at.Rect(p.r)
        local x, y = r and (r[1] + r[3]) / 2, r and (r[2] + r[4]) / 2
        if r and y > rect[2] and y < rect[4] then return at.At(x, y) end
    end
end
-- What the game's setting holds now; the switch of one that has several.
local BITS = { nameplateCastBarDisplay = 5, nameplateThreatDisplay = 3 }
local function Holds(w, name)
    local its = w.game.settings[name]
    if its and its.bits then return tostring(its.bits[BITS[name]]) end
    return its and its[1]
end

-- Each by its words: the game's name for it, what that holds while it is on, and after a click that turned it off.
local SETTINGS = { { "Always show", "nameplateShowAll", "1", "0" }, { "Class colors", "nameplateShowClassColor", "1", "0" },
    { "Pets and totems", "nameplateShowEnemyMinions", "1", "0" }, { "Threat colors", "nameplateThreatDisplay", "true", "false" },
    { "Cast bars", "nameplateShowCastBars", "1", "0" }, { "Flash when targeted", "nameplateCastBarDisplay", "true", "false" },
    { "Target of target", "showTargetOfTarget", "1", "0" }, { "Sticky targeting", "deselectOnClick", "0", "1" },
    { "Tab to players first", "TargetPriorityPvp", "3", "1" }, { "Enemy names", "UnitNameEnemyPlayerName", "1", "0" },
    { "Mouseover cast", "enableMouseoverCast", "1", "0" }, { "Incoming heals", "raidFramesDisplayIncomingHeals", "1", "0" },
    { "Aggro highlight", "raidFramesDisplayAggroHighlight", "1", "0" },
    { "Dispellable only", "raidFramesDisplayOnlyDispellableDebuffs", "1", "0" },
    { "Power bars", "raidFramesDisplayPowerBars", "1", "0" },
    { "Main tank and assist", "raidOptionDisplayMainTankAndAssist", "1", "0" },
    { "Loss of control", "lossOfControl", "1", "0" }, { "Low health flash", "doNotFlashLowHealthWarning", "0", "1" },
    { "Swing timer", "showSwingTimer", "1", "0" }, { "Damage meter", "damageMeterEnabled", "1", "0" },
    { "Cast on key down", "ActionButtonUseKeyDown", "1", "0" }, { "Lock action bars", "lockActionBars", "1", "0" },
    { "Cooldown numbers", "countdownForCooldowns", "1", "0" }, { "Projected textures", "graphicsProjectedTextures", "1", "0" },
    { "Auto loot", "autoLootDefault", "1", "0" }, { "Max distance", "cameraDistanceMaxZoomFactor", "2", "1.9" },
    { "Never adjust", "cameraSmoothStyle", "0", "4" } }
-- Those that take another setting of the game with them: as they are turned on, or either way.
local TWO = { ["Always show"] = "on", ["Dispellable only"] = "on", ["Projected textures"] = "both" }
local FRESH = Lines("Nameplates: Always show, [Class colors], Pets and totems, [Cast bars], Flash when targeted",
    "Targeting: Target of target, Sticky targeting, Tab to players first, [Enemy names]",
    "Alerts: [Loss of control], [Low health flash], Swing timer",
    "Controls: [Cast on key down], [Lock action bars], Cooldown numbers, [Projected textures]",
    "Camera: Max distance, Never adjust")
local FRESH_PVE = Lines("Nameplates: Always show, Threat colors, [Cast bars], Flash when targeted",
    "Targeting: Target of target, Sticky targeting, Mouseover cast",
    "Raid frames: [Incoming heals], [Aggro highlight], Dispellable only, Class colors, Power bars, [Main tank and assist]",
    "Alerts: [Loss of control], [Low health flash], Swing timer, Damage meter",
    "Controls: [Cast on key down], [Lock action bars], Cooldown numbers, [Projected textures], Auto loot",
    "Camera: Max distance, Never adjust")
-- The same with all of them on.
local function Lit(words) return (words:gsub("[%[%]]", ""):gsub("(: )([^\n]+)", function(sign, list)
    return sign .. "[" .. list:gsub(", ", "], [") .. "]"
end)) end
local ALL, ALL_PVE = Lit(FRESH), Lit(FRESH_PVE)

do
    local w = Enter("settings")
    same(Read.Where(w) .. ": " .. Seen(w).Right():match("^[^\n]+"), "pvp settings: Addon | Game | Profiles | Search", "the addon's own first")
    Seen(w).Click("Game")
    same(Groups(w), "Nameplates 2 of 5*, Targeting 1 of 4, Alerts 2 of 3, Controls 3 of 4, (Camera) | Turn all on", "the game's, how many of each "
        .. "are on")
    same(Seen(w).Tip("Nameplates") .. "; " .. Seen(w).Tip("Game"),
        "Nameplates / The bars over your enemies' heads. / 2 of 5 on; Game / The game's own "
        .. "settings that help in PVP, dungeons and raids. Your profile keeps them. / Your profile PVE keeps these.",
        "what they are about, and which profile keeps them")
    -- Each tab has those that are about it, and about both.
    local rows, changed = 0, w.changed
    for _, tab in ipairs({ { "pvp", FRESH }, { "pve", FRESH_PVE } }) do
        w.ns.Menu.Turned(tab[1])
        same(Ticks(w), tab[2], "those a fresh game has on are lit: " .. tab[1])
        for _, group in ipairs(w.ns.GameSettings.Groups(tab[1])) do
            Go(w, "game", group.key)
            same(Stands(w, group.key), "", "nothing cut: " .. group.key)
            local n = 0
            Seen.Each(w, function(row, at)
                n = n + 1
                -- What more there is to say of it stands under the pointer.
                local its, words = group.list[n], at.Point(row.frame)
                local alone, ALONE = w.game.settings[its[2]].own == true, " / The game keeps this one for each character alone."
                local name, does = words:match("^([^/]+) / ([^/]+)")
                check(name == row.words and #does > 20 and (words:sub(-#ALONE) == ALONE) == alone, "a name, and what it does: " .. words)
            end)
            same(n, #group.list, "a line each: " .. group.key)
            rows = rows + n
        end
    end
    local all, both = 0, 0
    for _, group in ipairs(w.ns.GameSettings.Groups()) do
        for _, its in ipairs(group.list) do all, both = all + 1, both + (its.half and 0 or 1) end
    end
    same(all .. " " .. rows, #SETTINGS + 1 .. " " .. #SETTINGS + 1 + both, "all there are, those about both on either tab")
    w.ns.Menu.Turned("pvp")
    for _, its in ipairs(SETTINGS) do
        local name, setting, on, off = table.unpack(its)
        local row, lit = Row(w, name), Holds(w, its[2]) == its[3]
        check(row ~= nil and On(w, name) == lit, name .. ": as the game has it")
        local many = #w.sounds
        for _ = 1, 2 do
            lit = not lit
            for i = #changed, 1, -1 do changed[i] = nil end
            Click(w, Row(w, name), name)
            same(Holds(w, setting) .. " " .. tostring(On(w, name)), (lit and on or off) .. " " .. tostring(lit), name .. (lit and " on" or " off"))
            same(#changed, (TWO[name] == "both" or lit and TWO[name]) and 2 or 1, name .. ": and nothing else")
        end
        same(tostring(w.sounds[many + 1] ~= w.sounds[many + 2]) .. #w.sounds - many, "true2", "a sound of its own for on and for off")
    end
    for i = #changed, 1, -1 do changed[i] = nil end
    same(#w.blocked + #w.errors, 0, "nothing the game forbids")
    w.ns.Menu.Turned("pve")
    same(Ticks(w), FRESH_PVE, "all as they were")
    w.ns.Menu.Turned("pvp")
    same(Ticks(w), FRESH, "all as they were")

    -- All of a tab at once; after that the button takes it back, every one of them as it was. What is about the other tab alone
    -- is not touched.
    local heard, held = #w.sounds, Copy(w.game.settings)
    same(Tip(w, Foot(w)), "Turn all on | All of the game's settings here that are still off, in every group.", "what it would do")
    Click(w, Foot(w), "the button")
    same(Ticks(w) .. " " .. Button(w), ALL .. " Undo", "all on, and a way back")
    same(Groups(w), "[Nameplates], [Targeting], [Alerts], [Controls], [Camera]* | Undo", "every group ticked")
    same(#w.sounds, heard + 1, "with one sound")
    same(Tip(w, Foot(w)), "Undo | Puts them back as they were.", "what it would do")
    w.ns.Menu.Turned("pve")
    same(Groups(w), "Nameplates 3 of 4, Targeting 2 of 3, Raid frames 3 of 6, Alerts 3 of 4, Controls 4 of 5, [Camera]* | Turn all on",
        "on the other tab those about both, and no way back there")
    w.ns.Menu.Turned("pvp")
    Click(w, Foot(w), "Undo")
    same(Ticks(w) .. " " .. Button(w), FRESH .. " Turn all on", "as they were")
    same(#w.sounds .. " " .. w.sounds[#w.sounds], heard + 2 .. " 857", "with the sound of a tick taken away")
    for name, its in pairs(held) do
        same(its.bits and table.concat({ tostring(w.game.settings[name].bits[3]), tostring(w.game.settings[name].bits[5]) })
            or w.game.settings[name][1],
            its.bits and table.concat({ tostring(its.bits[3]), tostring(its.bits[5]) }) or its[1], name .. ": back")
    end
    for _, tab in ipairs({ { "pve", ALL_PVE }, { "pvp", ALL } }) do
        w.ns.Menu.Turned(tab[1])
        Click(w, Foot(w), "the button")
        same(Ticks(w), tab[2], "all on: " .. tab[1])
    end
    for _, its in ipairs(SETTINGS) do same(Holds(w, its[2]), its[3], its[1] .. " on with the others") end
    same(w.game.settings.Sound_EnableMusic[1] .. " " .. w.game.settings.nameplateShowEnemies[1], "1 1", "and no other one touched")
    Click(w, Row(w, "Swing timer"), "one of them")
    same(Button(w), "Turn all on", "one off: there again")
    same(Holds(w, "showSwingTimer"), "0", "off")

    -- Changed elsewhere, as in the game's own options.
    w.env.C_CVar.SetCVar("showSwingTimer", "1")
    w.pass(0.1)
    same(tostring(Seen(w).Box("Swing timer")) .. Button(w), "onUndo", "seen at once")
    w.env.C_CVar.SetCVar("cameraDistanceMaxZoomFactor", "1")
    w.pass(0.1)
    same(tostring(On(w, "Swing timer")) .. tostring(On(w, "Max distance")) .. Button(w), "truefalseTurn all on", "and this one")
end

-- A group's box: a click turns all of it off while any is on, the next one all of it on; the words beside it only lead there.
do
    local w = Enter("settings")
    Go(w, "game", "target")
    local function Box(name) return select(2, Seen(w).Box(name)) end
    same(Tip(w, Box("Alerts")), "Alerts | Click: turn all of it off", "what a click on its box does")
    same(Tip(w, Seen(w).On("Alerts")), "Alerts | What the game shows you in a fight. | 2 of 3 on", "and on its name")
    Click(w, Box("Alerts"), "the box of Alerts")
    same(Groups(w), "Nameplates 2 of 5, Targeting 1 of 4*, (Alerts), Controls 3 of 4, (Camera) | Turn all on",
        "all of it off, and the group in view stays")
    same(Holds(w, "lossOfControl") .. Holds(w, "doNotFlashLowHealthWarning"), "01", "off")
    same(Tip(w, Box("Alerts")), "Alerts | Click: turn it on again", "the way back")
    Click(w, Box("Alerts"), "the box of Alerts")
    same(Groups(w), "Nameplates 2 of 5, Targeting 1 of 4*, [Alerts], Controls 3 of 4, (Camera) | Turn all on", "all of it on")
    same(Holds(w, "damageMeterEnabled"), "0", "but for what is about the other tab alone")
    w.game.settings.showSwingTimer.deaf = true
    Click(w, Box("Alerts"), "the box of Alerts")
    same(Groups(w):match("Alerts[^,]*") .. table.concat(w.errors, ", "), "Alerts 1 of 3The game didn't allow that change.", "one the game keeps")
    w.fight()
    Click(w, Box("Camera"), "the box of Camera")
    same(Groups(w):match("%(Camera%)") .. w.errors[2], "(Camera)" .. RED, "not in a fight")
    w.peace()
    local heard = #w.sounds
    Click(w, Seen(w).On("Camera"), "Camera")
    same(Boxes.List(w) .. #w.sounds - heard, "Max distance, Never adjust1", "a click on its name leads there")
    w.click(Seen(w).On("Camera"))
    same(Boxes.List(w) .. #w.sounds - heard, "Max distance, Never adjust1", "and is nothing once one is there")
end

-- The same of the addon's own: it turns what stands there on this tab, and brings back those that were on. The group goes along
-- to the other tab. A card being moved is let go as the window closes.
do
    local w = Enter("settings")
    local function Off()
        local list = {}
        for key in pairs(w.ns.db.off) do list[#list + 1] = key end
        table.sort(list)
        return table.concat(list, " ")
    end
    local NAME = "Zoning in and out"
    local function Box()
        Click(w, select(2, Seen(w).Box(NAME)), NAME)
        return Off()
    end
    Seen(w).Click(NAME)
    same(Box(), "card:bg emote:bg in:bg in:time rise", "those of the PVP tab off, and no other")
    same(Box(), "", "and on again")
    Seen(w).Click("New rank")
    same(Off() .. " " .. tostring((Seen(w).Box(NAME))), "rise some", "one of them off: a line in the box")
    same(Box() .. "; " .. Box(), "card:bg emote:bg in:bg in:time rise; rise", "all off, then all but the one that was")
    Seen(w).Click("PVE")
    same(Read.Where(w) .. " " .. Boxes.List(w), "pve settings == As you zone in, [New or existing instance], == As you leave, "
        .. "[Dungeon and raid result], [Reset button]", "the same group on the other tab")
    same(Box() .. "; " .. Box(), "card:run in:run reset rise; rise", "its own")
    Boxes.Click(w, "rise")
    Seen(w).Click("Window")
    local at = Boxes.Open(w, "place")
    Click(w, Plate(at, at.Row(Boxes.Name(w, "place")), w.ns.W.MOVE_IT), "Move it")
    same(tostring(w.ns.CardSpot.Moving()), "true", "a card to be moved")
    w.ns.Toggle()
    same(tostring(w.ns.CardSpot.Moving()) .. #w.errors + #w.blocked, "false0", "not once the window is closed")
end

-- What is on by the figure it holds: written another way, and for the camera more than enough.
for _, its in ipairs({ { "Max distance", "cameraDistanceMaxZoomFactor", "2.0", true },
    { "Max distance", "cameraDistanceMaxZoomFactor", "2.6", true },
    { "Max distance", "cameraDistanceMaxZoomFactor", "1.99", false },
    { "Swing timer", "showSwingTimer", "1.0", true }, { "Swing timer", "showSwingTimer", "2", false },
    { "Tab to players first", "TargetPriorityPvp", "2", false }, { "Sticky targeting", "deselectOnClick", "0.0", true } }) do
    local w = Enter("settings")
    w.game.settings[its[2]][1] = its[3]
    w.ns.Redraw()
    same(On(w, its[1]), its[4], its[1] .. " at " .. its[3])
end
-- One the game has on to begin with, turned off and on again.
do
    local w = Enter("settings")
    w.game.settings.cameraDistanceMaxZoomFactor = { "2.6", "2.6" }
    w.ns.Redraw()
    Click(w, Row(w, "Max distance"), "the camera")
    same(Holds(w, "cameraDistanceMaxZoomFactor"), "1", "near")
    Click(w, Row(w, "Max distance"), "the camera")
    same(Holds(w, "cameraDistanceMaxZoomFactor"), "2", "and far")
end

-- Nameplates that are to be shown always, while enemies have none at all: that is not on yet.
do
    local w = Enter("settings")
    w.game.settings.nameplateShowAll[1], w.game.settings.nameplateShowEnemies[1] = "1", "0"
    w.ns.Redraw()
    same(On(w, "Always show"), false, "none shown")
    Click(w, Row(w, "Always show"), "it")
    same(Holds(w, "nameplateShowAll") .. Holds(w, "nameplateShowEnemies") .. tostring(On(w, "Always show")), "11true", "both on")
    Click(w, Row(w, "Always show"), "it again")
    same(Holds(w, "nameplateShowAll") .. Holds(w, "nameplateShowEnemies"), "01", "then only in combat, as the game has them")
end
-- What is on the ground has to be seen in battlegrounds too, which have a quality of their own; where the game has only one, that
-- one tells.
do
    local w, NAME = Enter("settings"), "Projected textures"
    local function Both() return Holds(w, "graphicsProjectedTextures") .. tostring(Holds(w, "raidGraphicsProjectedTextures")) end
    w.game.settings.raidGraphicsProjectedTextures[1] = "0"
    w.ns.Redraw()
    same(On(w, NAME), false, "not in battlegrounds")
    Click(w, Row(w, NAME), "it")
    same(Both() .. tostring(On(w, NAME)), "11true", "both on")
    Click(w, Row(w, NAME), "it again")
    same(Both() .. tostring(On(w, NAME)), "00false", "both off")
    w.game.settings.raidGraphicsProjectedTextures = nil
    Click(w, Row(w, NAME), "it")
    same(Both() .. tostring(On(w, NAME)), "1niltrue", "the only one")
end
-- One the game leaves as it is, whatever it is told: the red line says so.
do
    local w = Enter("settings")
    w.game.settings.showSwingTimer.deaf = true
    Click(w, Row(w, "Swing timer"), "it")
    same(tostring(On(w, "Swing timer")) .. table.concat(w.errors, ", "), "falseThe game didn't allow that change.", "left as it is")
    Click(w, Foot(w), "the button")
    same(Ticks(w), (ALL:gsub("%[Swing timer%]", "Swing timer")), "all others on")
    same(Button(w) .. table.concat(w.errors, ", "), "UndoThe game didn't allow that change., The game didn't allow that change.",
        "said once more, and the way back for the others")
    w.game.settings.showSwingTimer.deaf = nil
    Click(w, Foot(w), "Undo")
    same(Ticks(w) .. " " .. Button(w), FRESH .. " Turn all on", "back")
    Click(w, Foot(w), "the button")
    same(tostring(Button(w)) .. #w.errors, "Undo2", "and not where it is done")
end

-- The field a name is written in, and what is looked for with the other one; the words on a button there.
local function Field(w)
    local content = w.ns.Column.Parts().pane.content
    for _, frame in ipairs(w.frames) do if frame.kind == "EditBox" and frame.parent == content then return frame end end
end
local function IsRed(field) return field.color and field.color[1] == 1 and field.color[2] < 0.5 end
-- The profiles, as the page has them: "[PVE], PVP, +": the one in use in brackets, "+" the button for a new one; a name that is
-- being written: "|Arena|", with a "!" where it can not be had.
local function Names(w)
    Go(w, "profiles")
    local words = {}
    Seen.Each(w, function(row)
        local name, its = row.words:match("^[^/|]+"):gsub("%s+$", ""), row.frame.its
        if its.writes then
            local field = Field(w)
            words[#words + 1] = "|" .. field:GetText() .. (IsRed(field) and "!" or "") .. "|"
        else
            words[#words + 1] = row.words == "New profile" and "+" or row.words:find("In use", 1, true) and "[" .. name .. "]" or name
        end
    end)
    return table.concat(words, ", ")
end
-- The row of one, scrolled to; nil where there is none. Its buttons by what they do, nil for one that is not there; what the
-- pointer is told of it.
local PLATES = { use = "Use it", anew = "Rename", drop = "Delete", keep = "Save", leave = "Cancel" }
local function Card(w, name)
    Go(w, "profiles")
    local writing, pane = w.ns.Menu.At().here.writing, w.ns.Column.Parts().pane
    pane.Move(-1e6)
    while true do
        local at, before = Seen(w), pane.offset
        for _, row in ipairs(at.Rows()) do
            local rect, clip, its = at.Rect(row.frame), at.Clip(row.frame), row.frame.its
            if (row.words:match("^[^/|]+"):gsub("%s+$", "") == name or its.writes and writing == name)
                and (not clip or rect[2] >= clip[2] - 0.5 and rect[4] <= clip[4] + 0.5) then
                return setmetatable({ at = at, frame = row.frame }, { __index = function(_, key) return Plate(at, row.frame, PLATES[key]) end })
            end
        end
        pane.Move(60)
        if pane.offset == before then return nil end
    end
end
-- A click on its button, where it is not in use.
local function Switch(w, name)
    Page(w, "settings")
    local card = Card(w, name)
    local use = card and card.use
    check(card ~= nil and (use ~= nil) == (name ~= w.ns.Profiles.Shown()), "a button for " .. name .. ", where it is not in use")
    if use then Click(w, use, "the profile " .. name) end
end

-- What was turned on in one profile is not taken back in another.
do
    local w = Enter("settings")
    Click(w, Foot(w), "the button")
    w.fight()
    Click(w, Foot(w), "Undo")
    same(w.errors[1] .. Ticks(w), RED .. ALL, "not in a fight")
    w.peace()
    Switch(w, "PVP")
    same(tostring(Button(w)), "nil", "no way back there")
    same(Seen(w).Tip("Game"):match("[^/]+$"), " Your profile PVP keeps these.", "which profile keeps them")
    Switch(w, "PVE")
    same(Button(w), "Undo", "but in the first one again")
    Click(w, Foot(w), "Undo")
    same(Ticks(w), FRESH, "and it does what it says")
end
-- The way back stays while the settings are as all on left them: after a login too, and after one is changed and changed
-- back. Another all on is a new beginning.
do
    local w = Enter("settings")
    Click(w, Foot(w), "the button")
    w = Again(w, "settings")
    same(Button(w), "Undo", "there at the next login")
    Click(w, Row(w, "Swing timer"), "one of them")
    same(Button(w), "Turn all on", "one off: all on again")
    Click(w, Row(w, "Swing timer"), "the same one")
    same(Button(w), "Undo", "on again: the way back again")
    Click(w, Foot(w), "Undo")
    same(Ticks(w) .. " " .. Button(w), FRESH .. " Turn all on", "all as they were before")
    Click(w, Foot(w), "the button")
    Click(w, Row(w, "Swing timer"), "one of them")
    Click(w, Foot(w), "all on")
    Click(w, Foot(w), "Undo")
    same(Ticks(w), (ALL:gsub("%[Swing timer%]", "Swing timer")), "back to the last all on alone")
    same(Button(Again(w, "settings")), "Turn all on", "and so at the next login")
end

-- In a fight nothing is changed, and the game's own red line says why.
do
    local w = Enter("settings")
    w.fight()
    Click(w, Row(w, "Swing timer"), "a setting")
    Click(w, Foot(w), "the button")
    same(table.concat(w.errors, ", ") .. " " .. #w.changed .. " " .. #w.blocked, RED .. ", " .. RED .. " 0 0", "not in a fight")
    same(Ticks(w), FRESH, "all as they were")
    w.env.ERR_NOT_IN_COMBAT = nil
    Click(w, Row(w, "Swing timer"), "a setting")
    same(w.errors[3], "You can't do that in combat.", "in words of its own where the game has none")
    w.peace()
    Click(w, Row(w, "Swing timer"), "a setting")
    same(Holds(w, "showSwingTimer"), "1", "after it")
end

-- What this game has not got, or lets no one change, is not there; nor is a group that has none left. One it guards only in a
-- fight (secure) is there.
do
    local w = Enter("settings")
    local its = w.game.settings
    its.nameplateShowEnemyMinions, its.deselectOnClick.locked, its.TargetPriorityPvp.fixed = nil, true, true
    its.lossOfControl.fixed, its.nameplateCastBarDisplay = true, nil
    w.ns.Redraw()
    same(Ticks(w), Lines("Nameplates: Always show, [Class colors], [Cast bars]", "Targeting: Target of target, [Enemy names]",
        "Alerts: [Low health flash], Swing timer", "Controls: [Cast on key down], [Lock action bars], Cooldown numbers, [Projected textures]",
        "Camera: Max distance, Never adjust"), "the others")
    same(Stands(w, "fewer settings"), "", "nothing cut")
    Click(w, Foot(w), "the button")
    same(tostring(Button(w)) .. its.deselectOnClick[1] .. its.TargetPriorityPvp[1] .. its.showTargetOfTarget[1], "Undo111", "all on that can be")
    Go(w, "game", "target")
    its.showTargetOfTarget, its.UnitNameEnemyPlayerName = nil, nil
    w.ns.Redraw()
    check(not Groups(w):find("Targeting", 1, true) and Groups(w):find("[Nameplates]*", 1, true), "a group with none left: the first one in view")
    -- A game that has one with several switches, but does not tell of each.
    w = Enter("settings")
    w.env.C_CVar.GetCVarBitfield = nil
    w.ns.Redraw()
    same(tostring((Row(w, "Flash when targeted"))) .. tostring(Row(w, "Cast bars") ~= nil), "niltrue", "not told")
    w.env.C_CVar = nil
    w.ns.Redraw()
    same(Seen(w).Right() .. "; " .. Seen(w).Left(), "Addon | Game | Profiles | Search; ", "none told: nothing to set")
    same(Stands(w, "no settings"), "", "nothing cut")
    same(Names(w), "[PVE], PVP, +", "the profiles are there")
end
-- The number of the switch, where the game has no name for it any more.
do
    local w = World(addonDir, {})
    w.env.Enum.NamePlateCastBarDisplay = nil
    w.load().ready()
    w.ns.Page("settings")
    Click(w, Row(w, "Flash when targeted"), "the fifth")
    same(Holds(w, "nameplateCastBarDisplay"), "true", "the fifth one")
end

------------------------------------------------------------------ the action bars, in words

-- What stands in a place: "Charge", a macro's name in brackets, "item 14530", "flyout 8"; nil for nothing.
local function Word(w, place)
    local its = w.game.bars[place]
    if not its then return nil end
    if its[1] == "spell" then
        local of = w.game.ranks[its[2]]
        return (THINGS.spells[of or its[2]] or { "spell " .. its[2] })[1] .. (of and " #" .. its[2] or "")
    end
    if its[1] == "macro" then return "[" .. its[2].name .. "]" end
    return its[1] .. " " .. its[2]
end
local function Bars(w)
    local words = {}
    for place = 1, 180 do
        local word = Word(w, place)
        if word then words[#words + 1] = place .. " " .. word end
    end
    return table.concat(words, ", ")
end
-- By hand, as the player drags something onto a bar or off it.
local function Put(w, place, its)
    w.game.bars[place] = its
    w.fire("ACTIONBAR_SLOT_CHANGED", place)
end
local function Spells(...)
    local bars = {}
    for place, id in pairs(...) do bars[place] = { "spell", id } end
    return bars
end
local KEYS = {}
for i, key in ipairs({ "1", "2", "3", "4", "5", "6", "7", "8", "T", "0", "-", "=" }) do KEYS["ACTIONBUTTON" .. i] = key end
for i = 1, 5 do KEYS["MULTIACTIONBAR1BUTTON" .. i] = "F" .. i end
KEYS.MULTIACTIONBAR2BUTTON6, KEYS.MULTIACTIONBAR2BUTTON11 = "BUTTON3", "SHIFT-W"
-- The buttons on the page Macros, "-" for none. A click on either: after Replace all the question, and yes to it.
local function Two(w)
    local at = Seen(w)
    local all, back = at.Has("Replace all"), at.Has("Undo")
    return all and back and "Replace all Undo" or all and "Replace all" or back and "Undo" or "-"
end
local function Undone(w) return Tip(w, Seen(w).On("Undo")) end
local function Replace(w)
    Click(w, Seen(w).On("Replace all"), "Replace all")
    Click(w, w.ns.Dialog.Parts().yes, "yes")
end
local function Undo(w) Click(w, Seen(w).On("Undo"), "Undo") end

-- The places there are, as the game numbers them.
local PLACES = {}
for place = 1, 180 do if place <= 120 or place >= 145 then PLACES[#PLACES + 1] = place end end
-- How many places two readings of the bars differ in: what the game did not tell of makes no difference.
do
    local Apart = Enter("macros").ns.ActionBars.Apart
    for _, its in ipairs({ { "?", "spell:1", 0 }, { nil, "?", 0 }, { "macro:?", "macro:One\n/dance", 0 }, { "macro:?", nil, 1 },
        { "macro:?", "spell:1", 1 }, { "rank:1", "spell:1", 0 }, { "spell:1", "spell:2", 1 }, { "spell:1", nil, 1 },
        { "macro:One\n/dance", "macro:One\n/sit", 1 } }) do
        local what = tostring(its[1]):gsub("\n", " ") .. " and " .. tostring(its[2]):gsub("\n", " ")
        same(Apart({ [73] = its[1] }, { [73] = its[2] }) .. " " .. Apart({ [73] = its[2] }, { [73] = its[1] }), its[3] .. " " .. its[3], what)
    end
    same(Apart({ [1] = "spell:1", [73] = "spell:1", [180] = "spell:1", [61] = "spell:1" }, { [61] = "spell:1" }), 3, "in three")
end

------------------------------------------------------------------ a report of a problem

local function Report(w)
    local name = Boxes.Name(w, "report")
    local at = Boxes.Open(w, "report")
    Click(w, Plate(at, at.Row(name), w.ns.W.REPORT_IT), "Report a problem")
end
do
    local w = Enter("settings", { name = "Grimtusk", bars = { [73] = { "spell", 100 } } })
    Report(w)
    local ask = w.ns.Dialog.Parts()
    local field, words = ask.copied.field, ask.copied.field:GetText()
    check(ask.room:IsVisible() and ask.copied:IsVisible() and not ask.yes, "a plate with a text, and one answer")
    same(Read.Asked(w), "Report a problem | Press Ctrl+C to copy it. Send it with a few words on what went wrong. | Close", "what to do with it")
    same(Stands(w, "the report"), "", "nothing cut")
    check(field:HasFocus() and field.marked == words, "all of it marked, for the keys to copy it")
    local function Has(part) check(words:find(part, 1, true) ~= nil, "it tells: " .. part) end
    for _, part in ipairs({ "KinetixPVPForever " .. w.ns.VERSION, "Game 1.60.1 (71542), 16001, enUS\n", "Level 60 Orc (2) WARRIOR, Horde, rank ",
        "Screen 2560x1440, interface 1399x787 at 1.00, window 100%", "Turned off: nothing", "Errors: none", "Log: 0 entries since " }) do
        Has(part)
    end
    check(not words:find("Grimtusk", 1, true) and not words:find("Madeup", 1, true), "and does not name him")
    -- What is typed over it changes nothing; Escape closes the plate and leaves the window.
    w.write(field, "x")
    same(field:GetText() == words and field.marked == words, true, "typed over: as it was, and marked")
    local size = ask.copied:GetVerticalScrollRange()
    ask.copied.scripts.OnMouseWheel(ask.copied, -1)
    check(ask.copied:GetVerticalScroll() <= size, "scrolled no further than it goes")
    -- What comes meanwhile draws the window anew, and leaves it; another page closes it.
    w.honor(5, 6)
    w.pass(5)
    w.ns.Redraw()
    check(ask.room:IsVisible() and field:HasFocus() and field:GetText() == words, "still there after a redraw")
    Page(w, "ranks")
    check(not ask.room:IsVisible(), "gone with the page")
    Page(w, "settings")
    check(not ask.room:IsVisible(), "and not back with it")
    Report(w)
    words = field:GetText()
    w.write(field, "ESCAPE")
    check(not ask.room:IsVisible() and w.env.KinetixPVPForeverFrame.shown and not field:HasFocus(), "closed by Escape, the window still there")
    -- With something turned off and errors kept; closed by its plate, and by Escape after a click elsewhere.
    w.ns.Switches.Set("sound:alert", false)
    w.ns.Switches.Set("bg:529", false)
    w.ns.Switches.Set("minimal", true)
    w.ns.Switches.Set("minimal", false)
    Report(w)
    words = field:GetText()
    Has("Turned off: bg:529, sound:alert\n")
    Click(w, w.ns.Dialog.Parts().no, "Close")
    check(not ask.room:IsVisible(), "closed")
    Report(w)
    w.fire("GLOBAL_MOUSE_DOWN", "LeftButton")
    w.pass(0.1)
    check(not field:HasFocus(), "a click elsewhere")
    w.env.KinetixPVPForeverFrame.scripts.OnKeyDown(w.env.KinetixPVPForeverFrame, "ESCAPE")
    check(not ask.room:IsVisible() and w.env.KinetixPVPForeverFrame.shown, "closed by Escape then too")
    -- The question of the macros has its two answers after it.
    Page(w, "macros")
    Click(w, Seen(w).On("Replace all"), "Replace all")
    check(w.ns.Dialog.Parts().yes and not ask.copied:IsVisible() and Read.Asked(w):find("| Cancel$"), "a question again: " .. Read.Asked(w))
end
do
    local w = Enter("settings", nil, { mac = true })
    Report(w)
    check(Read.Asked(w):find("Press Cmd+C", 1, true) and w.ns.Dialog.Parts().copied.field:GetText():find("enUS, Mac\n", 1,
        true),
        "a Mac's keys")
end

-- What goes wrong is told to the game as ever, the rest goes on, and the last few are kept for the report.
do
    local w = Enter("settings")
    w.caught = {}
    local function Kept()
        local list = {}
        for i, its in ipairs(w.env.KinetixPVPForeverDB.errors) do list[i] = its.words:match("broken %d+") .. " x" .. its.many end
        return table.concat(list, ", ")
    end
    local Draw = w.ns.SettingsPage.Draw
    local function Break(number)
        w.ns.SettingsPage.Draw = function() error("broken " .. number) end
        w.fire("UPDATE_FACTION")
        w.pass(0.1)
    end
    Break(1)
    same(#w.caught .. " " .. Kept() .. " " .. tostring(w.caught[1]:find("broken 1", 1, true) ~= nil), "1 broken 1 x1 true", "told once, and kept")
    Break(2)
    Break(1)
    same(#w.caught .. " " .. Kept(), "3 broken 2 x1, broken 1 x2", "the last one at the end, each once with how often it came")
    for i = 3, 6 do Break(i) end
    same(Kept(), "broken 1 x2, broken 3 x1, broken 4 x1, broken 5 x1, broken 6 x1", "no more than five")
    w.ns.SettingsPage.Draw, w.caught = Draw, nil
    w.ns.Redraw()
    Report(w)
    local words = w.ns.Dialog.Parts().copied.field:GetText()
    check(words:find("Errors: 5\n1x, last %d%d%d%d%-%d%d%-%d%d %d%d:%d%d: [^\n]*broken 6\n[^\n]*Made.lua"), "the latest first, and where it was")
    check(words:find("2x, last", 1, true), "how often")
    local next = Again(w, "settings")
    same(#next.ns.Errors(), 5, "still kept at the next login")
    local saved, shared = next.saved()
    shared.errors.version = "0.11.0"
    same(#New({ saved = saved, shared = shared }).ns.Errors(), 0, "those of an earlier version are not")
end

------------------------------------------------------------------ the profiles

-- A new one, its name written in the field.
local function Plus(w)
    Go(w, "profiles")
    Click(w, Seen.To(w, "New profile").On("New profile"), "New profile")
end
local function Add(w, name)
    Plus(w)
    w.write(Field(w), name)
    w.write(Field(w), "ENTER")
    w.pass(0.1)
end
-- One less, with yes to the question.
local function Drop(w, name)
    Click(w, Card(w, name).drop, "Delete at " .. name)
    Click(w, w.ns.Dialog.Parts().yes, "yes")
    w.pass(0.1)
end
-- What the pointer is told of a profile, and its buttons, from the left.
local function Row_(w, name)
    local card, words = Card(w, name), {}
    for _, key in ipairs({ "use", "anew", "drop", "keep", "leave" }) do if card[key] then words[#words + 1] = PLATES[key] end end
    local tip = card.at.Point(card.frame)
    w.point(nil)
    return tip .. " | " .. table.concat(words, ", ")
end

-- The whole way: PVP begins as everything is, what is changed in it stays in it, and so does PVE.
do
    local w = Enter("settings", { keys = KEYS, bars = Spells({ [73] = 100, [74] = 1715, [97] = 20252 }) })
    same(Names(w), "[PVE], PVP, +", "two to begin with, in the first one")
    same(Row_(w, "PVE"), "PVE / In use. What you change goes into it. | Rename", "the one in use")
    same(Row_(w, "PVP"), "PVP / Settings. Your action bars stay as they are. | Use it, Rename, Delete", "another one, never used")
    same(Seen(w).Tip("New profile"), "New profile / Begins as a copy of what you have now.", "a new one")
    local heard = #w.sounds
    Click(w, Card(w, "PVE").anew, "Rename at the one in use")
    same(Names(w) .. w.moves .. #w.changed .. #w.sounds - heard, "|PVE|, PVP, +000", "a field for its name")
    w.write(Field(w), "ESCAPE")
    w.pass(0.1)
    same(Names(w), "[PVE], PVP, +", "and left as it was")
    Switch(w, "PVP")
    same(Names(w) .. w.moves .. #w.changed, "PVE, [PVP], +00", "switched, and everything as it was")
    Click(w, Foot(w), "all settings on")
    Page(w, "macros")
    Replace(w)
    Put(w, 75, { "spell", 1680 })
    local PVE, PVP = "73 Charge, 74 Hamstring, 97 Intercept", "73 [Charge], 74 [Hamstring], 75 Whirlwind, 97 [Intercept]"
    same(Bars(w), PVP, "the bars in PVP")

    Switch(w, "PVE")
    same(Bars(w) .. "; " .. Ticks(w), PVE .. "; " .. FRESH, "PVE as it was left")
    same(Row_(w, "PVP"), "PVP / Settings, and your action bars as you left them. | Use it, Rename, Delete", "one he has been in")
    Page(w, "macros")
    same(Two(w), "Replace all", "nothing to undo there")
    Switch(w, "PVP")
    same(Bars(w) .. "; " .. Ticks(w), PVP .. "; " .. ALL, "PVP as it was left")
    Page(w, "macros")
    same(Two(w), "Replace all Undo", "the one he put there himself has a macro too")
    Put(w, 75, nil)
    w.pass(0.1)
    same(Two(w), "Undo", "and the others to undo")

    -- The next day he is in the one he left, and the other one is as it was.
    w = Again(w, "settings", nil, 80000)
    same(Names(w) .. Bars(w) .. w.moves .. #w.changed, "PVE, [PVP], +73 [Charge], 74 [Hamstring], 97 [Intercept]00",
        "a login changes nothing")
    Switch(w, "PVE")
    same(Bars(w) .. "; " .. Ticks(w), PVE .. "; " .. FRESH, "PVE is kept")
    same(#w.errors + #w.blocked, 0, "no word against any of it")
    -- After an undo in PVP it has the abilities too, and one changed in PVE's has no part in that.
    Put(w, 98, { "spell", 1715 })
    Switch(w, "PVP")
    Page(w, "macros")
    Undo(w)
    same(Bars(w), PVE, "undone in PVP")
    Switch(w, "PVE")
    same(Bars(w), PVE .. ", 98 Hamstring", "PVE with what was changed in it")
end

-- In a fight, or while the bars are kept from addons, none is switched to, made or lost.
do
    local w = Enter("settings", { bars = Spells({ [73] = 100 }) })
    w.fight()
    Click(w, Card(w, "PVP").use, "PVP")
    same(Names(w) .. table.concat(w.errors) .. #w.blocked, "[PVE], PVP, +" .. RED .. "0", "not in a fight")
    w.env.ERR_NOT_IN_COMBAT = nil
    Click(w, Card(w, "PVP").use, "PVP")
    same(w.errors[2], "You can't do that in combat.", "in words of its own")
    w.peace()
    w.game.secret = true
    Click(w, Card(w, "PVP").use, "PVP")
    same(Names(w) .. #w.errors, "[PVE], PVP, +3", "nor while the bars are kept from it")
    same(w.errors[3], "The game doesn't let addons change your action bars right now.", "and why")
    w.game.secret = nil
    Click(w, Card(w, "PVP").use, "PVP")
    same(Names(w), "PVE, [PVP], +", "then it is")
end

-- A new one: its name is written where the plate for it was.
do
    local w = Enter("settings", { bars = Spells({ [73] = 100, [99] = 1680 }) })
    local function Name(words, key)
        Plus(w)
        local field = Field(w)
        same(tostring(field:IsVisible() and field:HasFocus() and not Seen(w).Has("New profile")) .. field:GetText(), "true",
            "an empty field in its place")
        w.write(Field(w), words)
        local said = Names(w)
        w.write(Field(w), key)
        w.pass(0.1)
        return said
    end
    Switch(w, "PVP")
    Click(w, Row(w, "Swing timer"), "a setting")
    same(Name("  Arena ", "ENTER"), "PVE, [PVP], |  Arena |", "while it is written")
    same(Names(w), "PVE, PVP, [Arena], +", "there, and in use")
    same(Holds(w, "showSwingTimer") .. Bars(w), "173 Charge, 99 Whirlwind", "with everything as it was")
    Click(w, Row(w, "Swing timer"), "the setting")
    Put(w, 73, nil)
    Switch(w, "PVP")
    same(Holds(w, "showSwingTimer") .. Bars(w), "173 Charge, 99 Whirlwind", "and none of it in the one it was made from")
    Switch(w, "Arena")
    same(Holds(w, "showSwingTimer") .. Bars(w), "099 Whirlwind", "but in its own")
    same(Names(w), "PVE, PVP, [Arena], +", "three")

    -- By its plate too; not made: without a name, with one there is, with Escape, by its other plate, with a click elsewhere,
    -- or closed with the window.
    Name("   ", "ENTER")
    same(Names(w) .. #w.errors, "PVE, PVP, [Arena], +0", "without a name")
    Plus(w)
    w.write(Field(w), "pvp")
    w.write(Field(w), "ENTER")
    same(Names(w) .. ": " .. table.concat(w.errors), "PVE, PVP, [Arena], |pvp!|: There is a profile with that name.",
        "a name there is, in whatever letters: it waits for another")
    same(Stands(w, "a name there is"), "", "nothing cut")
    w.write(Field(w), "ESCAPE")
    local f = w.env.KinetixPVPForeverFrame
    -- The window hears of the same press, should the game tell it.
    f.scripts.OnKeyDown(f, "ESCAPE")
    check(f.shown, "Escape closes the field alone")
    w.pass(0.1)
    same(Names(w) .. tostring(Field(w):IsVisible()), "PVE, PVP, [Arena], +false", "and nothing made")
    Plus(w)
    w.write(Field(w), "Duel")
    same(tostring(Seen(w).Right():match("[^\n]+$")), "Create | Cancel", "a button for either")
    Seen(w).Click("Cancel")
    w.pass(0.1)
    same(Names(w), "PVE, PVP, [Arena], +", "canceled")
    Plus(w)
    w.write(Field(w), "Raid")
    f.scripts.OnKeyDown(f, "A")
    check(f.shown and f.passing ~= false, "letters are the field's")
    w.point(Field(w))
    w.fire("GLOBAL_MOUSE_DOWN", "LeftButton")
    same(Names(w), "PVE, PVP, [Arena], |Raid|", "a click in it")
    w.point(nil)
    Seen(w).Click("Game")
    w.pass(0.1)
    Click(w, Row(w, "Swing timer"), "a setting")
    w.pass(0.1)
    same(Names(w) .. Holds(w, "showSwingTimer"), "PVE, PVP, [Arena], +1", "another part of the page closes it")
    -- A click beside it leaves it there, with its letters, for the plate that makes it is clicked too.
    Plus(w)
    w.write(Field(w), "Raid")
    Field(w):ClearFocus()
    w.pass(0.1)
    same(Names(w), "PVE, PVP, [Arena], |Raid|", "a click beside it")
    Seen.Search(w, "sound")
    same(tostring(Field(w):IsVisible()), "false", "something looked for closes it")
    Seen.Search(w, "")
    for _, How in ipairs({ function() Page(w, "macros") Page(w, "settings") end,
        function() w.ns.Toggle() w.ns.Toggle() Page(w, "settings") end }) do
        Plus(w)
        w.write(Field(w), "Raid")
        How()
        w.pass(0.1)
        same(Names(w), "PVE, PVP, [Arena], +", "left unfinished")
    end
    f.scripts.OnKeyDown(f, "ESCAPE")
    check(not f.shown, "then Escape closes the window again")
    w.ns.Toggle()
    Page(w, "settings")

    -- So many letters at most, and as many as he likes: they scroll, and the field for a new one's name is in view.
    local WIDEST = ("W"):rep(12)
    Plus(w)
    w.write(Field(w), WIDEST .. "WW")
    same(Field(w):GetText(), WIDEST, "twelve letters at most")
    same(Stands(w, "the field"), "", "nothing cut")
    Seen.To(w, "Create").Click("Create")
    w.pass(0.1)
    same(Names(w), "PVE, PVP, Arena, [" .. WIDEST .. "], +", "the longest there can be")
    same(Stands(w, "the longest"), "", "whole")
    Switch(w, "PVE")
    same(Row_(w, WIDEST) .. Stands(w, "the longest, not in use"), WIDEST .. " / Settings, and your action bars as you left them. | Use it, "
        .. "Rename, Delete", "and with all its buttons")
    for i = 1, 12 do Add(w, "Number " .. i) end
    same(#w.ns.db.profiles .. Names(w):match("[^,]+, [^,]+$"), "16 [Number 12], +", "sixteen")
    check(w.ns.Column.Parts().pane.knob:IsVisible() and select(2, Names(w):gsub(",", "")) == 16, "all of them there, and it scrolls")
    Plus(w)
    local at = Places(w)
    local field, whole = at.Rect(Field(w)), at.Rect(w.env.KinetixPVPForeverFrame)
    check(field[2] >= whole[2] + 80 and field[4] <= whole[4] - 10, "the field in view")
    same(Stands(w, "sixteen, and one more"), "", "nothing cut")
    w.write(Field(w), "ESCAPE")
    w.pass(0.1)
end

-- Between two that are the same nothing is changed, neither on the bars nor of the settings; what one does not know is left.
do
    local w = Enter("settings", { bars = Spells({ [73] = 100, [61] = 1715 }) })
    local many = #w.sounds
    for _, name in ipairs({ "PVP", "PVE", "PVP" }) do Switch(w, name) end
    same(w.moves .. " " .. #w.changed .. " " .. #w.sounds - many, "0 0 3", "nothing changed, a sound each")
    Click(w, Row(w, "Swing timer"), "a setting")
    w.ns.db.profiles[1].settings.showSwingTimer = nil
    Switch(w, "PVE")
    same(Holds(w, "showSwingTimer") .. #w.blocked, "10", "one that PVE has nothing of")
    -- Asked for what there is not.
    local P = w.ns.Profiles
    P.Switch("none")
    P.Drop("none")
    P.Drop("PVE")
    same(tostring(P.Add("  ")) .. Names(w), "false[PVE], PVP, +", "nothing comes of it")
    w.fight()
    many = #w.errors
    same(tostring(P.Add("Raid")) .. #w.ns.db.profiles .. #w.errors - many, "false21", "none made in a fight")
end

-- Something held in the hand as he switches: it is let go, and never lands on a bar or keeps a place from being emptied.
do
    local w = Enter("settings", { bars = Spells({ [73] = 100 }), items = { [14530] = 5 } })
    Switch(w, "PVP")
    Put(w, 74, { "spell", 1680 })
    w.cursor = { "item", 14530 }
    Switch(w, "PVE")
    same(Bars(w) .. tostring(w.cursor), "73 Chargenil", "emptied")
    w.game.heavy[1680], w.cursor = true, { "item", 14530 }
    Switch(w, "PVP")
    same(Bars(w) .. tostring(w.cursor), "73 Chargenil", "one that can not be had any more")
end

-- One made of another that has the macros in it: what they took the place of goes with it, and each of the two has its own way
-- back. One that comes back by its name, after another character deleted it, begins anew too.
do
    local w = Enter("macros", { bars = Spells({ [73] = 100, [74] = 1715 }) })
    Replace(w)
    for _, name in ipairs({ "PVP", "Raid" }) do
        if name == "PVP" then
            Switch(w, name)
        else
            Switch(w, "PVE")
            same(Bars(w), "73 [Charge], 74 [Hamstring]", "in PVE as before")
            Add(w, name)
        end
        Page(w, "macros")
        same(Undone(w), "Undo | Charge: no key | Hamstring: no key", name .. ": to be undone there")
        Undo(w)
        same(Bars(w), "73 Charge, 74 Hamstring", name .. ": undone")
    end
    Switch(w, "PVE")
    local one, both = w.logout()
    local other = Enter("settings", { class = "MAGE" }, { shared = both })
    other.ns.Profiles.Drop("PVP")
    other.ns.Profiles.Drop("Raid")
    both = select(2, other.logout())
    w = Enter("settings", { bars = w.game.bars, macros = w.game.macros }, { saved = one, shared = both })
    Add(w, "PVP")
    same(Names(w) .. Bars(w), "PVE, [PVP], +73 [Charge], 74 [Hamstring]", "with everything as it is now")
    Switch(w, "PVE")
    w.ns.Profiles.Drop("PVP")
    same(tostring(Char(w).profiles.PVP), "nil", "nothing left of it")
end

-- One less: it asks first, over the page; Cancel and Escape leave it as it is.
do
    local w = Enter("settings", { bars = Spells({ [73] = 100 }) })
    local f = w.env.KinetixPVPForeverFrame
    check(not Card(w, "PVE").drop, "no Delete at the one in use")
    local function Ask(name) Click(w, Card(w, name).drop, "Delete at " .. name) end
    Ask("PVP")
    same(Read.Asked(w), "Delete the profile PVP? | Its game settings and action bars are forgotten for all your characters. | Delete | Cancel",
        "it asks")
    same(Stands(w, "the question"), "", "nothing cut")
    Click(w, w.ns.Dialog.Parts().no, "Cancel")
    same(Read.Asked(w) .. Names(w) .. #w.ns.db.profiles, "[PVE], PVP, +2", "Cancel: nothing done")
    Ask("PVP")
    f.scripts.OnKeyDown(f, "ESCAPE")
    same(Read.Asked(w) .. #w.ns.db.profiles .. tostring(f.shown), "2true", "Escape is Cancel, and the window stays")
    Ask("PVP")
    Click(w, w.ns.Dialog.Parts().yes, "Delete")
    w.pass(0.1)
    same(Read.Asked(w) .. Names(w) .. Bars(w), "[PVE], +73 Charge", "gone, and the bars as they are")
    same(Row_(w, "PVE"), "PVE / In use. What you change goes into it. | Rename", "the last one can not be deleted")
    w = Again(w, "settings")
    same(Names(w), "[PVE], +", "kept")
    -- A name that comes back begins anew.
    Put(w, 74, { "spell", 1715 })
    Add(w, "PVP")
    same(Names(w) .. Bars(w), "PVE, [PVP], +73 Charge, 74 Hamstring", "with everything as it is now")
end

-- Another name: Rename writes it anew in its place, all of it marked. Enter, or Save, gives it the name; a name another one
-- has turns the field red, and it waits; nothing at all, Escape, or Cancel leave it as it was.
do
    local w = Enter("settings", { bars = Spells({ [73] = 100 }) })
    local field = Field(w)
    local function Right(name)
        Click(w, Card(w, name).anew, "Rename at " .. name)
        w.pass(0.1)
    end
    local function Write(words, key)
        w.write(field, words)
        local said = Names(w)
        w.write(field, key)
        w.pass(0.1)
        return said
    end
    Right("PVP")
    same(Names(w) .. " " .. tostring(field:HasFocus()) .. " " .. tostring(field.marked), "[PVE], |PVP|, + true PVP",
        "written anew in its place, all of it marked")
    same(Stands(w, "a name written anew"), "", "nothing cut")
    same(Write("pve", "ENTER"), "[PVE], |pve!|, +", "a name there is, in whatever letters: red")
    same(Names(w) .. ": " .. w.errors[#w.errors], "[PVE], |pve!|, +: There is a profile with that name.", "it waits")
    w.write(field, "ESCAPE")
    w.pass(0.1)
    same(Names(w) .. " " .. w.ns.db.profiles[2].name, "[PVE], PVP, + PVP", "Escape: as it was")
    Right("PVP")
    w.write(field, "Raid")
    same(Row_(w, "PVP"):match("[^|]+$"), " Save, Cancel", "its buttons meanwhile")
    Click(w, Card(w, "PVP").leave, "Cancel")
    w.pass(0.1)
    same(Names(w), "[PVE], PVP, +", "Cancel: as it was")
    Right("PVP")
    w.write(field, "Raid")
    Click(w, Card(w, "PVP").keep, "Save")
    w.pass(0.1)
    same(Names(w), "[PVE], Raid, +", "Save: renamed")
    w.ns.Profiles.Rename("Raid", "PVP")
    Right("PVP")
    same(Write("Arena", "ENTER"), "[PVE], |Arena|, +", "another name, in the usual color")
    same(Names(w) .. " " .. w.ns.db.profiles[2].name, "[PVE], Arena, + Arena", "renamed")
    -- In other capitals; the one in use; nothing at all; the sign the game's codes begin with.
    Right("Arena")
    Write("ARENA", "ENTER")
    Right("PVE")
    Write("Raid", "ENTER")
    same(Names(w) .. " " .. w.ns.Profiles.Used(), "[Raid], ARENA, + Raid", "in capitals, and the one in use")
    Right("ARENA")
    Write("   ", "ENTER")
    same(Names(w), "[Raid], ARENA, +", "nothing at all: as it was")
    Right("ARENA")
    Write("Du|el", "ENTER")
    same(Names(w), "[Raid], Duel, +", "without the sign")
    -- What he had in either is his under its new name.
    Put(w, 74, { "spell", 1715 })
    Switch(w, "Duel")
    Put(w, 74, nil)
    Switch(w, "Raid")
    same(Bars(w), "73 Charge, 74 Hamstring", "his bars in it")
    same(#w.errors, 1, "no other word against it")
end

-- On another character, who was in one renamed twice and had bars of another one whose name went to a third: he finds his
-- under the names they have now, and nothing is said of it. One deleted and made anew by its name is not the one he knew.
do
    local w = Enter("settings", { bars = Spells({ [73] = 100 }) })
    Switch(w, "PVP")
    Put(w, 74, { "spell", 1715 })
    Add(w, "Raid")
    Put(w, 75, { "spell", 1680 })
    Switch(w, "PVP")
    local one, both = w.logout()
    local other = Enter("settings", { class = "MAGE", bars = Spells({ [1] = 118 }) }, { shared = both })
    local function Rename(name, new)
        Click(other, Card(other, name).anew, "Rename at " .. name)
        other.write(Field(other), new)
        other.write(Field(other), "ENTER")
        other.pass(0.1)
    end
    Rename("PVP", "Arena")
    Rename("Arena", "Alterac")
    other.ns.Profiles.Drop("Raid")
    Rename("PVE", "Raid")
    same(Names(other), "Raid, [Alterac], +", "on the other one")
    local two
    two, both = other.logout()
    w = Enter("settings", { bars = w.game.bars }, { saved = one, shared = both })
    same(Names(w) .. " " .. Bars(w) .. " " .. tostring(table.concat(w.said, " / "):find("You're in")),
        "Raid, [Alterac], + 73 Charge, 74 Hamstring nil", "his, under its new name, and nothing said of it")
    Switch(w, "Raid")
    same(Bars(w), "73 Charge", "what he had in PVE, under the name it has now")
    Switch(w, "Alterac")
    same(Bars(w), "73 Charge, 74 Hamstring", "and back")
    same(tostring(Char(w).profiles.PVP) .. tostring(Char(w).profiles.PVE), "nilnil", "nothing under the old names")

    -- Raid deleted there, and made anew by its name: his of the old one is forgotten.
    Add(w, "Duel")
    Put(w, 75, { "spell", 1680 })
    Switch(w, "Alterac")
    one, both = w.logout()
    other = Enter("settings", { class = "MAGE", bars = Spells({ [1] = 118 }) }, { saved = two, shared = both })
    other.ns.Profiles.Drop("Duel")
    Add(other, "Duel")
    both = select(2, other.logout())
    w = Enter("settings", { bars = w.game.bars }, { saved = one, shared = both })
    same(tostring(Char(w).profiles.Duel), "nil", "his of the old one, forgotten")
    Switch(w, "Duel")
    same(Bars(w), "73 Charge, 74 Hamstring", "the new one: his bars stay as they are")
end

-- What can not be put in its place as he switches: the chat names it, and it is still wanted there until something else is
-- put there; then that is.
do
    local w = Enter("settings", { bars = Spells({ [73] = 100 }) })
    Switch(w, "PVP")
    Put(w, 74, { "spell", 1680 })
    Put(w, 75, { "spell", 1715 })
    Switch(w, "PVE")
    w.game.heavy[1680] = true
    Switch(w, "PVP")
    same(Bars(w) .. " | " .. w.said[#w.said], "73 Charge, 75 Hamstring | KinetixPVPForever: Profile PVP: Whirlwind couldn't be put on"
        .. " your action bars.", "one left out, and named")
    w.pass(3)
    Switch(w, "PVE")
    w.game.heavy[1680] = nil
    Switch(w, "PVP")
    same(Bars(w), "73 Charge, 74 Whirlwind, 75 Hamstring", "still wanted there, and put there once it can be")
    Switch(w, "PVE")
    w.game.heavy[1680] = true
    Switch(w, "PVP")
    Put(w, 74, { "spell", 100 })
    w.pass(3)
    Switch(w, "PVE")
    w.game.heavy[1680] = nil
    Switch(w, "PVP")
    same(Bars(w), "73 Charge, 74 Charge, 75 Hamstring", "what he put there instead")
    -- Many: named, so many as there is room for.
    for place, id in pairs({ [74] = 1680, [76] = 5308, [77] = 676, [78] = 20252 }) do Put(w, place, { "spell", id }) end
    w.pass(3)
    Switch(w, "PVE")
    for _, id in ipairs({ 1680, 5308, 676, 20252 }) do w.game.heavy[id] = true end
    Switch(w, "PVP")
    same(w.said[#w.said], "KinetixPVPForever: Profile PVP: Disarm, Execute and 2 more couldn't be put on your action bars.",
        "so many as there is room for")
end

-- Undo, where an ability can not be put back in its place: the red line says so; the macro stays, and so does the way back
-- for it, until it can be.
do
    local w = Enter("macros", { bars = Spells({ [73] = 100, [74] = 1715 }) })
    Replace(w)
    w.game.heavy[1715] = true
    Undo(w)
    same(Bars(w) .. " | " .. tostring(w.errors[#w.errors]), "73 Charge, 74 [Hamstring] | One ability couldn't be put back.",
        "one left")
    same(Undone(w), "Undo | Hamstring: no key", "still to be undone")
    w.game.heavy[1715] = nil
    Undo(w)
    same(Bars(w) .. #w.errors, "73 Charge, 74 Hamstring1", "then undone")
end

-- Picked before the bars there are known, as he comes in out of a fight: shown as picked, and done as soon as they are.
-- Replace all is not there until then.
do
    local w = New({ game = { bars = Spells({ [73] = 100 }) }, inFight = true })
    w.ready()
    w.ns.Page("settings")
    same(table.concat(w.errors, "; "), "The window opens after this fight.", "never opened before in this session")
    table.remove(w.errors)
    w.peace()
    Click(w, Card(w, "PVP").use, "PVP")
    same(Names(w) .. " " .. w.ns.Profiles.Used() .. #w.errors, "PVE, [PVP], + PVE0", "picked, not yet done")
    Page(w, "macros")
    same(Two(w), "-", "Replace all waits")
    w.pass(2)
    Page(w, "settings")
    same(Names(w) .. " " .. w.ns.Profiles.Used(), "PVE, [PVP], + PVP", "done")
end

------------------------------------------------------------------ over the sessions

-- Two characters of one player: the settings that are the account's go with the profile each is in, those the game keeps
-- for each alone do not mix, and the bars are each one's own.
do
    local w = Enter("settings", { bars = Spells({ [73] = 100 }) })
    Switch(w, "PVP")
    Click(w, Row(w, "Swing timer"), "an account's setting")
    Click(w, Row(w, "Target of target"), "one of his own")
    Put(w, 73, { "spell", 1715 })
    local one, both = w.logout()
    -- The second one has never had a profile: he is in the one whose settings the game has now.
    local settings = w.game.settings
    settings.showTargetOfTarget = { "0", "0", own = true }
    local other = Enter("settings", { class = "MAGE", bars = Spells({ [1] = 118 }), settings = settings }, { shared = both })
    same(Names(other) .. Bars(other) .. #other.changed, "PVE, [PVP], +1 Polymorph0", "another character")
    Switch(other, "PVE")
    same(Holds(other, "showSwingTimer") .. Holds(other, "showTargetOfTarget") .. Bars(other), "001 Polymorph",
        "PVE's settings, his own bars as they are")
    Click(other, Row(other, "Pets and totems"), "one more of the account's")
    Put(other, 2, { "spell", 122 })
    local two
    two, both = other.logout()
    -- The first one comes back: he is in PVP still, and has its settings again, whatever the other one is in.
    settings.showTargetOfTarget = { "1", "0", own = true }
    local function Back(inFight)
        w = New({ saved = one, shared = both, game = { settings = settings, bars = Spells({ [73] = 1715 }) }, inFight = inFight })
        w.ready()
    end
    Back(true)
    same(Holds(w, "showSwingTimer") .. #w.blocked .. #w.errors, "000", "in a fight he waits")
    same(w.ns.Profiles.Used(), "PVP", "his own")
    w.peace()
    w.pass(2)
    same(Holds(w, "showSwingTimer") .. Holds(w, "nameplateShowEnemyMinions") .. Holds(w, "showTargetOfTarget") .. w.moves, "1010",
        "after it his settings are back, and his bars never left")
    -- Out of a fight at once; and what he takes with him is kept for the other one.
    settings.showSwingTimer[1], settings.nameplateShowEnemyMinions[1] = "0", "1"
    Back()
    same(Holds(w, "showSwingTimer") .. Holds(w, "nameplateShowEnemyMinions") .. w.moves, "100", "at once")
    one, both = w.logout()
    settings.showTargetOfTarget = { "0", "0", own = true }
    other = New({ saved = two, shared = both, game = { class = "MAGE", settings = settings, bars = Spells({ [1] = 118, [2] = 122 }) } })
    other.ready()
    same(other.ns.Profiles.Used() .. Holds(other, "showSwingTimer") .. Holds(other, "nameplateShowEnemyMinions")
        .. Holds(other, "showTargetOfTarget") .. other.moves, "PVE0100", "the other one in PVE, with what he changed in it")

    -- The profile he was in is gone, as the other one deleted it: he is in the one that is in use, and the bars on his screen
    -- stay, PVE's for him from now on. The chat tells him so, once.
    other.ns.Toggle()
    other.ns.Profiles.Drop("PVP")
    both = select(2, other.logout())
    local GONE = "KinetixPVPForever: The profile PVP was deleted on another character. You're in PVE now. Your action bars"
        .. " stay as they were."
    local function Told()
        local n = 0
        for _, line in ipairs(w.said) do n = n + (line == GONE and 1 or 0) end
        return n
    end
    Back()
    same(w.ns.Profiles.Used() .. #w.changed .. Bars(w) .. #w.ns.db.profiles .. Told(), "PVE073 Hamstring11", "his own was deleted")
    same(tostring(Char(w).profiles.PVP), "nil", "nothing left of it")
    w.pass(3)
    same(w.logout().profiles.PVE[1].bars[73], "spell:1715", "the bars PVE's for him from now on")
    -- Where he never had any there, the same.
    one.profiles.PVE = nil
    Back()
    same(w.ns.Profiles.Used() .. w.moves .. Bars(w) .. Told(), "PVE073 Hamstring1", "his own was deleted, and none kept for the other")
    -- In a fight he waits; left before it is over, he is told the next time, and the bars stay then too.
    one.profiles.PVE = { { bars = { [73] = "spell:100" } } }
    Back(true)
    same(w.ns.Profiles.Used() .. w.moves .. #w.blocked .. Told(), "PVE000", "not in a fight")
    local before = one
    one = w.logout()
    Back()
    same(w.ns.Profiles.Used() .. Bars(w) .. Told(), "PVE73 Hamstring1", "left in it: next time")
    one = before
    Back(true)
    w.peace()
    same(Bars(w) .. Told(), "73 Hamstring0", "a moment")
    w.pass(2)
    same(w.ns.Profiles.Used() .. Bars(w) .. Told(), "PVE73 Hamstring1", "after it")
    -- Left before the moment is over that it takes: the same.
    w = New({ saved = one, shared = both, game = { settings = settings, bars = Spells({ [73] = 1715 }) } })
    w.enter(w)
    w.pass(1)
    one = w.logout()
    same(Bars(w) .. Told(), "73 Hamstring0", "left at once")
    Back()
    same(w.ns.Profiles.Used() .. Bars(w) .. Told(), "PVE73 Hamstring1", "left at once: next time")
    one = w.logout()
    Back()
    same(Told(), 0, "told once")
end

-- His two specializations: the game has bars of their own for each, and so has every profile. They come a little later than he
-- is in the other one, and getting there takes him some seconds.
do
    local function Begin(w, later)
        w.pass(5)
        w.turn(later)
    end
    local function Turn(w, later)
        Begin(w, later)
        w.pass(5)
    end
    local w = Enter("macros", { bars = Spells({ [73] = 100 }), others = Spells({ [73] = 1715 }) })
    Turn(w)
    same(Bars(w) .. w.moves .. " " .. Two(w), "73 Hamstring0 Replace all", "the game's own")
    Replace(w)
    Begin(w, 1.5)
    w.pass(0.1)
    same(Two(w), "-", "neither while the bars are not there yet")
    local moves = w.moves
    w.ns.MacroKeys.Back()
    w.ns.MacroKeys.All()
    same(w.moves .. " " .. table.concat(w.errors, ", "), moves .. " Your action bars aren't ready yet., Your action bars aren't ready"
        .. " yet.", "nothing is changed until then, and the red line says why")
    w.pass(5)
    same(Bars(w) .. " " .. Two(w), "73 Charge Replace all", "the first one's")
    -- Each with its own in another profile too, what the macros took the place of with them.
    Switch(w, "PVP")
    Put(w, 74, { "spell", 1680 })
    Turn(w, 1.5)
    same(Bars(w), "73 [Hamstring]", "in PVP those there are, to begin with")
    Page(w, "macros")
    same(Two(w), "Undo", "to be undone there too")
    Undo(w)
    Put(w, 75, { "spell", 1680 })
    Switch(w, "PVE")
    same(Bars(w), "73 [Hamstring]", "PVE's of the second one")
    Turn(w)
    same(Bars(w) .. w.ns.Profiles.Used(), "73 ChargePVE", "PVE's of the first one, where PVP's stood")
    Switch(w, "PVP")
    same(Bars(w), "73 Charge, 74 Whirlwind", "PVP's of the first one")
    Turn(w)
    same(Bars(w), "73 Hamstring, 75 Whirlwind", "PVP's of the second one")

    -- Another one picked before they are there: as soon as they are. The last one picked counts.
    Begin(w, 1.5)
    Switch(w, "PVE")
    same(w.ns.Profiles.Used(), "PVP", "it waits")
    w.pass(5)
    same(w.ns.Profiles.Used() .. Bars(w) .. #w.errors, "PVE73 Charge2", "and is done, with no other word against it")
    Begin(w, 1.5)
    Switch(w, "PVP")
    Switch(w, "PVE")
    w.pass(5)
    same(w.ns.Profiles.Used() .. Bars(w), "PVE73 [Hamstring]", "picked again what he is in")
    -- Left before they are there: what was changed of the settings is kept, the bars come the next time.
    Switch(w, "PVP")
    Click(w, Row(w, "Swing timer"), "a setting")
    Put(w, 76, { "spell", 100 })
    Begin(w)
    local one, both = w.logout()
    same(both.profiles[2].settings.showSwingTimer .. tostring(one.profiles.PVP[2].bars[76]), "1spell:100", "kept as he left")
    local function Next(bars)
        local game = { bars = Copy(bars), others = Copy(w.game.others), spec = w.game.spec, macros = w.game.macros, settings = Copy(w.game.settings) }
        local next = New({ saved = one, shared = both, game = game })
        next.ready()
        return next
    end
    local next = Next(w.game.bars)
    same(next.ns.Profiles.Used() .. Bars(next) .. Holds(next, "showSwingTimer"), "PVP73 Charge, 74 Whirlwind1", "the next time")
    -- A game that does not tell any more, as he leaves, which one he is in.
    Put(next, 73, { "spell", 1715 })
    next.env.C_SpecializationInfo.GetActiveSpecGroup = function() end
    one, both = next.logout()
    same(one.profiles.PVP[1].bars[73] .. " " .. one.profiles.PVP[2].bars[73], "spell:1715 spell:1715", "the one he was in")

    -- Something changed on the bars just before he turns: the moment begins anew.
    w = Enter("settings", { bars = Spells({ [73] = 100 }), others = Spells({ [73] = 1715 }) })
    Turn(w)
    Switch(w, "PVP")
    Put(w, 74, { "spell", 1680 })
    Switch(w, "PVE")
    Turn(w)
    Switch(w, "PVP")
    w.pass(5)
    Put(w, 75, { "spell", 100 })
    w.pass(1)
    w.turn(1.5)
    w.pass(5)
    same(Bars(w), "73 Hamstring, 74 Whirlwind", "PVP's of the second one")
    Turn(w)
    same(Bars(w), "73 Charge, 75 Charge", "and of the first one")

    -- Changed since they were kept, and then another profile picked in the other one: as he left them.
    Switch(w, "PVE")
    Switch(w, "PVP")
    Put(w, 76, { "spell", 100 })
    Turn(w)
    Switch(w, "PVE")
    Turn(w)
    same(Bars(w), "73 Charge", "PVE's")
    Switch(w, "PVP")
    same(Bars(w), "73 Charge, 75 Charge, 76 Charge", "PVP's, with the last one")
    -- Never read in it before he turned.
    w = Enter("settings", { bars = Spells({ [73] = 100 }), others = Spells({ [73] = 1715 }) })
    Switch(w, "PVP")
    Put(w, 74, { "spell", 1680 })
    w.turn()
    w.pass(5)
    Switch(w, "PVE")
    Turn(w)
    same(Bars(w), "73 Charge", "PVE's again")
    Switch(w, "PVP")
    same(Bars(w), "73 Charge, 74 Whirlwind", "PVP's again")

    -- Left at once after turning, and the next time the game broke down: what he changed then stays, though what was written
    -- down says that the bars are another one's, if they are as near to his own.
    w = Enter("settings", { bars = Spells({ [73] = 100 }), others = Spells({ [73] = 1715 }) })
    Turn(w)
    for _, name in ipairs({ "PVP", "PVE" }) do Switch(w, name) end
    Turn(w)
    Switch(w, "PVP")
    Begin(w)
    one, both = w.logout()
    next = Next(w.game.bars)
    same(next.ns.Profiles.Used() .. Bars(next), "PVP73 Hamstring", "in PVP")
    Put(next, 74, { "spell", 1680 })
    next = Next(next.game.bars)
    same(next.ns.Profiles.Used() .. Bars(next), "PVP73 Hamstring, 74 Whirlwind", "broken down")

    -- However often the bars change, there is never more than one reading to come.
    next.pass(5)
    local many = #next.timers
    for _ = 1, 50 do next.fire("ACTIONBAR_SLOT_CHANGED", 73) end
    check(#next.timers <= many + 2, "so many readings to come: " .. #next.timers - many)

    -- A game that has no second one.
    w = New({ game = { bars = Spells({ [73] = 100 }) } })
    w.env.C_SpecializationInfo = nil
    w.ready()
    w.ns.Toggle()
    Switch(w, "PVP")
    Put(w, 74, { "spell", 1680 })
    Switch(w, "PVE")
    same(Bars(w), "73 Charge", "one set of bars")

    -- Bars with nothing on them are as good as none: the other profile's stay, where the game has none for him.
    w = Enter("settings", { bars = Spells({ [73] = 100 }) })
    Turn(w)
    same(Bars(w), "", "nothing there yet")
    Switch(w, "PVP")
    Put(w, 73, { "spell", 1715 })
    Switch(w, "PVE")
    same(Bars(w), "73 Hamstring", "what there is")
    Turn(w)
    same(Bars(w), "73 Charge", "and the first one's")

    -- A profile deleted while its bars stand in the other one, and one of its name made since: it begins anew.
    w = Enter("settings", { bars = Spells({ [73] = 100 }), others = Spells({ [73] = 1715 }) })
    Turn(w)
    Switch(w, "PVP")
    Put(w, 74, { "spell", 1680 })
    Turn(w)
    Switch(w, "PVE")
    w.ns.Profiles.Drop("PVP")
    w.ns.Profiles.Add("PVP")
    Switch(w, "PVE")
    Turn(w)
    same(Bars(w), "73 Hamstring", "PVE's of the second one, where the deleted one's stood")
    Switch(w, "PVP")
    same(Bars(w), "73 Hamstring", "none of its bars come back")

    -- Deleted while its macros stand there: what they took the place of is still known, and Undo puts it back.
    w = Enter("settings", { bars = Spells({ [73] = 100 }), others = Spells({ [73] = 1715 }) })
    Switch(w, "PVP")
    Turn(w)
    Page(w, "macros")
    Replace(w)
    same(Bars(w), "73 [Hamstring]", "a macro, in the second one")
    Page(w, "settings")
    Turn(w)
    Switch(w, "PVE")
    w.ns.Profiles.Drop("PVP")
    Turn(w)
    Page(w, "macros")
    same(w.ns.Profiles.Used() .. ", " .. Undone(w), "PVE, Undo | Hamstring: no key", "still to be undone, in PVE")
    Undo(w)
    same(Bars(w), "73 Hamstring", "undone")
    same(#w.blocked + #w.errors, 0, "no word against any of it")
end

-- Left in a fight that was on since he came: his settings were not his yet, so they are not kept as his.
do
    local w = Enter("settings")
    Switch(w, "PVP")
    Click(w, Row(w, "Swing timer"), "a setting")
    local one, both = w.logout()
    both.last = "PVE"
    local settings = w.game.settings
    settings.showSwingTimer[1] = "0"
    w = New({ saved = one, shared = both, game = { settings = settings }, inFight = true })
    w.ready()
    one, both = w.logout()
    same(both.profiles[2].settings.showSwingTimer, "1", "PVP's is still on")
    w = New({ saved = one, shared = both, game = { settings = settings } })
    w.ready()
    same(Holds(w, "showSwingTimer"), "1", "and put in the next time")
end

-- The game's list of macros is not at hand yet as he comes in, or no more as he leaves: that does not take him out of his
-- profile, whatever the other one has or has not where his macros are. PVP has one more here, where PVE has nothing.
for _, what in ipairs({ "coming in", "leaving", "both" }) do
    local w = Enter("macros", { bars = Spells({ [73] = 100, [74] = 1715 }) })
    Switch(w, "PVP")
    Page(w, "macros")
    Replace(w)
    for place = 61, 64 do Put(w, place, { "macro", w.game.macros.own[1] }) end
    w.game.unread = what ~= "coming in"
    local one, both = w.logout()
    w = New({ saved = one, shared = both, game = { bars = w.game.bars, macros = w.game.macros, unread = what ~= "leaving" } })
    w.ready()
    w.game.unread = nil
    same(w.ns.Profiles.Used() .. w.moves, "PVP0", what .. ": in PVP, nothing moved")
    w.ns.Page("settings")
    Switch(w, "PVE")
    same(Bars(w), "73 Charge, 74 Hamstring", what .. ": PVE as it was")
    Switch(w, "PVP")
    same(Bars(w), "61 [Charge], 62 [Charge], 63 [Charge], 64 [Charge], 73 [Charge], 74 [Hamstring]", what .. ": PVP as it was")
end

-- The game breaking down keeps the bars, as they are the server's, but forgets what the addon would have written: the bars
-- tell which profile he is in, so that those of the other one are not written over with them.
do
    local w = Enter("settings", { bars = Spells({ [73] = 100, [74] = 1715 }) })
    Switch(w, "PVP")
    Page(w, "macros")
    Replace(w)
    Page(w, "settings")
    Click(w, Row(w, "Swing timer"), "a setting")
    Switch(w, "PVE")
    local one, both = w.logout()
    local next = Enter("settings", w.game, { saved = one, shared = both })
    Switch(next, "PVP")
    Put(next, 75, { "spell", 1680 })
    -- Broken down here. The settings were not written down either.
    next.game.settings.showSwingTimer[1] = "0"
    local after = Enter("settings", next.game, { saved = one, shared = both })
    same(Names(after) .. Bars(after) .. Holds(after, "showSwingTimer"), "PVE, [PVP], +73 [Charge], 74 [Hamstring], 75 Whirlwind1",
        "in PVP, with its settings")
    same(after.said[#after.said], "KinetixPVPForever: You're in the profile PVP: the action bars on your screen are its own.",
        "and told so")
    Switch(after, "PVE")
    same(Bars(after), "73 Charge, 74 Hamstring", "PVE is not lost")
    Switch(after, "PVP")
    same(Bars(after), "73 [Charge], 74 [Hamstring], 75 Whirlwind", "nor PVP")
    -- As near to the one as to the other: the one he was in.
    Switch(after, "PVE")
    one, both = after.logout()
    local bars = Spells({ [73] = 1715 })
    bars[74] = { "macro", after.game.macros.own[2] }
    after = Enter("settings", { bars = bars, macros = after.game.macros }, { saved = one, shared = both })
    same(Names(after) .. #after.said, "[PVE], PVP, +0", "as near to either: nothing said")
end

-- Out of the game before he was in the world, or with the bars kept from addons all the time, or with none told: what was kept
-- stays.
do
    local w = Enter("settings", { bars = Spells({ [73] = 100 }) })
    Switch(w, "PVP")
    Click(w, Row(w, "Swing timer"), "a setting")
    local one, both = w.logout()
    local function Kept(its)
        local word = its.profiles.PVP[1].bars[73]
        return Bars({ game = { bars = { [73] = word and { "x", word } } } })
    end
    same(Kept(one), "73 x spell:100", "kept")
    w = New({ saved = one, shared = both, game = { bars = {} } })
    one, both = w.logout()
    same(Kept(one) .. tostring(both.profiles[2].settings.showSwingTimer), "73 x spell:1001", "never in the world")
    for _, game in ipairs({ { bars = {} }, { bars = Spells({ [73] = 1715 }), secret = true } }) do
        w = New({ saved = one, shared = both, game = game })
        w.ready()
        w.pass(5)
        same(Kept((w.logout())) .. #w.blocked + #w.errors, "73 x spell:1000", "nothing told")
    end
end

-- What the game tells no more as he leaves is what it told in play, a moment after it was changed, or after the fight that was
-- on then. Of a macro it has not told of since, the addon knows that it is one.
do
    local ONE, OTHER = { name = "One", icon = 1, body = "/dance" }, { name = "Two", icon = 1, body = "/sit" }
    local function Left(how)
        local w = Enter("settings", { bars = Spells({ [73] = 100, [74] = 1715 }), macros = { general = { ONE, OTHER }, own = {} } })
        Switch(w, "PVP")
        Put(w, 61, { "macro", ONE })
        how(w)
        local its = w.logout().profiles.PVP[1].bars
        return ("%s, %s, %s"):format(its[73], (tostring(its[61]):gsub("\n", " ")), (tostring(its[62]):gsub("\n", " ")))
    end
    local function Unread(w) w.game.unread = true end
    local function Nothing(w) w.game.bars = {} end
    local function Secret(w) w.game.secret = true end
    same(Left(function(w) w.pass(1) Unread(w) end), "spell:100, macro:?, nil", "macros not told, before the moment is over")
    same(Left(function(w) w.pass(3) Unread(w) end), "spell:100, macro:One /dance, nil", "macros not told, after it")
    for _, How in ipairs({ Nothing, Secret }) do
        same(Left(function(w) w.pass(3) How(w) end), "spell:100, macro:One /dance, nil", "nothing told")
    end
    same(Left(function(w)
        w.pass(3)
        Put(w, 61, { "macro", OTHER })
        Put(w, 62, { "macro", ONE })
        Put(w, 73, { "spell", 1680 })
        w.pass(1)
        Unread(w)
    end), "spell:1680, macro:One /dance, macro:?", "changed at the last moment")
    same(Left(function(w)
        w.pass(1)
        w.fight()
        w.pass(60)
        w.peace()
        w.pass(3)
        Nothing(w)
    end), "spell:100, macro:One /dance, nil", "after a fight")
    -- In a fight nothing is read: what was read before it counts.
    same(Left(function(w)
        w.pass(3)
        w.fight()
        Put(w, 73, nil)
        w.pass(60)
        Nothing(w)
    end), "spell:100, macro:One /dance, nil", "in a fight")
    -- Nothing changed on them since he is in it.
    do
        local w = Enter("settings", { bars = Spells({ [73] = 100 }) })
        Switch(w, "PVP")
        w.pass(3)
        Nothing(w)
        same(w.logout().profiles.PVP[1].bars[73], "spell:100", "read once he is in it")
    end
    -- What was read belongs to the profile it was read in.
    same(Left(function(w)
        w.pass(3)
        Switch(w, "PVE")
        Switch(w, "PVP")
        Put(w, 61, nil)
        w.pass(3)
        Switch(w, "PVE")
        Nothing(w)
    end), "spell:100, nil, nil", "in another one")
end

-- A higher rank learned while another profile is in use: where the highest stood, the highest stands again. A lower one, there
-- on purpose, stays what it is.
do
    local ID, LOW, NEW = 2061, 902061, 912061
    local w = Enter("settings", { class = "PRIEST", bars = Spells({ [1] = ID, [2] = LOW, [3] = 8122 }), ranks = { [LOW] = ID, [NEW] = ID },
        low = { [LOW] = true, [NEW] = true } })
    same(Bars(w), "1 Flash Heal, 2 Flash Heal #902061, 3 Psychic Scream", "in PVE")
    Switch(w, "PVP")
    w.game.low[ID], w.game.low[NEW] = true, nil
    Put(w, 1, { "spell", NEW })
    Put(w, 2, nil)
    Put(w, 4, { "spell", NEW })
    Switch(w, "PVE")
    same(Bars(w), "1 Flash Heal #912061, 2 Flash Heal #902061, 3 Psychic Scream", "the new rank, and the lower one")
    -- A game that does not tell which is his highest: the one that was there.
    same(#w.errors + #w.blocked, 0, "no word against any of it")
    for n = 1, 2 do
        w = Enter("settings", { class = "PRIEST", bars = Spells({ [1] = ID }), ranks = { [LOW] = ID, [NEW] = ID },
            low = { [LOW] = true, [NEW] = true } })
        Switch(w, "PVP")
        Put(w, 1, nil)
        w.game.low[ID] = true
        local Info = w.env.C_Spell.GetSpellInfo
        w.env.C_Spell.GetSpellInfo = function(which)
            if type(which) == "number" then return Info(which) end
            return n == 2 and { spellID = LOW } or nil
        end
        Switch(w, "PVE")
        same(Word(w, 1), "Flash Heal", "as it was kept " .. n)
    end
end

-- Only plain figures and words are kept, and nothing of the bars' places the game has not got.
do
    local bars = {}
    for _, place in ipairs(PLACES) do bars[place] = { "spell", 100 } end
    local w = Enter("settings", { bars = bars })
    Switch(w, "PVP")
    Put(w, 73, nil)
    Put(w, 1, { "spell", 1715 })
    Switch(w, "PVE")
    local many = 0
    for _, place in ipairs(PLACES) do many = many + (Word(w, place) == "Charge" and 1 or 0) end
    same(many, 156, "every place back")
    Page(w, "macros")
    Replace(w)
    many = 0
    for _, place in ipairs(PLACES) do many = many + (Word(w, place) == "[Charge]" and 1 or 0) end
    same(many, 156, "and every one swapped")
end

------------------------------------------------------------------ what can not be put back

-- What the pointer can not have again is never taken away, and what is gone by now leaves what is there.
do
    local HEAL, CURSE = { name = " ", icon = 1, body = "/cast Hamstring" }, { name = " ", icon = 1, body = "/cast Charge" }
    local w = Enter("settings", { items = { [14530] = 5, [8545] = 3 }, sets = { "Shield", "Axe" }, macros = { general = { HEAL, CURSE }, own = {} },
        bars = { [73] = { "flyout", 8 }, [74] = { "item", 14530 }, [75] = { "equipmentset", "Axe" }, [76] = { "macro", HEAL },
            [77] = { "macro", CURSE }, [78] = { "item", 8545 }, [79] = { "spell", 100 } } })
    Switch(w, "PVP")
    for place, its in pairs({ [73] = { "spell", 100 }, [74] = { "spell", 100 }, [75] = { "spell", 100 }, [76] = { "spell", 100 },
        [77] = { "spell", 100 }, [78] = { "spell", 100 }, [79] = { "flyout", 8 }, [80] = { "flyout", 9 } }) do Put(w, place, its) end
    w.game.items[8545] = nil
    Switch(w, "PVE")
    same(Bars(w), "73 Charge, 74 item 14530, 75 equipmentset Axe, 76 [ ], 77 [ ], 78 Charge, 79 flyout 8, 80 flyout 9",
        "put back what can be")
    check(w.game.bars[76][2] == HEAL and w.game.bars[77][2] == CURSE, "macros of one name each in its place, by what they show")

    -- An ability of his pet's can not be picked up by its number: it stays where it is, and nothing comes in its place.
    w = Enter("settings", { class = "HUNTER", bars = { [1] = { "spell", 17253, "pet" }, [2] = { "spell", 1499 } } })
    Switch(w, "PVP")
    Put(w, 2, { "spell", 2649, "pet" })
    Put(w, 1, { "spell", 1499 })
    Switch(w, "PVE")
    same(Bars(w), "1 Freezing Trap, 2 Growl", "his pet's")

    -- All but of which kind it is kept from addons: it is left alone.
    w = Enter("macros", { bars = Spells({ [73] = 100 }), secret = "id" })
    same(Two(w), "-", "nothing to change")
    Switch(w, "PVP")
    Put(w, 74, { "spell", 1715 })
    Switch(w, "PVE")
    same(Bars(w) .. #w.errors, "73 Charge, 74 Hamstring0", "left alone")

    -- A macro alone in its name is known by that, whatever the game tells besides.
    local ONLY = { name = "Only", icon = 1, body = "/cast Hamstring" }
    w = Enter("settings", { macros = { general = { ONLY }, own = {} }, bars = { [73] = { "macro", ONLY }, [74] = { "spell", 100 } } })
    w.env.GetMacroSpell = nil
    Switch(w, "PVP")
    Put(w, 73, nil)
    Switch(w, "PVE")
    same(Bars(w), "73 [Only], 74 Charge", "by its name alone")

    -- Two of one name that show the same: which is which the game does not tell, so neither is touched.
    local TWIN = { name = " ", icon = 1, body = "/startattack\n/cast Hamstring" }
    w = Enter("settings", { macros = { general = { HEAL, TWIN }, own = {} }, bars = { [73] = { "macro", TWIN }, [74] = { "spell", 100 } } })
    Switch(w, "PVP")
    Put(w, 74, nil)
    Put(w, 75, { "macro", HEAL })
    Switch(w, "PVE")
    check(w.game.bars[73][2] == TWIN and w.game.bars[75][2] == HEAL, "left where they are")
    same(Word(w, 74), "Charge", "the others put back")

    -- One that shows no ability may have the number 0 on the bars, though it is in the list: it is there by its name, is kept
    -- and comes back. Of two of that name neither is touched.
    local STONE = { name = "Stone", icon = 1, body = "#showtooltip\n/use Healthstone" }
    w = Enter("settings", { nought = true, macros = { general = { STONE }, own = {} },
        bars = { [73] = { "macro", STONE }, [74] = { "spell", 100 } } })
    Switch(w, "PVP")
    Put(w, 73, { "spell", 1715 })
    Switch(w, "PVE")
    same(Bars(w), "73 [Stone], 74 Charge", "a macro of an item's, back in its place")
    Switch(w, "PVP")
    same(Bars(w), "73 Hamstring, 74 Charge", "and what stood there instead")
    local OTHER = { name = "Stone", icon = 1, body = "#showtooltip\n/use 13" }
    w = Enter("settings", { nought = true, macros = { general = { STONE, OTHER }, own = {} },
        bars = { [73] = { "macro", OTHER }, [74] = { "spell", 100 } } })
    Switch(w, "PVP")
    Put(w, 74, nil)
    Switch(w, "PVE")
    check(w.game.bars[73][2] == OTHER, "two of one name and no number: left where it is")
    same(Word(w, 74), "Charge", "the other place put back")

    -- A mount: taken from its place in the journal's list; where a filter keeps it out of that, as its ability. The button for
    -- one of his favorites has a number of its own.
    for how, filtered in pairs({ listed = {}, filtered = { [2997] = true } }) do
        w = Enter("settings", { mounts = { [2997] = true, [2998] = true }, filtered = filtered,
            bars = { [73] = { "summonmount", 2997 }, [74] = { "summonmount", 268435455 }, [75] = { "summonmount", 2998 } } })
        Switch(w, "PVP")
        for place = 73, 75 do Put(w, place, { "spell", 100 }) end
        Switch(w, "PVE")
        same(Bars(w), "73 summonmount 2997, 74 summonmount 268435455, 75 summonmount 2998", "his mounts back: " .. how)
        Switch(w, "PVP")
        same(Bars(w), "73 Charge, 74 Charge, 75 Charge", "and what stood there: " .. how)
        same(#w.errors .. tostring(w.cursor), "0nil", "nothing red, nothing in hand: " .. how)
    end
    -- The first of that list is taken from there too.
    w = Enter("settings", { mounts = { [2997] = true } })
    local Journal, taken = w.env.C_MountJournal, {}
    local first, pick = Journal.GetDisplayedMountID(1), Journal.Pickup
    Journal.Pickup = function(place)
        taken[#taken + 1] = place
        return pick(place)
    end
    Put(w, 73, { "summonmount", first })
    Switch(w, "PVP")
    Put(w, 73, { "spell", 100 })
    Switch(w, "PVE")
    same(Bars(w) .. ", taken from " .. table.concat(taken, " "), "73 summonmount " .. first .. ", taken from 1", "the first of the list")

    -- A macro deleted since leaves a dead button behind, which is nothing: what belongs there comes.
    w = Enter("macros", { bars = Spells({ [73] = 100, [74] = 1715 }) })
    Switch(w, "PVP")
    Page(w, "macros")
    Replace(w)
    table.remove(w.game.macros.own, 1)
    w.fire("UPDATE_MACROS")
    w.pass(0.1)
    same(Undone(w), "Undo | Hamstring: no key", "no undo for the one that is gone")
    Switch(w, "PVE")
    same(Bars(w), "73 Charge, 74 Hamstring", "PVE's own again")
    Switch(w, "PVP")
    same(Bars(w), "74 [Hamstring]", "in PVP nothing, as he left it")

    -- One he has changed since is still the one; one named like another by now is told apart by its text.
    w = Enter("macros", { bars = Spells({ [73] = 100 }) })
    Switch(w, "PVP")
    Page(w, "macros")
    Replace(w)
    Switch(w, "PVE")
    w.env.EditMacro(121, nil, nil, "/cast Charge\n/say Charge!")
    Switch(w, "PVP")
    same(Bars(w), "73 [Charge]", "by its name")
    Switch(w, "PVE")
    w.env.CreateMacro("Charge", 1, "/dance", false)
    Switch(w, "PVP")
    same(w.game.bars[73][1] == "macro" and w.game.bars[73][2].body, "/cast Charge\n/say Charge!", "by its text")
    Switch(w, "PVE")
    w.env.EditMacro(121, nil, nil, "/cast Charge")
    Switch(w, "PVP")
    same(Bars(w), "73 Charge", "neither its text nor the only one of its name: the ability stays")
end

-- A game that tells next to nothing: the page is there, and nothing fails.
do
    local w = World(addonDir, { bare = true }).load()
    local ok, wrong = pcall(function()
        w.ready()
        w.ns.Toggle()
        for _, page in ipairs({ "settings", "macros" }) do Page(w, page) end
        Page(w, "settings")
        Click(w, Card(w, "PVP").use, "PVP")
        same(Names(w) .. Ticks(w), "PVE, [PVP], +", "the profiles' names")
        Go(w, "addon", "calls")
        same(Boxes.List(w, "bg:489"),
            "== When someone is up for, [Warsong Gulch], [Arathi Basin], [Alterac Valley], [Darkspear Islands], [World PVP], "
            .. "[Week's quest], == When it's about your group, [Who's up already], [Group up?], [You're a group now], [One more?], [Room as you log "
            .. "in], [Asks to join]", "and the addon's own, the battlegrounds by their whole names, as nothing tells in which language it is")
        w.logout()
        same(#w.blocked, 0, "nothing against it")
    end)
    check(ok, "a game that tells next to nothing: " .. tostring(wrong))
end

------------------------------------------------------------------ players at random

-- What a player does over some sessions with two characters: switching, changing settings and bars by hand and by the
-- buttons, making and deleting profiles, turning into the other specialization, leaving, breaking down. The test keeps its own
-- account of every profile, and the game is to be as that says after every step. There is always something on the bars.
local ACCOUNT = { "nameplateShowAll", "nameplateShowEnemies", "nameplateShowClassColor", "nameplateShowEnemyMinions", "nameplateShowCastBars",
    "nameplateCastBarDisplay", "deselectOnClick", "TargetPriorityPvp", "doNotFlashLowHealthWarning", "showSwingTimer",
    "graphicsProjectedTextures", "raidGraphicsProjectedTextures",
    "ActionButtonUseKeyDown", "cameraDistanceMaxZoomFactor", "UnitNameEnemyPlayerName", "lockActionBars", "cameraSmoothStyle" }
local OWN = { "showTargetOfTarget", "lossOfControl", "countdownForCooldowns" }
-- Which macro takes which ability's place, of those that they have on their bars.
local STAND = { WARRIOR = { Charge = "Charge", Hamstring = "Hamstring", Execute = "Execute", Disarm = "Disarm", Intercept = "Intercept",
    Whirlwind = "Whirlwind", Pummel = "Kick", ["Shield Bash"] = "Shield Bash", ["Shield Wall"] = "Shield Wall",
    ["Berserker Rage"] = "Berserker Rage" },
    MAGE = { Polymorph = "Sheep", ["Frost Nova"] = "Frost Nova", Counterspell = "Counterspell", Blizzard = "Blizzard", Blink = "Blink",
        ["Remove Lesser Curse"] = "Decurse", Flamestrike = "Flamestrike" } }
local HIS = { WARRIOR = { 100, 1715, 5308, 676, 20252, 1680, 6552, 72, 871, 18499 }, MAGE = { 118, 122, 2139, 10, 1953, 475, 2120 } }

local function Play(seed)
    math.randomseed(seed)
    local R = math.random
    local account, general, shared = Enter("settings").game.settings, {}, nil
    local people = {}
    for i, class in ipairs({ "WARRIOR", "MAGE" }) do
        people[i] = { class = class, bars = {}, others = {}, spec = 1, macros = { general = general, own = {} }, settings = {}, kept = {} }
        for _, name in ipairs(OWN) do people[i].settings[name] = Copy(account[name]) end
        for _ = 1, 8 do people[i].bars[PLACES[R(#PLACES)]] = { "spell", HIS[class][R(#HIS[class])] } end
        for _ = 1, R(6) do people[i].others[PLACES[R(#PLACES)]] = { "spell", HIS[class][R(#HIS[class])] } end
    end
    -- The profiles as they should be: their names in order; what all have in common of each; people[i].kept[name]: { own, and
    -- for either specialization the bars as he left them there }.
    -- ANY: a macro the game has not told of since it was put there, before he left and the game broke down.
    local names, common, who, w, ANY = { "PVE", "PVP" }, {}, nil, nil, "[?]"
    -- ids: the number each profile has, as the addon gives them; made: the last one given.
    local ids, made = { PVE = 1, PVP = 2 }, 2
    -- The macros that stood on the bars of his other specialization as the game broke down: the addon does not know of them.
    local unknown = {}
    local story = {}
    local function Tell(...) story[#story + 1] = table.concat({ ... }, " ") end

    local function Now(name) return Holds(w, name) end
    local function Settings(list)
        local all = {}
        for _, name in ipairs(list) do all[name] = Now(name) end
        return all
    end
    local function Places_(others)
        local all, bars = {}, w.game.bars
        w.game.bars = others or bars
        for _, place in ipairs(PLACES) do all[place] = Word(w, place) end
        w.game.bars = bars
        return all
    end
    -- What the profile should have where he is now, if he was ever there in it.
    local function Has(name) return (who.kept[name] or {})[w.game.spec] end
    -- As the game breaks down after an Undo, what was written down before it names macros that the Undo took out of the game's
    -- list: such a place keeps what stands there.
    local function Lost(word)
        local name = people.crashed and word and word:match("^%[(.*)%]$")
        for _, list in pairs(name and w.game.macros or {}) do
            for _, its in ipairs(list) do if its.name == name then return false end end
        end
        return name ~= nil and name ~= false
    end
    local function Wrong(want, what)
        for _, place in ipairs(PLACES) do
            local now = Word(w, place)
            if now ~= want[place] and want[place] ~= ANY and not Lost(want[place]) then
                return ("%s: place %d has %s, not %s"):format(what, place, tostring(now), tostring(want[place]))
            end
        end
    end
    local function Off(want, own, what)
        for _, name in ipairs(ACCOUNT) do
            if want and want[name] ~= Now(name) then return ("%s: %s is %s, not %s"):format(what, name, Now(name), want[name]) end
        end
        for _, name in ipairs(OWN) do
            local its = own and own[name] or want and want[name]
            if its and its ~= Now(name) then return ("%s: his %s is %s, not %s"):format(what, name, Now(name), its) end
        end
    end
    local function Keep(notBars)
        local all, its = Settings(ACCOUNT), who.kept[who.used] or {}
        for name, value in pairs(Settings(OWN)) do all[name] = value end
        common[who.used], who.kept[who.used], its.own, its.id = all, its, Settings(OWN), ids[who.used]
        if not notBars then its[w.game.spec] = Places_() end
    end

    -- In and out. last: the profile whose settings the game has.
    local last = "PVE"
    -- After the game broke down the test knows no more than what was written down, and reads its account again from what the
    -- addon made of that. before: the character's table before; of no other profile any bars may have been lost since.
    local function Reread(before)
        local char, wrong = Char(w), nil
        names, common, who.kept, who.used, last = {}, {}, {}, char.profile, w.ns.db.last
        ids, made = {}, w.ns.db.made
        for i, its in ipairs(w.ns.db.profiles) do
            names[i], common[its.name], ids[its.name] = its.name, Copy(its.settings), its.id
            if its.settings then
                common[its.name].nameplateCastBarDisplay = tostring(its.settings.nameplateCastBarDisplay)
            end
            local old = its.name ~= who.used and its.name ~= before.profile and before.profiles[its.name] or {}
            for spec = 1, 2 do
                for place, word in pairs(old[spec] and old[spec].bars or {}) do
                    if char.profiles[its.name][spec].bars[place] ~= word then wrong = "lost of " .. its.name .. " at " .. place end
                end
            end
        end
        for name, its in pairs(char.profiles) do
            who.kept[name] = { own = Copy(its.settings), id = its.id }
            for spec = 1, 2 do
                local bars = its[spec] and its[spec].bars and {}
                for place, word in pairs(bars and its[spec].bars or {}) do
                    local kind, rest = word:match("^(%a+):(.*)$")
                    bars[place] = kind == "spell" and THINGS.spells[tonumber(rest)][1]
                        or kind == "macro" and "[" .. rest:match("^[^\n]*") .. "]" or kind .. " " .. rest
                end
                who.kept[name][spec] = bars
            end
        end
        return wrong
    end
    local function In(one, crashed)
        who = one
        local settings = {}
        for name, its in pairs(account) do settings[name] = one.settings[name] or its end
        w = New({ saved = one.saved, shared = shared, game = { class = one.class, bars = one.bars, others = one.others, spec = one.spec,
            macros = one.macros, settings = settings, items = { [14530] = 5 }, keys = KEYS,
            worn = one.class == "WARRIOR" and { [16] = 272592, [17] = 272591 } or nil } })
        local before = Places_()
        local deleted = one.saved and not (function()
            local name, renamed = one.saved.profile, shared and shared.renamed or {}
            for _ = 1, 10 do name = renamed[name] or name end
            for _, its in ipairs(shared and shared.profiles or {}) do if its.name == name then return true end end
        end)()
        w.game.unread = not deleted and not one.turned and R(3) == 1
        w.ready()
        if w.game.unread then
            w.game.unread = nil
            w.fire("UPDATE_MACROS")
        end
        w.ns.Page("settings")
        local there = {}
        for _, name in ipairs(names) do there[name] = true end
        -- What he has of one renamed since goes with it, by its number; of one deleted since whose name another one has, he
        -- has nothing.
        local named, olds = {}, {}
        for name, id in pairs(ids) do named[id] = name end
        for old in pairs(one.kept) do olds[#olds + 1] = old end
        for _, old in ipairs(olds) do
            local its = one.kept[old]
            local new = not there[old] and its.id and named[its.id]
            if new then
                one.kept[new], one.kept[old] = its, nil
                if one.used == old then one.used = new end
            elseif there[old] and its.id and its.id ~= ids[old] then
                one.kept[old] = nil
            end
        end
        -- The one he was in was deleted by the other: he is in the one the other was in last, with the bars he has.
        local gone = one.used and not there[one.used]
        if not there[one.used or ""] then one.used = last end
        -- Broken down, or for the first time since then where he was not when it did. The bars stay; only where he had left at
        -- once after turning, as was written down, the addon may take him back to that.
        if crashed or one.unsure == one.spec then
            local its = one.saved
            local wrong = crashed and not deleted and its.whose[one.spec] == its.profile and Wrong(before, "coming in")
            one.unsure, one.turned = crashed and 3 - one.spec or nil, nil
            return wrong or Reread(its)
        end
        for name in pairs(one.kept) do if not there[name] then one.kept[name] = nil end end
        local kept = one.kept[one.used] or {}
        local wrong = Wrong(not gone and one.turned and Has(one.used) or before, "coming in")
        if gone and not wrong then
            local told = false
            for _, line in ipairs(w.said) do told = told or line:find("was deleted on another character", 1, true) ~= nil end
            if not told then wrong = "coming in: not told it was deleted" end
        end
        one.turned = nil
        if w.ns.Profiles.Used() ~= one.used then return "in " .. w.ns.Profiles.Used() .. ", not in " .. one.used end
        if last ~= one.used or gone then wrong = wrong or Off(common[one.used], kept.own, "coming in") end
        last = one.used
        return wrong
    end
    local function Down() who.bars, who.others, who.spec = w.game.bars, w.game.others, w.game.spec end
    local function Out(turned)
        Keep(turned)
        local told = not turned and R(4) > 1
        if told then w.pass(3) end
        Down()
        who.turned = turned
        w.game.unread = R(3) == 1
        who.saved, shared = w.logout(R(2) == 1)
        w.game.unread = nil
        for place, word in pairs(told and who.saved.profiles[who.used][who.spec].bars or {}) do
            check(word ~= "macro:?", "a macro not told at " .. place)
        end
        -- The game writes the settings down as it is left.
        people.down = { account = Copy(account), own = { Copy(people[1].settings), Copy(people[2].settings) } }
    end

    local wrong = In(people[R(2)])
    for step = 1, 45 do
        if wrong then break end
        local act, used = R(16), who.used
        if act <= 3 then
            local name = names[R(#names)]
            Tell("to", name)
            if name ~= used then
                local from = Places_()
                Keep()
                local kept = who.kept[name]
                Switch(w, name)
                who.used, last = name, name
                wrong = Wrong(Has(name) or from, "switched") or Off(common[name], kept and kept.own, "switched")
            end
        elseif act <= 5 then
            local place, its = PLACES[R(#PLACES)], ({ { "spell", HIS[who.class][R(#HIS[who.class])] }, { "item", 14530 }, nil })[R(3)]
            Tell("by hand at", place)
            local one = next(w.game.bars)
            if its or one and (one ~= place or next(w.game.bars, one)) then Put(w, place, its) end
        elseif act == 6 then
            local row = SETTINGS[R(#SETTINGS)]
            Tell("click", row[1])
            Page(w, "settings")
            w.click(Row(w, row[1]))
        elseif act == 7 then
            local its = SETTINGS[R(#SETTINGS)]
            Tell("option", its[1])
            if not w.game.settings[its[2]].bits then w.env.C_CVar.SetCVar(its[2], its[R(3, 4)]) end
        elseif act == 8 then
            Page(w, "macros")
            local words, before, stand = Two(w), Places_(), STAND[who.class]
            local all, back = words:find("Replace all", 1, true) ~= nil, words:find("Undo", 1, true) ~= nil
            -- Undo: every ability back, and no macro gone that stands on a bar of any profile, his other specialization's too.
            local function Back(from)
                Undo(w)
                for _, place in ipairs(PLACES) do
                    local was, now = from[place], Word(w, place)
                    if now ~= was and not (was and was:sub(1, 1) == "[" and "[" .. (stand[now or ""] or "") .. "]" == was) then
                        wrong = "undone: " .. tostring(was) .. " to " .. tostring(now)
                    end
                end
            end
            if all and (not back or R(2) == 1) then
                Tell("replace all")
                Replace(w)
                for _, place in ipairs(PLACES) do
                    local was, now = before[place], Word(w, place)
                    if now ~= (stand[was or ""] and "[" .. stand[was] .. "]" or was) then
                        wrong = "swapped: " .. tostring(was) .. " to " .. tostring(now)
                    end
                end
                -- And back at once it is as it was, what was swapped before that too.
                if not wrong and R(3) == 1 then
                    Tell("and back")
                    Back(before)
                end
            elseif back then
                Tell("undo")
                Back(before)
            else
                Tell("neither")
            end
        elseif act == 9 and #names < 4 then
            local name = ({ "Arena", "Raid", "Alterac", "Duel" })[R(4)]
            local there = false
            for _, its in ipairs(names) do there = there or its == name end
            Tell("new", name)
            Page(w, "settings")
            if not there then
                local from, all = Places_(), Settings(ACCOUNT)
                Keep()
                Add(w, name)
                names[#names + 1] = name
                made = made + 1
                common[name], who.kept[name], who.used, last, ids[name] = nil, nil, name, name, made
                wrong = Wrong(from, "a new one") or Off(all, nil, "a new one")
            end
        elseif act == 10 and #names > 1 then
            local n = R(#names)
            local name = names[n]
            Tell("delete", name)
            if name ~= used then
                Page(w, "settings")
                local from = Places_()
                Drop(w, name)
                table.remove(names, n)
                -- What the other character has under that name stays with him, till he knows it is gone.
                common[name], who.kept[name], ids[name] = nil, nil, nil
                wrong = Card(w, name) and "still there" or Wrong(from, "deleted")
            end
        elseif act == 14 then
            -- Another name for one: what each of them has of it goes with it; the other finds his under it as he comes in.
            local n = R(#names)
            local name, new = names[n], ({ "Arena", "Raid", "Alterac", "Duel", "pvp", "Pve" })[R(6)]
            local taken = false
            for _, its in ipairs(names) do taken = taken or its ~= name and its:lower() == new:lower() end
            Tell("rename", name, new)
            if not taken and new ~= name then
                Page(w, "settings")
                local from = Places_()
                w.click(Card(w, name).anew)
                w.write(Field(w), new)
                w.write(Field(w), "ENTER")
                w.pass(0.1)
                names[n], common[new], common[name], ids[new], ids[name] = new, common[name], nil, ids[name], nil
                who.kept[new], who.kept[name] = who.kept[name], nil
                if last == name then last = new end
                if who.used == name then who.used = new end
                wrong = Wrong(from, "renamed") or not Card(w, new) and "not renamed" or Card(w, name) and "the old name still there"
            end
        elseif act >= 15 then
            -- Into the other specialization: what he left there in this profile, or else what the game has there. Now and then
            -- he leaves at once, or picks another profile at once.
            -- It takes him some seconds.
            w.pass(5)
            local unsure, before = who.unsure == 3 - w.game.spec, Copy(Char(w))
            Keep()
            local there, how, kept = Places_(w.game.others), R(4), who.kept[used].own
            Tell("turns", how)
            w.turn(how ~= 1 and R(3) == 1 and 1.5 or nil)
            if how == 1 then
                Out(true)
                wrong = In(people[R(2)])
            else
                local want, name = Has(used) or there, names[R(#names)]
                if how == 2 then
                    if name ~= w.ns.Profiles.Shown() then Switch(w, name) end
                    who.kept[used][w.game.spec] = want
                    want, who.used, last = Has(name) or want, name, name
                end
                w.pass(5)
                if who.used ~= used then kept = (who.kept[name] or {}).own end
                if unsure then
                    wrong, who.unsure = Reread(before), nil
                else
                    wrong = Wrong(want, "turned") or Off(common[who.used], kept, "turned")
                end
            end
        elseif act <= 12 then
            local next = act == 11 and who or people[R(2)]
            Tell("out, and in with", next.class)
            Out()
            wrong = In(next)
        elseif act == 13 and people.down and who.saved then
            -- Broken down: what was written down last is what there is, but for the bars and the macros, which are the game's.
            -- The test asks for no more than that nothing is lost: the bars stay, and those of every other profile are as they
            -- were written down.
            Tell("broken down")
            for name, its in pairs(people.down.account) do if type(its) == "table" then account[name] = Copy(its) end end
            for i = 1, 2 do people[i].settings = Copy(people.down.own[i]) end
            for _, its in pairs(w.game.others) do unknown[its[2]] = true end
            people.crashed = true
            local class = who.class
            Down()
            wrong = In(who, true)
            check(class == who.class, "the same one")
        end
        local there = {}
        for _, list in pairs(w.game.macros) do for _, its in ipairs(list) do there[its] = true end end
        for _, bars in ipairs({ w.game.bars, w.game.others }) do
            for place, its in pairs(bars) do
                if its[1] == "macro" and not there[its[2]] and not unknown[its[2]] then wrong = wrong or "a macro gone that stands at " .. place end
            end
        end
        if #w.blocked + #w.errors > 0 then wrong = wrong or "a word against it: " .. tostring(w.errors[1] or w.blocked[1]) end
        if w.cursor then wrong = wrong or "something left in the pointer's hand" end
        if w.game.settings.Sound_EnableMusic[1] ~= "1" then wrong = wrong or "another setting touched" end
        if wrong then wrong = "step " .. step .. ": " .. wrong end
    end
    return wrong, table.concat(story, "; ")
end

local players, first = tonumber(arg[3]) or 60, tonumber(arg[4]) or 1
for seed = first, first + players - 1 do
    local ok, wrong, story = xpcall(Play, debug.traceback, seed)
    if not ok then wrong, story = wrong, "" end
    check(not wrong, ("player %d: %s\n   %s"):format(seed, tostring(wrong), tostring(story)))
end

------------------------------------------------------------------ the report of a full log, and of a game that tells little

do
    local w = dofile("tests/scenes.lua").week(addonDir, { game = { name = "Grimtusk" } })
    w.ns.Page("settings")
    w.ns.Switches.Set("sound:alert", false)
    local kept = w.env.KinetixPVPForeverDB.errors
    kept[1], kept[2] = { words = "broken", at = w.server, many = 2, from = "Made.lua:1" }, { words = "torn", at = w.server, many = 1 }
    Report(w)
    same(w.ns.Dialog.Parts().copied.field:GetText(), "KinetixPVPForever " .. w.ns.VERSION .. "\n" .. Lines(
        "Game 1.60.1 (71542), 16001, enUS",
        "Level 60 Orc (2) WARRIOR, Horde, rank 6, 7885 points, highest this week 11",
        "Screen 2560x1440, interface 1399x787 at 1.00, window 100%",
        "Turned off: sound:alert",
        "Page pvp settings, figure none, tried none",
        "",
        "Sharing: guild 0 (0 online), friends 0 (0 online), Battle.net 0 (0 online), communities 0 (0 online); 0 waiting",
        "Friends' queues told by the game: true",
        "Run the addon: 0",
        "",
        "Errors: 2",
        "1x, last 2026-12-18 18:45: torn",
        "2x, last 2026-12-18 18:45: broken",
        "Made.lua:1",
        "",
        "Log: 30 entries since 2026-12-14 18:00, now 2026-12-18 18:45 (UTC)",
        "2026-12-18 18:30, bg:489, honor 14, points 25, kills 7, deaths 5, result lost, games 1",
        "2026-12-18 18:20, bg:489, honor 2, points 25, kills 1, deaths 3, result lost, games 1",
        "2026-12-18 17:59, bg:489, honor 39, points 25, kills 13, deaths 4, result lost, games 1",
        "2026-12-18 17:35, bg:489, honor 15, points 25, kills 8, result lost, games 1",
        "2026-12-18 17:21, bg:489, honor 565, points 100, kills 18, result won, won 1, games 1",
        "2026-12-18 03:26, bg:30, honor 486, points 100, kills 41, deaths 7, result won, won 1, games 1",
        "2026-12-18 03:20, quest:96918, honor 300, points 750",
        "2026-12-18 02:46, bg:529, honor 212, points 25, kills 28, deaths 8, result lost, games 1"),
        "a report of a log with some of everything in it")
    w.env.GetBuildInfo, w.env.GetPhysicalScreenSize = function() error("none") end, function() error("none") end
    w.ns.Game.Rank = function() end
    same(w.ns.Report.Words():match("\n(.-)\nTurned"), Lines("Game none (none), none, enUS",
        "Level 60 Orc (2) WARRIOR, Horde, rank not told", "Screen nonexnone, interface 1399x787 at 1.00, window 100%"),
            "where the game tells nothing")
end

if failed > 0 then
    print(("pvp keys: %d of %d FAILED"):format(failed, count))
    os.exit(1)
end
print(("pvp keys: ok (%d checks)"):format(count))
