-- What the made-up game (madeup_game.lua) has of meeting others: the numbers of those in his group and what they heal or tank
-- as, a look at one of them ("Inspect"), being invited to a group, a battlemaster's talk window, what is said in the guild's
-- chat and whispered, and the character's own gestures. Names, and what each is given and hands back, are the client's own
-- (Blizzard_APIDocumentationGenerated: PartyInfoDocumentation, GossipInfoDocumentation, ChatInfoDocumentation,
-- ChatFrameUtil; what "Inspect" calls as Blizzard_InspectUI has it).
-- In the made-up game's figures (w.game): a member of his group (madeup_group.lua) may have guid, role ("HEALER"); inspect: by
-- name, what a look at him shows: { items = { [slot] = item }, suffix = { [slot] = number }, rank, points (into the rank),
-- kills, far (he is too far away), mute (the game never answers), late (so many seconds after the rest the game has his rank
-- and his kills, and tells of it; until then those of the one before him, where keeps is set) }; inspecting: the game's own
-- window for it is open;
-- far: { [a name] = true }: who of his group is out of the game's view;
-- linked: the guild's chat is one with Discord's, where the game lets no addon write; noEmote, noAccept: "blocked" or
-- "forbidden", what the game says to a gesture, and to an addon that takes an invitation; dead: he is; popupLate: the game's
-- own question stands only after the addons have heard of it.
-- It notes: w.looked: { a name }, each look; w.accepted, w.declined: { who had invited him }; w.emotes: { a word };
-- w.blocked: { a call }.
-- For the tests: w.invites(name, guid): someone invites him; w.talk(options): he speaks to somebody, w.battlemaster(): to a
-- battlemaster, w.silent(): no more; w.guildSays(text, name, guid), w.whispers(text, name, guid): lines in the chat;
-- w.inspects(unit): he has a look at one himself, as the game's own menu does it, w.closes(): that window is closed.
local HEARD = { GUILD = "CHAT_MSG_GUILD", WHISPER = "CHAT_MSG_WHISPER" }

return function(w, env, g)
    g.inspect = g.inspect or {}
    w.looked, w.accepted, w.declined, w.emotes, w.blocked = {}, {}, {}, {}, {}
    local function Inside()
        for i = 1, 3 do
            if g.queues[i] and g.queues[i].status == "active" then return true end
        end
        return false
    end

    -- A match that runs: nobody there can be looked at any more. Until its gates open (g.state below 3) they can.
    local function Shut() return Inside() and (g.state or 3) >= 3 end

    local function Blocked(call, forbidden)
        w.blocked[#w.blocked + 1] = call
        w.fire(forbidden and "ADDON_ACTION_FORBIDDEN" or "ADDON_ACTION_BLOCKED", "KinetixPVPForever", call)
    end

    ------------------------------------------------------------------ those of his group

    local Guid = env.UnitGUID
    env.UnitGUID = function(unit)
        local its = w.unit(unit)
        if not its then return Guid(unit) end
        return its.me and Guid("player") or its.guid or "Player-9-" .. its.name:gsub(" ", "")
    end
    -- The race and the sex of one of his group, as the game has them (race: its number); and of anyone it has seen, by the
    -- number it has for him (g.seen: { class, race: its name, sex }).
    local Race, Sex = env.UnitRace, env.UnitSex
    env.UnitRace = function(unit)
        local its = w.unit(unit)
        if not its or its.me then return Race(unit) end
        if its.race then return "A race", "A race", its.race end
    end
    env.UnitSex = function(unit)
        local its = w.unit(unit)
        if not its or its.me then return Sex(unit) end
        return its.sex
    end
    env.GetPlayerInfoByGUID = function(guid)
        local its = g.seen and g.seen[guid]
        if its then return "A class", its.class, its.race, its.race, its.sex, "Someone", "" end
    end
    env.UnitGroupRolesAssigned = function(unit)
        local its = w.unit(unit)
        if Inside() then return w.secret("NONE") end
        return its and its.role or "NONE"
    end

    -- Whom the game has in view: who is far away (g.far: by name), or not in this world with him, is not.
    env.UnitIsVisible = function(unit)
        local its = w.unit(unit)
        return unit == "player" or its ~= nil and not (g.far and g.far[its.name]) and not Shut()
    end

    -- The game calls what was hooked after its own.
    env.hooksecurefunc = function(name, fn)
        local before = env[name]
        env[name] = function(...)
            before(...)
            fn(...)
        end
    end

    local looked, ready, honor                  -- the one looked at last, since when the game has him (GetTime), and whose
                                                -- rank and kills it has
    env.CanInspect = function(unit)
        local its = w.unit(unit)
        return its ~= nil and not its.me and not Shut() and not (g.inspect[its.name] or {}).far
    end
    env.NotifyInspect = function(unit)
        if not env.CanInspect(unit) then error("nobody to be looked at") end
        looked, ready = w.unit(unit), false
        local its, guid = looked, env.UnitGUID(unit)
        w.looked[#w.looked + 1] = its.name
        local shows = g.inspect[its.name] or {}
        if shows.mute then return end
        env.C_Timer.After(0.4, function()
            if looked ~= its then return end
            ready = env.GetTime()
            if not shows.late then honor = shows end
            w.fire("INSPECT_READY", guid)
            -- The game's own window opens by itself for the one it waits for.
            local waits = env.InspectFrame.unit
            if waits and env.UnitGUID(waits) == guid then g.inspecting = true end
        end)
        if shows.late then
            env.C_Timer.After(0.4 + shows.late, function()
                if looked ~= its then return end
                honor = shows
                w.fire("INSPECT_HONOR_UPDATE")
            end)
        end
    end
    env.ClearInspectPlayer = function()
        looked, ready = nil, false
        if not g.keeps then honor = nil end
    end
    function w.inspects(unit)
        g.inspecting = false
        env.NotifyInspect(unit)
        env.InspectFrame.unit = unit
    end
    function w.closes()
        g.inspecting, env.InspectFrame.unit = false, nil
        env.ClearInspectPlayer()
    end
    env.GetInspectHonorData = function()
        local its = honor
        if not its then return 0, 0, 0, 0, 0, 0, 0, 0, 0 end
        return its.today or 0, 0, 0, 0, its.kills or 0, 0, its.rank or 0, its.points or 0, its.need or 1000
    end
    local Id, Link = env.GetInventoryItemID, env.GetInventoryItemLink
    local function Of(unit)
        local its = unit ~= "player" and w.unit(unit)
        return its and ready and looked and looked.name == its.name and g.inspect[its.name] or its and {} or nil
    end
    -- slow: so many seconds after its word the game has all he wears, until then only what is in the places first.
    local function Item(its, slot)
        if its.slow and env.GetTime() - ready < its.slow then
            local there = false
            for _, one in ipairs(its.first or {}) do there = there or one == slot end
            if not there then return nil end
        end
        return its.items and its.items[slot] or nil
    end
    env.GetInventoryItemID = function(unit, slot)
        local its = Of(unit)
        if its then return Item(its, slot) end
        return Id(unit, slot)
    end
    env.GetInventoryItemLink = function(unit, slot)
        local its = Of(unit)
        if not its then return Link(unit, slot) end
        local id = Item(its, slot)
        return id and ("|cffffffff|Hitem:%d::::::%s:1:60|h[A thing]|h|r"):format(id, its.suffix and its.suffix[slot] or "") or nil
    end
    env.InspectFrame = { IsShown = function() return g.inspecting == true end }

    ------------------------------------------------------------------ being invited

    local dialog
    env.StaticPopup_FindVisible = function(which) return dialog and which == "PARTY_INVITE" and dialog or nil end
    -- stays: an addon has answered it, so the game's window stands there until somebody closes it.
    local function Over(accepted, stays)
        local its = dialog
        if not stays then dialog = nil end
        table.insert(accepted and w.accepted or w.declined, its.from)
        if its.fn then its.fn(accepted) end
    end
    env.AcceptGroup = function()
        if not dialog or dialog.taken then return end
        if g.noAccept then return Blocked("AcceptGroup()", g.noAccept == "forbidden") end
        dialog.taken = true
        Over(true, true)
    end
    env.DeclineGroup = function()
        if dialog then Over(false) end
    end
    -- He answers it himself.
    function w.answers(yes)
        dialog.taken, dialog.inviteAccepted = yes, yes and 1 or nil
        Over(yes)
    end
    -- fn(accepted): what comes of it, for the network. Not answered within a minute it is declined.
    function w.invites(name, guid, fn)
        if g.group or dialog and not dialog.taken then return false end
        local its = { from = name, fn = fn, which = "PARTY_INVITE" }
        env.C_Timer.After(60, function()
            if dialog == its and its.taken then its:Hide() elseif dialog == its then Over(false) end
        end)
        -- As the game's own window: closed without a word, it has declined.
        function its.Hide(self)
            if self.hidden then return end
            self.hidden = true
            if not self.inviteAccepted then
                if self.taken then error("the invitation he took is declined after all") end
                if dialog == self then Over(false) end
            elseif dialog == self then
                dialog = nil
            end
        end
        if not g.popupLate then dialog = its end
        w.pending = its
        w.fire("PARTY_INVITE_REQUEST", name, false, false, false, true, false, false, guid or "Player-9-0", false)
        dialog = its
        return true
    end
    function w.question() return dialog end

    ------------------------------------------------------------------ the talk window

    env.C_GossipInfo = { GetOptions = function() return g.gossip or {} end }
    function w.talk(options)
        g.gossip = options or {}
        w.fire("GOSSIP_SHOW")
    end
    -- As one has it: the choice of the battleground bears the game's own picture for it.
    function w.battlemaster(override)
        w.talk({ { gossipOptionID = 1, name = "I would like to go to the battleground.", icon = override and 132053 or 132051,
            overrideIconID = override and 132051 or nil, status = 0, flags = 0, orderIndex = 0 } })
    end
    function w.silent()
        g.gossip = nil
        w.fire("GOSSIP_CLOSED", false)
    end

    ------------------------------------------------------------------ the chat, and his gestures

    local Chat = env.C_ChatInfo.SendChatMessage
    env.C_ChatInfo.SendChatMessage = function(text, kind, ...)
        if kind == "GUILD" and g.linked then return Blocked("UNKNOWN()") end
        Chat(text, kind, ...)
    end
    -- At nobody ("none"), and quiet where he cannot make it as he runs.
    env.C_ChatInfo.PerformEmote = function(word, whom, quiet)
        if type(word) ~= "string" or whom ~= nil and type(whom) ~= "string" then error("no such gesture") end
        if g.noEmote then return Blocked("PerformEmote()", g.noEmote == "forbidden") end
        w.emotes[#w.emotes + 1] = word .. (whom == "none" and "" or " at someone") .. (quiet and "" or ", aloud")
        return true
    end
    env.UnitIsDeadOrGhost = function(unit)
        local its = w.unit(unit)
        return unit == "player" and g.dead == true or its ~= nil and g.fallen ~= nil and g.fallen[its.name] == true
    end
    local number = 0
    local function Says(kind, text, name, guid)
        number = number + 1
        w.fire(HEARD[kind], w.heard(text), w.heard(name), "", "", "", "", 0, 0, "", 0, number, w.heard(guid or "Player-9-0"), 0,
            false, false, false, false)
    end
    function w.guildSays(text, name, guid) Says("GUILD", text, name, guid) end
    function w.whispers(text, name, guid) Says("WHISPER", text, name, guid) end
end
