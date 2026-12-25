-- The character on the stage at the left of KinetixPVPForever's window: where each page has him stand, and how, the moves he
-- makes as it opens and as a game is picked, the mount he is seen with, and the page Mount, where one is picked.
-- usage (from the project's folder): lua tests/stage_test.lua KinetixPVPForever [stop | write]
local addonDir = arg[1] or "KinetixPVPForever"
local Scenes = dofile("tests/scenes.lua")
local Places = dofile("tests/places.lua")
local Read = dofile("tests/read_window.lua")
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
local function TabOf(w, key)
    for _, word in ipairs(w.ns.Tabs.Parts().words) do if word.key == key then return word end end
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
    Char(w).tab, Char(w).way, Char(w).mount = page, way, mount
    w.ns.Toggle()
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
local STAGE = { summary = { 234, 428, 316 }, mount = { 234, 428, 316 }, won = { 234, 370, 251 }, lost = { 234, 370, 267 },
    ranks = { 234, 400, 296 }, career = { 234, 400, 296 }, gear = { 239, 400, 287 }, macros = { 234, 380, 277 },
    settings = { 234, 410, 300 }, groups = { 234, 370, 267 }, people = { 239, 400, 287 }, field = { 234, 368, 270 } }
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
    local function Seen(height)
        local _, y = scene:Project3DPointTo2D(0, 0, height)
        return y / scene:GetEffectiveScale()
    end
    local function Stood(what, tall, page)
        local foot, head, right = Floor(page or "summary")
        local across = scene:Project3DPointTo2D(0, 0, 0) / scene:GetEffectiveScale()
        check(math.abs(Seen(0) - foot) < 0.5 and math.abs(Seen(tall) - head) < 0.5 and math.abs(across - right) < 0.5,
            ("%s: feet %.1f, head %.1f, %.1f to the right"):format(what, Seen(0), Seen(tall), across))
    end
    Stood("he stands on the floor, his head where it belongs", 2.2)
    same(he.model.sheathed == false and he.model.dressed and not he.model.unarmed and he.model.own, true,
        "with all he wears, his weapon in his hand, as he looks")
    same(Did(he) .. " " .. ("%.2f"):format(he.yaw), "0 0.42", "at ease, turned a little")
    check(steed.shown == false and not he.seated, "no mount")
    check(scene.lit and scene.set.SetLightDirection[3] < 0, "in light from above")
    check(scene.level > w.ns.Tabs.Parts().cross.level, "before the window's edge")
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
    same(Frame(w).points[1][4] .. " " .. Frame(w).points[1][5] .. " " .. tostring(Frame(w).moving), "0 0 nil", "the window stays")
    -- The whole interface hidden and shown again: turned as he was, in what he has put on meanwhile.
    before = he.times
    w.env.UIParent:Hide()
    w.fire("UNIT_MODEL_CHANGED", "player")
    same(he.times, before, "not while nothing is to be seen")
    w.env.UIParent:Show()
    same(he.times .. " " .. Turned(), before + 1 .. " -4.83", "but as it comes back, and still turned")
    w.fire("UNIT_MODEL_CHANGED", "player")
    w.click(TabOf(w, "gear"))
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
    -- Where each page has him: at once, with nothing of him gone for a moment, by the same model, and no second move.
    for _, page in ipairs({ "gear", "summary", "career", "macros", "settings", "groups", "people", "ranks", "summary", "history", "gear" }) do
        w.click(TabOf(w, page))
        same(scene.alpha, 1, "in view all the while: " .. page)
        -- The last of his games was left early; up for no battleground he stands as on the Summary.
        local where = page == "history" and "won" or page == "groups" and "summary" or page
        w.watch(1)
        Stood("in his place on the page " .. page, 3.1, where)
        Held(where)
        same(Turned(), "0.42", "turned as before")
    end
    w.click(TabOf(w, "summary"))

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
    same(Read.Person(none), "Stone Guard Odoba | 1,135 / 1,650 | 515 to Blood Guard, 6 wins | 8,177 honor | 2,190 kills | Icon-6", "the rest as ever")

    -- A game without such scenes, and one whose scene fails later: the window stands without him, and says why in its notes.
    w = Open("summary", { noScene = true })
    local a, b = w.ns.Figure.Scene()
    same(tostring(a) .. tostring(b), "nilnil", "no scene")
    same(Read.Person(w), "Stone Guard Odoba | 1,135 / 1,650 | 515 to Blood Guard, 6 wins | 8,177 honor | 2,190 kills | Icon-6",
        "the window all the same")
    check(Char(w).figure:find("^none: .*no such kind of frame") ~= nil, "noted: " .. tostring(Char(w).figure))
    w.fire("UNIT_MODEL_CHANGED", "player")
    check(not w.ns.MountButton.Parts().button.shown, "no button for a mount where nobody is to be seen on it")
    w.click(TabOf(w, "gear"))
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
            check(x > 60 and x < 420 and y > 401 and y < 471 and its[3] - its[1] < 420, ("a shadow on the floor: %.0f %.0f"):format(x, y))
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
                    w.click(TabOf(w, turn % 2 == 0 and "history" or "career"))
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
    w.click(w.ns.GearPage.Parts().set)
    w.watch(6)
    same(Did(he) .. " " .. he.sheathed .. " " .. #he.wears, "0 hand 8", "the whole set on him")
    w.click(w.ns.GearPage.Parts().off)
    w.watch(6)
    same(Did(he) .. " " .. he.sheathed .. " " .. #he.wears, "0 hand 0", "taken off again, and no second move")
end

-- Another page picked in the middle of a move: that ends, he goes to his place there, stands as he does there and has his
-- weapon in his hand; the mount beside him or under him stands still as well, and he keeps his seat on it.
for _, way in ipairs({ "foot", "beside", "ride" }) do
    for _, page in ipairs({ "history", "career", "gear", "macros", "settings" }) do
        for _, result in ipairs({ "won", "lost" }) do
            local w = Open("summary", nil, result, way, 82)
            Char(w).moves.lost = 1
            w.ns.Toggle()
            w.ns.Toggle()
            local scene, _, he, steed = w.ns.Figure.Scene()
            w.watch(0.5)
            w.click(TabOf(w, page))
            w.watch(10)
            local what = ("%s, %s, on to %s"):format(way, result, page)
            local alone = way == "foot" or page == "history" or page == "gear"
            check(scene.alpha == 1 and scene.scripts.OnUpdate == nil, "seen: " .. what)
            same(he.animation[1], not alone and way == "ride" and 91 or alone and (page == "career" or page == "macros") and 25 or 0,
                "how he is there: " .. what)
            same(he.sheathed, not alone and way == "ride" and "back" or "hand", "his weapon: " .. what)
            same(steed.shown and steed.animation[1] or "none", alone and "none" or 0, "the mount stands still: " .. what)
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
        for _, page in ipairs({ "career", "history", "macros", "settings", "career", "people", "ranks", "gear", "summary" }) do
            w.click(TabOf(w, page))
            w.watch(1)
            same(he.animation[1], (page == "career" or page == "macros") and its[1] or 0, ("on the page %s, with %s"):format(page, tostring(its[2])))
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

-- A game picked in the history: he goes to it, makes the first of the moves for how it ended, once, and has his weapon in his
-- hand after it; so on a battleground's own page. The page itself opens on the newest game without one.
do
    local function Row(list, result, n)
        for _, row in ipairs(list) do
            if row:IsVisible() and row.row.entry and row.row.entry.result == result then
                n = (n or 1) - 1
                if n == 0 then return row end
            end
        end
    end
    local w = Open("summary", nil, "left")
    local scene, _, he = w.ns.Figure.Scene()
    w.watch(1)
    Did(he)
    w.click(TabOf(w, "history"))
    w.watch(6)
    same(Did(he), "", "no move as the page opens")
    local function Seen(z)
        local x, y = scene:Project3DPointTo2D(0, 0, z)
        return ("%.0f %.0f"):format(x / scene:GetEffectiveScale(), y / scene:GetEffectiveScale())
    end
    local function At(page)
        local foot, head, x = Floor(page)
        return ("%.0f %.0f / %.0f %.0f"):format(x, foot, x, head)
    end
    for _, its in ipairs({ { "won", 68, 1 }, { "lost", 77, 1 }, { "lost", 77, 2 }, { "left", nil, 1 }, { "won", 68, 1 } }) do
        w.click(Row(w.ns.HistoryPvp.Parts().rows, its[1], its[3]))
        w.watch(0.5)
        same(Did(he) .. " " .. scene.alpha, (its[2] and "0 " .. its[2] or "0") .. " 1", "picked, a game " .. its[1])
        same(Seen(0) .. " / " .. Seen(2.2), At(its[1] == "lost" and "lost" or "won"), "where he stands for a game " .. its[1])
        w.watch(8)
        same(Did(he) .. " " .. he.sheathed, (its[2] and "0" or "") .. " hand", "once, and he stands again: " .. its[1])
    end
    same(Char(w).moves.won == nil and Char(w).moves.lost == nil, true, "none of these takes the turn of one the window opens with")
    -- On the page of a battleground, of World PVP and of the Quests he stands before it, and makes none of these moves.
    for _, key in ipairs({ "bg:489", "bg:30", "world", "quest" }) do
        w.ns.OpenPlace(key)
        w.watch(1)
        same(Seen(0) .. " / " .. Seen(2.2) .. " " .. Did(he), At("field") .. " ", "on the page of " .. key)
    end
    -- One opened from another page, by its number: the same as picked there.
    for _, its in ipairs({ { "won", 68 }, { "lost", 77 } }) do
        local number
        for i, entry in ipairs(Char(w).log) do if entry.result == its[1] then number = i end end
        w.ns.Page("career")
        w.watch(1)
        Did(he)
        w.ns.OpenGame(number)
        w.watch(0.5)
        check(Did(he):find(tostring(its[2]), 1, true) ~= nil, "opened from another page, a game " .. its[1])
        w.watch(8)
    end
end

-- What is behind him: the painting of the battleground a game was in, the world's, that of the quests, or the cloth of his
-- side; and the floor under him goes where he goes.
do
    local w = Scenes.week(addonDir)
    w.ns.Toggle()
    w.watch(1)
    local function Behind()
        local parts, words = w.ns.Backdrop.Parts(), {}
        local cloth, painting = 0, 0
        for _, part in ipairs(parts.cloth) do cloth = cloth + (part.shown and 1 or 0) end
        for _, part in ipairs(parts.painting) do painting = painting + (part.shown and 1 or 0) end
        words[1] = cloth == 6 and painting == 0 and "the cloth" or cloth == 0 and painting == 2 and tostring(parts.painting[1].file)
            or "something between"
        local floor = Places(w).Rect(parts.floor)
        words[2] = ("%.0f %.0f"):format((floor[1] + floor[3]) / 2, (floor[2] + floor[4]) / 2)
        return table.concat(words, ", ")
    end
    same(Behind(), "the cloth, 234 427", "on the Summary")
    w.click(TabOf(w, "history"))
    local rows = {}
    for _, row in ipairs(w.ns.HistoryPvp.Parts().rows) do
        local its = row.row
        local key = its.kind == "bg" and its.entry.key or its.kind
        if row:IsVisible() and its.entry and not rows[key] then rows[key] = its.number end
    end
    local seen = 0
    for key, number in pairs(rows) do
        seen = seen + 1
        w.ns.OpenGame(number)
        w.watch(1)
        -- With three lines of figures he stands higher.
        local figures = 0
        for _, cell in ipairs(w.ns.HistoryPvp.Parts().match.facts.cells) do if cell.shown then figures = figures + 1 end end
        same(Behind(), tostring(w.ns.Art.Face(key).file) .. (figures > 8 and ", 234 353" or ", 234 369"), "behind a row of " .. key)
    end
    check(seen >= 4, "of every kind: " .. seen)
    w.click(TabOf(w, "gear"))
    same(Behind(), "the cloth, 239 399", "and the cloth again")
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
                same(table.concat(Places(w).Rect(grip), " "), "39 86.012 429 454.012", "the mouse takes hold of both: " .. what)
                if MOUNTS[id][7] then
                    known = known + 1
                    local b = Bounds(scene, steed)
                    local left, right, top = way == "ride" and 29 or 56, way == "ride" and 531 or 536, way == "ride" and 495 or 512
                    check(b[1] > left and b[3] < right and b[4] < top, ("all of it has room: %s, %.0f to %.0f, %.0f high"):format(what, b[1],
                        b[3], b[4]))
                    check(b[3] - b[1] > 180 and b[4] - b[2] > 180, ("and it is large: %s, %.0f to %.0f"):format(what, b[1], b[3]))
                end
                local _, foot = At(scene, 0, 0)
                check(math.abs(foot - (way == "ride" and 156 or 151)) < 1, ("on the floor: %s, %.1f"):format(what, foot))
                if way == "beside" then
                    local x, head = At(scene, 0, 0, TALL * he.size)
                    check(head - foot < 316.5 and head - foot > 145, ("he is no larger than alone: %s, %.0f"):format(what, head - foot))
                    check(x > 100 and x < 240, ("at the left of it: %s, %.0f"):format(what, x))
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
                        check(b[1] > 29 and b[3] < 531 and b[4] < 495, ("it has room however it is turned: %s, %.0f to %.0f"):format(what,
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
    same(("%.0f"):format(select(2, At(scene, 0, 0, 2.2))), "467", "as large as ever")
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

    -- On the page Gear he stands by himself, his gear to be looked at; off it as he was. What is tried on him, too.
    w = Open("summary", nil, nil, "ride", 82)
    scene, _, he, steed = w.ns.Figure.Scene()
    w.watch(1)
    w.click(TabOf(w, "gear"))
    same(scene.alpha, 0, "not seen before he stands")
    w.watch(1)
    check(not he.seated and steed.shown == false and scene.alpha == 1, "on the page Gear he stands on his feet")
    w.click(w.ns.GearPage.Parts().set)
    w.watch(1)
    same((he.seated and "mounted " or "") .. #he.wears, "8", "a set on him")
    w.click(TabOf(w, "macros"))
    w.watch(1)
    check(he.seated == steed and steed.shown, "on the next page he sits on it again")
    w.click(TabOf(w, "gear"))
    w.ns.Toggle()
    w.ns.Toggle()
    w.watch(1)
    check(he.seated == steed and steed.shown, "closed on the page Gear and opened again: on Summary, mounted")
    w.click(TabOf(w, "summary"))
    w.watch(1)
    check(he.seated == steed, "and mounted off it")
end

------------------------------------------------------------------ the page Mount

-- The page in words: under him the name of the one he is seen with, and the ways, the one in use in brackets; then a line for
-- each group with its mounts, the lit one in brackets: "Black Wolf: On foot, Beside, [Mounted] / Collected: [Black Wolf] / Not
-- collected: ..."; "On foot: ..." for none.
local function Page(w)
    local parts, lines, list = w.ns.MountsPage.Parts(), {}, {}
    lines[1] = (parts.name.shown and parts.name.text or "On foot") .. ": " .. Read.Choices(parts.ways, ", ")
    for _, head in ipairs(parts.heads) do
        if head.shown ~= head.over.shown then check(false, "half a group: " .. head.text) end
        if head.shown then list[#list + 1] = { -head.points[1][5], 0, head.text .. ":" } end
    end
    for _, tile in pairs(parts.seen) do
        local on = tile.lit == true
        if on ~= (tile.rim[1].color[4] > 0) then check(false, "half a rim: " .. tile.name.text) end
        if on ~= (Read.Tone(tile.name) == "ffd27d") then check(false, "half lit: " .. tile.name.text) end
        list[#list + 1] = { -tile.points[1][5], tile.points[1][4], on and "[" .. tile.its.name .. "]" or tile.its.name }
    end
    table.sort(list, function(a, b) if a[1] ~= b[1] then return a[1] < b[1] end return a[2] < b[2] end)
    for _, its in ipairs(list) do
        if its[3]:sub(-1) == ":" then
            lines[#lines + 1] = its[3]
        else
            lines[#lines] = lines[#lines] .. (lines[#lines]:sub(-1) == ":" and " " or ", ") .. its[3]
        end
    end
    return table.concat(lines, " / ")
end
local function Tile(w, name)
    for _, tile in pairs(w.ns.MountsPage.Parts().seen) do if tile.its.name == name then return tile end end
end
local function Tip(w, piece)
    w.enterFrame(piece)
    local words = {}
    for i, line in ipairs(w.tooltip.shown and w.tooltip.lines or {}) do words[i] = line.text end
    w.leaveFrame(piece)
    check(not w.tooltip.shown, "the tooltip goes with the pointer")
    return table.concat(words, " | ")
end

-- The window open on the page Mount, over the Summary.
local function Mount(opt, way, mount)
    local w = Open("summary", opt, nil, way, mount)
    w.ns.MountsPage.Pick(true)
    w.ns.Redraw()
    return w
end
-- Which item the tooltip is of.
local function ItemOf(w) return w.tooltip.shown and w.tooltip.item and w.tooltip.item.itemID end

do
    local w = Open("history", { game = { mounts = { [12] = true } } })
    local parts = w.ns.MountsPage.Parts()
    local button = w.ns.MountButton.Parts().button
    local _, _, he, steed = w.ns.Figure.Scene()
    w.watch(1)
    -- The button at his bottom right, with the picked one's picture, on the pages where he may be seen with it, and the Gear and
    -- the Ranks; it leads to the page, which stands over that, and "Back" or a word of the menu leads back.
    for page, at in pairs({ summary = "430 390 468 428", ranks = "430 364 468 402", career = "430 364 468 402", gear = "416 408 454 446",
        macros = "430 342 468 380", settings = "430 374 468 412", groups = "430 390 468 428", history = "", people = "" }) do
        w.click(TabOf(w, page))
        same(button.shown and table.concat(Places(w).Rect(button), " ") or "", at, "the button at his bottom right: " .. page)
        check(at == "" or button.icon.file == MOUNTS[12][3], "with the picture of his mount: " .. page)
    end
    w.click(TabOf(w, "career"))
    same(Tip(w, button), "Mount | The mount your character is shown with.", "what it is for")
    w.click(button)
    check(w.ns.MountsPage.Picked() and parts.page.shown and not w.ns.CareerPvp.Parts().page.shown,
        "a click opens the page in place of the one before")
    same(Read.Tabs(w) .. " " .. tostring(button.shown), "Career false", "the menu tells what it is over; no button there")
    w.watch(1)
    same(Page(w), "On foot: [On foot], Beside, Mounted / Collected: Black Wolf / Not collected: Black War Wolf, Black War Kodo, "
        .. "Black War Raptor, Red Skeletal Warhorse, Frostwolf Howler", "all he has, and those of PVP he lacks")
    same(Stands(w, "the page"), "", "all has room")
    for i, words in ipairs({ "On foot | Your character without a mount.", "Beside | The mount stands next to your character.",
        "Mounted | Your character sits on it." }) do same(Tip(w, parts.ways.choices[i]), words, "what the ways are") end
    same(Tip(w, parts.heads[1].over) .. "; " .. Tip(w, parts.heads[2].over), "Collected | Click one to see your character with it.; "
        .. "Not collected | PVP mounts you can still get. Click one to try it.", "what the groups are")
    same(Read.Button(parts.plate) .. ": " .. Tip(w, parts.plate), "Back: Click: back to Career", "the way back")
    w.click(parts.plate)
    check(not w.ns.MountsPage.Picked() and w.ns.CareerPvp.Parts().page.shown and button.shown, "and back to the page before")
    w.click(button)
    w.click(TabOf(w, "macros"))
    same(Read.Tabs(w) .. " " .. tostring(w.ns.MountsPage.Picked()), "Macros false", "another one can be picked from there")
    w.click(button)
    w.click(TabOf(w, "macros"))
    check(not w.ns.MountsPage.Picked() and w.ns.MacrosPage.Parts().page.shown, "or the one it is over")
    w.click(button)

    -- A click on one puts him on it; on another, that one under him; the ways under the page's name.
    w.click(Tile(w, "Black War Raptor"))
    w.watch(1)
    same(Page(w):match("^[^/]+") .. (he.seated and steed.model.mount or "on foot"), "Black War Raptor: On foot, Beside, [Mounted] 79", "on it")
    -- The button's picture, seen on the page under this one.
    local function Pictured()
        w.click(parts.plate)
        local file = button.shown and button.icon.file
        w.click(button)
        return file
    end
    check(Tile(w, "Black War Raptor").lit and Pictured() == MOUNTS[79][3], "it is lit, and on the button")
    same(Stands(w, "with him on it"), "", "all has room")
    w.click(parts.ways.choices[2])
    w.watch(1)
    same(Page(w):match("^[^/]+") .. (he.seated and "on it" or steed.model.mount), "Black War Raptor: On foot, [Beside], Mounted 79",
        "beside it")
    w.click(Tile(w, "Black Wolf"))
    w.watch(1)
    same(Page(w):match("^[^/]+") .. (he.seated and "on it" or steed.model.mount), "Black Wolf: On foot, [Beside], Mounted 12", "beside another")
    w.click(parts.ways.choices[1])
    w.watch(1)
    check(not Tile(w, "Black Wolf").lit and not parts.name.shown and steed.shown == false, "on foot none is lit")
    same(Pictured(), MOUNTS[12][3], "the button keeps the last one's picture")
    w.click(parts.ways.choices[3])
    w.watch(1)
    same(Page(w):match("^[^/]+") .. (he.seated and steed.model.mount or "on foot"), "Black Wolf: On foot, Beside, [Mounted] 12", "on it again")
    local next = w.again().ready()
    next.ns.Toggle()
    next.watch(1)
    same(select(4, next.ns.Figure.Scene()).model.mount .. " " .. tostring(Char(next).tab), "12 nil",
        "the same mount at the next login, the window on Summary")

    -- Every tile shows its own, standing in it, in the light the character stands in.
    for name, of in pairs({ ["Black Wolf"] = 12, ["Black War Kodo"] = 76, ["Frostwolf Howler"] = 108 }) do
        local tile = Tile(w, name)
        same(tile.actor.model.look .. " " .. tile.scene.alpha, MOUNTS[of][4] .. " 1", "as it looks: " .. name)
        check(tile.scene.scripts.OnUpdate == nil, "and left alone: " .. name)
        if MOUNTS[of][7] then
            local b = Bounds(tile.scene, tile.actor)
            check(b[1] > -10 and b[3] < tile.scene.width + 10 and b[4] < tile.scene.height * 0.95 and b[2] > 0,
                ("it has room in its tile: %s, %.0f %.0f %.0f %.0f of %.0f"):format(name, b[1], b[2], b[3], b[4], tile.scene.width))
            check(b[3] - b[1] > 60, "and is large in it: " .. name)
        end
    end
    -- The tooltips: of one he has its name; of one he lacks the game's own of the item it is got as.
    same(Tip(w, Tile(w, "Black Wolf")), "Black Wolf", "his own")
    for _, its in ipairs({ { 82, 18245 }, { 76, 18247 }, { 79, 18246 }, { 80, 18248 }, { 108, 19029 } }) do
        local tile = Tile(w, MOUNTS[its[1]][1])
        w.enterFrame(tile)
        same(ItemOf(w), its[2], "the item it is got as: " .. MOUNTS[its[1]][1])
        w.leaveFrame(tile)
    end
    -- One is earned while the page is open.
    w.game.mounts[82] = true
    w.fire("NEW_MOUNT_ADDED", 82)
    w.pass(1)
    same(Page(w):match("Collected: .+"), "Collected: Black War Wolf, [Black Wolf] / Not collected: Black War Kodo, Black War Raptor, "
        .. "Red Skeletal Warhorse, Frostwolf Howler", "it is his now")

    -- The last of them earned: nothing is left over of the group it was in.
    w = Mount({ game = { mounts = { [76] = true, [79] = true, [80] = true, [108] = true } } })
    same(Page(w):match("Not.+"), "Not collected: Black War Wolf", "one more to earn")
    w.game.mounts[82] = true
    w.fire("NEW_MOUNT_ADDED", 82)
    w.pass(1)
    same(Page(w):match("/ (.+)"), "Collected: Black War Kodo, Black War Raptor, Black War Wolf, Frostwolf Howler, Red Skeletal Warhorse",
        "all of them his")

    -- The Alliance's; favorites before the rest; those the game hides, or has no look for, are not there.
    w = Mount({ game = { faction = "Alliance", mounts = { [6] = true, [9] = "favorite", [11] = true, [2971] = true, [12] = true },
        hidden = { [12] = true } } })
    same(Page(w), "On foot: [On foot], Beside, Mounted / Collected: Black Stallion, Brown Horse, Pinto Horse / Not collected: "
        .. "Black War Steed, Black War Ram, Black War Tiger, Black Battlestrider, Stormpike Battle Charger",
        "the Alliance's, the favorite first, the hidden one and the ball of light left out")
    same(w.ns.MountButton.Parts().button.icon.file, MOUNTS[9][3], "none picked: the first of his")
    for _, its in ipairs({ { 75, 18241 }, { 78, 18244 }, { 81, 18242 }, { 77, 18243 }, { 109, 19030 } }) do
        local tile = Tile(w, MOUNTS[its[1]][1])
        w.enterFrame(tile)
        same(ItemOf(w), its[2], "the Alliance's item: " .. MOUNTS[its[1]][1])
        w.leaveFrame(tile)
    end
    w = Mount({ game = { mounts = { [82] = true }, lookless = MOUNTS[82][4] } })
    check(Tile(w, "Black War Wolf") ~= nil, "a look told in the game's other way")
    -- None of his own; a journal that has none at all.
    w = Mount({ game = { mounts = {} } })
    same(Page(w):match("/ (.-):"), "Not collected", "none of his own")
    same(w.ns.MountButton.Parts().button.icon.file, MOUNTS[82][3], "the button shows the first of PVP")
    for _, page in ipairs({ "mount", "summary" }) do
        w = page == "mount" and Mount({ game = { journal = false } }, "ride", 82) or Open(page, { game = { journal = false } }, nil, "ride", 82)
        w.watch(1)
        check(not w.ns.MountButton.Parts().button.shown and not select(3, w.ns.Figure.Scene()).seated, "no journal: no button, he on foot")
        same(Stands(w, "no journal"), "", "and nothing wrong")
    end

    -- Many of his own: the list scrolls; only so many tiles as are in view, each with the right one.
    local all = {}
    for id, its in pairs(MOUNTS) do if id ~= 2971 and id ~= 82 then all[id] = its[1]:find("a") and "favorite" or true end end
    w = Mount({ game = { mounts = all } }, "ride", 12)
    parts = w.ns.MountsPage.Parts()
    local pane, seen, most = parts.pane, {}, 0
    while true do
        w.watch(0.3)
        -- Only the longest names there are have no room.
        for name in (Stands(w, "scrolled to " .. pane.offset) .. ", "):gmatch("(.-), ") do check(name == "" or #name > 23, "cut: " .. name) end
        local many = 0
        for number, tile in pairs(parts.seen) do
            many = many + 1
            seen[number] = tile.its.id
            same(tile.actor.model.mount and MOUNTS[tile.actor.model.mount][4], tile.its.display, "its own look: " .. tile.its.name)
            check(tile.scene.alpha == 1, "seen: " .. tile.its.name)
        end
        most = math.max(most, many)
        local before = pane.offset
        pane.Move(60)
        if pane.offset == before then break end
    end
    local mine = 0
    for _ in pairs(all) do mine = mine + 1 end
    same(#seen, mine + 1, "all of them are there, and the one still to earn")
    check(#parts.tiles == most and most <= 15, "with no more tiles than are in view at once: " .. #parts.tiles)
    local order = {}
    for i, id in ipairs(seen) do
        order[i] = ("%s%s %05d"):format(id == 82 and "3" or all[id] == "favorite" and "1" or "2", MOUNTS[id][1], id)
    end
    for i = 2, #order do check(order[i - 1] <= order[i], "in their order: " .. order[i - 1] .. ", " .. order[i]) end
    -- Where it was scrolled to stays as one is picked, and goes as the page is opened anew.
    pane.Move(-9999)
    pane.Move(120)
    local tile
    for _, its in pairs(parts.seen) do if its.its.mine and not its.lit then tile = its end end
    w.click(tile)
    same(pane.offset .. " " .. tostring(tile.lit), "120 true", "picked, and the list stays")
    w.click(parts.plate)
    w.click(w.ns.MountButton.Parts().button)
    same(pane.offset, 0, "opened anew it begins at the top")
    pane.Move(120)
    w.ns.Toggle()
    w.ns.Toggle()
    same(tostring(Char(w).tab) .. " " .. tostring(w.ns.MountsPage.Picked()), "nil false", "closed on it and opened again: on Summary")
    w.click(w.ns.MountButton.Parts().button)
    same(pane.offset, 0, "and the list at its top once it is opened")
    -- No scenes, but the window all the same: the icons in the tiles.
    w = Mount({ noScene = true, game = { mounts = { [12] = true } } })
    check(Tile(w, "Black Wolf").icon.file == MOUNTS[12][3], "its icon where the game has no such scene")
    same(Stands(w, "without scenes"), "", "nothing wrong")
end

------------------------------------------------------------------ everything on screen, as it was drawn and looked at

-- Every piece of the page Mount (shape.lua), compared with tests/stage_shape.txt, which is written anew by
-- "lua tests/stage_test.lua KinetixPVPForever write" once a change was drawn (draw.lua) and looked at.
do
    local shape = dofile("tests/shape.lua")()
    for _, its in ipairs({ { "on foot", nil }, { "on a mount", "ride" }, { "beside it", "beside" } }) do
        local w = Mount({ game = { mounts = { [12] = true } } }, its[2], 12)
        w.watch(1)
        shape.Add("the page Mount, " .. its[1], w)
        local scene, _, he, steed = w.ns.Figure.Scene()
        local at = scene.set.SetCameraPosition
        shape.Say(("camera %.3f %.3f %.3f, he %.3f turned %.3f, the mount at %.3f %.3f turned %.3f"):format(at[1], at[2], at[3], he.size,
            he.yaw, steed.place[1], steed.place[2], steed.yaw))
    end
    local all = {}
    for id in pairs(MOUNTS) do all[id] = true end
    local w = Mount({ game = { mounts = all } }, "ride", 12)
    w.watch(1)
    shape.Add("the page Mount, with many", w)
    shape.Compare(same, "tests/stage_shape.txt", arg[2] == "write")
end

if failed > 0 then
    print(("pvp stage: %d of %d FAILED"):format(failed, count))
    os.exit(1)
end
print(("pvp stage: ok (%d checks)"):format(count))
