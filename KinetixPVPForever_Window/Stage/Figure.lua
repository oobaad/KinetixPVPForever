local _, ns = ...
if not ns.NAME then return end

-- The player's own character on the stage at the window's left, with everything he wears: a live figure in a scene of the
-- game's (Scene.lua), as its character window has one. What he puts on is seen on him at once; what is tried on him from the
-- page Gear, and what a rank unlocks, as in the game's dressing room; dragged to a side he turns. Where he stands, how large
-- and how, is for the page in view to say (Stage.lua). As the window opens he makes one move for how his last battleground
-- ended, and as a game is picked in the history one for that (Moves.lua); after it he stands. On the pages that say so he is
-- seen with the mount picked (Mounts.lua), on it or beside it. The camera is put so that they have room, whatever his race
-- and whichever mount it is. Where the game has no such scene the window has no figure, and all else as ever.
-- Another of the guild may stand there in his place (GuildPage.lua): the game shows no one it has not in view, but it
-- lets the player's own model be undressed and given what the other one wears, and be of another race. His face is then
-- the player's. Where that can not be, a character of the game's own stands there for him (StandIns.lua).

local Figure = {}
ns.Figure = Figure
local Game, Character, Look, Mounts, Moves, Number = ns.Game, ns.Character, ns.Look, ns.Mounts, ns.Moves, ns.Number

-- The scene is as high as the window, so that a raised weapon is not cut off at its menu, and reaches so far out at either
-- side of the stage; the mouse takes hold of him under the menu alone.
local TOP, OUT, UNDER = Look.RIM, 40, Look.MENU - 2
local HIGH = Look.HIGH - Look.RIM - TOP
-- How he is seen with a mount, on it and beside it, beside how he is without: how much further up the ground is, how much
-- higher all of it may be, how wide, and how far the middle of that is from where he stands; and never higher than that.
local RIDE, BESIDE = { up = 5, more = 1.07, wide = 500, aside = 6 }, { up = 0, more = 1.14, wide = 478, aside = 22 }
local CEILING = 62
local AHEAD_OF = 0.057                              -- so far under the middle of the light on the ground he stands, by his
                                                    -- height
local TURN, RIDDEN, LED = math.rad(24), math.rad(34), math.rad(8)   -- how he is turned, the mount under him, beside him
local TALL = 2.43                                   -- how tall the one is whom the shares below are measured by
-- On a mount: how high its back is and how far from there he reaches up, as shares of either's height. Beside it: how far
-- the two stand apart, from the mount's side on, which counts up to so wide; how far its front is ahead of him; and how
-- wide he is to his left. All but the first two as shares of his height.
local BACK, SEATED, APART, BROAD, AHEAD, ARM = 0.72, 0.58, 0.27, 0.6, 0.4, 0.36
-- The game's numbers for how he stands, sits, and stands ready to fight: with nothing in his hand, with a weapon in one, in
-- both, and with a long one in both, a staff or a polearm by their kinds.
local STAND, SIT, READY, LONG = 0, 91, { none = 25, one = 26, both = 27, long = 28 }, { [6] = true, [10] = true }
local MAIN = 16                                     -- the place of what he holds in his right hand
local STEPS, MUTE = 10, 3                           -- so often the camera is looked after, and where the game tells nothing
local LATE = 0.5                                    -- so many seconds another race's model is looked for in vain
local GRIP, WIDER, OVER = 127, 195, 44              -- the mouse holds him so far to either side; with a mount; over him
local PER = 0.0105                                  -- how far he turns as the mouse goes on by one of the window's units
-- The shadows under a mount (Scene.lua), as shares of how wide it stands.
local HOOVES, STANCE = { { 0, 0, 1.15, 0.23, 0.85 }, { 0.2, 0.1, 0.85, 0.17, 0.75 } }, 0.62

local scene, he, steed, grip                        -- the two actors, and what the mouse takes hold of
local reach                                         -- how wide the stage is his scene was made for
local at = ns.Style.STAND                           -- the stage he is on (Stage.lua)
local dressed                                       -- all that his model was made for, in one word; nil: to be made anew
local way, mount                                    -- how he is seen now, and with which mount; nil: alone
local size, low, top = 1, nil, nil                  -- how large he is drawn beside that, and the corners of his own measure
local rides, looks = false, nil                     -- whether he sits on it, and how that one looks
local checks = 0                                    -- how often the camera was looked after since he changed
local dress                                         -- what is put on him (Dress.lua)
local angle, held = TURN, nil                       -- how he is turned; while he is dragged, where the mouse would be at 0
local due, weapon, turn = nil, "hand", 0            -- the move he has to make; where his weapon is; the number of his dress
local who                                           -- the name of the one who stands there now; nil: the player
local own, foreign = nil, nil                       -- the number of the player's model; whether the game shows one of
                                                    -- another race in its place, once that was tried
local since                                         -- from when on that was looked for in vain (GetTime); nil: not since he
                                                    -- changed

-- What came of it, kept with the log, to be found there.
local function Note(words, ...)
    if ns.char then ns.char.figure = words:format(...) end
end

-- Whatever of it the game refuses, the window stands without him.
local function Try(fn, ...)
    local ok, told = pcall(fn, ...)
    if ok then return end
    Note("none: %s", tostring(told))
    if scene then
        ns.Script(scene, "OnUpdate", nil)
        scene:Hide()
    end
    if grip then grip:Hide() end
    ns.Backdrop.Shade(ns.EMPTY)
    he = nil
end

------------------------------------------------------------------ where they stand

local function Tall() return (top[3] - low[3]) * size end

-- Where he stands in the window, from its top on: a step ahead of the middle of the light.
local function Ground() return at.y + AHEAD_OF * at.high end

-- What the camera has to see: from the scene's lower left, where the ground under him is, how high the top of all may be,
-- how wide it may be, and where the middle of that is. By himself that is only his height; over his head there is room for
-- the horns of the largest helmets.
local function View(its)
    local foot, centre = TOP + HIGH - Ground(), OUT + at.x
    if not its then return { foot = foot, top = foot + at.high, wide = math.huge, centre = centre, ground = { 0, 0 } } end
    foot = foot + its.up
    return { foot = foot, top = math.min(foot + its.more * at.high, TOP + HIGH - CEILING), wide = its.wide,
        centre = centre + its.aside, ground = { 0, 0 } }
end

-- The shadows, for him and for the mount: where they stand, and how large.
local function Shade(x, y, a, b, turned)
    local list, race, sex = {}, Game.Body()
    if at.who then race, sex = at.who.race, at.who.sex end
    if way ~= "ride" then scene.Under(list, race, sex, 0, 0, Tall()) end
    if way then
        local wide = math.abs(math.sin(turned)) * (b[1] - a[1]) / 2 + math.abs(math.cos(turned)) * (b[2] - a[2]) / 2
        scene.Shadows(list, HOOVES, x, y, wide * STANCE)
    end
    ns.Backdrop.Shade(list)
end

-- The two in their places, turned as they are, and the camera where it sees them.
local function Stand()
    local tall = Tall()
    if not way then
        he:SetYaw(angle)
        scene.Fit({ { 0, 0, tall } }, View())
        return Shade()
    end
    local a, b = ns.Scene.Measure(steed)
    if not a then a, b = { -1.5, -0.6, 0 }, { 1.5, 0.6, 2.4 } end
    local ride = way == "ride"
    local x = ride and 0 or AHEAD * tall - b[1]
    local y = ride and 0 or math.min((b[2] - a[2]) / 2, BROAD * tall) + APART * tall
    local turned = ride and angle - TURN + RIDDEN or LED
    local points = ns.Scene.Corners(a, b, 1, x, y, turned)
    steed:SetPosition(x, y, 0)
    steed:SetYaw(turned)
    if ride then
        points[#points + 1] = { 0, 0, BACK * b[3] + SEATED * tall }
        scene.Fit(points, View(RIDE))
    else
        he:SetYaw(angle)
        points[#points + 1], points[#points + 2] = { 0, 0, tall }, { 0, -ARM * tall, tall / 2 }
        -- He is never seen larger than he is alone.
        scene.Fit({ { 0, 0, tall } }, View())
        local view = View(BESIDE)
        view.least = scene.Camera()
        scene.Fit(points, view)
    end
    Shade(x, y, a, b, turned)
end

-- As the game's own journal does it: the mount as large as its model is, he as much smaller or larger as he is on it.
local function Join()
    size = 1
    if way then
        local told = Number((steed:CalculateMountScale(he)))
        if told and told > 0 then size = 1 / told end
    end
    he:SetScale(size)
    he:SetPosition(0, 0, 0)
    if way == "ride" then
        he:SetYaw(0)
        steed:AttachToMount(he, mount.seat or SIT, mount.kit)
    end
    rides = way == "ride"
end

------------------------------------------------------------------ what they do

-- How he stands when he does nothing: at ease, or ready to fight, with what he holds; with his mount always at ease, as a
-- weapon held up would reach out of the window there.
local function Ready() return at.pose == "ready" and not way end
local function Ease()
    if not Ready() then return STAND end
    local id = Character.Worn(MAIN)
    return not id and READY.none or not Character.IsBoth(id) and READY.one or LONG[Character.Sort(id)] and READY.long
        or READY.both
end

-- The move he has to make, if any, once; the mount's with it. Then they stand, and he has his weapon in his hand again.
local function Act()
    local its, now = due, turn
    due = nil
    if not its or at.who then return end
    local function Rest(seconds, fn)
        ns.After(seconds, function()
            if now == turn and he then Try(fn) end
        end)
    end
    if way ~= "ride" then
        he:SetAnimation(its.move)
        Rest(its.seconds, function()
            he:SetAnimation(Ease())
            if weapon ~= "hand" then
                weapon = "hand"
                he:SetSheathed(false, false)
            end
        end)
    end
    if way then
        local move, seconds = Moves.Mount(its.result, Number((steed:GetModelFileID())))
        steed:SetAnimation(move)
        Rest(seconds, function() steed:SetAnimation(STAND) end)
    end
end

-- Standing as another page has him stand, by the same model. The move the two were in is over; on the mount he sits on.
local function Change()
    turn = turn + 1
    if way then steed:SetAnimation(STAND) end
    if way == "ride" then return end
    if weapon ~= "hand" then
        weapon = "hand"
        he:SetSheathed(false, false)
    end
    he:SetAnimation(Ease())
end

------------------------------------------------------------------ every frame, until they stand

-- Whether an actor's model is of the race that was asked for, one of the player's own sex: a game that shows no other race
-- in his place gives his own.
function Figure.Is(actor, race)
    if race == Game.Body() then return true end
    local model = Number((actor:GetModelFileID()))
    foreign = model ~= nil and model ~= own or nil
    return foreign
end
-- The game shows none of another race: whoever is one has the emblem of his class in his place from now on.
function Figure.Never()
    foreign = false
    ns.Again()
end
local function Right()
    if at.who then return at.who.extra ~= nil or Figure.Is(he, at.who.race) end
    own = own or Number((he:GetModelFileID()))
    return true
end

-- Their models have to be there first; they are seen only once they stand.
local function Step()
    if not he:IsLoaded() or way and not steed:IsLoaded() then return end
    if checks == 0 then
        if not Right() then
            -- Just after it was asked for, the game may still tell of the model before it.
            since = since or GetTime()
            if GetTime() - since < LATE then return end
            ns.Script(scene, "OnUpdate", nil)
            return Figure.Never()
        end
        low, top = ns.Scene.Measure(he)
        local told = low and top[3] - low[3] or 0
        if told < 0.5 or told > 6 then low, top = { -0.8, -0.9, 0 }, { 0.8, 0.9, TALL } end
        Join()
    else
        local foot, head = { 0, 0, 0 }, { 0, 0, Tall() }
        local agrees = scene.Agrees(foot, head)
        if agrees or agrees == nil and checks >= MUTE or checks >= STEPS then
            local far, _, middle = scene.Camera()
            Note("%s, height %.3f, drawn %.3f, camera %.3f away at %.3f, %s, %d checks", way or "foot", top[3] - low[3],
                size, far, middle, agrees and "as reckoned" or agrees == nil and "not told" or "not as reckoned", checks)
            ns.Script(scene, "OnUpdate", nil)
            scene:SetAlpha(1)
            return Act()
        end
    end
    Stand()
    checks = checks + 1
end
local function Watch() ns.Script(scene, "OnUpdate", function() Try(Step) end) end

-- The scene, as wide as the stage is now.
local function Spread()
    local wide = at.wide or Look.PART
    if wide == reach then return end
    reach = wide
    scene.Put(-OUT, TOP, wide + 2 * OUT, HIGH)
end

-- The mouse takes hold of him where he stands.
local function Reach()
    local wide = way and WIDER or GRIP
    local up = math.max(UNDER, Ground() - at.high - OVER)
    Look.Place(grip, at.x - wide, up, 2 * wide, Ground() + 8 - up)
end

-- He as he is now, with what is tried on him: that is looked at, so he stands alone meanwhile. His weapon is in his hand,
-- but on a mount, and for a move that has it elsewhere. Another one has on only what he wears himself.
local function Model(where, race)
    he:SetModelByUnit("player", where ~= "hand", at.who == nil, where == "away", true, false, race)
end
local function Dress()
    local before, tried = way, at.who ~= nil or (at.wear or ns.EMPTY)[1] ~= nil
    way = at.steed and "ride" or at.ride and not tried and Mounts.Way() or nil
    mount = at.steed or way and Mounts.Picked() or nil
    if rides and way ~= "ride" then
        steed:DetachFromMount(he)
        rides = false
    end
    -- Another way to be seen, or someone else: not before it all stands.
    local name = at.who and at.who.name
    if way ~= before or name ~= who or mount and mount.display ~= looks then scene:SetAlpha(0) end
    who = name
    turn = turn + 1
    if not due then weapon = "hand" end
    if mount and mount.display ~= looks then
        looks = mount.display
        steed:SetModelByCreatureDisplayID(looks, true)
    end
    steed:SetShown(mount ~= nil)
    if mount then steed:SetAnimation(STAND) end
    local where = at.who and "hand" or way == "ride" and "back" or weapon
    local extra = at.who and at.who.extra
    local race = at.who and not extra and at.who.race ~= Game.Body() and at.who.race or nil
    if extra then
        if he:SetModelByCreatureDisplayID(extra, false) == false then return ns.StandIns.Refused(extra) end
    elseif race and not pcall(Model, where, race) then
        return Figure.Never()
    elseif not race then
        Model(where)
    end
    for _, slot in ipairs(at.empty or ns.EMPTY) do pcall(he.UndressSlot, he, slot) end
    dress.Put(at.wear)
    he:SetAnimation(Ease())
    Reach()
    checks, since = 0, nil
    Watch()
end

-- Turned with the mouse, for as long as its button is down.
local function Mouse() return GetCursorPosition() / grip:GetEffectiveScale() * PER end
local function Turn()
    angle = Mouse() - held
    if checks > 0 then Stand() end
end
local function Hold(_, button)
    if button ~= "LeftButton" then return end
    held = Mouse() - angle
    ns.Script(grip, "OnUpdate", function() Try(Turn) end)
end
local function Let()
    ns.Script(grip, "OnUpdate", nil)
end

local function Make(window, level)
    scene = ns.Scene.New(window)
    Spread()
    scene:SetFrameLevel(level)
    scene:SetAlpha(0)
    grip = CreateFrame("Frame", nil, window)
    grip:SetFrameLevel(level + 1)
    grip:EnableMouse(true)
    for event, fn in pairs({ OnMouseDown = Hold, OnMouseUp = Let, OnHide = Let }) do ns.Script(grip, event, fn) end
    he, steed = scene.Actor(), scene.Actor()
    dress = ns.Dress.New(he)
    for _, actor in ipairs({ he, steed }) do actor:SetAnimationBlendOperation(Enum.ModelBlendOperation.Anim) end
end

function Figure.Make(window, level) Try(Make, window, level) end

------------------------------------------------------------------ on the stage

-- All that takes his model anew, in one word: how he is seen, with which mount, and what is put on him and away.
local function Word()
    local picked, words = at.steed or at.ride and Mounts.Way() and Mounts.Picked(), {}
    words[1] = at.who and at.who.name .. (at.who.extra or "")
        or picked and (at.steed and "ride" or Mounts.Way()) .. picked.id or ""
    for _, its in ipairs(at.wear or ns.EMPTY) do words[#words + 1] = its.id .. (its.hand or "") end
    for _, slot in ipairs(at.empty or ns.EMPTY) do words[#words + 1] = "-" .. slot end
    return table.concat(words, " ")
end

-- Whether another one can stand there: as the player's model is one of his own sex; of another race only where the game
-- shows that, which is seen once it was tried and the player himself was seen before.
function Figure.Can(race, sex)
    if not (he and race) then return false end
    local mine, my = Game.Body()
    if sex == nil or sex ~= my then return false end
    return race == mine or own ~= nil and foreign ~= false
end

-- The same of what is known of one, who has to wear something too.
function Figure.Knows(its) return next(its.items or ns.EMPTY) ~= nil and Figure.Can(its.race, its.sex) end

-- How one can stand on the stage by what is known of him (its): his race, his sex and his class; and who stands there for
-- him, where the game can not show him in his own gear; nil where it can. The two of them nil: neither can be, and there is
-- the emblem of his class.
function Figure.Of(name, its, there)
    local race, sex, class = ns.KnownPlayers.Body(name, its, there)
    if Figure.Knows(its) then return race, sex, class, nil, true end
    local extra = he and ns.StandIns.Of(race, sex, class) or nil
    return race, sex, class, extra, extra ~= nil
end
-- Why it is a stand-in, for a tooltip.
function Figure.Why(its) return ns.W.STAND_INS[next(its.items or ns.EMPTY) and "sex" or "gear"] end

-- As the page in view has him (Stage.lua): dressed anew only where that takes another model; else he goes to his place there
-- at once.
function Figure.Show(stage)
    local before = at
    at = stage
    if not (he and ns.char) then return end
    scene:SetShown(not at.none)
    grip:SetShown(not at.none)
    if at.none then
        dressed = nil
        return ns.Backdrop.Shade(ns.EMPTY)
    end
    local word = Word()
    Try(Spread)
    if word ~= dressed then
        dressed = word
        return Try(Dress)
    end
    if at.pose ~= before.pose then Try(Change) end
    if at.x == before.x and at.y == before.y and at.high == before.high then return end
    Reach()
    if checks > 0 then
        checks = 1
        Try(Stand)
        Watch()
    end
end

-- As he changes while the window is open.
function Figure.Draw()
    dressed = nil
    Figure.Show(at)
end
ns.On({ "UNIT_MODEL_CHANGED" }, function(_, unit)
    if unit == "player" and scene and scene:IsVisible() then Figure.Draw() end
end)

-- Before he is shown again, with a move to make (Moves.lua): each time the window opens, turned as at first, the one whose
-- turn it is, but where it opens for another; and on a page.
function Figure.Act(move)
    if not he then return end
    due, dressed = move, nil
    weapon = due and due.weapon or "hand"
end
function Figure.Open(move)
    angle = TURN
    if he and ns.char then Figure.Act(move or Moves.Next()) end
end

-- The scene, nil where there is none, what the mouse takes hold of, and the two actors; for the tests.
function Figure.Scene() return he and scene, grip, he, steed end
