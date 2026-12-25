local _, ns = ...
if not ns.NAME then return end

-- A scene of the game's for live figures: its light, and its camera, which is put where all there is to see has room.
-- Places in a scene are in yards: so far to the front, to the right and up. The camera looks back at them, a little upward.

local Scene = {}
ns.Scene = Scene
local Look, Number = ns.Look, ns.Number
local VIEW, TILT = math.rad(26.6), math.rad(-3)     -- how wide the camera sees, and how far it looks up
local SIN, COS = math.sin(TILT), math.cos(TILT)
-- The light on them: the way it falls, its color, and that of the shade.
local FALL, SUN, SHADE = { -0.80, 0.45, -0.42 }, { 0.88, 0.80, 0.70 }, { 0.56, 0.52, 0.57 }
local STEPS, NEAR = 16, 0.4                         -- how often a place for the camera is bettered; as near as this is there
-- The shadows under one who stands: so far ahead of his middle and to the right of it, how wide to either side, how high,
-- how dark; a male orc's two boots have one each. Their places are shares of one so tall.
local BODY, BOTH = { 0.05, 0, 0.95, 0.17, 0.62 }, { 0, 0, 0.66, 0.075, 0.9 }
local BOOTS = { { 0.12, -0.3, 0.42, 0.075, 0.9 }, { -0.08, 0.3, 0.46, 0.075, 0.9 } }
local TALL, ORC = 2.43, 2                           -- how tall that is; the game's number for that race
local right = 1                                     -- how much larger the game draws a yard than it was reckoned to

-- Where the game has no such scene this fails: whoever asks for one has to be ready for that.
function Scene.New(parent)
    local scene = CreateFrame("ModelScene", nil, parent)
    scene:SetCameraFieldOfView(VIEW)
    scene:SetCameraNearClip(0.1)
    scene:SetCameraFarClip(200)
    scene:SetCameraOrientationByYawPitchRoll(math.pi, TILT, 0)
    scene:SetLightType(Enum.ModelLightType.Directional)
    scene:SetLightDirection(FALL[1], FALL[2], FALL[3])
    scene:SetLightAmbientColor(SHADE[1], SHADE[2], SHADE[3])
    scene:SetLightDiffuseColor(SUN[1], SUN[2], SUN[3])
    scene:SetLightVisible(true)

    local from, down, across, high, lens            -- its place and size; how large a yard is seen that is one yard away
    local far, side, middle = 10, 0, 1              -- how far away the camera stands, and what it looks at

    -- Where it stands in its parent, and how large it is. The game's camera sees as wide as that from corner to corner.
    function scene.Put(x, y, wide, tall)
        from, down, across, high = x, y, wide, tall
        Look.Place(scene, x, y, wide, tall)
        lens = tall / 2 / math.tan(VIEW / 2 / math.sqrt(1 + (wide / tall) ^ 2))
    end

    function scene.Actor()
        local actor = scene:CreateActor(nil, "ModelSceneActorTemplate")
        actor:SetPosition(0, 0, 0)
        actor:Show()
        return actor
    end

    -- Where a place is seen, from the scene's lower left corner; and how large a yard is there.
    function scene.See(x, y, z)
        local up = z - middle
        local each = lens * right / math.max(0.1, far - x * COS - up * SIN)
        return across / 2 + (y - side) * each, high / 2 + (up * COS - x * SIN) * each, each
    end

    -- Shadows on the ground of it, as the stage draws them (Backdrop.lua), to a list: those spots ({ ahead, right, wide,
    -- high, dark } each) around a place there, at a share of their size. And those under one of a race and a sex who
    -- stands there, so tall; z: so high up, where he stands higher than the others.
    function scene.Shadows(list, spots, x, y, share, z)
        for _, its in ipairs(spots) do
            local at, up, each = scene.See(x + its[1] * share, y + its[2] * share, z or 0)
            list[#list + 1] = { from + at, down + high - up, its[3] * share * each, its[4] * share * each, its[5] }
        end
    end
    function scene.Under(list, race, sex, x, y, tall, z)
        scene.Shadows(list, { BODY }, x, y, tall / TALL, z)
        scene.Shadows(list, race == ORC and sex == 2 and BOOTS or { BOTH }, x, y, tall / TALL, z)
    end

    -- The camera put as near as it can be with all these places in view ({ x, y, z } each). its: ground, the place on the
    -- ground, { x, y }, that is seen so high up (foot); top, how high the highest of them may be; wide, how far apart those
    -- at the outmost left and right, and centre, where the middle between these is; least: no nearer than that.
    function scene.Fit(points, its)
        local size = 0
        for _, p in ipairs(points) do size = math.max(size, math.abs(p[1]), math.abs(p[2]), p[3]) end
        far, side, middle = 4 * size, 0, size / 2
        for _ = 1, STEPS do
            local left, last, most = math.huge, -math.huge, -math.huge
            for _, p in ipairs(points) do
                local x, y = scene.See(p[1], p[2], p[3])
                left, last, most = math.min(left, x), math.max(last, x), math.max(most, y)
            end
            local _, foot, each = scene.See(its.ground[1], its.ground[2], 0)
            side = side + ((left + last) / 2 - its.centre) / each
            middle = middle + (foot - its.foot) / each
            far = math.max(far * math.max((most - foot) / (its.top - its.foot), (last - left) / its.wide), its.least or 0)
        end
        scene:SetCameraPosition(far * COS, side, middle + far * SIN)
    end
    function scene.Camera() return far, side, middle end

    -- Whether the game shows two places, one above the other, where they were reckoned to be: nil where it does not tell.
    -- Where they are elsewhere, what is reckoned from now on is put right by them.
    local function Told(p)
        local _, y = scene:Project3DPointTo2D(p[1], p[2], p[3])
        y = Number(y)
        return y and y / scene:GetEffectiveScale()
    end
    function scene.Agrees(low, top)
        local foot, head = Told(low), Told(top)
        local _, its = scene.See(low[1], low[2], low[3])
        local _, other = scene.See(top[1], top[2], top[3])
        if not (foot and head) or head - foot < 20 or other - its < 20 then return nil end
        if math.abs(foot - its) < NEAR and math.abs(head - other) < NEAR then return true end
        right = math.max(0.25, math.min(4, right * (head - foot) / (other - its)))
        return false
    end
    return scene
end

-- The corners of what stands in a scene, so large, by its model's own measure (low, top: { x, y, z } each): at a place on
-- the ground, turned.
function Scene.Corners(low, top, size, x, y, angle)
    local corners, cos, sin = {}, math.cos(angle), math.sin(angle)
    for _, a in ipairs({ low[1], top[1] }) do
        for _, b in ipairs({ low[2], top[2] }) do
            for _, c in ipairs({ low[3], top[3] }) do
                corners[#corners + 1] = { x + (a * cos - b * sin) * size, y + (a * sin + b * cos) * size, c * size }
            end
        end
    end
    return corners
end

-- The measure of an actor's model as it moves now, its two corners; the game may tell of them as six numbers or as two
-- points. nil where it does not.
function Scene.Measure(actor)
    local its = { actor:GetActiveBoundingBox() }
    if type(its[1]) == "table" then
        local low, top = its[1], type(its[2]) == "table" and its[2] or ns.EMPTY
        its = { low.x, low.y, low.z, top.x, top.y, top.z }
    end
    for i = 1, 6 do
        its[i] = Number(its[i])
        if not its[i] then return nil end
    end
    return { its[1], its[2], its[3] }, { its[4], its[5], its[6] }
end
