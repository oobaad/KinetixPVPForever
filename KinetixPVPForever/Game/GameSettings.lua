local _, ns = ...

-- The game's own settings that are worth having on in PVP, and those for dungeons and raids, by the groups they stand in on
-- the page Settings: the key of its words (W.OPTIONS), the game's name for it, and what that holds while it is on.
--   half    it is of use in this half of the window alone, "pvp" or "pve"
--   bit     the game keeps several switches under that name: the number of this one
--   least   so much is on, and more is too
--   with    another setting it takes besides: its name, what that holds then, and what once it is off (nil: left as it is)
-- A target's own cast bar is not among them: this game shows it whatever that setting says.

local GameSettings = {}
ns.GameSettings = GameSettings
local Ask, Text = ns.Game.Ask, ns.Game.Text

local AIMED = Enum and Enum.NamePlateCastBarDisplay and Enum.NamePlateCastBarDisplay.HighlightWhenCastTarget or 5
local THREAT = Enum and Enum.NamePlateThreatDisplay and Enum.NamePlateThreatDisplay.HealthBarColor or 3
GameSettings.GROUPS = {
    { key = "nameplates",
        { "plates", "nameplateShowAll", "1", with = { "nameplateShowEnemies", "1" } },
        { "colors", "nameplateShowClassColor", "1", half = "pvp" },
        { "pets", "nameplateShowEnemyMinions", "1", half = "pvp" },
        { "threat", "nameplateThreatDisplay", true, bit = THREAT, half = "pve" },
        { "casts", "nameplateShowCastBars", "1" },
        { "aimed", "nameplateCastBarDisplay", true, bit = AIMED } },
    { key = "target",
        { "second", "showTargetOfTarget", "1" },
        { "keep", "deselectOnClick", "0" },
        { "tab", "TargetPriorityPvp", "3", half = "pvp" },
        { "names", "UnitNameEnemyPlayerName", "1", half = "pvp" },
        { "over", "enableMouseoverCast", "1", half = "pve" } },
    { key = "group",
        { "heals", "raidFramesDisplayIncomingHeals", "1", half = "pve" },
        { "aggro", "raidFramesDisplayAggroHighlight", "1", half = "pve" },
        { "dispel", "raidFramesDisplayOnlyDispellableDebuffs", "1", with = { "raidFramesDisplayDebuffs", "1" },
            half = "pve" },
        { "classes", "raidFramesDisplayClassColor", "1", half = "pve" },
        { "power", "raidFramesDisplayPowerBars", "1", half = "pve" },
        { "tanks", "raidOptionDisplayMainTankAndAssist", "1", half = "pve" } },
    { key = "you",
        { "control", "lossOfControl", "1" },
        { "flash", "doNotFlashLowHealthWarning", "0" },
        { "swing", "showSwingTimer", "1" },
        { "meter", "damageMeterEnabled", "1", half = "pve" } },
    { key = "view",
        { "press", "ActionButtonUseKeyDown", "1" },
        { "lock", "lockActionBars", "1" },
        { "numbers", "countdownForCooldowns", "1" },
        -- The second one is the same for raids and battlegrounds, which have a quality of their own.
        { "circles", "graphicsProjectedTextures", "1", with = { "raidGraphicsProjectedTextures", "1", "0" } },
        { "loot", "autoLootDefault", "1", half = "pve" } },
    { key = "camera",
        { "camera", "cameraDistanceMaxZoomFactor", "2", least = 2 },
        { "still", "cameraSmoothStyle", "0" } },
}

-- All the names above, each with the number of its switch or false.
local NAMES = {}
for _, group in ipairs(GameSettings.GROUPS) do
    for _, its in ipairs(group) do
        NAMES[its[2]] = its.bit or false
        if its.with then NAMES[its.with[1]] = false end
    end
end

------------------------------------------------------------------ asked of the game

-- What a setting holds now, a word or whether its switch is on; nil where the game has none of that name.
local function Now(name)
    if NAMES[name] then
        local on = Ask(C_CVar and C_CVar.GetCVarBitfield, name, NAMES[name])
        if type(on) == "boolean" then return on end
        return nil
    end
    return Text(Ask(C_CVar and C_CVar.GetCVar, name))
end

-- Whether the game keeps it for each character alone, and whether it lets no one change it. What it calls secure can not be
-- changed in a fight, and no setting is changed here in one.
local function Kind(name)
    local ok, _, _, _, own, locked, _, fixed = pcall(C_CVar and C_CVar.GetCVarInfo, name)
    return ok and own == true, not ok or locked == true or fixed == true
end

local function Set(name, value)
    if NAMES[name] then return Ask(C_CVar and C_CVar.SetCVarBitfield, name, NAMES[name], value) end
    Ask(C_CVar and C_CVar.SetCVar, name, value)
end

------------------------------------------------------------------ one of them

-- Whether something it may hold is on. The game's words may write one figure in more than one way ("2", "2.0").
local function Is(its, value)
    if its.least then return (tonumber(value) or 0) >= its.least end
    return value == its[3] or tonumber(value) ~= nil and tonumber(value) == tonumber(its[3])
end

-- Whether the game has it, for an addon to change.
function GameSettings.Has(its)
    local _, shut = Kind(its[2])
    return not shut and Now(its[2]) ~= nil
end

-- Whether the game keeps it for each character alone.
function GameSettings.Own(its) return (Kind(its[2])) end

function GameSettings.On(its)
    local other = its.with and Now(its.with[1])
    return Is(its, Now(its[2])) and (other == nil or other == its.with[2])
end

-- Off is what the game has it at to begin with; where that is on, the other one of two. Whether the game did it.
function GameSettings.Switch(its, on)
    local value = its[3]
    if its.bit then
        value = on
    elseif not on then
        value = Text(Ask(C_CVar and C_CVar.GetCVarDefault, its[2]))
        if not value or Is(its, value) then value = its[3] == "1" and "0" or "1" end
    end
    Set(its[2], value)
    local other = its.with and its.with[on and 2 or 3]
    if other then Set(its.with[1], other) end
    return GameSettings.On(its) == on
end

------------------------------------------------------------------ all of them

-- Those the game has, by their groups: { key, list } each; for one half of the window without those of the other alone.
function GameSettings.Groups(half)
    local groups = {}
    for _, group in ipairs(GameSettings.GROUPS) do
        local list = {}
        for _, its in ipairs(group) do
            if (not half or (its.half or half) == half) and GameSettings.Has(its) then list[#list + 1] = its end
        end
        if list[1] then groups[#groups + 1] = { key = group.key, list = list } end
    end
    return groups
end

-- Those of them that are still off.
function GameSettings.Left(half)
    local left = {}
    for _, group in ipairs(GameSettings.Groups(half)) do
        for _, its in ipairs(group.list) do
            if not GameSettings.On(its) then left[#left + 1] = its end
        end
    end
    return left
end

-- What they hold now, to be kept with a profile: all of them, and by themselves those that are this character's alone.
function GameSettings.Read()
    local all, own = {}, {}
    for name in pairs(NAMES) do
        all[name] = Now(name)
        if Kind(name) then own[name] = all[name] end
    end
    return all, own
end

-- What they all hold now, in one line: to tell whether anything has changed.
function GameSettings.Print()
    local all, words = GameSettings.Read(), {}
    for name in pairs(NAMES) do words[#words + 1] = name .. "=" .. tostring(all[name]) end
    table.sort(words)
    return table.concat(words, ";")
end

-- They hold again what was kept, the character's own before what all have in common.
function GameSettings.Write(all, own)
    for name in pairs(NAMES) do
        local value = own[name]
        if value == nil then value = all[name] end
        if value ~= nil and value ~= Now(name) then Set(name, value) end
    end
end
