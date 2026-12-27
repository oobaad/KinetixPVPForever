local _, ns = ...
if not ns.NAME then return end

-- Several together on the stage (Stage.lua), each in what he wears, as for a photograph: the player in front, and further
-- back, at both sides of him, up to four others; of two at one side the outer one stands behind the other. The player
-- stands there as he is, and whoever is in his group and in view as the game itself shows him; anyone else as on the
-- page Guild, by the player's own model of the other one's race and in his gear (Figure.lua), and where that can not be, a
-- character of the game's own for him (StandIns.lua). Who can not be shown at all has the emblem of his class in his place.
-- They are at ease, and are seen once all of them are there, or have been waited for long enough. The scene is as large as
-- that of the player alone, and nothing in it is taken hold of.

local Party = {}
ns.Party = Party
local Game, Look, Figure, Share, KnownPlayers = ns.Game, ns.Look, ns.Figure, ns.Share, ns.KnownPlayers

Party.MOST = 5
local TOP, OUT = Look.RIM, 40                       -- the scene is as high as the window, and reaches out at either side
local HIGH = Look.HIGH - 2 * Look.RIM
-- One at a side alone, and of two there the inner and the outer one: how tall he is, and where the ground is. By how many
-- others there are: where each of them stands, by his middle in the window's units, and as which of those.
local ALONE, INNER, OUTER = { 224, 459 }, { 214, 466 }, { 198, 458 }
local LEFT, RIGHT = { 96, ALONE }, { 428, ALONE }
local PLACES = { { RIGHT }, { LEFT, RIGHT }, { { 79, OUTER }, { 161, INNER }, { 390, INNER } },
    { { 79, OUTER }, { 161, INNER }, { 365, INNER }, { 447, OUTER } } }
Party.FULL = 262                                    -- he is no taller where two stand at a side: they are to be seen
local AHEAD_OF = 0.057                              -- so far under where he is told to stand the ground is, by his height
local INWARD, FACING = math.rad(-14), math.rad(8)   -- those at the sides are turned to the middle a little, that one is not
local TALL = 2.43                                   -- as tall as this is one whose model does not tell
local LATE, OVER = 3, 15                            -- so many seconds in view they are waited for, and looked after
local FRAME = 0.1                                   -- a picture takes no longer: what does was a loading screen
local STAND = 0

local scene
local actors = {}                                   -- { actor, dress } each
-- Who stands there: { its: the one on the stage, actor, dress, x, high and foot (as above; none of the player himself),
-- there, tall } each.
local cast = {}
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

-- Where the one with this number stands, of so many others: his middle, his height, and where the ground is.
function Party.Place(i, many)
    local its = PLACES[many][i]
    return its[1], its[2][1], its[2][2]
end

------------------------------------------------------------------ where they stand

local function Ground() return at.y + AHEAD_OF * at.high end

-- He is as tall there as he is to be; the others are as far away as makes a yard so much smaller.
local function Stand()
    local he, list = cast[1], {}
    if not he.there then return end
    local foot = TOP + HIGH - Ground()
    scene.Fit({ { 0, 0, he.tall } },
        { foot = foot, top = foot + at.high, wide = math.huge, centre = OUT + at.x, ground = { 0, 0 } })
    local _, _, near = scene.See(0, 0, 0)
    local _, _, next_ = scene.See(-1, 0, 0)
    local away = next_ / (near - next_)             -- how far the camera is from him
    for _, its in ipairs(cast) do
        if its.there then
            local x, y, z = 0, 0, 0
            if its ~= he then
                x = away * (1 - at.high / its.high)
                local middle, low, each = scene.See(x, 0, 0)
                y, z = (OUT + its.x - middle) / each, (TOP + HIGH - its.foot - low) / each
            end
            its.actor:SetPosition(x, y, z)
            its.actor:SetYaw(its == he and FACING or its.x > at.x and INWARD or -INWARD)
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
-- They have their weapons in their hands, but put away where more than three stand there: there is no room for them then.
-- False where the game takes no other race; nil where it does not give the one it has in view.
local function Model(its)
    local one, away = its.its, #at.people > 3
    if one.extra then
        if its.actor:SetModelByCreatureDisplayID(one.extra, false) == false then ns.StandIns.Refused(one.extra) end
        return true
    end
    local unit = one.me and "player" or one.unit
    if unit and its.actor:SetModelByUnit(unit, away, true, false, true, false) ~= false then return true end
    if unit and not one.me then return nil end
    local race = one.its.race
    its.own = not one.me and race ~= Game.Body()
    if its.own then
        local ok = pcall(its.actor.SetModelByUnit, its.actor, "player", away, false, false, true, false, race)
        if not ok then return false end
    else
        its.actor:SetModelByUnit("player", away, one.me == true, false, true, false)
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
            local its = { its = one, actor = actors[n].actor, dress = actors[n].dress, race = one.race, sex = one.sex }
            if one.me then
                its.race, its.sex = Game.Body()
            else
                its.x, its.high, its.foot = Party.Place(i - 1, #at.people - 1)
            end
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

-- The player with some others, by their names, as they can stand there; there: those online. Of more than there is room for
-- those come first who can be shown. Each: { name, its (what is known of him), race, sex, me, unit (his place in the
-- player's group, where the game has him in view), extra (who stands there for him: StandIns.lua), class, bare: he can not
-- be shown }.
function Party.Of(names, there)
    local people, fellows = {}, {}
    for _, one in ipairs((KnownPlayers.Fellows())) do fellows[one.name] = one end
    for i, name in ipairs(names) do
        local fellow, one = fellows[name] or ns.EMPTY, { name = name, at = i, its = KnownPlayers.Facts(name, there) }
        local race, sex, class, extra, known = Figure.Of(name, one.its, there)
        one.race, one.sex, one.extra = race, sex, extra
        if fellow.unit and Game.Ask(UnitIsVisible, fellow.unit) == true and not Party.Missing(name) then
            one.unit, one.extra = fellow.unit, nil
        end
        one.class = class or one.its.class or fellow.class
        one.bare = not (one.unit or known)
        people[i] = one
    end
    table.sort(people, function(a, b)
        if #people >= Party.MOST and a.bare ~= b.bare then return b.bare end
        return a.at < b.at
    end)
    for i = #people, Party.MOST, -1 do people[i] = nil end
    table.insert(people, 1, { name = Share.Me() or "", its = Share.Mine(), me = true })
    return people
end
-- The emblems of those who can not be shown, by the pen of whoever draws the window's left.
local CREST, SMALL = 44, 38                         -- half the size of one; and where two of them stand side by side
function Party.Crests(pen, people)
    local half = #people > 3 and SMALL or CREST
    for i, one in ipairs(people) do
        if one.bare and one.class then
            local x, high, foot = Party.Place(i - 1, #people - 1)
            pen:Piece(ns.Art.Class(one.class), x - half, foot - high / 2 - half, 2 * half, 2 * half)
        end
    end
end

-- As the page in view has it: { people: as above, the player first; x, y, high: where he stands }; nil for none.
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
