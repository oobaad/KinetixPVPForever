-- The character on the stage at the left of KinetixPVPForever's window: where each page has him stand, and how, the move he
-- makes as it opens, the mount he is seen with, and the page Mount, where one is picked.
-- usage (from the project's folder): lua tests/stage_test.lua KinetixPVPForever [stop]
local addonDir = arg[1] or "KinetixPVPForever"
local Scenes = dofile("tests/scenes.lua")
local Places = dofile("tests/places.lua")
local Read = dofile("tests/read_cards.lua")
local Seen = Read.Seen
local MOUNTS = dofile("tests/mounts.lua")

local count, failed = 0, 0
local function check(ok, what)
    count = count + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. what)
        if arg[2] == "stop" then os.exit(1) end
    end
end
local function same(got, want, what)
    check(got == want, ("%s: got [%s], wanted [%s]"):format(what, tostring(got), tostring(want)))
end

local function Frame(w) return w.env.KinetixPVPForeverFrame end
local function Char(w) return w.env.KinetixPVPForeverChar end
-- A click on a page's word in the menu; the page Mount has none there.
local function Menu(w, key)
    if key == "mount" then return w.ns.Go("mount") end
    Seen(w).Click(w.ns.W.PAGES[key])
end
-- How the last battleground of a log ended; nil: what it says.
local function Ended(w, result)
    local log = Char(w).log
    for i = #log, 1, -1 do
        if log[i].key:find("^bg:") then
            if result then log[i].result = result end
            return log[i].result
        end
    end
end
-- The window open on a page, his last battleground ended so ("left" unless told: nothing for him to make a move for), with
-- a mount: how he is seen with it, and which.
local function Open(page, opt, ended, way, mount)
    local w = Scenes.day(addonDir, opt)
    Ended(w, ended or "left")
    Char(w).way, Char(w).mount = way, mount
    if page == "summary" then w.ns.Toggle() else w.ns.Page(page, "pvp") end
    return w
end
local function Stands(w, what)
    local at = Places(w)
    for _, wrong in ipairs(at.wrong) do check(false, what .. ": " .. wrong) end
    count = count + 1
    return table.concat(at.cut, ", ")
end
-- What an actor was told to do since it was asked last, in order.
local function Did(actor)
    local words = table.concat(actor.does, " ")
    for i = #actor.does, 1, -1 do actor.does[i] = nil end
    return words
end

-- Where a page has him: how far right and down on the floor, and how high he is there. A little further down than that are his
-- feet, in the light. In his scene, whose lower left corner is 40 to the left of the window and 597 down: the height of his
-- feet there, of the top of his head, and how far right he is.
local STAGE = { summary = { 254, 469.5, 319 }, mount = { 254, 469.5, 319 }, people = { 254, 469.5, 319 },
    ranks = { 262, 474, 346 }, career = { 257, 448, 310 }, challenges = { 257, 414, 310 }, gear = { 255, 460, 343 },
    macros = { 250, 393, 282 }, groups = { 262, 478, 329 } }
local function Floor(page)
    local x, y, high = table.unpack(STAGE[page])
    local foot = 597 - y - 0.057 * high
    return foot, foot + high, 40 + x
end

------------------------------------------------------------------ where he stands

do
    local w = Open("summary")
    local scene, grip, he, steed = w.ns.Figure.Scene()
    same(scene.alpha, 0, "not seen before he stands")
    w.watch(1)
    same(scene.alpha, 1, "seen once he does")
    check(scene.scripts.OnUpdate == nil, "and nothing more is done each moment")
    check(tonumber(Char(w).figure:match("(%d+) checks")) <= 3, "after a few looks: " .. Char(w).figure)
    local function Up(height)
        local _, y = scene:Project3DPointTo2D(0, 0, height)
        return y / scene:GetEffectiveScale()
    end
    local function Stood(what, tall, page)
        local foot, head, right = Floor(page or "summary")
        local across = scene:Project3DPointTo2D(0, 0, 0) / scene:GetEffectiveScale()
        check(math.abs(Up(0) - foot) < 0.5 and math.abs(Up(tall) - head) < 0.5 and math.abs(across - right) < 0.5,
            ("%s: feet %.1f, head %.1f, %.1f to the right"):format(what, Up(0), Up(tall), across))
    end
    Stood("he stands on the floor, his head where it belongs", 2.2)
    same(he.model.sheathed == false and he.model.dressed and not he.model.unarmed and he.model.own, true,
        "with all he wears, his weapon in his hand, as he looks")
    same(Did(he) .. " " .. ("%.2f"):format(he.yaw), "0 0.42", "at ease, turned a little")
    check(steed.shown == false and not he.seated, "no mount")
    check(scene.lit and scene.set.SetLightDirection[3] < 0, "in light from above")
    local menu = w.ns.Menu.Parts()
    check(scene.level > menu.behind.level and scene.level < menu.front.level and scene.level < menu.cross.level
        and scene.level < w.ns.Stage.Parts().room.level, "before the menu's ground, under its words and those of the page")
    check(Char(w).figure:find("^foot, height 2%.200, drawn 1%.000, camera [%d.]+ away at [%d.]+, as reckoned, %d checks$") ~= nil,
        "how he came to stand is kept: " .. Char(w).figure)
    check(not scene.mouse, "the mouse goes past his scene, which is larger than he is")
    -- The camera, the light and he himself, as they are set.
    local function Set(name)
        local words = {}
        for i, value in ipairs(scene.set[name]) do words[i] = ("%.3f"):format(value) end
        return table.concat(words, " ")
    end
    same(Set("SetCameraFieldOfView") .. ", " .. Set("SetCameraNearClip") .. ", " .. Set("SetCameraFarClip") .. ", "
        .. Set("SetCameraOrientationByYawPitchRoll"), "0.464, 0.100, 200.000, 3.142 -0.052 0.000", "how the camera sees")
    same(Set("SetLightType") .. ", " .. Set("SetLightDirection") .. ", " .. Set("SetLightAmbientColor") .. ", " .. Set("SetLightDiffuseColor"),
        "0.000, -0.800 0.450 -0.420, 0.560 0.520 0.570, 0.880 0.800 0.700", "how the light falls")
    same(table.concat(he.place, " ") .. " " .. he.blend .. " " .. tostring(he.shown), "0 0 0 1 true",
        "in the middle of the scene, one move passing into the next")
    local p = scene.points[1]
    same(table.concat({ p[4], p[5], scene.width, scene.height }, " "), "-40 -3 569 594", "over the window's left part and as high as that")

    -- What he puts on is seen at once, without his being gone for a moment; not while the window is closed, where it is seen
    -- as it opens; another's clothes are nothing to him.
    local before = he.times
    w.fire("UNIT_MODEL_CHANGED", "player")
    same(he.times .. " " .. scene.alpha, before + 1 .. " 1", "dressed anew, in view all the while")
    w.watch(1)
    Stood("still where he was", 2.2)
    w.fire("UNIT_MODEL_CHANGED", "target")
    same(he.times, before + 1, "not for another's")
    w.ns.Toggle()
    w.fire("UNIT_MODEL_CHANGED", "player")
    same(he.times, before + 1, "nor while the window is closed")
    w.ns.Toggle()
    same(he.times, before + 2, "but as it opens")
    w.watch(1)
    -- Another shape: taller, as a druid's bear or a potion makes him.
    w.game.figure.tall = 3.1
    w.fire("UNIT_MODEL_CHANGED", "player")
    w.watch(1)
    Stood("grown", 3.1)

    -- Dragged to a side he turns with the mouse, to the right to his left, however large the player has made the window; the
    -- window stays where it is. He keeps it through other clothes, and as another page is picked; opened anew he stands as
    -- at first. No other button turns him, and up and down do nothing.
    local function Turned() return ("%.2f"):format(he.yaw) end
    local stood = Frame(w).points[1][4] .. " " .. Frame(w).points[1][5]
    same(Turned(), "0.42", "as he stands at first")
    w.hold(grip, 100, 0)
    same(Turned(), "1.47", "a hundred units to the right")
    w.mouse = { 900, 40 }
    w.watch(1)
    same(Turned(), "1.47", "let go of, the mouse turns him no more")
    w.hold(grip, 0, 300)
    same(Turned(), "1.47", "nothing up or down")
    w.hold(grip, -700, 0)
    same(Turned(), "-5.88", "all the way round and on")
    w.hold(grip, 50, 0, "RightButton")
    same(Turned(), "-5.88", "not by the other button")
    w.scale = 0.5
    w.hold(grip, 50, 0)
    same(Turned(), "-4.83", "in a window half as large, half the way on the screen")
    w.scale = nil
    same(Frame(w).points[1][4] .. " " .. Frame(w).points[1][5] .. " " .. tostring(Frame(w).moving), stood .. " nil", "the window stays")
    -- The whole interface hidden and shown again: turned as he was, in what he has put on meanwhile.
    before = he.times
    w.env.UIParent:Hide()
    w.fire("UNIT_MODEL_CHANGED", "player")
    same(he.times, before, "not while nothing is to be seen")
    w.env.UIParent:Show()
    same(he.times .. " " .. Turned(), before + 1 .. " -4.83", "but as it comes back, and still turned")
    w.fire("UNIT_MODEL_CHANGED", "player")
    Menu(w, "gear")
    w.watch(1)
    same(Turned(), "-4.83", "in other clothes, on another page")
    Stood("turned", 3.1, "gear")
    w.hold(grip, 10, 0, nil, true)
    w.ns.Toggle()
    w.mouse = { 0, 0 }
    w.ns.Toggle()
    w.watch(1)
    same(Turned(), "0.42", "closed while he is held, and opened anew: as at first, let go of")
    -- What the mouse takes hold of lies over him, from his feet to the top of his head, above his scene. What is written on
    -- the stage stands above that: nothing with a tooltip of its own, or to be clicked, is out of the mouse's reach there,
    -- and none of it is over more of him than his feet, whatever page is open.
    check(grip.level > scene.level, "above the scene")
    local function Held(page)
        local foot, head, right = Floor(page)
        local at = Places(w)
        local hold = at.Rect(grip)
        check(math.abs(hold[1] - (right - 40 - 127)) < 0.01 and math.abs(hold[3] - (right - 40 + 127)) < 0.01, "to either side of him on " .. page)
        check(math.abs(hold[2] - math.max(48, 597 - head - 44)) < 0.02 and math.abs(hold[4] - (597 - foot + 8)) < 0.02,
            ("from over his head to his feet on %s: %.1f %.1f"):format(page, hold[2], hold[4]))
        for _, f in ipairs(w.frames) do
            if f ~= grip and at.Inside(f) and f:IsVisible() and (f.Tell or f.kind == "Button") then
                local its = at.Rect(f)
                if its[1] < hold[3] and its[3] > hold[1] and its[2] < hold[4] and its[4] > hold[2] then
                    check(f.level > grip.level and its[2] > hold[4] - 12, ("at his feet, over what holds him, on %s: %.0f %.0f %.0f %.0f"):format(
                        page, its[1], its[2], its[3], its[4]))
                end
            end
        end
    end
    -- Where each page has him: at once, with nothing of him gone for a moment, by the same model, and no second move. The
    -- history shows a place, and the settings themselves: nobody stands there, and nothing takes hold of the mouse.
    for _, page in ipairs({ "gear", "summary", "career", "macros", "settings", "groups", "people", "challenges", "ranks", "summary",
        "history", "gear", "mount", "summary" }) do
        Menu(w, page)
        if page == "settings" or page == "history" then
            w.watch(1)
            check(not scene.shown and not grip.shown, "nobody on the page " .. page)
            same(#Seen(w).Icons(true) >= 0 and he.sheathed, "hand", "his weapon as before")
        else
            check(scene.shown and grip.shown, "he is there on " .. page)
            if page ~= "ranks" then same(scene.alpha, 1, "in view all the while: " .. page) end
            w.watch(1)
            Stood("in his place on the page " .. page, 3.1, page)
            Held(page)
            same(Turned(), "0.42", "turned as before")
        end
    end

    -- Every size there is, the camera's view told across as well as up, the corners told as points, the window made smaller or
    -- larger by the player.
    for _, its in ipairs({ { tall = 1.1 }, { tall = 1.6 }, { tall = 2.0, box = "points" }, { tall = 2.9, wide = true }, { tall = 5.5 },
        { tall = 2.2, loads = 40 }, { tall = 2.1, low = -0.2 }, { tall = 2.1, low = 0.3, box = "points" } }) do
        for _, scale in ipairs({ 1, 0.64, 1.15 }) do
            local one = Scenes.day(addonDir, { game = { figure = { tall = its.tall, loads = its.loads or 3, box = its.box, wide = its.wide,
                low = its.low } } })
            one.scale = scale
            one.ns.Toggle()
            one.watch(3)
            scene = one.ns.Figure.Scene()
            same(scene.alpha, 1, "seen, so tall: " .. its.tall)
            Stood(("%.1f tall at %.2f"):format(its.tall, scale), its.tall)
        end
    end
    -- Where the game tells less he stands as well as can be known, and is seen.
    for _, its in ipairs({ { tall = 2.2, loads = 3, box = "none" }, { tall = 2.2, loads = 3, box = "half" }, { tall = 0.4, loads = 3 },
        { tall = 7, loads = 3 }, { tall = 2.2, loads = 3, mute = true } }) do
        local one = Open("summary", { game = { figure = its } })
        one.watch(1)
        same(one.ns.Figure.Scene().alpha, 1, "seen all the same")
        check(one.ns.Figure.Scene().scripts.OnUpdate == nil, "and left alone")
        check(Char(one).figure:find(its.mute and "^foot, height 2.200" or "^foot, height 2.430"), "as tall as it says, or as most are: "
            .. Char(one).figure)
        same(Char(one).figure:find("not told", 1, true) ~= nil, its.mute == true, "and whether it told is noted")
    end
    -- What it tells of where he is seen makes no sense: the camera is not moved for ever, nor out of the world.
    for _, its in ipairs({ { 156, 166 }, { 166, 156 }, { 0, 3000 }, { 206, 231 }, { 151, 1800 }, { 1000, 1330 }, { -1000, -670 } }) do
        local one = Open("summary", { game = { figure = { tall = 2.4, loads = 3 } } })
        local its_scene = one.ns.Figure.Scene()
        its_scene.Project3DPointTo2D = function(_, _, _, z) return 274, z == 0 and its[1] or its[2], 0.5 end
        one.watch(1)
        local at = its_scene.set.SetCameraPosition
        check(its_scene.alpha == 1 and at[1] > 2 and at[1] < 60 and math.abs(at[2]) < 0.5 and at[3] > -3 and at[3] < 4,
            ("told %d and %d: %d %.2f %.2f %.2f"):format(its[1], its[2], its_scene.alpha, at[1], at[2], at[3]))
        check(its_scene.scripts.OnUpdate == nil, "and left alone")
    end
    -- It never says the same twice: he is seen after a few tries.
    do
        local one = Open("summary")
        local its_scene, turn = one.ns.Figure.Scene(), 0
        local Told = its_scene.Project3DPointTo2D
        its_scene.Project3DPointTo2D = function(...)
            local x, y, depth = Told(...)
            turn = turn + 1
            return x, y + (turn % 4 < 2 and 9 or -9), depth
        end
        one.watch(1)
        same(its_scene.alpha .. " " .. tostring(its_scene.scripts.OnUpdate) .. " " .. Char(one).figure:match("not as reckoned, %d+ checks"),
            "1 nil not as reckoned, 10 checks", "not looked for without an end")
    end
    -- A model that never comes: nothing is seen of him, and nothing fails.
    local none = Open("summary", { game = { figure = { tall = 2.2, loads = 1e9 } } })
    none.watch(2)
    same(none.ns.Figure.Scene().alpha, 0, "no model, nothing seen")
    same(Seen(none).Left(), "Stone Guard | 8,177 honor\n1,135 / 1,650\n6\n515 to Blood Guard, 6 wins", "the rest as ever")

    -- A game without such scenes, and one whose scene fails later: the window stands without him, and says why in its notes.
    w = Open("summary", { noScene = true })
    local a, b = w.ns.Figure.Scene()
    same(tostring(a) .. tostring(b), "nilnil", "no scene")
    same(Seen(w).Left(), "Stone Guard | 8,177 honor\n1,135 / 1,650\n6\n515 to Blood Guard, 6 wins", "the window all the same")
    check(Char(w).figure:find("^none: .*no such kind of frame") ~= nil, "noted: " .. tostring(Char(w).figure))
    w.fire("UNIT_MODEL_CHANGED", "player")
    check(not w.ns.MountButton.Parts().button.shown, "no button for a mount where nobody is to be seen on it")
    for _, page in ipairs({ "gear", "groups", "people", "ranks", "career", "macros", "mount" }) do Menu(w, page) end
    w.ns.Toggle()
    w.ns.Toggle()
    w = Open("summary")
    scene, grip, he = w.ns.Figure.Scene()
    he.SetYaw = function() error("not any more") end
    w.fire("UNIT_MODEL_CHANGED", "player")
    w.watch(1)
    check(not scene.shown and w.ns.Figure.Scene() == nil and Char(w).figure:find("not any more", 1, true), "gone once it fails, and noted")
    check(not grip.shown, "nor does the mouse take hold of anything there")
    w.ns.Toggle()
    w.ns.Toggle()
    w.watch(1)
    check(not scene.shown and scene.scripts.OnUpdate == nil, "and not tried again")
end

-- The shadows on the floor: under him one large and one for each of an orc's boots, one more for anyone else; on a mount
-- those of the mount alone, beside it all of them. They lie at his feet, one behind another from where the light comes.
do
    local function Shadows(w)
        local list = {}
        for _, t in ipairs(w.ns.Backdrop.Shadows()) do
            if t.shown then list[#list + 1] = t end
        end
        return list
    end
    local function Many(game, way)
        local w = Open("summary", { game = game }, nil, way, 12)
        w.watch(1)
        for _, t in ipairs(Shadows(w)) do
            local its = Places(w).Rect(t)
            local x, y = (its[1] + its[3]) / 2, (its[2] + its[4]) / 2
            check(x > 80 and x < 440 and y > 440 and y < 512 and its[3] - its[1] < 420, ("a shadow on the floor: %.0f %.0f"):format(x, y))
        end
        return #Shadows(w)
    end
    same(Many() .. " " .. Many({ race = "Orc", sex = 3 }) .. " " .. Many({ race = "Tauren" }), "3 2 2", "under his feet")
    same(Many(nil, "ride") .. " " .. Many(nil, "beside") .. " " .. Many({ race = "Troll" }, "beside"), "2 5 4", "with a mount")
    -- Without the mount and beside it again each is there as before; where he is gone himself there is none.
    local w = Open("summary", nil, nil, "beside", 12)
    local many = {}
    for _, way in ipairs({ "beside", "foot", "beside" }) do
        Char(w).way = way
        w.ns.Figure.Draw()
        w.watch(1)
        many[#many + 1] = #Shadows(w)
    end
    select(3, w.ns.Figure.Scene()).SetYaw = function() error("not any more") end
    w.fire("UNIT_MODEL_CHANGED", "player")
    w.watch(1)
    same(table.concat(many, " ") .. " " .. #Shadows(w), "5 3 5 0", "as he comes and goes")
end

------------------------------------------------------------------ the move he makes as the window opens

-- Each race's and either sex's: what he does after a game won, or lost, one after the other, how long, and where his weapon
-- is meanwhile; after it he stands, his weapon in his hand again.
do
    local W, L = { 68, 82, 74 }, { 77, 79, 186 }
    local HANDS = { [68] = "hand", [82] = "back", [74] = "back", [77] = "back", [79] = "away", [186] = "back" }
    -- How long the client's own models take, in seconds: an orc's.
    local ORC = { [68] = 2.77, [82] = 2.87, [74] = 3, [77] = 3.67, [79] = 4.73, [186] = 2 }
    for _, race in ipairs({ "Human", "Dwarf", "Gnome", "NightElf", "Orc", "Scourge", "Tauren", "Troll", "Goblin" }) do
        for sex = 2, 3 do
            for result, moves in pairs({ won = W, lost = L }) do
                local w = Open("summary", { game = { race = race, sex = sex } }, result)
                local scene, _, he = w.ns.Figure.Scene()
                for turn = 1, 4 do
                    local move = moves[(turn - 1) % 3 + 1]
                    local what = ("%s %d, %s, %d"):format(race, sex, result, turn)
                    if turn > 1 then
                        w.ns.Toggle()
                        w.ns.Toggle()
                    end
                    same(Did(he) .. " " .. scene.alpha, turn == 1 and "0 0" or "0 1", "first he stands: " .. what)
                    w.watch(0.25)
                    same(Did(he) .. " " .. he.sheathed, move .. " " .. HANDS[move], "what he does: " .. what)
                    local long = 0
                    while long < 8 and #he.does == 0 do
                        w.watch(0.05)
                        long = long + 0.05
                    end
                    check(long > 1.7 and long < 5.2, ("for a while: %s, %.2f"):format(what, long))
                    if race == "Orc" and sex == 2 then
                        check(math.abs(long + 0.15 - ORC[move]) < 0.16, ("as long as it takes: %s, %.2f"):format(what, long))
                    end
                    same(Did(he) .. " " .. he.sheathed, "0 hand", "then he stands: " .. what)
                    w.watch(8)
                    Menu(w, turn % 2 == 0 and "gear" or "career")
                    w.watch(3)
                    -- On the Career he is ready to fight, with nothing in his hand.
                    same(Did(he) .. " " .. he.sheathed, (turn % 2 == 0 and "" or "25") .. " hand",
                        "and that is all, whatever page is picked: " .. what)
                end
                same(Char(w).moves[result], 1, "whose turn it was is kept: " .. race)
            end
        end
    end

    -- How long each takes, in thousandths of a second, as the client's own models have it (moves2.py): a man's, a woman's; and
    -- the jump of those mounts whose own is not two seconds long. What is shorter than two is done over and over.
    local LENGTHS = {
        Human = { { 2500, 2866, 3333, 4333, 4734, 3334 }, { 2334, 2866, 3000, 400, 4533, 2000 } },
        Dwarf = { { 3000, 2866, 3000, 667, 4734, 2000 }, { 2000, 2867, 3300, 1000, 4733, 2000 } },
        Gnome = { { 2000, 2333, 2334, 4100, 3666, 1000 }, { 2000, 2333, 2334, 4100, 3667, 1667 } },
        NightElf = { { 2000, 3000, 2666, 3666, 4000, 1466 }, { 800, 2533, 2067, 2800, 2500, 1666 } },
        Orc = { { 2766, 2867, 3000, 3666, 4733, 2000 }, { 1333, 2867, 3300, 1333, 4333, 1467 } },
        Scourge = { { 2333, 4567, 3400, 534, 4667, 2000 }, { 2000, 2000, 2000, 3000, 3000, 2000 } },
        Tauren = { { 2000, 2866, 2667, 1000, 4667, 2000 }, { 2000, 2867, 3300, 800, 4666, 2000 } },
        Troll = { { 3300, 3167, 2667, 3666, 4667, 1667 }, { 2166, 2500, 2333, 1334, 3333, 2000 } },
    }
    local JUMPS = { [123410] = 2667, [123418] = 2667, [124696] = 3966, [124711] = 3966, [125546] = 2733, [125715] = 4000,
        [7704354] = 3067, [7704356] = 3067, [7704360] = 3833, [7704362] = 3833, [7780798] = 4566, [7935081] = 3966,
        [7958137] = 4566, [125614] = 2000 }
    for race, both in pairs(LENGTHS) do
        for sex = 1, 2 do
            local w = Open("summary", { game = { race = race, sex = sex + 1 } })
            for n, long in ipairs(both[sex]) do
                local result = n < 4 and "won" or "lost"
                Ended(w, result)
                if n % 3 == 1 then Char(w).moves[result] = 0 end
                local its, times = w.ns.Moves.Next(), math.ceil(1.99 / (long / 1000))
                check(math.abs(its.seconds - times * long / 1000) < 0.011 * times, ("%s %d, %d: %.2f, %d of %d"):format(race, sex,
                    its.move, its.seconds, times, long))
            end
            if race == "Orc" then
                for model, long in pairs(JUMPS) do
                    local move, seconds = w.ns.Moves.Mount("won", model)
                    check(move == 94 and math.abs(seconds - long / 1000) < 0.006, ("a mount's, %d: %s"):format(model, seconds))
                end
            end
        end
    end

    -- Nothing after a draw, a game left early, one that goes on, or before any; nor by a game before one of those.
    for _, result in ipairs({ "draw", "left", "none" }) do
        local w = Open("summary", nil, result)
        local _, _, he = w.ns.Figure.Scene()
        w.watch(6)
        same(Did(he) .. " " .. he.sheathed, "0 hand", "he only stands after: " .. result)
    end
    for _, scene in ipairs({ "empty", "odds" }) do
        local w = Scenes[scene](addonDir)
        if scene == "odds" then
            for i = #Char(w).log, 1, -1 do if Char(w).log[i].key:find("^bg:") then table.remove(Char(w).log, i) end end
        end
        w.ns.Toggle()
        local _, _, he = w.ns.Figure.Scene()
        w.watch(6)
        same(Did(he), "0", "no battleground yet: " .. scene)
    end
    -- It is the last battleground that counts, whatever came after it.
    local w = Scenes.day(addonDir)
    Ended(w, "won")
    w.fire("PLAYER_ENTERING_WORLD")
    w.honor(20, 1)
    w.pass(60)
    w.ns.Toggle()
    local _, _, he = w.ns.Figure.Scene()
    w.watch(0.5)
    same(Did(he), "0 68", "a kill in the world later, he still cheers")
    -- Dressed anew in the middle of it he stands, and what was to come after it does not come.
    w.fire("UNIT_MODEL_CHANGED", "player")
    same(Did(he), "0", "dressed anew he stands")
    w.watch(6)
    same(Did(he), "", "and nothing of the move comes later")
    -- Closed before he made it, he makes the next one as the window opens again; dressed in the middle of one without his
    -- weapon he has that in his hand again.
    w = Open("summary", nil, "lost")
    Char(w).moves.lost = 1
    w.ns.Toggle()
    w.ns.Toggle()
    _, _, he = w.ns.Figure.Scene()
    w.watch(0.5)
    same(Did(he):match("%d+$") .. " " .. he.sheathed, "79 away", "on his knees, without his weapon")
    w.fire("UNIT_MODEL_CHANGED", "player")
    w.watch(0.5)
    same(he.sheathed, "hand", "dressed, it is in his hand again")
    -- What is tried on him is there to be looked at: in the middle of a move as well, which ends there.
    w = Open("gear", nil, "lost")
    _, _, he = w.ns.Figure.Scene()
    w.watch(0.5)
    same(Did(he) .. " " .. he.sheathed, "0 77 back", "he cries on the page Gear too")
    Seen(w).Click("Rare set")
    w.watch(6)
    same(Did(he) .. " " .. he.sheathed .. " " .. #he.wears, "0 hand 8", "the whole set on him")
    Seen(w).Click("Take off")
    w.watch(6)
    same(Did(he) .. " " .. he.sheathed .. " " .. #he.wears, "0 hand 0", "taken off again, and no second move")
end

-- Another page picked in the middle of a move: that ends, he goes to his place there, stands as he does there and has his
-- weapon in his hand. He is seen with his mount on the Summary and on the page Mount alone; there it stands still, and he
-- keeps his seat on it.
for _, way in ipairs({ "foot", "beside", "ride" }) do
    for _, page in ipairs({ "history", "career", "gear", "macros", "settings", "ranks", "mount" }) do
        for _, result in ipairs({ "won", "lost" }) do
            local w = Open("summary", nil, result, way ~= "foot" and way or nil, 82)
            Char(w).moves.lost = 1
            w.ns.Toggle()
            w.ns.Toggle()
            local scene, _, he, steed = w.ns.Figure.Scene()
            w.watch(0.5)
            Menu(w, page)
            w.watch(10)
            local what = ("%s, %s, on to %s"):format(way, result, page)
            local nobody, alone = page == "history" or page == "settings", way == "foot" or page ~= "mount"
            check(scene.shown ~= nobody and scene.scripts.OnUpdate == nil, "seen: " .. what)
            if not nobody then
                same(he.animation[1], not alone and way == "ride" and 91 or alone and (page == "career" or page == "macros") and 25 or 0,
                    "how he is there: " .. what)
                same(he.sheathed, not alone and way == "ride" and "back" or "hand", "his weapon: " .. what)
                same(steed.shown and steed.animation[1] or "none", alone and "none" or 0, "the mount stands still: " .. what)
            end
            -- And back on the Summary: as he was, without a second move.
            Did(he)
            Menu(w, "summary")
            w.watch(8)
            same(he.animation[1] .. " " .. he.sheathed .. " " .. (steed.shown and steed.animation[1] or "none") .. " " .. scene.alpha,
                (way == "ride" and "91 back 0" or "0 hand " .. (way == "beside" and "0" or "none")) .. " 1", "and back: " .. what)
        end
    end
end

-- How he stands on each page: at ease, or ready to fight, with what he holds: nothing, a weapon in one hand, in both, a long
-- one in both. With his mount always at ease.
do
    local AXE, SWORD, POLEARM, SHIELD = 272592, 272604, 272602, 272591
    for _, its in ipairs({ { 25 }, { 26, AXE }, { 26, AXE, SHIELD }, { 25, nil, SHIELD }, { 27, SWORD }, { 28, POLEARM } }) do
        local w = Open("summary", { game = { worn = { [16] = its[2], [17] = its[3] } } })
        local _, _, he = w.ns.Figure.Scene()
        w.watch(1)
        for _, page in ipairs({ "career", "history", "macros", "settings", "career", "people", "challenges", "gear", "summary" }) do
            Menu(w, page)
            w.watch(1)
            -- Where nobody stands, he is as he was before.
            if page ~= "history" and page ~= "settings" then
                same(he.animation[1], (page == "career" or page == "macros") and its[1] or 0,
                    ("on the page %s, with %s"):format(page, tostring(its[2])))
            end
        end
    end
    -- What he takes into his hand while the page is open.
    local w = Open("career")
    local _, _, he = w.ns.Figure.Scene()
    w.watch(1)
    w.game.worn = { [16] = SWORD }
    w.fire("UNIT_MODEL_CHANGED", "player")
    w.watch(1)
    same(he.animation[1], 27, "with another weapon")
end

-- The pages about one place show that, and nobody in front of it: a game picked in the history, a battleground, a dungeon,
-- World PVP and the Quests. A window that opens on one of them has him make his move once he comes into view.
do
    local w = Open("summary", nil, "left")
    local scene, grip, he = w.ns.Figure.Scene()
    w.watch(1)
    Did(he)
    local function Nobody(what)
        w.watch(1)
        local shadows = 0
        for _, t in ipairs(w.ns.Backdrop.Shadows()) do shadows = shadows + (t.shown and 1 or 0) end
        same(tostring(scene.shown) .. " " .. tostring(grip.shown) .. " " .. shadows .. " " .. Did(he), "false false 0 ", what)
    end
    for number in ipairs(Char(w).log) do
        w.ns.OpenGame(number)
        Nobody("a game picked, " .. number)
    end
    for _, key in ipairs({ "bg:489", "bg:30", "world", "quest", "run:797" }) do
        w.ns.OpenPlace(key)
        Nobody("on the page of " .. key)
    end
    w.ns.Page("summary", "pvp")
    w.watch(1)
    same(tostring(scene.shown) .. " " .. scene.alpha .. " " .. Did(he), "true 1 0", "back on the Summary, at ease")
    w.ns.Toggle()
    Ended(w, "won")
    w.ns.OpenGame(1)
    Nobody("the window opens on a game")
    w.ns.Page("summary", "pvp")
    w.watch(0.5)
    same(Did(he), "0 68", "he cheers as he comes into view")
    w.watch(6)
    same(Did(he), "0", "once")
    Menu(w, "career")
    Menu(w, "summary")
    w.watch(6)
    same(Did(he):find("%f[%d]%d%d%f[%D]") and "a move" or "none", "a move", "ready to fight on Career, then at ease")
end

-- What is behind all that: his homeland; of a page about one place the painting of that; on the PVE tab the dungeon he was in
-- last. In the minimal view nothing.
do
    local w = Scenes.week(addonDir)
    w.ns.Toggle()
    w.watch(1)
    local Art = w.ns.Art
    local function Behind()
        local parts = w.ns.Backdrop.Parts()
        local painting = parts.painting[1].shown and tostring(parts.painting[1].file) or nil
        check(parts.painting[1].shown == true or not parts.painting[2].shown, "half a painting")
        check(not (parts.land.shown and painting), "one picture alone")
        return parts.land.shown and "his homeland" or painting or "nothing"
    end
    local function Of(key) return tostring(Art.Face(key).file) end
    local menu = { "summary", "ranks", "career", "challenges", "people", "groups", "gear", "macros", "settings" }
    for _, page in ipairs(menu) do
        Menu(w, page)
        same(Behind(), "his homeland", "on the page " .. page)
    end
    local kinds, seen = {}, 0
    for number, entry in ipairs(Char(w).log) do
        local key = entry.key:find("^bg:") and entry.key or entry.key:match("^quest") or entry.key:find("^zone") and "world"
        if key and not kinds[key] then
            kinds[key], seen = true, seen + 1
            w.ns.OpenGame(number)
            same(Behind(), Of(key), "behind a row of " .. key)
        end
    end
    check(seen >= 4, "of every kind: " .. seen)
    for _, key in ipairs({ "bg:489", "bg:529", "bg:30", "bg:2997", "world", "quest" }) do
        w.ns.OpenPlace(key)
        same(Behind(), Of(key), "on the page of " .. key)
    end
    for _, key in ipairs({ "run:797", "run:808", "run:838" }) do
        w.ns.OpenPlace(key)
        same(Behind(), Of(key), "on the page of " .. key)
    end
    -- The other tab, by what he ran last, and before any run.
    w.ns.Page("summary", "pve")
    local runs = Char(w).runs or {}
    same(#runs, 0, "no run in this log")
    same(Behind(), "his homeland", "no dungeon yet")
    for _, minimal in ipairs({ true, false }) do
        w.ns.db.minimal = minimal or nil
        w.ns.Again()
        for _, page in ipairs(menu) do
            w.ns.Page(page, "pvp")
            w.ns.Redraw()
            same(Behind(), minimal and "nothing" or "his homeland", (minimal and "minimal, " or "not minimal, ") .. page)
        end
        w.ns.OpenPlace("bg:489")
        same(Behind(), minimal and "nothing" or Of("bg:489"), minimal and "minimal, a battleground" or "a battleground")
    end
    w = Scenes.runs(addonDir)
    w.ns.Page("summary", "pve")
    runs = Char(w).runs
    local last = w.ns.Dungeons.Of(runs[#runs].map)[1].key
    for _, page in ipairs({ "summary", "career", "challenges", "people", "groups", "gear", "macros", "settings" }) do
        Menu(w, page)
        local parts = w.ns.Backdrop.Parts()
        same(parts.painting[1].shown and tostring(parts.painting[1].file), Of(last), "the dungeon he was in last, on " .. page)
    end
end

------------------------------------------------------------------ the mount with him

local HORDE, ALLIANCE = { 82, 76, 79, 80, 108 }, { 75, 78, 81, 77, 109 }
-- The corners of what stands in the scene, where the made-up game's own camera sees them, from its lower left.
local function Bounds(scene, actor)
    local box = { actor:GetActiveBoundingBox() }
    local its = { math.huge, math.huge, -math.huge, -math.huge }
    local cos, sin = math.cos(actor.yaw), math.sin(actor.yaw)
    for _, a in ipairs({ box[1], box[4] }) do
        for _, b in ipairs({ box[2], box[5] }) do
            for _, c in ipairs({ box[3], box[6] }) do
                local x, y = scene:Project3DPointTo2D(actor.place[1] + (a * cos - b * sin) * actor.size,
                    actor.place[2] + (a * sin + b * cos) * actor.size, actor.place[3] + c * actor.size)
                x, y = x / scene:GetEffectiveScale(), y / scene:GetEffectiveScale()
                its = { math.min(its[1], x), math.min(its[2], y), math.max(its[3], x), math.max(its[4], y) }
            end
        end
    end
    return its
end
-- Where a place on the ground is seen.
local function At(scene, x, y, z)
    local across, up = scene:Project3DPointTo2D(x, y, z or 0)
    return across / scene:GetEffectiveScale(), up / scene:GetEffectiveScale()
end

do
    local known = 0
    for _, its in ipairs({ { "Horde", "Orc", HORDE }, { "Horde", "Tauren", { 76, 12, 79 } }, { "Alliance", "Gnome", ALLIANCE },
        { "Alliance", "NightElf", { 78, 81 } } }) do
        for _, id in ipairs(its[3]) do
            local TALL = ({ Orc = 2.43, Tauren = 2.9, Gnome = 1.2, NightElf = 2.35 })[its[2]]
            for _, way in ipairs({ "ride", "beside" }) do
                local w = Open("summary", { game = { faction = its[1], race = its[2], figure = { tall = TALL, loads = 3 },
                    mounts = { [id] = true } } }, nil, way, id)
                local scene, grip, he, steed = w.ns.Figure.Scene()
                local what = ("%s on %s, %s"):format(its[2], MOUNTS[id][1], way)
                same(scene.alpha, 0, "not seen before both are there: " .. what)
                w.watch(1)
                same(scene.alpha, 1, "seen: " .. what)
                same(steed.shown and steed.model.mount, id, "the mount picked: " .. what)
                same(Did(steed) .. " | " .. Did(he):match("^%d+"), "0 | 0", "both at ease: " .. what)
                same(steed.size .. " " .. ("%.3f"):format(he.size), "1 " .. ("%.3f"):format(1 / MOUNTS[id][5]),
                    "he as much smaller or larger as he is on it: " .. what)
                same(he.seated == steed, way == "ride", "in its saddle, or beside it: " .. what)
                same(he.sheathed, way == "ride" and "back" or "hand", "his weapon: " .. what)
                same(("%.0f %.1f %.0f %.1f"):format(table.unpack(Places(w).Rect(grip))), "59 124.7 449 495.7",
                    "the mouse takes hold of both: " .. what)
                if MOUNTS[id][7] then
                    known = known + 1
                    local b = Bounds(scene, steed)
                    local left, right, top = way == "ride" and 49 or 76, way == "ride" and 551 or 556, way == "ride" and 457 or 474
                    check(b[1] > left and b[3] < right and b[4] < top, ("all of it has room: %s, %.0f to %.0f, %.0f high"):format(what, b[1],
                        b[3], b[4]))
                    check(b[3] - b[1] > 180 and b[4] - b[2] > 180, ("and it is large: %s, %.0f to %.0f"):format(what, b[1], b[3]))
                end
                local _, foot = At(scene, 0, 0)
                check(math.abs(foot - (way == "ride" and 114.3 or 109.3)) < 1, ("on the floor: %s, %.1f"):format(what, foot))
                if way == "beside" then
                    local x, head = At(scene, 0, 0, TALL * he.size)
                    check(head - foot < 319.5 and head - foot > 145, ("he is no larger than alone: %s, %.0f"):format(what, head - foot))
                    check(x > 120 and x < 260, ("at the left of it: %s, %.0f"):format(what, x))
                    check(steed.place[2] > 0, "which stands to the right: " .. what)
                end
                same(Stands(w, what), "", "nothing cut: " .. what)
                check(Char(w).figure:find("^" .. way .. ", height") ~= nil, "noted: " .. Char(w).figure)

                -- Turned, the mount with its rider; beside it he alone.
                local before, mine = steed.yaw, he.yaw
                w.hold(grip, 60, 0)
                same(("%.2f %.2f"):format(steed.yaw - before, he.yaw - mine), way == "ride" and "0.63 0.00" or "0.00 0.63", "turned: " .. what)
                if MOUNTS[id][7] and way == "ride" then
                    for _ = 1, 10 do
                        w.hold(grip, 60, 0)
                        local b = Bounds(scene, steed)
                        check(b[1] > 49 and b[3] < 551 and b[4] < 457, ("it has room however it is turned: %s, %.0f to %.0f"):format(what,
                            b[1], b[3]))
                    end
                end
            end
        end
    end
    check(known > 12, "the corners of most are known: " .. known)

    -- The move: on it the mount makes it for both, beside it each his own; how long, by the mount's model.
    local LONG = { [82] = 2.67, [76] = 3.97, [79] = 2, [12] = 2.67 }
    for id, long in pairs(LONG) do
        for _, way in ipairs({ "ride", "beside" }) do
            local w = Open("summary", nil, "won", way, id)
            local _, _, he, steed = w.ns.Figure.Scene()
            w.watch(0.3)
            same(Did(steed) .. " | " .. Did(he), way == "ride" and "0 94 | 0 seated 91" or "0 94 | 0 68", "won: " .. MOUNTS[id][1] .. " " .. way)
            local took = 0.15
            while took < 8 and #steed.does == 0 do
                w.watch(0.05)
                took = took + 0.05
            end
            check(math.abs(took - long) < 0.2, ("so long: %s, %.2f"):format(MOUNTS[id][1], took))
            w.watch(5)
            same(Did(steed) .. " | " .. Did(he), way == "ride" and "0 | " or "0 | 0", "then they stand: " .. way)
        end
    end
    local w = Open("summary", nil, "lost", "ride", 82)
    local scene, _, he, steed = w.ns.Figure.Scene()
    w.watch(0.3)
    same(Did(steed) .. " | " .. Did(he), "0 14 | 0 seated 91", "lost: it hangs its head")
    w.watch(5)
    same(Did(steed) .. " | " .. Did(he), "0 | ", "and raises it again")

    same(he.kit, 0, "nothing more is done with him")
    local other = Open("summary", { game = { kit = 4711 } }, nil, "ride", 82)
    other.watch(1)
    same(select(3, other.ns.Figure.Scene()).kit, 4711, "but with a mount the journal has more for")

    -- Down from it and up again; what he wears changed while he sits; another one under him.
    w.fire("UNIT_MODEL_CHANGED", "player")
    w.watch(1)
    check(he.seated == steed and scene.alpha == 1, "dressed anew he still sits on it")
    Char(w).way = nil
    w.ns.Figure.Draw()
    w.watch(1)
    check(not he.seated and steed.shown == false, "down from it")
    same(("%.0f"):format(select(2, At(scene, 0, 0, 2.2))), "428", "as large as ever")
    same(he.sheathed, "hand", "his weapon in his hand")
    Char(w).way, Char(w).mount = "beside", 76
    w.ns.Figure.Draw()
    same(scene.alpha, 0, "not seen while the other one comes")
    w.watch(1)
    check(scene.alpha == 1 and steed.model.mount == 76 and not he.seated, "beside another one")

    -- The game tells no measure of the mount, or no scale, or something that makes no sense of it: they are seen all the same.
    for _, its in ipairs({ { scale = "none" }, { scale = 0 }, { box = "none" }, { mute = true } }) do
        for _, way in ipairs({ "ride", "beside" }) do
            local figure = { tall = 2.2, loads = 3 }
            for key, value in pairs(its) do figure[key] = value end
            local one = Open("summary", { game = { figure = figure } }, nil, way, 82)
            one.watch(1)
            local its_scene, _, its_he = one.ns.Figure.Scene()
            same(its_scene.alpha .. " " .. its_he.size, its.scale and "1 1" or "1 " .. 1 / MOUNTS[82][5], "seen all the same: " .. way)
        end
    end
    -- A mount whose model never comes: nothing is seen, and nothing fails.
    local none = Open("summary", nil, nil, "ride", 82)
    select(4, none.ns.Figure.Scene()).IsLoaded = function() return false end
    none.watch(3)
    same(none.ns.Figure.Scene().alpha, 0, "nothing seen")

    -- On every other page he stands by himself, on Gear with what is tried on; off it as he was. On the PVE tab the same.
    for _, side in ipairs({ "pvp", "pve" }) do
        w = Open("summary", nil, nil, "ride", 82)
        w.ns.Page("summary", side)
        scene, _, he, steed = w.ns.Figure.Scene()
        w.watch(1)
        check(he.seated == steed and steed.shown, "on it on the Summary, " .. side)
        for i, page in ipairs({ "gear", "career", "groups", "people", "challenges", "macros", side == "pvp" and "ranks" or "gear" }) do
            Menu(w, page)
            if i == 1 then same(scene.alpha, 0, "not seen before he stands") end
            w.watch(1)
            check(not he.seated and steed.shown == false and scene.alpha == 1, "he stands on his feet on " .. page .. ", " .. side)
        end
        if side == "pvp" then
            Menu(w, "gear")
            Seen(w).Click("Rare set")
            w.watch(1)
            same((he.seated and "mounted " or "") .. #he.wears, "8", "a set on him")
        end
        w.ns.Toggle()
        w.ns.Toggle()
        w.watch(1)
        check(he.seated == steed and steed.shown, "closed on another page and opened again: on Summary, mounted")
        Menu(w, "groups")
        w.watch(1)
        Menu(w, "summary")
        w.watch(1)
        check(he.seated == steed and scene.alpha == 1, "and on it again as he comes back")
    end
end

------------------------------------------------------------------ the page Mount

-- The page in words: at the left whom he is seen with, then the ways, the one in use in brackets, and a line for each group's
-- head and for every two mounts; the lit one in brackets.
local function Lit(w)
    local at, list = Seen(w), {}
    for _, its in pairs(MOUNTS) do
        for n = 1, 2 do
            local ok, piece = pcall(at.Find, its[1], n)
            -- The name at the left is gold as well.
            if ok and at.Rect(piece.r)[1] > 540 and Read.Tone(piece.r) == "ffd27d" then list[its[1]] = true end
        end
    end
    local names = {}
    for name in pairs(list) do names[#names + 1] = name end
    table.sort(names)
    return table.concat(names, ", ")
end
local function Page(w) return Seen(w).Left() .. "\n--\n" .. Seen.Whole(w) .. "\nlit: " .. Lit(w) end
-- The window open on the page Mount, over the Summary.
local function Mount(opt, way, mount)
    local w = Open("summary", opt, nil, way, mount)
    w.ns.Go("mount")
    return w
end
-- The way in use, by its word over the list; and which one of that name it is, where he is seen with it at the left too.
local function Way(w)
    local at, lit = Seen(w), {}
    for _, word in ipairs({ "On foot", "Beside", "Mounted" }) do
        if Read.Tone(at.Find(word).r) == "ffd27d" then lit[#lit + 1] = word end
    end
    return table.concat(lit, " and ")
end
local function Which(w, name)
    local at = Seen(w)
    return at.Rect(at.Find(name).r)[1] < 540 and 2 or 1
end
-- Which item the tooltip is of.
local function ItemOf(w) return w.tooltip.shown and w.tooltip.item and w.tooltip.item.itemID end
-- The pictures in view: { the look, how strong, the scene } each, from the top.
local function Looks(w)
    local list = {}
    for _, f in ipairs(w.frames) do
        if f.actor and f.display and f:IsVisible() then list[#list + 1] = f end
    end
    return list
end
local function Click(w, name)
    Seen.To(w, name)
    Seen(w).Click(name, Which(w, name))
end

do
    local w = Open("career", { game = { mounts = { [12] = true } } })
    local button = w.ns.MountButton.Parts().button
    local _, _, he, steed = w.ns.Figure.Scene()
    w.watch(1)
    -- The button at his bottom right, with the picked one's picture, on both Summary pages, and where he stands as he does
    -- there, as on a history with nothing in it; and nowhere else.
    for _, side in ipairs({ "pve", "pvp" }) do
        for _, page in ipairs({ "history", "career", "gear", "macros", "settings", "groups", "people", "challenges", "summary" }) do
            w.ns.Page(page, side)
            w.watch(0.5)
            same(button:IsVisible() and table.concat(Places(w).Rect(button), " ") or "", (page == "summary" or page == "history"
                and side == "pve") and "404 448 442 486" or "", "the button at his bottom right: " .. page .. ", " .. side)
        end
        check(button.icon.file == MOUNTS[12][3], "with the picture of his mount: " .. side)
    end
    local at = Seen(w)
    same(at.Point(button), "Mount / The mount your character is shown with.", "what it is for")
    w.click(button)
    same(Read.Where(w) .. " " .. Read.Lit(w) .. " " .. tostring(button:IsVisible()), "pvp mount Summary false", "a click opens the page")
    w.watch(1)
    same(Page(w), "‹ Summary\n--\nCollected\nBlack Wolf\nNot collected\nBlack War Wolf | Black War Kodo\nBlack War Raptor | Red Skeletal "
        .. "Warhorse\nFrostwolf Howler\nlit: ", "all he has, and those of PVP he lacks")
    same(Stands(w, "the page"), "", "all has room")
    same(Seen(w).Tips(), "On foot / Your character without a mount.\nBeside / The mount stands next to your character.\nMounted / Your "
        .. "character sits on it.\nCollected / Click one to see your character with it.\nBlack Wolf\nNot collected / PVP mounts you can "
        .. "still get. Click one to try it.\nHorn of the Black War Wolf\nBlack War Kodo\nWhistle of the Black War Raptor\nRed Skeletal "
        .. "Warhorse", "under the pointer")
    Seen(w).Click("‹ Summary")
    same(Read.Where(w) .. " " .. tostring(button:IsVisible()), "pvp summary true", "and back")
    w.click(button)
    Menu(w, "macros")
    same(Read.Where(w), "pvp macros", "another one can be picked from there")
    w.ns.Page("summary", "pvp")
    w.click(button)

    -- A click on one puts him on it; on another, that one under him; the ways over the list.
    Click(w, "Black War Raptor")
    w.watch(1)
    same(Page(w) .. " " .. (he.seated and steed.model.mount or "on foot"), "‹ Summary\nBlack War Raptor\n--\nCollected\nBlack Wolf\nNot "
        .. "collected\nBlack War Wolf | Black War Kodo\nBlack War Raptor | Red Skeletal Warhorse\nFrostwolf Howler\nlit: Black War Raptor 79",
        "on it")
    -- The button's picture, seen on the page under this one.
    local function Pictured()
        Seen(w).Click("‹ Summary")
        local file = button.shown and button.icon.file
        w.click(button)
        return file
    end
    same(Pictured(), MOUNTS[79][3], "and on the button")
    same(Stands(w, "with him on it"), "", "all has room")
    Seen(w).Click("Beside")
    w.watch(1)
    same(Way(w) .. " " .. Lit(w) .. " " .. (he.seated and "on it" or steed.model.mount), "Beside  79", "beside it")
    Click(w, "Black Wolf")
    w.watch(1)
    same(Way(w) .. " " .. Lit(w) .. " " .. (he.seated and "on it" or steed.model.mount), "Beside Black Wolf 12", "beside another")
    Seen(w).Click("On foot")
    w.watch(1)
    same(Seen(w).Left() .. " " .. Way(w) .. " " .. Lit(w) .. tostring(steed.shown), "‹ Summary On foot false", "on foot none is lit")
    same(Pictured(), MOUNTS[12][3], "the button keeps the last one's picture")
    Seen(w).Click("Mounted")
    w.watch(1)
    same(Seen(w).Left():gsub("\n", " / ") .. " " .. Way(w) .. " " .. Lit(w) .. " " .. (he.seated and steed.model.mount or "on foot"),
        "‹ Summary / Black Wolf Mounted Black Wolf 12", "on it again")
    local next = w.again().ready()
    next.ns.Toggle()
    next.watch(1)
    same(select(4, next.ns.Figure.Scene()).model.mount .. " " .. Read.Where(next), "12 pvp summary",
        "the same mount at the next login, the window on Summary")

    -- Each picture shows its own, standing in it, in the light the character stands in.
    local known = 0
    for _, scene in ipairs(Looks(w)) do
        local of
        for id, its in pairs(MOUNTS) do if its[4] == scene.actor.model.look then of = id end end
        check(of ~= nil and scene.alpha == 1 and scene.scripts.OnUpdate == nil, "as it looks, and left alone: " .. tostring(of))
        if MOUNTS[of][7] then
            known = known + 1
            local b = Bounds(scene, scene.actor)
            check(b[1] > -10 and b[3] < scene.width + 10 and b[4] < scene.height * 0.951 and b[2] > 0,
                ("it has room in its tile: %s, %.0f %.0f %.0f %.0f of %.0f"):format(MOUNTS[of][1], b[1], b[2], b[3], b[4], scene.width))
            check(b[3] - b[1] > 60, "and is large in it: " .. MOUNTS[of][1])
        end
    end
    check(known >= 3, "the corners of some are known: " .. known)
    -- The tooltips: of one he has its name; of one he lacks the game's own of the item it is got as.
    same(Seen(w).Tip("Black Wolf", Which(w, "Black Wolf")), "Black Wolf", "his own")
    for _, its in ipairs({ { 82, 18245 }, { 76, 18247 }, { 79, 18246 }, { 80, 18248 }, { 108, 19029 } }) do
        Seen.To(w, MOUNTS[its[1]][1])
        local view = Seen(w)
        view.Point(view.On(MOUNTS[its[1]][1]))
        same(ItemOf(w), its[2], "the item it is got as: " .. MOUNTS[its[1]][1])
        w.point(nil)
    end
    -- One is earned while the page is open.
    w.game.mounts[82] = true
    w.fire("NEW_MOUNT_ADDED", 82)
    w.pass(1)
    same(Page(w), "‹ Summary\nBlack Wolf\n--\nCollected\nBlack War Wolf | Black Wolf\nNot collected\nBlack War Kodo | Black War Raptor\n"
        .. "Red Skeletal Warhorse | Frostwolf Howler\nlit: Black Wolf", "it is his now")

    -- The last of them earned: nothing is left over of the group it was in.
    w = Mount({ game = { mounts = { [76] = true, [79] = true, [80] = true, [108] = true } } })
    same(Page(w), "‹ Summary\n--\nCollected\nBlack War Kodo | Black War Raptor\nFrostwolf Howler | Red Skeletal Warhorse\nNot collected\n"
        .. "Black War Wolf\nlit: ", "one more to earn")
    w.game.mounts[82] = true
    w.fire("NEW_MOUNT_ADDED", 82)
    w.pass(1)
    same(Page(w), "‹ Summary\n--\nBlack War Kodo | Black War Raptor\nBlack War Wolf | Frostwolf Howler\nRed Skeletal Warhorse\nlit: ",
        "all of them his")

    -- The Alliance's; favorites before the rest; those the game hides, or has no look for, are not there.
    w = Mount({ game = { faction = "Alliance", mounts = { [6] = true, [9] = "favorite", [11] = true, [2971] = true, [12] = true },
        hidden = { [12] = true } } })
    same(Page(w), "‹ Summary\n--\nCollected\nBlack Stallion | Brown Horse\nPinto Horse\nNot collected\nBlack War Steed | Black War Ram\n"
        .. "Black War Tiger | Black Battlestrider\nStormpike Battle Charger\nlit: ",
        "the Alliance's, the favorite first, the hidden one and the ball of light left out")
    same(w.ns.MountButton.Parts().button.icon.file, MOUNTS[9][3], "none picked: the first of his")
    for _, its in ipairs({ { 75, 18241 }, { 78, 18244 }, { 81, 18242 }, { 77, 18243 }, { 109, 19030 } }) do
        Seen.To(w, MOUNTS[its[1]][1])
        local view = Seen(w)
        view.Point(view.On(MOUNTS[its[1]][1]))
        same(ItemOf(w), its[2], "the Alliance's item: " .. MOUNTS[its[1]][1])
        w.point(nil)
    end
    w = Mount({ game = { mounts = { [82] = true }, lookless = MOUNTS[82][4] } })
    check(Seen(w).Has("Black War Wolf"), "a look told in the game's other way")
    -- None of his own; a journal that has none at all.
    w = Mount({ game = { mounts = {} } })
    same(Page(w), "‹ Summary\n--\nNot collected\nBlack War Wolf | Black War Kodo\nBlack War Raptor | Red Skeletal Warhorse\nFrostwolf "
        .. "Howler\nlit: ", "none of his own")
    same(w.ns.MountButton.Parts().button.icon.file, MOUNTS[82][3], "the button shows the first of PVP")
    for _, page in ipairs({ "mount", "summary" }) do
        w = page == "mount" and Mount({ game = { journal = false } }, "ride", 82) or Open(page, { game = { journal = false } }, nil, "ride", 82)
        w.watch(1)
        check(not w.ns.MountButton.Parts().button.shown and not select(3, w.ns.Figure.Scene()).seated, "no journal: no button, he on foot")
        same(Stands(w, "no journal"), "", "and nothing wrong")
    end

    -- Many of his own: the list scrolls; only so many pictures as are in view, each the right one.
    local all = {}
    for id, its in pairs(MOUNTS) do if id ~= 2971 and id ~= 82 then all[id] = its[1]:find("a") and "favorite" or true end end
    w = Mount({ game = { mounts = all } }, "ride", 12)
    local pane, seen, order, scenes = w.ns.Column.Parts().pane, {}, {}, 0
    while true do
        w.watch(0.3)
        -- Only the longest names there are have no room.
        for name in (Stands(w, "scrolled to " .. pane.offset) .. ", "):gmatch("(.-), ") do check(name == "" or #name > 23, "cut: " .. name) end
        local view = Looks(w)
        scenes = math.max(scenes, #view)
        for _, scene in ipairs(view) do
            same(scene.actor.model.look, scene.display, "its own look")
            check(scene.alpha == 1, "seen: " .. scene.display)
        end
        for _, row in ipairs(Seen(w).Rows()) do
            for name in (row.words .. " | "):gmatch("(.-) | ") do
                if not seen[name] and name ~= "" then seen[name], order[#order + 1] = true, name end
            end
        end
        local before = pane.offset
        pane.Move(60)
        if pane.offset == before then break end
    end
    -- By name, those he likes first; two heads, and names that two of them share, once.
    local want, names = {}, {}
    for id, its in pairs(MOUNTS) do
        if id ~= 2971 then want[#want + 1] = (id == 82 and "3" or all[id] == "favorite" and "1" or "2") .. its[1] end
    end
    table.sort(want)
    for _, name in ipairs(want) do if names[#names] ~= name:sub(2) then names[#names + 1] = name:sub(2) end end
    table.insert(names, 1, "Collected")
    table.insert(names, #names, "Not collected")
    same(table.concat(order, ", "), table.concat(names, ", "), "all of them are there, in their order")
    check(scenes <= 10, "with no more pictures than are in view at once: " .. scenes)
    -- Where it was scrolled to stays as one is picked, and goes as the page is opened anew.
    pane.Move(-9999)
    pane.Move(120)
    local before = pane.offset
    local name = Seen(w).Rows()[2].words:match("^[^|]+[^| ]")
    Seen(w).Click(name, Which(w, name))
    same(pane.offset .. " " .. tostring(Lit(w) ~= ""), before .. " true", "picked, and the list stays")
    Seen(w).Click("‹ Summary")
    w.click(w.ns.MountButton.Parts().button)
    same(pane.offset, 0, "opened anew it begins at the top")
    pane.Move(120)
    w.ns.Toggle()
    w.ns.Toggle()
    same(Read.Where(w), "pvp summary", "closed on it and opened again: on Summary")
    w.click(w.ns.MountButton.Parts().button)
    same(pane.offset, 0, "and the list at its top once it is opened")
    -- No scenes, but the window all the same: the icons in the tiles.
    w = Mount({ noScene = true, game = { mounts = { [12] = true } } })
    local icons = 0
    for _, piece in ipairs(Seen(w).pieces) do
        if piece.kind == 1 and piece.seen and piece.r.file == MOUNTS[12][3] then icons = icons + 1 end
    end
    same(icons, 2, "its icon where the game has no such scene: two of the mounts have the same one")
    same(Stands(w, "without scenes"), "", "nothing wrong")
end

if failed > 0 then
    print(("pvp stage: %d of %d FAILED"):format(failed, count))
    os.exit(1)
end
print(("pvp stage: ok (%d checks)"):format(count))
