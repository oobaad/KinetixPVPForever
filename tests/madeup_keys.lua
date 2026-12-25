-- What the made-up game (madeup_game.lua) has of what the player presses: the action bars and the pointer's hand, the keys,
-- and the game's settings. Names, and what each is given and hands back, are the client's own description's; that a place
-- the game has not got breaks it down, and that none of it may be changed in a fight, is what is told of the real one.
-- In the made-up game's figures (w.game): bars: { [place] = { "spell", number } (one of his pet's: "pet" after that) or
-- { "macro", one of macros } or { "item",
-- number } or { "equipmentset", name } or { "flyout", number } }, where a macro that is gone from macros stays, dead; sets:
-- the names of the equipment sets; spec: which of his two specializations he is in, others: the bars of the other one; keys:
-- { [what it does] = the key }; settings: { [name] = { value, the one to begin with,
-- own = kept for each character alone, locked, secure (not in a fight), fixed, deaf (it stays as it is, without a word) } },
-- or { bits = { [number] = on }, many = how many }; secret:
-- what stands on the bars is kept from addons ("id": all but of which kind it is); nought: a macro that shows no ability has
-- the number 0 there, though it is in the list; a mount's ability picked up is the mount (a guess);
-- heavy: { [an ability's number] = true }, those that can not be picked up (forgotten since); ranks and low: madeup_kit.lua.
-- It notes: w.cursor (what the pointer holds), w.moves (how often something was put on a bar or taken off), w.changed (the
-- settings changed, "name=value" each).

local THINGS, MOUNTS = dofile("tests/things.lua"), dofile("tests/mounts.lua")
local SECRET = setmetatable({}, { __eq = function() error("a secret value compared") end })

-- The settings as a fresh game might have them, those of the addon's list (GameSettings.lua) and one more; which of them are
-- secure is as the wiki lists them (warcraft.wiki.gg, Console variables).
local function Settings()
    return { nameplateShowAll = { "0", "0" }, nameplateShowEnemies = { "1", "1" },
        nameplateShowClassColor = { "1", "1", secure = true },
        nameplateShowEnemyMinions = { "0", "0" }, nameplateShowCastBars = { "1", "1", secure = true },
        nameplateCastBarDisplay = { bits = { true, true, false, false, false }, many = 5 },
        graphicsProjectedTextures = { "1", "1" }, raidGraphicsProjectedTextures = { "1", "1" },
        showTargetOfTarget = { "0", "0", own = true, secure = true }, deselectOnClick = { "1", "1" }, TargetPriorityPvp = { "1", "1" },
        lossOfControl = { "1", "1", own = true }, doNotFlashLowHealthWarning = { "0", "0" }, showSwingTimer = { "0", "0" },
        ActionButtonUseKeyDown = { "1", "1", secure = true }, countdownForCooldowns = { "0", "0", own = true },
        cameraDistanceMaxZoomFactor = { "1.9", "1.9" }, Sound_EnableMusic = { "1", "1" },
        UnitNameEnemyPlayerName = { "1", "1" }, lockActionBars = { "1", "1" }, cameraSmoothStyle = { "4", "4" },
        nameplateThreatDisplay = { bits = { true, true, false }, many = 3 }, enableMouseoverCast = { "0", "0" },
        raidFramesDisplayIncomingHeals = { "1", "1" }, raidFramesDisplayAggroHighlight = { "1", "1" },
        raidFramesDisplayOnlyDispellableDebuffs = { "0", "0" }, raidFramesDisplayDebuffs = { "1", "1" },
        raidFramesDisplayClassColor = { "0", "0" }, raidFramesDisplayPowerBars = { "0", "0" },
        raidOptionDisplayMainTankAndAssist = { "1", "1" }, autoLootDefault = { "0", "0" }, damageMeterEnabled = { "0", "0" } }
end

return function(w, env, g, more)
    g.bars, g.keys, g.settings, g.sets = g.bars or {}, g.keys or {}, g.settings or Settings(), g.sets or {}
    g.heavy, g.spec, g.others = g.heavy or {}, g.spec or 1, g.others or {}
    w.moves, w.changed = 0, {}
    w.secret(SECRET)

    local function Free(what)
        if not env.InCombatLockdown() then return end
        w.blocked[#w.blocked + 1] = what
        error("blocked in a fight: " .. what)
    end

    ------------------------------------------------------------------ the bars and the pointer

    local function Place(number)
        if type(number) ~= "number" or number % 1 ~= 0 or number < 1 or number > 180 or number > 120 and number < 145 then
            print("The made-up game has broken down: no place " .. tostring(number) .. " on its bars")
            os.exit(1)
        end
        return number
    end
    local function Changed(number)
        w.moves = w.moves + 1
        w.fire("ACTIONBAR_SLOT_CHANGED", number)
    end
    -- The ability a macro shows, by its number; and its own number, 0 for one that is gone from the list, which stays on the
    -- bars for all that.
    local function Shows(macro)
        local shows = macro.body:match("#showtooltip ([^\n;%[]+)") or macro.body:match("/cast ([^\n;%[]+)")
        local least
        for id, its in pairs(shows and THINGS.spells or {}) do if its[1] == shows then least = math.min(least or id, id) end end
        return least
    end
    local function Number(macro)
        if g.unread then return 0 end
        for i, its in ipairs(g.macros.general) do if its == macro then return i end end
        for i, its in ipairs(g.macros.own) do if its == macro then return 120 + i end end
        return 0
    end
    env.GetMacroSpell = function(number)
        local its = number > 120 and g.macros.own[number - 120] or g.macros.general[number]
        return its and Shows(its)
    end
    local function At(place) return g.bars[Place(place)] end
    env.GetActionInfo = function(place)
        local its = At(place)
        if not its then return end
        if g.secret then return g.secret == "id" and its[1] or SECRET, SECRET end
        if its[1] ~= "macro" then return its[1], its[2], its[3] end
        local number, shows = Number(its[2]), Shows(its[2])
        if number > 0 and shows then return "macro", shows, "spell" end
        return "macro", g.nought and 0 or number
    end
    env.C_ActionBar = {
        HasAction = function(place) return At(place) ~= nil end,
        IsHighestSpellRank = function(id)
            if type(id) ~= "number" then error("no such ability") end
            return not g.low[id]
        end,
        GetActionText = function(place)
            local its = At(place)
            if its and its[1] == "macro" and Number(its[2]) > 0 then return its[2].name end
        end,
    }
    -- Into his other specialization; later: so many seconds before its bars come.
    env.C_SpecializationInfo = env.C_SpecializationInfo or {}
    env.C_SpecializationInfo.GetActiveSpecGroup = function() return g.spec end
    function w.turn(later)
        if env.InCombatLockdown() then error("not in a fight") end
        g.spec = 3 - g.spec
        w.fire("ACTIVE_TALENT_GROUP_CHANGED", g.spec, 3 - g.spec)
        local function Come()
            g.bars, g.others = g.others, g.bars
            w.fire("ACTIONBAR_SLOT_CHANGED", 0)
        end
        if later then env.C_Timer.After(later, Come) else Come() end
    end
    env.ClearCursor = function() w.cursor, w.held = nil, nil end
    env.GetCursorInfo = function() if w.cursor then return table.unpack(w.cursor) end end
    env.PickupAction = function(place)
        Free("PickupAction")
        local its = At(place)
        if w.cursor or not its then return end
        w.cursor, g.bars[place] = its, nil
        Changed(place)
    end
    env.PlaceAction = function(place)
        Free("PlaceAction")
        local its = At(place)
        if not w.cursor then return end
        w.cursor, w.held, g.bars[place] = its, nil, w.cursor
        Changed(place)
    end
    local Hold = env.PickupMacro
    env.PickupMacro = function(number)
        Hold(number)
        w.cursor = { "macro", w.held }
    end
    env.C_Spell.PickupSpell = function(id)
        if type(id) ~= "number" then error("no such ability") end
        if not g.heavy[id] and (THINGS.spells[id] or g.ranks[id]) then w.cursor = { "spell", id } end
        for mount, its in pairs(MOUNTS) do
            if its[2] == id and g.mounts[mount] then w.cursor = { "summonmount", mount } end
        end
    end
    env.C_Item.PickupItem = function(id)
        if type(id) ~= "number" then error("no such item") end
        if env.C_Item.GetItemCount(id) > 0 then w.cursor = { "item", id } end
    end
    env.C_EquipmentSet = {
        GetEquipmentSetID = function(name) for i, its in ipairs(g.sets) do if its == name then return i - 1 end end end,
        PickupEquipmentSet = function(id) w.cursor = { "equipmentset", g.sets[id + 1] or error("no such set") } end,
    }

    ------------------------------------------------------------------ the keys

    env.GetBindingKey = function(what)
        if type(what) ~= "string" then error("no such binding") end
        return g.keys[what]
    end
    -- The short form is the one on the buttons: short only in what is held besides.
    local LONG = { BUTTON3 = "Middle Mouse", MOUSEWHEELUP = "Mouse Wheel Up", MOUSEWHEELDOWN = "Mouse Wheel Down", TAB = "Tab",
        NUMPADPLUS = "Num Pad +", SPACE = "Spacebar", HOME = "Home" }
    env.GetBindingText = function(key, short)
        if not key then return "" end
        local held, plain = "", key
        while plain:match("^%u+%-.") do
            held, plain = held .. (short and plain:sub(1, 1):lower() .. "-" or plain:match("^%u+%-")), plain:gsub("^%u+%-", "", 1)
        end
        return held .. (LONG[plain] or plain:gsub("^BUTTON", "Mouse Button "):gsub("^NUMPAD", "Num Pad "))
    end

    ------------------------------------------------------------------ the settings

    local function Raw(its)
        if not its.bits then return its[1] end
        local words = {}
        for i = 1, its.many do words[i] = its.bits[i] and "1" or "0" end
        return "v1" .. table.concat(words)
    end
    local function Shut(its) return not its or its.fixed or its.deaf end
    env.C_CVar = {
        GetCVar = function(name) return g.settings[name] and Raw(g.settings[name]) or nil end,
        GetCVarDefault = function(name) return g.settings[name] and g.settings[name][2] or nil end,
        GetCVarInfo = function(name)
            local its = g.settings[name]
            if not its then return end
            return Raw(its), its[2] or "", not its.own, its.own == true, its.locked == true, its.secure == true, its.fixed == true
        end,
        SetCVar = function(name, value)
            if type(name) ~= "string" or type(value) ~= "string" then
                w.blocked[#w.blocked + 1] = "no word for " .. tostring(name)
                error("a setting holds a word")
            end
            Free("SetCVar")
            local its = g.settings[name]
            if Shut(its) then return end
            if its.bits then error("the switches of this one are set by themselves") end
            its[1], w.changed[#w.changed + 1] = value, name .. "=" .. value
            w.fire("CVAR_UPDATE", name, value)
            return true
        end,
        GetCVarBitfield = function(name, number)
            local its = g.settings[name]
            if not (its and its.bits) then return end
            if number < 1 or number > its.many then error("no such switch") end
            return its.bits[number] == true
        end,
        SetCVarBitfield = function(name, number, on)
            if type(on) ~= "boolean" then error("a switch is on or off") end
            Free("SetCVarBitfield")
            local its = g.settings[name]
            if Shut(its) or not its.bits then return end
            if number < 1 or number > its.many then error("no such switch") end
            its.bits[number], w.changed[#w.changed + 1] = on, name .. "#" .. number .. "=" .. tostring(on)
            w.fire("CVAR_UPDATE", name, Raw(its))
            return true
        end,
    }
    env.Enum.NamePlateCastBarDisplay = { SpellName = 1, SpellIcon = 2, SpellTarget = 3, HighlightImportantCasts = 4,
        HighlightWhenCastTarget = 5 }

    ------------------------------------------------------------------ a field one writes in

    function more.SetMaxLetters(self, many) self.most = many end
    function more.SetTextInsets(self, ...) self.insets = { ... } end
    -- One of several lines is as high as they take; what is marked in it, for the keys that copy: here all or nothing.
    function more.SetMultiLine(self, on) self.multi = on == true end
    function more.HighlightText(self) self.marked = self:GetText() end
    local High = getmetatable(env.UIParent).__index({ kind = "EditBox" }, "GetHeight")
    function more.GetHeight(self)
        if self.kind ~= "EditBox" or not self.multi then return High(self) end
        local lines = select(2, self:GetText():gsub("\n", "")) + 1
        return lines * self.fontSize + self.insets[3] + self.insets[4]
    end
    function more.GetVerticalScrollRange(self) return math.max(0, self.child:GetHeight() - self:GetHeight()) end
    -- It takes the keyboard by itself as it comes into sight, if it is not told otherwise.
    function more.SetAutoFocus(self, on) self.grabs = on end
    local Color = getmetatable(env.UIParent).__index({ kind = "FontString" }, "SetTextColor")
    function more.SetTextColor(self, ...)
        if self.kind == "EditBox" then self.color = { ... } else Color(self, ...) end
    end
    -- Letters written into the field that has the keyboard, one after the other; "ENTER" and "ESCAPE" are told it by name.
    function w.write(box, words)
        if not (box:HasFocus() and box:IsVisible()) then error("nothing to write in") end
        if words == "ENTER" or words == "ESCAPE" then
            return box.scripts[words == "ENTER" and "OnEnterPressed" or "OnEscapePressed"](box)
        end
        box.text, box.marked = ((box.marked == nil and box:GetText() or "") .. words):sub(1, (box.most or 255) > 0 and box.most or 9999), nil
        if box.scripts.OnTextChanged then box.scripts.OnTextChanged(box, true) end
    end
end
