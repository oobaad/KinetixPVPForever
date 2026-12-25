local _, ns = ...
if not ns.NAME then return end

-- Several together on the stage (Stage.lua): up to five of a group, each in what he wears, as for a photograph: up to three
-- side by side in front, the first of the group in the middle where they are three, and two more behind them, higher up, in
-- the gaps between those. The player stands there as he is, and whoever is in his group and in view as the game itself
-- shows him; anyone else as on the page Guild, by the player's own model of the other one's race and in his gear
-- (Figure.lua), and where that can not be, a character of the game's own for him (StandIns.lua). Who can not be shown at all
-- leaves his place free: what stands there instead is for the page to draw. They are at ease, and are seen once all of them
-- are there, or have been waited for long enough. The scene is as large as that of the player alone, and nothing in it is
-- taken hold of.

local Party = {}
ns.Party = Party
local Game, Look, Figure = ns.Game, ns.Look, ns.Figure

Party.MOST = 5
local TOP, OUT = Look.RIM, 40                       -- the scene is as high as the window, and reaches out at either side
local HIGH = Look.HIGH - 2 * Look.RIM
-- By how many they are: how high the tallest of them is; where each stands, so far to the right of the middle, in the
-- window's units, and whether behind the others; and how wide the room is that each has for his name.
local HIGHEST = { 256, 245, 218, 200, 188 }
local PLACES = { { { 0 } }, { { -92 }, { 92 } }, { { 0 }, { -152 }, { 152 } }, { { -80 }, { 80 }, { -164, 1 }, { 164, 1 } },
    { { 0 }, { -152 }, { 152 }, { -76, 1 }, { 76, 1 } } }
local ROOMY = { 436, 180, 148, 136, 148 }
local BEHIND, UP = 0.9, 44                          -- those behind: so far, in yards, and so much higher up they stand
local AHEAD_OF = 0.057                              -- so far under the middle of the light they stand, by the height
local INWARD, FACING = math.rad(-14), math.rad(8)   -- those at the sides are turned to the middle a little, that one is not
local TALL = 2.43                                   -- as tall as this is one whose model does not tell
local LATE, OVER = 3, 15                            -- so many seconds in view they are waited for, and looked after
local FRAME = 0.1                                   -- a picture takes no longer: what does was a loading screen
local STAND = 0

local scene
local actors = {}                                   -- { actor, dress } each
local cast = {}                                     -- who stands there: { its: the one on the stage, actor, dress, aside (in
                                                    -- the window's units), back (1: behind), there, tall } each
local at                                            -- the party on the stage; nil: none
local dressed                                       -- all that it was made for, in one word
local waited, stood                                 -- for so long since then; how many of them stood as last looked at
local missing = {}                                  -- whom the game did not give though it has him in view, by name: when
local AGAIN = 60                                    -- after so many seconds he is tried again

-- Whatever of it the game refuses, the stage is without them.
local function Try(fn, ...)
    local ok, told = pcall(fn, ...)
    if ok then return end
    if ns.char then ns.char.figures = tostring(told) end
    if scene then
        ns.Script(scene, "OnUpdate", nil)
        scene:Hide()
    end
    scene = nil
end

-- Where the one with this number stands, of so many: how far to the right of the middle, in the window's units; how much
-- higher up than those in front; and whether behind them (1, or 0).
function Party.Place(i, many)
    local its = PLACES[many][i]
    return its[1], its[2] and UP or 0, its[2] or 0
end
function Party.Room(many) return ROOMY[many] end
function Party.High(many) return HIGHEST[many] end

------------------------------------------------------------------ where they stand

local function Ground() return at.y + AHEAD_OF * at.high end

local function Stand()
    local tallest, list = 0, {}
    for _, its in ipairs(cast) do tallest = math.max(tallest, its.there and its.tall or 0) end
    if tallest == 0 then return end
    local foot = TOP + HIGH - Ground()
    scene.Fit({ { 0, 0, tallest } },
        { foot = foot, top = foot + at.high, wide = math.huge, centre = OUT + at.x, ground = { 0, 0 } })
    for _, its in ipairs(cast) do
        if its.there then
            local x = -BEHIND * its.back
            local _, low, each = scene.See(x, 0, 0)
            local y, z = its.aside / each, its.back > 0 and (foot + UP - low) / each or 0
            its.actor:SetPosition(x, y, z)
            its.actor:SetYaw(its.aside == 0 and FACING or its.aside > 0 and INWARD or -INWARD)
            scene.Under(list, its.race, its.sex, x, y, its.tall, z)
        end
    end
    ns.Backdrop.Shade(list)
end

-- Their models come one after the other. One of another race than the player's, by his own model, is looked at: whether the
-- game shows that.
local function Come(its)
    local actor = its.actor
    if not actor:IsLoaded() then return false end
    if its.own and not Figure.Is(actor, its.race) then return false end
    local low, top = ns.Scene.Measure(actor)
    local tall = low and top[3] - low[3] or 0
    its.there, its.tall = true, tall >= 0.5 and tall <= 6 and tall or TALL
    return true
end
local function Step(passed)
    local there, foreign = 0, false
    waited = waited + math.min(passed, FRAME)
    for _, its in ipairs(cast) do
        if its.there or Come(its) then
            there = there + 1
        elseif its.own and its.actor:IsLoaded() then
            foreign = true
        end
    end
    if foreign and waited >= LATE then
        ns.Script(scene, "OnUpdate", nil)
        return Figure.Never()
    end
    if there == #cast or waited >= LATE then
        if there ~= stood then Stand() end
        stood = there
        scene:SetAlpha(1)
        if there == #cast or waited >= OVER then ns.Script(scene, "OnUpdate", nil) end
    end
end

------------------------------------------------------------------ who they are

-- Whether one the game has in view was not given by it a moment ago: he stands there by what is known of him, if at all.
function Party.Missing(name) return missing[name] ~= nil and GetTime() - missing[name] < AGAIN end

-- Each one's model: himself, one the game has in view, a stand-in, or the player's own, undressed, of the other one's race.
-- Their weapons are put away: side by side there is no room for them. False where the game takes no other race; nil where
-- it does not give the one it has in view.
local function Model(its)
    local one = its.its
    if one.extra then
        if its.actor:SetModelByCreatureDisplayID(one.extra, false) == false then ns.StandIns.Refused(one.extra) end
        return true
    end
    local unit = one.me and "player" or one.unit
    if unit and its.actor:SetModelByUnit(unit, true, true, false, true, false) ~= false then return true end
    if unit and not one.me then return nil end
    local race = one.its.race
    its.own = not one.me and race ~= Game.Body()
    if its.own then
        local ok = pcall(its.actor.SetModelByUnit, its.actor, "player", true, false, false, true, false, race)
        if not ok then return false end
    else
        its.actor:SetModelByUnit("player", true, one.me == true, false, true, false)
    end
    if not one.me then its.dress.Put(ns.Dress.Worn(one.its.items)) end
    return true
end

local function Dress()
    for _, its in ipairs(actors) do
        its.actor:Hide()
        its.dress.Off()
    end
    cast, waited, stood = {}, 0, 0
    scene:SetAlpha(0)
    ns.Backdrop.Shade(ns.EMPTY)
    for i, one in ipairs(at.people) do
        if not one.bare then
            local n = #cast + 1
            if not actors[n] then
                actors[n] = { actor = scene.Actor() }
                actors[n].dress = ns.Dress.New(actors[n].actor)
                actors[n].actor:SetAnimationBlendOperation(Enum.ModelBlendOperation.Anim)
            end
            local aside, _, back = Party.Place(i, #at.people)
            local its = { its = one, actor = actors[n].actor, dress = actors[n].dress, aside = aside, back = back,
                race = one.race, sex = one.sex }
            if one.me then its.race, its.sex = Game.Body() end
            cast[n] = its
            local given = Model(its)
            if given == nil then
                missing[one.name] = GetTime()
                return ns.Soon(ns.Again)
            elseif not given then
                return Figure.Never()
            end
            its.actor:Show()
            -- Not all of them breathe in at once.
            its.actor:SetAnimation(STAND, 0, 1, (i - 1) * 0.7)
        end
    end
    ns.Script(scene, "OnUpdate", function(_, passed) Try(Step, passed) end)
end

-- All that takes other models, in one word.
local function Word()
    local words = {}
    for _, one in ipairs(at.people) do
        words[#words + 1] = one.name .. (one.me and "!" or one.unit or one.extra or one.bare and "-" or "")
        if not (one.me or one.unit or one.extra or one.bare) then
            words[#words + 1] = tostring(one.its.race)
            for _, its in ipairs(ns.Dress.Worn(one.its.items)) do words[#words + 1] = its.id .. (its.hand or "") end
        end
    end
    return table.concat(words, " ")
end

function Party.Make(window, level)
    Try(function()
        scene = ns.Scene.New(window)
        scene.Put(-OUT, TOP, Look.PART + 2 * OUT, HIGH)
        scene:SetFrameLevel(level)
        scene:Hide()
    end)
end

-- As the page in view has it: { people: { name, its (what is known of him), race, sex, me, unit (his place in the player's
-- group, where the game has him in view), extra (who stands there for him: StandIns.lua), bare (he can not be shown) } each,
-- x, y, high }; nil for none.
function Party.Show(party)
    local before = at
    at = party
    if not (scene and ns.char) then return end
    scene:SetShown(at ~= nil)
    if not at then
        dressed = nil
        return
    end
    local word = Word()
    if word ~= dressed then
        dressed = word
        return Try(Dress)
    end
    if not before or before.x ~= at.x or before.y ~= at.y or before.high ~= at.high then
        if stood > 0 then return Try(Stand) end
    elseif stood > 0 then
        -- The shadows are the player's own as he stands there alone.
        Try(Stand)
    end
end

-- One of them puts something else on.
ns.On({ "UNIT_MODEL_CHANGED" }, function(_, unit)
    if not (at and scene and scene:IsVisible()) then return end
    for _, one in ipairs(at.people) do
        if unit == (one.me and "player" or one.unit) then
            dressed = nil
            return Party.Show(at)
        end
    end
end)

-- The scene, nil where there is none, and who stands in it; for the tests.
function Party.Parts() return { scene = scene, cast = cast } end
