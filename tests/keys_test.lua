-- KinetixPVPForever's page Settings and the profiles: what a click changes in the game, what it leaves alone, and that every
-- profile gives back what was left in it, the macros that took the place of abilities too. At the end players at random, each
-- with two characters, over many sessions.
-- usage (from the project's folder): lua tests/keys_test.lua KinetixPVPForever [stop | write | go] [how many players at random]
--     [the first one's number]
local addonDir = arg[1] or "KinetixPVPForever"
local World = dofile("tests/madeup_game.lua")
local Places = dofile("tests/places.lua")
local Read = dofile("tests/read_window.lua")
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
    Char(w).tab = page
    w.ns.Toggle()
    return w
end
-- The same one after the next login, or with another build's saved tables.
local function Again(w, page, change, gap)
    local next = w.again(change, gap).ready()
    Char(next).tab = page
    next.ns.Toggle()
    return next
end
local function Page(w, key)
    Char(w).tab = key
    w.ns.Redraw()
end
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
-- What the stage says of a piece of the page Settings while the pointer is on it: there is no tooltip, and it stays there once
-- the pointer is gone.
local function Shows(w, piece)
    w.point(piece)
    local words = Read.Told(w)
    check(not w.tooltip.shown, "no tooltip besides: " .. words)
    w.point(nil)
    same(Read.Told(w), words, "it stays on the stage")
    return words
end
local function Lines(...) return table.concat({ ... }, "\n") end

------------------------------------------------------------------ the settings

local function Parts(w) return w.ns.Settings.Parts() end
local function Row(w, name)
    for _, row in ipairs(Parts(w).rows) do if row.shown and row.name.text == name then return row end end
end
-- What is ticked among the game's settings and among the addon's own; no more than one of both is picked, the one explained.
local function Ticked(w)
    local game, own = Read.Settings(w), Read.Addon(w)
    check(select(2, (game .. own):gsub("%*", "")) <= 1, "no more than one explained")
    return (game:gsub("%*", "")), (own:gsub("%*", ""))
end
local function Ticks(w) return (Ticked(w)) end
local function Mine(w) return (select(2, Ticked(w))) end
-- What stands around them: the profiles, the plate at the foot, the sizes where they are others than those of a fresh window.
local function Top(w, profiles, button, sizes)
    return ("Game | Profile | %s | Addon | %s | %s | Version %s | Report a problem"):format(profiles, sizes or "90% [100%] 115%", button,
        w.ns.VERSION)
end
local function Button(w) return Parts(w).button.shown and Parts(w).button.text.text or nil end
-- What the game's setting holds now; the switch of one that has several.
local function Holds(w, name)
    local its = w.game.settings[name]
    if its and its.bits then return tostring(its.bits[5]) end
    return its and its[1]
end

-- Each by its words: the game's name for it, what that holds while it is on, and after a click that turned it off.
local SETTINGS = { { "Always show", "nameplateShowAll", "1", "0" }, { "Class colors", "nameplateShowClassColor", "1", "0" },
    { "Pets and totems", "nameplateShowEnemyMinions", "1", "0" }, { "Cast bars", "nameplateShowCastBars", "1", "0" },
    { "Flash when targeted", "nameplateCastBarDisplay", "true", "false" }, { "Target of target", "showTargetOfTarget", "1", "0" },
    { "Sticky targeting", "deselectOnClick", "0", "1" }, { "Tab to players first", "TargetPriorityPvp", "3", "1" },
    { "Loss of control", "lossOfControl", "1", "0" }, { "Low health flash", "doNotFlashLowHealthWarning", "0", "1" },
    { "Swing timer", "showSwingTimer", "1", "0" }, { "Projected textures", "graphicsProjectedTextures", "1", "0" },
    { "Cast on key down", "ActionButtonUseKeyDown", "1", "0" }, { "Cooldown numbers", "countdownForCooldowns", "1", "0" },
    { "Max distance", "cameraDistanceMaxZoomFactor", "2", "1.9" },
    { "Enemy names", "UnitNameEnemyPlayerName", "1", "0" }, { "Lock action bars", "lockActionBars", "1", "0" },
    { "Never adjust", "cameraSmoothStyle", "0", "4" } }
local FRESH = Lines("Enemy nameplates: Always show, [Class colors], Pets and totems, [Cast bars], Flash when targeted",
    "Targeting: Target of target, Sticky targeting, Tab to players first, [Enemy names]",
    "Alerts: [Loss of control], [Low health flash], Swing timer",
    "Controls: [Cast on key down], [Lock action bars], Cooldown numbers, [Projected textures]",
    "Camera: Max distance, Never adjust")
local ALL = Lines("Enemy nameplates: [Always show], [Class colors], [Pets and totems], [Cast bars], [Flash when targeted]",
    "Targeting: [Target of target], [Sticky targeting], [Tab to players first], [Enemy names]",
    "Alerts: [Loss of control], [Low health flash], [Swing timer]",
    "Controls: [Cast on key down], [Lock action bars], [Cooldown numbers], [Projected textures]",
    "Camera: [Max distance], [Never adjust]")

do
    local w = Enter("settings")
    same(Ticks(w), FRESH, "those a fresh game has on are lit")
    same(Read.SettingsTop(w), Top(w, "[PVE], PVP, +", "Turn all on"), "what stands around them")
    same(Stands(w, "the settings"), "", "nothing cut")
    for _, row in ipairs(Parts(w).rows) do
        if row.shown then
            same(row.name.fontSize, row.name.text == "Flash when targeted" and 14.5 or 15, "in the page's letters: " .. row.name.text)
        end
    end
    local rows, changed = 0, w.changed
    for _, its in ipairs(SETTINGS) do
        local name, setting, on, off = table.unpack(its)
        local row, lit = Row(w, name), Holds(w, its[2]) == its[3]
        check(row ~= nil and row.check.shown == lit, name .. ": as the game has it")
        local many = #w.sounds
        for _ = 1, 2 do
            lit = not lit
            changed[1] = nil
            Click(w, row, name)
            same(Holds(w, setting) .. " " .. tostring(row.check.shown), (lit and on or off) .. " " .. tostring(lit),
                name .. (lit and " on" or " off"))
            -- Shown always, they have to be shown at all; what is on the ground has a second one for battlegrounds.
            same(#changed, (name == "Always show" and lit or name == "Projected textures") and 2 or 1, name .. ": and nothing else")
            changed[2] = nil
        end
        same(tostring(w.sounds[many + 1] ~= w.sounds[many + 2]) .. #w.sounds - many, "true2", "a sound of its own for on and for off")
        rows = rows + 1
    end
    local shown = 0
    for _, row in ipairs(Parts(w).rows) do shown = shown + (row.shown and 1 or 0) end
    same(shown, rows, "no other one")
    same(#w.blocked + #w.errors, 0, "nothing the game forbids")
    same(Ticks(w), FRESH, "all as they were")

    -- All of them at once; after that the button takes it back, every one of them as it was.
    local heard, held = #w.sounds, Copy(w.game.settings)
    Click(w, Parts(w).button, "the button")
    same(Ticks(w) .. " " .. Button(w), ALL .. " Undo", "all on, and a way back")
    same(#w.sounds, heard + 1, "with one sound")
    same(Shows(w, Parts(w).button), "Undo | Puts them back as they were.", "what it would do")
    Click(w, Parts(w).button, "Undo")
    same(Ticks(w) .. " " .. Button(w), FRESH .. " Turn all on", "as they were")
    same(#w.sounds .. " " .. w.sounds[#w.sounds], heard + 2 .. " 857", "with the sound of a tick taken away")
    for name, its in pairs(held) do
        same(its.bits and tostring(w.game.settings[name].bits[5]) or w.game.settings[name][1], its.bits and tostring(its.bits[5]) or its[1],
            name .. ": back")
    end
    Click(w, Parts(w).button, "the button")
    same(Ticks(w), ALL, "all on once more")
    for _, its in ipairs(SETTINGS) do same(Holds(w, its[2]), its[3], its[1] .. " on with the others") end
    same(w.game.settings.Sound_EnableMusic[1] .. " " .. w.game.settings.nameplateShowEnemies[1], "1 1", "and no other one touched")
    Click(w, Row(w, "Swing timer"), "one of them")
    same(Button(w), "Turn all on", "one off: there again")
    same(Holds(w, "showSwingTimer"), "0", "off")

    -- Changed elsewhere, as in the game's own options.
    w.env.C_CVar.SetCVar("showSwingTimer", "1")
    w.env.C_CVar.SetCVar("cameraDistanceMaxZoomFactor", "1")
    w.pass(0.1)
    same(tostring(Row(w, "Swing timer").check.shown) .. tostring(Row(w, "Max distance").check.shown) .. Button(w),
        "truefalseTurn all on", "seen at once")

    -- What each does, on the stage as the pointer comes onto it; one the game keeps for each character alone says so in a
    -- line of its own.
    same(Shows(w, Row(w, "Always show")), "Always show | Nameplates over every enemy in sight, not only in combat.", "what it does")
    for _, row in ipairs(Parts(w).rows) do
        if row.shown then
            local words, alone = Shows(w, row), w.game.settings[row.its[2]].own == true
            local ALONE = " | The game keeps this one for each character alone."
            local name, does = words:gsub("%.$", ""):match("^([^|]+) | ([^|]+)")
            check(name == row.name.text and #does > 20 and (words:sub(-#ALONE) == ALONE) == alone, "a name, and what it does: " .. words)
            check(row.lit == true and Read.Settings(w):find(name, 1, true), "the one lit: " .. name)
        end
    end
    same(Shows(w, Parts(w).button), "Turn all on | Max distance.", "which ones it would turn on")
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
    same(Row(w, its[1]).check.shown, its[4], its[1] .. " at " .. its[3])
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
    same(Row(w, "Always show").check.shown, false, "none shown")
    Click(w, Row(w, "Always show"), "it")
    same(Holds(w, "nameplateShowAll") .. Holds(w, "nameplateShowEnemies") .. tostring(Row(w, "Always show").check.shown), "11true", "both on")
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
    same(Row(w, NAME).check.shown, false, "not in battlegrounds")
    Click(w, Row(w, NAME), "it")
    same(Both() .. tostring(Row(w, NAME).check.shown), "11true", "both on")
    Click(w, Row(w, NAME), "it again")
    same(Both() .. tostring(Row(w, NAME).check.shown), "00false", "both off")
    w.game.settings.raidGraphicsProjectedTextures = nil
    Click(w, Row(w, NAME), "it")
    same(Both() .. tostring(Row(w, NAME).check.shown), "1niltrue", "the only one")
end
-- One the game leaves as it is, whatever it is told: the red line says so.
do
    local w = Enter("settings")
    w.game.settings.showSwingTimer.deaf = true
    Click(w, Row(w, "Swing timer"), "it")
    same(tostring(Row(w, "Swing timer").check.shown) .. table.concat(w.errors, ", "), "falseThe game didn't allow that change.", "left as it is")
    Click(w, Parts(w).button, "the button")
    same(Ticks(w), (ALL:gsub("%[Swing timer%]", "Swing timer")), "all others on")
    same(Button(w) .. table.concat(w.errors, ", "), "UndoThe game didn't allow that change., The game didn't allow that change.",
        "said once more, and the way back for the others")
    w.game.settings.showSwingTimer.deaf = nil
    Click(w, Parts(w).button, "Undo")
    same(Ticks(w) .. " " .. Button(w), FRESH .. " Turn all on", "back")
    Click(w, Parts(w).button, "the button")
    same(tostring(Button(w)) .. #w.errors, "Undo2", "and not where it is done")
end

-- What was turned on in one profile is not taken back in another.
do
    local w = Enter("settings")
    Click(w, Parts(w).button, "the button")
    w.fight()
    Click(w, Parts(w).button, "Undo")
    same(w.errors[1] .. Ticks(w), RED .. ALL, "not in a fight")
    w.peace()
    Click(w, Parts(w).names[2], "the other profile")
    same(Read.SettingsTop(w), Top(w, "PVE, [PVP], +", "-"), "no way back there")
    Click(w, Parts(w).names[1], "the first one")
    same(Read.SettingsTop(w), Top(w, "[PVE], PVP, +", "Undo"), "but in the first one again")
    Click(w, Parts(w).button, "Undo")
    same(Ticks(w), FRESH, "and it does what it says")
end
-- The way back stays while the settings are as all on left them: after a login too, and after one is changed and changed
-- back. Another all on is a new beginning.
do
    local w = Enter("settings")
    Click(w, Parts(w).button, "the button")
    w = Again(w, "settings")
    same(Button(w), "Undo", "there at the next login")
    Click(w, Row(w, "Swing timer"), "one of them")
    same(Button(w), "Turn all on", "one off: all on again")
    Click(w, Row(w, "Swing timer"), "the same one")
    same(Button(w), "Undo", "on again: the way back again")
    Click(w, Parts(w).button, "Undo")
    same(Ticks(w) .. " " .. Button(w), FRESH .. " Turn all on", "all as they were before")
    Click(w, Parts(w).button, "the button")
    Click(w, Row(w, "Swing timer"), "one of them")
    Click(w, Parts(w).button, "all on")
    Click(w, Parts(w).button, "Undo")
    same(Ticks(w), (ALL:gsub("%[Swing timer%]", "Swing timer")), "back to the last all on alone")
    same(Button(Again(w, "settings")), "Turn all on", "and so at the next login")
end

-- In a fight nothing is changed, and the game's own red line says why.
do
    local w = Enter("settings")
    w.fight()
    Click(w, Row(w, "Swing timer"), "a setting")
    Click(w, Parts(w).button, "the button")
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
    same(Ticks(w), Lines("Enemy nameplates: Always show, [Class colors], [Cast bars]",
        "Targeting: Target of target, [Enemy names]", "Alerts: [Low health flash], Swing timer",
        "Controls: [Cast on key down], [Lock action bars], Cooldown numbers, [Projected textures]",
        "Camera: Max distance, Never adjust"), "the others")
    same(Stands(w, "fewer settings"), "", "nothing cut")
    Click(w, Parts(w).button, "the button")
    same(tostring(Button(w)) .. its.deselectOnClick[1] .. its.TargetPriorityPvp[1] .. its.showTargetOfTarget[1], "Undo111", "all on that can be")
    its.showTargetOfTarget, its.UnitNameEnemyPlayerName = nil, nil
    w.ns.Redraw()
    check(not Ticks(w):find("Targeting", 1, true), "a group with none left")
    -- Three groups with one each: two of them side by side, and the third one under the second.
    for name in pairs(its) do
        if name ~= "nameplateShowClassColor" and name ~= "showSwingTimer" and name ~= "countdownForCooldowns" then its[name] = nil end
    end
    w.ns.Redraw()
    same(Ticks(w), Lines("Enemy nameplates: [Class colors]", "Alerts: [Swing timer]", "Controls: [Cooldown numbers]"), "one each")
    local at = {}
    for i, head in ipairs(Parts(w).heads) do if head.shown then at[i] = head.points[1] end end
    check(#at == 3 and at[2][4] > at[1][4] + 100 and at[2][5] == at[1][5], "side by side")
    check(at[3][4] == at[2][4] and at[3][5] < at[2][5] - 30, "one under the other")
    -- A game that has one with several switches, but does not tell of each.
    w = Enter("settings")
    w.env.C_CVar.GetCVarBitfield = nil
    w.ns.Redraw()
    same(tostring((Row(w, "Flash when targeted"))) .. tostring(Row(w, "Cast bars") ~= nil), "niltrue", "not told")
    w.env.C_CVar = nil
    w.ns.Redraw()
    same(Ticks(w) .. Read.Profiles(w) .. tostring(Button(w)), "[PVE], PVP, +nil", "none told: the profiles alone")
    same(Stands(w, "no settings"), "", "nothing cut")
end
-- The number of the switch, where the game has no name for it any more.
do
    local w = World(addonDir, {})
    w.env.Enum.NamePlateCastBarDisplay = nil
    w.load().ready()
    Char(w).tab = "settings"
    w.ns.Toggle()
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
-- The buttons at the right of the top line of the page Macros, "-" for none. A click on either: after Replace all the
-- question, and yes to it.
local function Two(w) return (Read.Over(w):match("^[^|]+ | ([^|]+) |")) end
local function Undone(w) return Tip(w, w.ns.Macros.Parts().back) end
local function Replace(w)
    Click(w, w.ns.Macros.Parts().all, "Replace all")
    Click(w, w.ns.Ask.Parts().yes, "yes")
end
local function Undo(w) Click(w, w.ns.Macros.Parts().back, "Undo") end


-- The places there are, as the game numbers them.
local PLACES = {}
for place = 1, 180 do if place <= 120 or place >= 145 then PLACES[#PLACES + 1] = place end end
-- How many places two readings of the bars differ in: what the game did not tell of makes no difference.
do
    local Apart = Enter("macros").ns.Bars.Apart
    for _, its in ipairs({ { "?", "spell:1", 0 }, { nil, "?", 0 }, { "macro:?", "macro:One\n/dance", 0 }, { "macro:?", nil, 1 },
        { "macro:?", "spell:1", 1 }, { "rank:1", "spell:1", 0 }, { "spell:1", "spell:2", 1 }, { "spell:1", nil, 1 },
        { "macro:One\n/dance", "macro:One\n/sit", 1 } }) do
        local what = tostring(its[1]):gsub("\n", " ") .. " and " .. tostring(its[2]):gsub("\n", " ")
        same(Apart({ [73] = its[1] }, { [73] = its[2] }) .. " " .. Apart({ [73] = its[2] }, { [73] = its[1] }), its[3] .. " " .. its[3], what)
    end
    same(Apart({ [1] = "spell:1", [73] = "spell:1", [180] = "spell:1", [61] = "spell:1" }, { [61] = "spell:1" }), 3, "in three")
end

------------------------------------------------------------------ the addon's own options

local function Own(w, name)
    for _, row in ipairs(Parts(w).own) do if row.shown and row.name.text == name then return row end end
end
local function Pick(switch, words)
    for _, choice in ipairs(switch.choices) do if choice:IsVisible() and choice.text.text == words then return choice end end
end
local EXPLAINED = {}                                -- what is explained on the page, for the file at the end
local OWN_ALL = Lines("On screen: Minimal view, [Minimap button], [Result card], [Guild alerts]",
    "Sharing: [My progress], [Post in guild chat], [Post guild wins], [Result emote]",
    "Group alerts: [Warsong], [Arathi], [Alterac], [Darkspear], [World PVP], [Sound]")
-- Each by its words in its row, those on the stage, and where it is kept while it is off.
local ADDON = { { "Minimap button", "Minimap button", "button", false }, { "Result card", "Result card", "card", false },
    { "Guild alerts", "Guild alerts", "news", false }, { "My progress", "My progress", "share", false },
    { "Post guild wins", "Post guild wins", "wins", false, true }, { "Post in guild chat", "Post in guild chat", "post", false },
    { "Result emote", "Result emote", "emote", false }, { "Warsong", "Warsong Gulch", "bg:489", true },
    { "Arathi", "Arathi Basin", "bg:529", true }, { "Alterac", "Alterac Valley", "bg:30", true },
    { "Darkspear", "Darkspear Islands", "bg:2997", true }, { "World PVP", "World PVP", "world", true },
    { "Sound", "Sound", "silent", true } }

do
    local w = Enter("settings")
    local mini = w.env.KinetixPVPForeverMinimapButton
    local function DB() return w.env.KinetixPVPForeverDB end
    same(Mine(w), OWN_ALL, "all on to begin with")
    same(Stands(w, "the addon's options"), "", "nothing cut")
    local called = 0
    for _, its in ipairs(ADDON) do
        local name, whole, key, off, on = table.unpack(its)
        local row, heard = Own(w, name), #w.sounds
        local function Kept() if key:find("^bg:") or key == "world" then return DB().quiet[key] end return DB()[key] end
        same(Kept(), nil, name .. ": nothing kept of it while it is on")
        Click(w, row, name)
        same(tostring(Kept()) .. " " .. tostring(row.check.shown), tostring(off) .. " false", name .. " off")
        same(w.sounds[heard + 1], 857, "with the sound of a tick taken away")
        local words = Shows(w, row)
        check(words:find(whole .. " | ", 1, true) == 1 and #words > #whole + 23 and row.lit == true, name .. ": what it does, " .. words)
        Click(w, row, name)
        same(tostring(Kept()) .. " " .. tostring(row.check.shown), tostring(on) .. " true", name .. " on again")
        for i = heard + 1, #w.sounds do if w.sounds[i] == w.env.SOUNDKIT.UI_71_SOCIAL_QUEUEING_TOAST then called = called + 1 end end
    end
    same(called, 1, "the alert's own sound as that is turned on, and with nothing else")
    same(Mine(w), OWN_ALL, "all on again")

    -- The minimal view is the one that is off to begin with. The page is another at once, and as it was at once again.
    local begins = w.ns.Hero.Parts().line
    same(tostring(DB().minimal) .. " " .. tostring(begins:IsVisible()), "nil false", "off, and nothing kept of it")
    Click(w, Own(w, "Minimal view"), "the minimal view")
    same(Mine(w), (OWN_ALL:gsub("Minimal view", "[Minimal view]")), "on")
    same(tostring(DB().minimal) .. " " .. tostring(begins:IsVisible()), "true true", "kept, and there")
    same(Stands(w, "the minimal view"), "", "nothing cut in it")
    Click(w, Own(w, "Minimal view"), "the minimal view again")
    same(Mine(w) .. tostring(DB().minimal) .. " " .. tostring(begins:IsVisible()), OWN_ALL .. "nil false", "and off")

    -- The button on the minimap goes at once, and stays away.
    Click(w, Own(w, "Minimap button"), "the button's")
    check(not mini.shown, "gone")
    w.travel(1446)
    check(not mini.shown, "and it stays away behind a loading screen")
    local next = Again(w, "settings")
    check(not next.env.KinetixPVPForeverMinimapButton.shown, "and at the next login")
    Click(next, Own(next, "Minimap button"), "the button's")
    check(next.env.KinetixPVPForeverMinimapButton.shown, "back at once")
end

-- Whatever of the page the pointer comes onto is explained on the stage, in full and without a tooltip, and stays there: each
-- setting and option with its row lit and no other one, the groups' words, the profiles and what makes and deletes one, the
-- sizes, the version, the plate and the word at the foot. The first setting is, until then.
for _, clubs in ipairs({ {}, { { id = 9107, name = "Bonebreakers", members = {} } } }) do
    local w = Enter("settings", { clubs = clubs })
    w.fire("INITIAL_CLUBS_LOADED")
    w.watch(1)
    local parts = Parts(w)
    same(Read.Told(w), "Always show | Nameplates over every enemy in sight, not only in combat.", "the first one, before any")
    check(Read.Settings(w):find("^Enemy nameplates: Always show%*,"), "its row lit")
    local seen, many = {}, 0
    local function Explained(piece, name, row)
        local words = Shows(w, piece)
        local title, does = words:match("^(.-) | (.+)$")
        check(title ~= nil and (name == nil or title == name) and #does >= 20 and does:find("%.$") ~= nil, tostring(name) .. ": explained, " .. words)
        local lit = select(2, (Read.Settings(w) .. Read.Addon(w)):gsub("%*", ""))
        same(lit .. " " .. tostring(not row or row.lit == true), (row and 1 or 0) .. " true", words .. ": the row lit, and no other one")
        same(Stands(w, words), "", words .. ": nothing cut")
        local at = Places(w)
        for _, list in ipairs({ { parts.title }, parts.words, parts.note }) do
            for _, line in ipairs(list) do
                local its = line.shown and line.text ~= "" and at.Rect(line)
                check(not its or its[1] >= w.ns.Look.SIDE - 0.01 and its[3] <= w.ns.Look.END + 0.01 and its[4] <= w.ns.Look.FOOT,
                    words .. ": on the stage")
            end
        end
        seen[words], many = true, many + 1
        if clubs[1] then EXPLAINED[#EXPLAINED + 1] = words:gsub(w.ns.VERSION:gsub("%.", "%%."), "(version)") end
        return words
    end
    for _, row in ipairs(parts.rows) do if row.shown then Explained(row, row.name.text, row) end end
    for _, row in ipairs(parts.own) do if row.shown then Explained(row, nil, row) end end
    for _, heads in ipairs({ parts.heads, parts.ownHeads }) do
        for _, one in ipairs(heads) do if one.shown then Explained(one.over, one.text) end end
    end
    for _, one in ipairs({ parts.game, parts.addon, parts.head, parts.size, parts.version }) do Explained(one.over, one.text) end
    Explained(parts.button, "Turn all on")
    Explained(parts.report, "Report a problem")
    Explained(parts.plus, "New profile")
    for _, chip in ipairs(parts.names) do if chip.shown then Shows(w, chip) end end
    local size
    for _, choice in ipairs(parts.sizes.choices) do size = Explained(choice, "Window size") end
    same(size, Shows(w, parts.size.over), "each of the sizes as the word over them")
    local other = 0
    for _ in pairs(seen) do other = other + 1 end
    same(many - other, 3, "each its own, but for the sizes")
    same(Mine(w):find("\nCommunities: [Bonebreakers]\n", 1, true) ~= nil, clubs[1] ~= nil, "his communities")
    -- A click does what it does, and what is explained stays; with another page between too.
    Click(w, Row(w, "Swing timer"), "a setting")
    w.point(Own(w, "Arathi"))
    w.point(nil)
    Page(w, "macros")
    Page(w, "settings")
    same(Read.Told(w), "Arathi Basin | An alert when someone of your guild, communities or friends is up for it.", "as it was left")
    check(Read.Addon(w):find("[Arathi]*", 1, true), "and its row lit")
end
-- What is explained is of what there is: a profile with its new name, and not one that is gone.
do
    local w = Enter("settings")
    local function Chip(name) for _, chip in ipairs(Parts(w).names) do if chip.shown and chip.profile == name then return chip end end end
    w.point(Chip("PVP"))
    w.click(Chip("PVP"), "RightButton")
    w.write(Parts(w).field, "Arena")
    w.write(Parts(w).field, "ENTER")
    w.pass(0.1)
    w.point(nil)
    check(not Read.Told(w):find("PVP", 1, true), "renamed, and explained by the name it had: " .. Read.Told(w))
    w.point(Chip("Arena"))
    w.point(Chip("Arena").cross)
    Click(w, Chip("Arena").cross, "the cross")
    w.point(nil)
    Click(w, w.ns.Ask.Parts().yes, "Delete")
    w.pass(0.1)
    check(not Read.Told(w):find("Arena", 1, true), "deleted, and explained still: " .. Read.Told(w))
end
-- A newer version someone has: a plate at the end of the menu, on this page as on every other (people_test.lua); here stands
-- his own, as before.
do
    local w = Enter("settings")
    w.watch(1)
    same(Read.SettingsTop(w) .. " / " .. Read.Newer(w), Top(w, "[PVE], PVP, +", "Turn all on") .. " / none", "none")
    w.ns.Release.Newest = function() return "10.10.10" end
    w.ns.Redraw()
    same(Read.SettingsTop(w) .. " / " .. Read.Newer(w), Top(w, "[PVE], PVP, +", "Turn all on") .. " / 10.10.10 is out", "told")
    same(Read.Tone(Parts(w).version), "b0a8bd", "his own pale")
    same(Stands(w, "a newer version"), "", "nothing cut")
end

-- How large the window is: in the middle as it was, dragged as far as the pointer goes, on the screen whatever its size; no more
-- than the screen has room for.
do
    local w = Enter("settings")
    local f = w.env.KinetixPVPForeverFrame
    local function At()
        local x, y = f:GetCenter()
        return ("%g: %.0f %.0f"):format(f.scale, x * f.scale - w.env.UIParent.width / 2, y * f.scale - w.env.UIParent.height / 2)
    end
    local function Size(words) Click(w, Pick(Parts(w).sizes, words), words) end
    same(At(), "1: 0 0", "as it is made")
    same(Shows(w, Parts(w).sizes.choices[1]), "Window size | How large this window is.", "a size under the pointer: what it is of")
    same(Shows(w, Parts(w).version.over), "Version " .. w.ns.VERSION
        .. " | An addon can't look it up. Once two others you share with have a newer one, the menu at the top says so.",
        "and the version at the foot")
    w.drag(f, 60, -40)
    for _, its in ipairs({ { "115%", "1.15" }, { "90%", "0.9" }, { "100%", "1" }, { "115%", "1.15" }, { "90%", "0.9" } }) do
        Size(its[1])
        same(Read.Choices(Parts(w).sizes):match("%[(.-)%]"), its[1], "the one in use")
        same(w.env.KinetixPVPForeverDB.scale, its[2] ~= "1" and tonumber(its[2]) or nil, "kept for all characters")
        same(At(), its[2] .. ": 60 -40", its[1] .. ", where it stood")
    end
    w.drag(f, -30, 30)
    same(At() .. " | " .. table.concat(Char(w).place, " "), "0.9: 30 -10 | 30 -10", "dragged as far as the pointer went")
    local next = Again(w, "settings")
    f, w = next.env.KinetixPVPForeverFrame, next
    same(At(), "0.9: 30 -10", "the same at the next login")
    Size("115%")
    -- On a smaller screen: no larger than there is room for, and no larger one to pick; where that leaves one or none, there is
    -- nothing to pick.
    for _, screen in ipairs({ { 1040, 900, 0.9, "" }, { 1700, 640, 1, "90% [100%]" }, { 800, 500, 0.75, "" } }) do
        w.env.UIParent:SetSize(screen[1], screen[2])
        w.fire("DISPLAY_SIZE_CHANGED")
        w.pass(0.1)
        same(f.scale, screen[3], "as large as there is room for")
        w.ns.Redraw()
        same(Read.Choices(Parts(w).sizes) .. " " .. tostring(Parts(w).size.shown), screen[4] .. " " .. tostring(screen[4] ~= ""),
            "the sizes there is room for")
    end
    same(w.env.KinetixPVPForeverDB.scale, 1.15, "his choice kept for the other screen")
    w.env.UIParent:SetSize(3000, 2000)
    w.fire("UI_SCALE_CHANGED")
    w.pass(0.1)
    w.ns.Redraw()
    same(f.scale .. " " .. Read.Choices(Parts(w).sizes), "1.15 90% 100% [115%]", "a large one: the same three")
    Size("100%")
    same(w.env.KinetixPVPForeverDB.scale, nil, "its first size: nothing to keep")
    -- A size earlier versions had, still kept: the nearest there is.
    for old, new in pairs({ [0.8] = "0.9 [90%] 100% 115%", [1.3] = "1.15 90% 100% [115%]", [1.75] = "1.15 90% 100% [115%]" }) do
        local then_ = Enter("settings", nil, { shared = { scale = old } })
        same(then_.env.KinetixPVPForeverFrame.scale .. " " .. Read.Choices(Parts(then_).sizes), new, "kept at " .. old)
    end
end

------------------------------------------------------------------ a report of a problem

do
    local w = Enter("settings", { name = "Grimtusk", bars = { [73] = { "spell", 100 } } })
    Click(w, Parts(w).report, "Report a problem")
    local ask = w.ns.Ask.Parts()
    local field, words = ask.copied.field, ask.copied.field:GetText()
    check(ask.room:IsVisible() and ask.copied:IsVisible() and not ask.yes.shown, "a plate with a text, and one answer")
    same(ask.plate.head.text .. " | " .. ask.plate.note.text .. " | " .. ask.no.text.text,
        "Report a problem | Press Ctrl+C to copy it. Send it with a few words on what went wrong. | Close", "what to do with it")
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
    Click(w, Parts(w).report, "Report a problem")
    words = field:GetText()
    w.write(field, "ESCAPE")
    check(not ask.room:IsVisible() and w.env.KinetixPVPForeverFrame.shown and not field:HasFocus(), "closed by Escape, the window still there")
    -- With something turned off and errors kept; closed by its plate, and by Escape after a click elsewhere.
    Click(w, Own(w, "Sound"), "the sound")
    Click(w, Own(w, "Arathi"), "an alert")
    Click(w, Parts(w).report, "Report a problem")
    words = field:GetText()
    Has("Turned off: bg:529, sound")
    Click(w, ask.no, "Close")
    check(not ask.room:IsVisible(), "closed")
    Click(w, Parts(w).report, "Report a problem")
    w.fire("GLOBAL_MOUSE_DOWN", "LeftButton")
    w.pass(0.1)
    check(not field:HasFocus(), "a click elsewhere")
    w.env.KinetixPVPForeverFrame.scripts.OnKeyDown(w.env.KinetixPVPForeverFrame, "ESCAPE")
    check(not ask.room:IsVisible() and w.env.KinetixPVPForeverFrame.shown, "closed by Escape then too")
    -- The question of the macros has its two answers after it.
    Page(w, "macros")
    Click(w, w.ns.Macros.Parts().all, "Replace all")
    check(ask.yes.shown and ask.no.shown and not ask.copied:IsVisible() and ask.no.text.text == "Cancel", "a question again")
end
do
    local w = Enter("settings", nil, { mac = true })
    Click(w, Parts(w).report, "Report a problem")
    check(w.ns.Ask.Parts().plate.note.text:find("Press Cmd+C", 1, true) and w.ns.Ask.Parts().copied.field:GetText():find("enUS, Mac\n", 1, true),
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
    local Draw = w.ns.Settings.Draw
    local function Break(number)
        w.ns.Settings.Draw = function() error("broken " .. number) end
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
    w.ns.Settings.Draw, w.caught = Draw, nil
    w.ns.Redraw()
    Click(w, Parts(w).report, "Report a problem")
    local words = w.ns.Ask.Parts().copied.field:GetText()
    check(words:find("Errors: 5\n1x, last %d%d%d%d%-%d%d%-%d%d %d%d:%d%d: [^\n]*broken 6\n[^\n]*Made.lua"), "the latest first, and where it was")
    check(words:find("2x, last", 1, true), "how often")
    local next = Again(w, "settings")
    same(#next.ns.Errors(), 5, "still kept at the next login")
    local saved, shared = next.saved()
    shared.errors.version = "0.11.0"
    same(#New({ saved = saved, shared = shared }).ns.Errors(), 0, "those of an earlier version are not")
end

------------------------------------------------------------------ the profiles

local function Chip(w, name)
    for _, chip in ipairs(Parts(w).names) do if chip.shown and chip.profile == name then return chip end end
end
local function Switch(w, name)
    Page(w, "settings")
    Click(w, Chip(w, name), "the profile " .. name)
end

-- The whole way: PVP begins as everything is, what is changed in it stays in it, and so does PVE.
do
    local w = Enter("settings", { keys = KEYS, bars = Spells({ [73] = 100, [74] = 1715, [97] = 20252 }) })
    same(Read.Profiles(w), "[PVE], PVP, +", "two to begin with, in the first one")
    same(Shows(w, Chip(w, "PVE")), "PVE | In use: what you change here and on your action bars goes into it. | Click: "
        .. "rename",
        "the one in use")
    same(Shows(w, Chip(w, "PVP")), "PVP | Its game settings. Your action bars stay as they are and go into it. | Click: use it."
        .. " Right-click: rename", "another one, never used")
    same(Shows(w, Parts(w).plus), "New profile | A copy of your game settings and action bars as they are now.", "a new one")
    local heard = #w.sounds
    Click(w, Chip(w, "PVE"), "the one in use")
    same(Read.Profiles(w) .. w.moves .. #w.changed .. #w.sounds - heard, "|PVE|, PVP, +000", "in use already: a field for its name")
    w.write(Parts(w).field, "ESCAPE")
    w.pass(0.1)
    same(Read.Profiles(w), "[PVE], PVP, +", "and left as it was")
    Switch(w, "PVP")
    same(Read.Profiles(w) .. w.moves .. #w.changed, "PVE, [PVP], +00", "switched, and everything as it was")
    Click(w, Parts(w).button, "all settings on")
    Page(w, "macros")
    Replace(w)
    Put(w, 75, { "spell", 1680 })
    local PVE, PVP = "73 Charge, 74 Hamstring, 97 Intercept", "73 [Charge], 74 [Hamstring], 75 Whirlwind, 97 [Intercept]"
    same(Bars(w), PVP, "the bars in PVP")

    Switch(w, "PVE")
    same(Bars(w) .. "; " .. Ticks(w), PVE .. "; " .. FRESH, "PVE as it was left")
    same(Shows(w, Chip(w, "PVP")), "PVP | Its game settings, and your action bars as you left them in it. | Click: use it."
        .. " Right-click: rename", "one he has been in")
    Page(w, "macros")
    same(Two(w), "Replace all", "nothing to undo there")
    Switch(w, "PVP")
    same(Bars(w) .. "; " .. Ticks(w), PVP .. "; " .. ALL, "PVP as it was left")
    Page(w, "macros")
    same(Two(w), "Undo Replace all", "the one he put there himself has a macro too")
    Put(w, 75, nil)
    w.pass(0.1)
    same(Two(w), "Undo", "and the others to undo")

    -- The next day he is in the one he left, and the other one is as it was.
    w = Again(w, "settings", nil, 80000)
    same(Read.Profiles(w) .. Bars(w) .. w.moves .. #w.changed, "PVE, [PVP], +73 [Charge], 74 [Hamstring], 97 [Intercept]00",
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
    Click(w, Chip(w, "PVP"), "PVP")
    same(Read.Profiles(w) .. table.concat(w.errors) .. #w.blocked, "[PVE], PVP, +" .. RED .. "0", "not in a fight")
    w.env.ERR_NOT_IN_COMBAT = nil
    Click(w, Chip(w, "PVP"), "PVP")
    same(w.errors[2], "You can't do that in combat.", "in words of its own")
    w.peace()
    w.game.secret = true
    Click(w, Chip(w, "PVP"), "PVP")
    same(Read.Profiles(w) .. #w.errors, "[PVE], PVP, +3", "nor while the bars are kept from it")
    same(w.errors[3], "The game doesn't let addons change your action bars right now.", "and why")
    w.game.secret = nil
    Click(w, Chip(w, "PVP"), "PVP")
    same(Read.Profiles(w), "PVE, [PVP], +", "then it is")
end

-- A new one: its name is written in the place of the plus.
do
    local w = Enter("settings", { bars = Spells({ [73] = 100, [99] = 1680 }) })
    local function Name(words, key)
        Click(w, Parts(w).plus, "the plus")
        same(Parts(w).field.shown and Parts(w).field:HasFocus() and not Parts(w).plus.shown, true, "a field in its place")
        w.write(Parts(w).field, words)
        local said = Read.Profiles(w)
        w.write(Parts(w).field, key)
        w.pass(0.1)
        return said
    end
    Switch(w, "PVP")
    Click(w, Row(w, "Swing timer"), "a setting")
    same(Name("  Arena ", "ENTER"), "PVE, [PVP], |  Arena |", "while it is written")
    same(Read.Profiles(w), "PVE, PVP, [Arena], +", "there, and in use")
    same(Holds(w, "showSwingTimer") .. Bars(w), "173 Charge, 99 Whirlwind", "with everything as it was")
    Click(w, Row(w, "Swing timer"), "the setting")
    Put(w, 73, nil)
    Switch(w, "PVP")
    same(Holds(w, "showSwingTimer") .. Bars(w), "173 Charge, 99 Whirlwind", "and none of it in the one it was made from")
    Switch(w, "Arena")
    same(Holds(w, "showSwingTimer") .. Bars(w), "099 Whirlwind", "but in its own")
    same(Read.Profiles(w), "PVE, PVP, [Arena], +", "three")

    -- Not made: without a name, with one there is, with Escape, with a click elsewhere, or closed with the window.
    Name("   ", "ENTER")
    same(Read.Profiles(w) .. #w.errors, "PVE, PVP, [Arena], +0", "without a name")
    Click(w, Parts(w).plus, "the plus")
    w.write(Parts(w).field, "pvp")
    w.write(Parts(w).field, "ENTER")
    same(Read.Profiles(w) .. ": " .. table.concat(w.errors), "PVE, PVP, [Arena], |pvp!|: There is a profile with that name.",
        "a name there is, in whatever letters: it waits for another")
    w.write(Parts(w).field, "ESCAPE")
    local f = w.env.KinetixPVPForeverFrame
    -- The window hears of the same press, should the game tell it.
    f.scripts.OnKeyDown(f, "ESCAPE")
    check(f.shown, "Escape closes the field alone")
    w.pass(0.1)
    same(Read.Profiles(w) .. Parts(w).field:GetText(), "PVE, PVP, [Arena], +", "and nothing made")
    Click(w, Parts(w).plus, "the plus")
    w.write(Parts(w).field, "Raid")
    f.scripts.OnKeyDown(f, "A")
    check(f.shown and f.passing ~= false, "letters are the field's")
    w.point(Parts(w).field)
    w.fire("GLOBAL_MOUSE_DOWN", "LeftButton")
    same(Read.Profiles(w), "PVE, PVP, [Arena], |Raid|", "a click in it")
    w.point(nil)
    Click(w, Row(w, "Swing timer"), "a setting")
    w.pass(0.1)
    same(Read.Profiles(w) .. Holds(w, "showSwingTimer"), "PVE, PVP, [Arena], +1", "a click elsewhere closes it, and does what it does")
    for _, How in ipairs({ function() Page(w, "macros") Page(w, "settings") end,
        function() w.ns.Toggle() w.ns.Toggle() Page(w, "settings") end, function() Parts(w).field:ClearFocus() end }) do
        Click(w, Parts(w).plus, "the plus")
        w.write(Parts(w).field, "Raid")
        How()
        w.pass(0.1)
        same(Read.Profiles(w) .. Parts(w).field:GetText(), "PVE, PVP, [Arena], +", "left unfinished")
    end
    f.scripts.OnKeyDown(f, "ESCAPE")
    check(not f.shown, "then Escape closes the window again")
    w.ns.Toggle()
    Page(w, "settings")

    -- So many letters, and so many names, as there is room for in four lines, over the settings and beside the addon's own: one
    -- too long for what is left of them is red, and waits.
    local WIDEST = ("W"):rep(12)
    local function Within(what)
        local at, end_, lines = Places(w), w.ns.Settings.Parts().addon.points[1][4], {}
        for _, piece in ipairs({ Parts(w).plus, Parts(w).field, table.unpack(Parts(w).names) }) do
            if piece.shown then
                local its = at.Rect(piece)
                lines[math.floor((its[2] + its[4]) / 2 + 0.5)] = true
                check(its[1] >= w.ns.Look.LEFT and its[3] <= end_, what .. ": within its column")
                for _, head in ipairs(Parts(w).heads) do
                    local under = at.Rect(head)
                    check(not head.shown or under[1] >= its[3] or under[3] <= its[1] or under[2] >= (its[2] + its[4]) / 2 + 8,
                        what .. ": over the settings, " .. head.text)
                end
            end
        end
        -- Nor does the field a name is written in stand on the light under the profile in use.
        for _, name in ipairs(Parts(w).field.shown and Parts(w).names or {}) do
            for _, light in ipairs(name.shown and name.line or {}) do
                local its, under = at.Rect(Parts(w).field), at.Rect(light)
                check(not light.shown or its[1] >= under[3] or its[3] <= under[1] or its[2] >= under[4] or its[4] <= under[2],
                    what .. ": the field beside the light under " .. name.text.text)
            end
        end
        local many = 0
        for _ in pairs(lines) do many = many + 1 end
        return many
    end
    Click(w, Parts(w).plus, "the plus")
    w.write(Parts(w).field, WIDEST .. "WW")
    same(Parts(w).field:GetText(), WIDEST, "twelve letters at most")
    same(Stands(w, "the field"), "", "nothing cut")
    Within("the field")
    w.write(Parts(w).field, "ENTER")
    w.pass(0.1)
    same(Read.Profiles(w) .. " " .. Within("the longest"), "PVE, PVP, Arena, [" .. WIDEST .. "], + 4", "the longest there can be: in four lines")
    same(Stands(w, "the longest"), "", "whole")
    Click(w, Parts(w).plus, "the plus")
    w.write(Parts(w).field, "MMMMMMMMMMMM")
    same(Read.Profiles(w), "PVE, PVP, Arena, [" .. WIDEST .. "], |MMMMMMMMMMMM!|", "too long for what is left of the lines: red")
    local errors = #w.errors
    w.write(Parts(w).field, "ENTER")
    same(table.concat(w.errors, " / ", errors + 1), "There is no room for a name that long.", "and why")
    same(Read.Profiles(w), "PVE, PVP, Arena, [" .. WIDEST .. "], |MMMMMMMMMMMM!|", "it waits")
    Parts(w).field:HighlightText()
    w.write(Parts(w).field, "Battleground")
    same(Read.Profiles(w), "PVE, PVP, Arena, [" .. WIDEST .. "], |Battleground|", "one that fits")
    Within("one that fits")
    w.write(Parts(w).field, "ENTER")
    w.pass(0.1)
    local FULL = "PVE, PVP, Arena, " .. WIDEST .. ", [Battleground], (+)"
    same(Read.Profiles(w) .. " " .. Within("a long name"), FULL .. " 4", "no room for one more")
    same(Stands(w, "a long name"), "", "nothing cut")
    same(Shows(w, Chip(w, "Battleground")):match("^%S+"), "Battleground", "its name on the stage")
    -- A name written longer: those after it further down while it is, and still in their place. Too long for the lines, the
    -- name waits red.
    w.click(Chip(w, "PVE"), "RightButton")
    w.write(Parts(w).field, "MMMMMMMMMMMM")
    same(Read.Profiles(w), "|MMMMMMMMMMMM!|, PVP, Arena, " .. WIDEST .. ", [Battleground], (+)", "the first one written longer")
    same(Stands(w, "the first one written longer"), "", "nothing cut")
    Within("the first one written longer")
    errors = #w.errors
    w.write(Parts(w).field, "ENTER")
    same(table.concat(w.errors, " / ", errors + 1), "There is no room for a name that long.", "and why")
    w.write(Parts(w).field, "ESCAPE")
    w.pass(0.1)
    same(Read.Profiles(w), FULL, "as it was")
    same(Stands(w, "as it was"), "", "nothing cut")
    -- Room again after that: the field is there anew, with nothing in it.
    Switch(w, "PVE")
    for _, name in ipairs({ "PVP", "Battleground", WIDEST }) do
        w.point(Chip(w, name))
        w.point(Chip(w, name).cross)
        Click(w, Chip(w, name).cross, "the cross")
        Click(w, w.ns.Ask.Parts().yes, "Delete")
        w.point(nil)
        w.pass(0.1)
    end
    Click(w, Parts(w).plus, "the plus")
    same(Read.Profiles(w), "[PVE], Arena, ||", "an empty field")
end

-- Between two that are the same nothing is changed, neither on the bars nor of the settings; what one does not know is left.
-- A click on the one in use does nothing at all, in a fight either.
do
    local w = Enter("settings", { bars = Spells({ [73] = 100, [61] = 1715 }) })
    local many = #w.sounds
    for _, name in ipairs({ "PVP", "PVE", "PVP" }) do Switch(w, name) end
    same(w.moves .. " " .. #w.changed .. " " .. #w.sounds - many, "0 0 3", "nothing changed, a sound each")
    w.fight()
    Switch(w, "PVP")
    same(#w.errors + #w.sounds - many, 3, "the one in use")
    w.peace()
    Click(w, Row(w, "Swing timer"), "a setting")
    w.ns.db.profiles[1].settings.showSwingTimer = nil
    Switch(w, "PVE")
    same(Holds(w, "showSwingTimer") .. #w.blocked, "10", "one that PVE has nothing of")
    -- Asked for what there is not.
    local P = w.ns.Profiles
    P.Switch("none")
    P.Drop("none")
    P.Drop("PVE")
    same(tostring(P.Add("  ")) .. Read.Profiles(w), "false[PVE], PVP, +", "nothing comes of it")
    w.fight()
    many = #w.errors
    same(tostring(P.Add("Raid")) .. #w.ns.db.profiles .. #w.errors - many, "false21", "none made in a fight")
end

-- Where there is no room for one more the plus is gray, and says why; what was written last is gone.
do
    local w, many = Enter("settings"), 0
    while Parts(w).plus.room and many < 12 do
        many = many + 1
        Click(w, Parts(w).plus, "the plus")
        w.write(Parts(w).field, "P" .. many)
        w.write(Parts(w).field, "ENTER")
        w.pass(0.1)
    end
    check(many > 1 and many < 12 and not Parts(w).field.shown, "no more room")
    same(Stands(w, "as many as there is room for"), "", "nothing cut")
    same(Read.Profiles(w):match("%S+$"), "(+)", "the plus gray")
    same(Shows(w, Parts(w).plus), "New profile | There is no room for another one.", "and why")
    Click(w, Parts(w).plus, "the gray plus")
    same(tostring(Parts(w).field.shown), "false", "no field for it")
    w.ns.Profiles.Drop("P1")
    Click(w, Parts(w).plus, "the plus again")
    same(Parts(w).field:GetText(), "", "nothing left of the last one")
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
            Click(w, Parts(w).plus, "the plus")
            w.write(Parts(w).field, name)
            w.write(Parts(w).field, "ENTER")
            w.pass(0.1)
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
    Click(w, Parts(w).plus, "the plus")
    w.write(Parts(w).field, "PVP")
    w.write(Parts(w).field, "ENTER")
    w.pass(0.1)
    same(Read.Profiles(w) .. Bars(w), "PVE, [PVP], +73 [Charge], 74 [Hamstring]", "with everything as it is now")
    Switch(w, "PVE")
    w.ns.Profiles.Drop("PVP")
    same(tostring(Char(w).profiles.PVP), "nil", "nothing left of it")
end

-- One less: the cross asks first, over the page; Cancel and Escape leave it as it is.
do
    local w = Enter("settings", { bars = Spells({ [73] = 100 }) })
    local f = w.env.KinetixPVPForeverFrame
    local function Over(piece)
        w.point(piece)
        w.pass(0.1)
        return Read.Profiles(w)
    end
    local function Cross(name)
        Over(Chip(w, name))
        Over(Chip(w, name).cross)
        Click(w, Chip(w, name).cross, "the cross of " .. name)
        w.point(nil)
    end
    same(Over(Chip(w, "PVE")), "[PVE], PVP, +", "none for the one in use")
    same(Over(Chip(w, "PVP")), "[PVE], PVP x, +", "a cross under the pointer")
    same(Over(Chip(w, "PVP").cross) .. " " .. Read.Told(w), "[PVE], PVP x, + Delete PVP | Its game settings and action bars are forgotten for all "
        .. "your characters.", "what it does, on the stage")
    check(not w.tooltip.shown, "and no tooltip")
    Cross("PVP")
    same(Read.Asked(w), "Delete the profile PVP? |  | Its game settings and action bars are forgotten for all your characters."
        .. " | Delete, Cancel", "it asks")
    same(Stands(w, "the question"), "", "nothing cut")
    Click(w, w.ns.Ask.Parts().no, "Cancel")
    same(Read.Asked(w) .. Read.Profiles(w) .. #w.ns.db.profiles, "[PVE], PVP, +2", "Cancel: nothing done")
    Cross("PVP")
    f.scripts.OnKeyDown(f, "ESCAPE")
    same(Read.Asked(w) .. #w.ns.db.profiles .. tostring(f.shown), "2true", "Escape is Cancel, and the window stays")
    Cross("PVP")
    Click(w, w.ns.Ask.Parts().yes, "Delete")
    w.pass(0.1)
    same(Read.Asked(w) .. Read.Profiles(w) .. Bars(w), "[PVE], +73 Charge", "gone, and the bars as they are")
    same(Over(Chip(w, "PVE")), "[PVE], +", "the last one, without a cross")
    w.point(nil)
    w = Again(w, "settings")
    same(Read.Profiles(w), "[PVE], +", "kept")
    -- A name that comes back begins anew.
    Put(w, 74, { "spell", 1715 })
    Click(w, Parts(w).plus, "the plus")
    w.write(Parts(w).field, "PVP")
    w.write(Parts(w).field, "ENTER")
    w.pass(0.1)
    same(Read.Profiles(w) .. Bars(w), "PVE, [PVP], +73 Charge, 74 Hamstring", "with everything as it is now")
end

-- Another name: a right-click on one writes its name anew in its place, all of it marked. Enter gives it the name; a name
-- another one has turns the field red, and it waits; nothing at all, or Escape, leave it as it was.
do
    local w = Enter("settings", { bars = Spells({ [73] = 100 }) })
    local field = Parts(w).field
    local function Right(name)
        check(w.click(Chip(w, name), "RightButton"), "a right-click on " .. name)
        w.pass(0.1)
    end
    local function Write(words, key)
        w.write(field, words)
        local said = Read.Profiles(w)
        w.write(field, key)
        w.pass(0.1)
        return said
    end
    same(table.concat(Chip(w, "PVP").clicks, " "), "LeftButtonUp RightButtonUp", "both buttons")
    Right("PVP")
    same(Read.Profiles(w) .. " " .. tostring(field:HasFocus()) .. " " .. tostring(field.marked), "[PVE], |PVP|, + true PVP",
        "written anew in its place, all of it marked")
    same(Stands(w, "a name written anew"), "", "nothing cut")
    same(Write("pve", "ENTER"), "[PVE], |pve!|, +", "a name there is, in whatever letters: red")
    same(Read.Profiles(w) .. ": " .. w.errors[#w.errors], "[PVE], |pve!|, +: There is a profile with that name.", "it waits")
    w.write(field, "ESCAPE")
    w.pass(0.1)
    same(Read.Profiles(w) .. " " .. w.ns.db.profiles[2].name, "[PVE], PVP, + PVP", "Escape: as it was")
    Right("PVP")
    same(Write("Arena", "ENTER"), "[PVE], |Arena|, +", "another name, in the usual color")
    same(Read.Profiles(w) .. " " .. w.ns.db.profiles[2].name, "[PVE], Arena, + Arena", "renamed")
    -- In other capitals; the one in use; nothing at all; the sign the game's codes begin with.
    Right("Arena")
    Write("ARENA", "ENTER")
    Right("PVE")
    Write("Raid", "ENTER")
    same(Read.Profiles(w) .. " " .. w.ns.Profiles.Used(), "[Raid], ARENA, + Raid", "in capitals, and the one in use")
    Right("ARENA")
    Write("   ", "ENTER")
    same(Read.Profiles(w), "[Raid], ARENA, +", "nothing at all: as it was")
    Right("ARENA")
    Write("Du|el", "ENTER")
    same(Read.Profiles(w), "[Raid], Duel, +", "without the sign")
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
    local function Add(on, name)
        Click(on, Parts(on).plus, "the plus")
        on.write(Parts(on).field, name)
        on.write(Parts(on).field, "ENTER")
        on.pass(0.1)
    end
    Switch(w, "PVP")
    Put(w, 74, { "spell", 1715 })
    Add(w, "Raid")
    Put(w, 75, { "spell", 1680 })
    Switch(w, "PVP")
    local one, both = w.logout()
    local other = Enter("settings", { class = "MAGE", bars = Spells({ [1] = 118 }) }, { shared = both })
    local function Rename(name, new)
        check(other.click(Chip(other, name), "RightButton"), "a right-click on " .. name)
        other.write(Parts(other).field, new)
        other.write(Parts(other).field, "ENTER")
        other.pass(0.1)
    end
    Rename("PVP", "Arena")
    Rename("Arena", "Alterac")
    other.ns.Profiles.Drop("Raid")
    Rename("PVE", "Raid")
    same(Read.Profiles(other), "Raid, [Alterac], +", "on the other one")
    local two
    two, both = other.logout()
    w = Enter("settings", { bars = w.game.bars }, { saved = one, shared = both })
    same(Read.Profiles(w) .. " " .. Bars(w) .. " " .. tostring(table.concat(w.said, " / "):find("You're in")),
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
    Char(w).tab = "settings"
    w.ns.Toggle()
    w.peace()
    Click(w, Chip(w, "PVP"), "PVP")
    same(Read.Profiles(w) .. " " .. w.ns.Profiles.Used() .. #w.errors, "PVE, [PVP], + PVE0", "picked, not yet done")
    Page(w, "macros")
    same(Two(w), "-", "Replace all waits")
    w.pass(2)
    Page(w, "settings")
    same(Read.Profiles(w) .. " " .. w.ns.Profiles.Used(), "PVE, [PVP], + PVP", "done")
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
    same(Read.Profiles(other) .. Bars(other) .. #other.changed, "PVE, [PVP], +1 Polymorph0", "another character")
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
    w.ns.Swap.Back()
    w.ns.Swap.All()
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
    Char(w).tab = "settings"
    w.ns.Toggle()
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
    same(Read.Profiles(after) .. Bars(after) .. Holds(after, "showSwingTimer"), "PVE, [PVP], +73 [Charge], 74 [Hamstring], 75 Whirlwind1",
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
    same(Read.Profiles(after) .. #after.said, "[PVE], PVP, +0", "as near to either: nothing said")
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
    local ONE, TWO = { name = "One", icon = 1, body = "/dance" }, { name = "Two", icon = 1, body = "/sit" }
    local function Left(how)
        local w = Enter("settings", { bars = Spells({ [73] = 100, [74] = 1715 }), macros = { general = { ONE, TWO }, own = {} } })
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
        Put(w, 61, { "macro", TWO })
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
        Click(w, Chip(w, "PVP"), "PVP")
        same(Read.Profiles(w) .. Ticks(w), "PVE, [PVP], +", "the profiles' names")
        same(Mine(w), (OWN_ALL:gsub("%[(%a+)%], ", { Warsong = "[Warsong Gulch], ", Arathi = "[Arathi Basin], ",
            Alterac = "[Alterac Valley], ", Darkspear = "[Darkspear Islands], " })), "and the addon's own, the battlegrounds by "
            .. "their whole names, as nothing tells in which language it is")
        check(#Read.Told(w) > 20, "something explained: " .. Read.Told(w))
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
        Char(w).tab = "settings"
        w.ns.Toggle()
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
            if its[2] ~= "nameplateCastBarDisplay" then w.env.C_CVar.SetCVar(its[2], its[R(3, 4)]) end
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
            if Parts(w).plus.room and not there then
                local from, all = Places_(), Settings(ACCOUNT)
                Keep()
                w.click(Parts(w).plus)
                w.write(Parts(w).field, name)
                w.write(Parts(w).field, "ENTER")
                w.pass(0.1)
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
                local chip, from = Chip(w, name), Places_()
                w.point(chip)
                w.point(chip.cross)
                w.click(chip.cross)
                w.click(w.ns.Ask.Parts().yes)
                w.point(nil)
                w.pass(0.1)
                table.remove(names, n)
                -- What the other character has under that name stays with him, till he knows it is gone.
                common[name], who.kept[name], ids[name] = nil, nil, nil
                wrong = Chip(w, name) and "still there" or Wrong(from, "deleted")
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
                w.click(Chip(w, name), "RightButton")
                w.write(Parts(w).field, new)
                w.write(Parts(w).field, "ENTER")
                w.pass(0.1)
                names[n], common[new], common[name], ids[new], ids[name] = new, common[name], nil, ids[name], nil
                who.kept[new], who.kept[name] = who.kept[name], nil
                if last == name then last = new end
                if who.used == name then who.used = new end
                wrong = Wrong(from, "renamed") or not Chip(w, new) and "not renamed" or Chip(w, name) and "the old name still there"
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
                    -- (A click on the one that is lit is about its name.)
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

------------------------------------------------------------------ how it looks

do
    local shape = dofile("tests/shape.lua")()
    local w = Enter("settings", { bars = Spells({ [73] = 100, [74] = 1715, [61] = 18499 }), keys = KEYS })
    w.watch(1)
    shape.Add("the settings", w)
    Click(w, Parts(w).plus, "the plus")
    w.write(Parts(w).field, "Arena")
    shape.Add("a name being written", w)
    w.write(Parts(w).field, "ENTER")
    w.pass(0.1)
    Click(w, Parts(w).button, "the button")
    w.point(Chip(w, "PVP"))
    w.point(Chip(w, "PVP").cross)
    Click(w, Chip(w, "PVP").cross, "the cross")
    shape.Add("all on, and the question before one is deleted", w)
    Click(w, w.ns.Ask.Parts().no, "Cancel")
    w.point(nil)
    w.click(Chip(w, "Arena"), "RightButton")
    w.write(Parts(w).field, "pvp")
    shape.Add("a name written anew, one there is", w)
    w.write(Parts(w).field, "ESCAPE")
    -- As much as there may be: four lines of profiles, a community, a newer version, and one with two notes explained.
    w = Enter("settings", { clubs = { { id = 9107, name = "Bonebreakers", members = {} } } })
    w.fire("INITIAL_CLUBS_LOADED")
    for _, name in ipairs({ "Arena", ("W"):rep(12), "Battleground" }) do
        Click(w, Parts(w).plus, "the plus")
        w.write(Parts(w).field, name)
        w.write(Parts(w).field, "ENTER")
        w.pass(0.1)
    end
    w.ns.Release.Newest = function() return "10.10.10" end
    w.ns.Redraw()
    w.point(Row(w, "Loss of control"))
    w.point(nil)
    w.watch(1)
    shape.Add("as much as there may be", w)
    -- One of the addon's own boxes off; and a report, of a log with some of everything in it.
    w = dofile("tests/scenes.lua").week(addonDir, { game = { name = "Grimtusk" } })
    Char(w).tab = "settings"
    w.ns.Toggle()
    Click(w, Own(w, "Sound"), "a box")
    w.watch(1)
    shape.Add("the sound off", w)
    local kept = w.env.KinetixPVPForeverDB.errors
    kept[1], kept[2] = { words = "broken", at = w.server, many = 2, from = "Made.lua:1" }, { words = "torn", at = w.server, many = 1 }
    Click(w, Parts(w).report, "Report a problem")
    shape.Add("a report", w)
    w.env.GetBuildInfo, w.env.GetPhysicalScreenSize = function() error("none") end, function() error("none") end
    w.ns.Game.Rank = function() end
    for _, words in ipairs(EXPLAINED) do shape.Say("explained: " .. words) end
    shape.Say(w.ns.Report.Words():match("\n(.-)\nTurned"):gsub("\n", " / "):gsub("%d+x%d+ at", "(size) at") .. ": where the game tells nothing")
    shape.Compare(same, "tests/keys_shape.txt", arg[2] == "write")
end

if failed > 0 then
    print(("pvp keys: %d of %d FAILED"):format(failed, count))
    os.exit(1)
end
print(("pvp keys: ok (%d checks)"):format(count))
