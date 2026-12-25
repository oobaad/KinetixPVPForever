-- The made-up game's scenes for live figures, and its journal of mounts (madeup_game.lua). A scene shows where a point of it
-- is seen as the game's own camera reckons; an actor's model is there only after it was asked for a few times, and its
-- measure and what it can do are those of the client's own models (mounts.lua).
-- In the made-up game's figures (w.game): figure: { tall, low (where its box begins), loads (how often it is asked for before
-- it is there), box ("points", "half" or "none" instead of six numbers), mute (the scene does not tell where a point is seen),
-- wide (the camera sees as wide as it is told from left to right, not from corner to corner), scale (what the game says of
-- how large a mount is, "none": nothing), races (another race asked for in the player's place: "none": it gives his own all the
-- same, "error": it does not take that) }; mounts: { [its number] = true, or "favorite" }, those he has; journal: false, the
-- game has none; hidden: { [its number] = true }, those the journal does not show to him.
-- An actor notes: model (of: the one of his group it is of), animation (what it does now), does (all it was told to do, in
-- order), size, place, yaw, seated (the mount it sits on), sheathed.

local MOUNTS = dofile("tests/mounts.lua")
local SEAT = 91

return function(w, env, g)
    local scene, actors = {}, {}
    local function Numbers(name, ...)
        for i = 1, select("#", ...) do
            if type((select(i, ...))) ~= "number" then error(name .. " wants numbers") end
        end
    end
    for _, name in ipairs({ "SetCameraFieldOfView", "SetCameraNearClip", "SetCameraFarClip", "SetCameraPosition",
        "SetCameraOrientationByYawPitchRoll", "SetLightType", "SetLightDirection", "SetLightAmbientColor",
        "SetLightDiffuseColor" }) do
        scene[name] = function(self, ...)
            Numbers(name, ...)
            self.set = self.set or {}
            self.set[name] = { ... }
        end
    end
    function scene.SetLightVisible(self, on) self.lit = on end
    function scene.CreateActor(self, name, template)
        if name ~= nil or template ~= "ModelSceneActorTemplate" then error("no such actor: " .. tostring(template)) end
        local made = setmetatable({ scene = self, asked = 0, size = 1, place = { 0, 0, 0 }, yaw = 0, does = {} }, { __index = actors })
        self.actor = self.actor or made
        self.cast = self.cast or {}
        self.cast[#self.cast + 1] = made
        return made
    end
    -- Where a point is seen, from the scene's lower left corner, in the units of the whole screen.
    function scene.Project3DPointTo2D(self, x, y, z)
        Numbers("Project3DPointTo2D", x, y, z)
        local set = self.set or {}
        local at, turned, view = set.SetCameraPosition, set.SetCameraOrientationByYawPitchRoll, set.SetCameraFieldOfView
        if g.figure.mute or not (at and turned and view) then return end
        local yaw, pitch = turned[1], turned[2]
        local ahead = { math.cos(-pitch) * math.cos(yaw), math.cos(-pitch) * math.sin(yaw), math.sin(-pitch) }
        local up = { math.sin(pitch) * math.cos(yaw), math.sin(pitch) * math.sin(yaw), math.cos(pitch) }
        local side = { -math.sin(yaw), math.cos(yaw), 0 }
        local from = { x - at[1], y - at[2], z - at[3] }
        local function Along(way) return from[1] * way[1] + from[2] * way[2] + from[3] * way[3] end
        local deep = Along(ahead)
        if deep <= 0 then return end
        -- As wide as it is told from corner to corner: proved by where the character stood in the game on 2026-12-20.
        local each = self.height / 2 / math.tan(view[1] / 2 / math.sqrt(1 + (self.width / self.height) ^ 2)) / deep
        if g.figure.wide then each = self.width / 2 / math.tan(view[1] / 2) / deep end
        local scale = self:GetEffectiveScale()
        return (self.width / 2 - Along(side) * each) * scale, (self.height / 2 + Along(up) * each) * scale, 0.5
    end

    ------------------------------------------------------------------ the actors

    local byLook = {}
    for id, its in pairs(MOUNTS) do byLook[its[4]] = byLook[its[4]] or { id = id, its = its } end
    -- The player's own model, or that of one of his group whom the game has in view: anyone else's is refused.
    function actors.SetModelByUnit(self, unit, sheathed, dressed, unarmed, own, bow, race)
        local its = unit ~= "player" and w.unit(unit) or nil
        if unit ~= "player" and not (its and env.UnitIsVisible(unit)) or its and g.figure.refuses == its.name then return false end
        if race ~= nil then
            Numbers("SetModelByUnit", race)
            if g.figure.races == "error" then error("no such race") end
            if g.figure.races == "none" then race = nil end
        end
        self.before = self:GetModelFileID()
        self.model, self.asked = { sheathed = sheathed, dressed = dressed, unarmed = unarmed, own = own, bow = bow, race = race,
            of = its and its.name or nil }, 0
        self.sheathed = unarmed and "away" or sheathed and "back" or "hand"
        self.times = (self.times or 0) + 1
        return true
    end
    -- A mount, or a character of the game's own, by the addon's list of them (StandIns.lua): as large as a player's.
    -- g.figure.extras: "none", the game has none of those.
    local function Extra(look)
        for _, sexes in pairs(g.figure.extras ~= "none" and w.ns.StandIns.LIST or {}) do
            for _, some in pairs(sexes) do
                for _, display in pairs(some) do if display == look then return true end end
            end
        end
        return false
    end
    function actors.SetModelByCreatureDisplayID(self, look, own)
        Numbers("SetModelByCreatureDisplayID", look)
        if not byLook[look] and Extra(look) then
            self.before = nil
            self.model, self.asked = { extra = look }, 0
            self.times = (self.times or 0) + 1
            return true
        end
        if not byLook[look] then return false end
        self.model, self.asked = { look = look, mount = byLook[look].id, own = own }, 0
        self.times = (self.times or 0) + 1
        return true
    end
    function actors.IsLoaded(self)
        self.asked = self.asked + 1
        return self.model ~= nil and self.asked >= g.figure.loads
    end
    function actors.GetModelFileID(self)
        if not self.model then return nil end
        if self.before and self.asked < g.figure.loads + (g.figure.late or 0) then return self.before end
        return self.model.look and byLook[self.model.look].its[6] or self.model.extra and 800000 + self.model.extra
            or self.model.race and 900000 + self.model.race or 121287
    end
    function actors.GetActiveBoundingBox(self)
        if g.figure.box == "none" or self.asked < g.figure.loads then return end
        local box
        if self.model.look then
            box = byLook[self.model.look].its[7]
            if not box then return end
        else
            -- As he sits, what his model is measured from is the saddle.
            local low = (g.figure.low or 0) - (self.seated and 0.42 * g.figure.tall or 0)
            box = { -0.5, -0.6, low, 0.5, 0.6, low + g.figure.tall }
        end
        if g.figure.box == "points" then return { x = box[1], y = box[2], z = box[3] }, { x = box[4], y = box[5], z = box[6] } end
        if g.figure.box == "half" then return { x = box[1], y = box[2], z = box[3] } end
        return box[1], box[2], box[3], box[4], box[5], box[6]
    end
    function actors.SetAnimationBlendOperation(self, how)
        if how ~= 0 and how ~= 1 then error("no such way to blend") end
        self.blend = how
    end
    function actors.SetAnimation(self, animation, ...)
        Numbers("SetAnimation", animation)
        self.animation = { animation, ... }
        self.does[#self.does + 1] = animation
    end
    function actors.SetYaw(self, yaw)
        Numbers("SetYaw", yaw)
        self.yaw = yaw
    end
    function actors.SetPosition(self, x, y, z)
        Numbers("SetPosition", x, y, z)
        self.place = { x, y, z }
    end
    function actors.SetScale(self, size)
        if type(size) ~= "number" or size <= 0 then error("no such size") end
        self.size = size
    end
    function actors.SetSheathed(self, sheathed, hidden) self.sheathed = hidden and "away" or sheathed and "back" or "hand" end
    function actors.Show(self) self.shown = true end
    function actors.Hide(self) self.shown = false end
    function actors.SetShown(self, on) self.shown = on end
    function actors.CalculateMountScale(self, rider)
        if not (self.model and self.model.look and rider.model) then error("no mount and rider") end
        if g.figure.scale == "none" then return end
        return g.figure.scale or byLook[self.model.look].its[5]
    end
    function actors.AttachToMount(self, rider, animation, kit)
        Numbers("AttachToMount", animation)
        if kit ~= nil then Numbers("AttachToMount", kit) end
        rider.seated, rider.animation, rider.kit = self, { animation }, kit
        rider.does[#rider.does + 1] = "seated " .. animation
        return true
    end
    function actors.DetachFromMount(self, rider)
        if rider.seated ~= self then error("he does not sit on that") end
        rider.seated = nil
        return true
    end

    ------------------------------------------------------------------ the journal

    g.mounts, g.hidden = g.mounts or {}, g.hidden or {}
    local function Shown()
        local list = {}
        for id in pairs(MOUNTS) do
            if not (g.filtered and g.filtered[id]) then list[#list + 1] = id end
        end
        table.sort(list)
        return list
    end
    env.C_MountJournal = {
        GetMountIDs = function()
            local ids = {}
            for id in pairs(MOUNTS) do ids[#ids + 1] = id end
            table.sort(ids, function(a, b) return a > b end)
            return ids
        end,
        GetMountInfoByID = function(id)
            local its = MOUNTS[id]
            if not its then return end
            return its[1], its[2], its[3], false, g.mounts[id] ~= nil, 0, g.mounts[id] == "favorite", false, nil, g.hidden[id] == true,
                g.mounts[id] ~= nil, id, false
        end,
        -- The magicians' ball of light is no mount to sit on.
        GetMountInfoExtraByID = function(id)
            local its = MOUNTS[id]
            if not its then return end
            return its[4] ~= g.lookless and its[4] or nil, "", "", id == 2971, 230, 4, SEAT, g.kit or 0, false
        end,
        -- Its list: the first of all those there are but the ones a filter keeps out (g.filtered: { [id] = true }).
        GetNumDisplayedMounts = function() return #Shown() end,
        GetDisplayedMountID = function(place) return Shown()[place] or error("no such place in the list") end,
        Pickup = function(place)
            if place == 0 then w.cursor = { "summonmount", 268435455 } return end
            w.cursor = { "summonmount", Shown()[place] or error("no such place in the list") }
        end,
        GetMountAllCreatureDisplayInfoByID = function(id)
            return MOUNTS[id] and { { creatureDisplayID = MOUNTS[id][4], isVisible = true } } or nil
        end,
    }
    if g.journal == false then env.C_MountJournal = nil end
    return scene, actors, MOUNTS
end
