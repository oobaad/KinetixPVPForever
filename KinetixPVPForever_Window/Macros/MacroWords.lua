local _, ns = ...
if not ns.NAME then return end

-- What a macro does, in a line of plain words: read from its own text, so that it says what is in there now, with his own
-- weapons and with /startattack or without. A few that do something their text does not tell have their line in
-- W.MACRO.DOES, by the macro's name.

local MacroWords = {}
ns.MacroWords = MacroWords
local W, M, Character = ns.W, ns.W.MACRO, ns.Character

local STANCES = { 2457, 71, 2458 }                  -- a warrior's, as the game numbers them
local function Stance(number) return Character.SpellName(STANCES[number]) or "" end
local SHIELD, MAIN = "17", "16"                     -- the slots a weapon goes in

-- Several in a row: "a", "a and b", "a, b and c".
local function List(all)
    if #all < 2 then return all[1] or "" end
    return W.AND:format(table.concat(all, ", ", 1, #all - 1), all[#all])
end
local function Large(words) return (words:gsub("^%l", string.upper)) end

-- What stands after a command: { name, sure (a "!" before it), whom (the word of M.WHOM), when (that of M.WHEN), stance,
-- form, again (what is not begun anew) } for each of those parted by ";".
local WHOM = { { "@focus", "focus" }, { "@cursor", "ground" }, { "@player", "self" }, { "@mouseover", "point" },
    { "@pet", "pet" } }
local WHEN = { "nocombat", "combat", "nostealth", "stealth", "noworn", "worn", "swimming", "indoors", "nopet", "pet" }
local function Read(rest)
    local all = {}
    for part in (rest .. ";"):gmatch("%s*(.-)%s*;") do
        local conditions, name = part:match("^(.-)%s*([^%[%]]*)$")
        local first, last = conditions:match("^%[(.-)%]"), conditions:match("%[([^%[%]]*)%]$")
        local its = { name = name:gsub("^!", ""):gsub("%((.-)%)$", " (%1)"), sure = name:find("^!") ~= nil }
        for _, one in ipairs(first and WHOM or ns.EMPTY) do
            if first:find(one[1], 1, true) then
                its.whom = one[2]
                break
            end
        end
        if its.whom == "point" and last:find("@player", 1, true) then its.whom = "friend" end
        for word in (first or ""):gmatch("[^,]+") do
            local key, value = word:match("^(%a+):?(.*)$")
            if key == "stance" or key == "nostance" then its.stance = { key == "stance", tonumber(value) } end
            if key == "form" or key == "noform" then its.form = { key == "form", value } end
            if key == "nochanneling" then its.again = true end
            for _, when in ipairs(WHEN) do
                if key == when then its.when = its.when or when end
            end
        end
        all[#all + 1] = its
    end
    return all
end

local function Whom(its) return its.whom and M.WHOM[its.whom] and " " .. M.WHOM[its.whom] or "" end
local function Aim(its) return M.AIM[its and its.whom or "target"] end

-- A stance or a form that is taken before all else: how that is said, nil for a line that does something else.
local function Before(all)
    for _, its in ipairs(all) do
        local form = its.form and not its.form[1] and its.form[2] ~= ""
        local named = its.name == Stance(1) or its.name == Stance(2) or its.name == Stance(3)
        if not (form or its.stance and named) then return nil end
    end
    if all[2] or all[1].when then return M.RIGHT_STANCE end
    local stance = all[1].stance
    if stance and stance[1] then return M.LEAVES:format(Stance(stance[2])) end
    return M.GOES_TO:format(all[1].name)
end

-- What a line /cast or /use does: "Vanish in combat, else Stealth"; "Kick on your focus, else your target". On whom is said
-- once where it is the same for all of them.
local function Cast(all)
    local words, one = {}, all[2] ~= nil and all[1].whom
    for _, its in ipairs(all) do one = its.whom == one and one end
    for i, its in ipairs(all) do
        local when = its.when and M.WHEN[its.when]
        words[i] = its.name .. (when and (i == 1 or i < #all) and " " .. when or "") .. (one and "" or Whom(its))
        if i == #all and i > 1 then words[i] = M.ELSE:format(words[i]) end
    end
    return table.concat(words, ", ") .. (one and "," .. Whom(all[1]) or "")
end

-- A sequence: its abilities, one with each press; or the ranks of one.
local function Sequence(rest)
    local names, one = {}, nil
    for name in rest:gsub("^reset=%S+%s*", ""):gmatch("%s*([^,]+)") do
        names[#names + 1] = name
        local plain = name:gsub("%(.-%)$", "")
        if one == nil or one == plain then one = plain else one = false end
    end
    return one and M.RANKS_UP:format(one) or M.IN_TURN:format(names[1], table.concat(names, ", ", 2))
end

-- What each other command does, before the abilities or by itself.
local DOES = {
    stopcasting = function() return M.STOPS_CAST end,
    stopattack = function() return M.STOPS_ATTACK end,
    cancelform = function() return M.LEAVES_FORM end,
    cancelaura = function(rest) return M.DROPS, rest end,
    dismount = function() return M.OFF_MOUNT end,
    petfollow = function() return M.PET_BACK end,
    petattack = function(rest) return M.PET_SENT:format(Aim(rest ~= "" and Read(rest)[1] or nil)) end,
    targetenemyplayer = function(rest) return rest == "" and M.NEAREST or M.NEAREST_NONE end,
    targetenemy = function() return M.NEXT_NONE end,
    readycheck = function() return M.ASKS_READY end,
    countdown = function(rest) return rest == "0" and M.STOPS_TIMER or M.STARTS_TIMER:format(rest) end,
    focus = function(rest) return M.SETS_FOCUS:format(Aim(Read(rest)[1])) end,
    clearfocus = function() return M.CLEARS_FOCUS end,
    assist = function(rest) return M.ASSISTS:format(rest == "focus" and M.AIM.only or Aim(Read(rest)[1])) end,
    tm = function(rest)
        local mark, aim = rest:match("%d+$"), Aim(Read(rest)[1])
        return mark == "0" and M.UNMARKS_IT:format(aim) or M.MARKS_IT:format(M.MARKS[mark], aim)
    end,
}

-- The line of one (MacroMaker.List).
function MacroWords.Line(its)
    if M.DOES[its.name] then return M.DOES[its.name] end
    local first, parts, dropped, note, attack, use, says = {}, {}, {}, nil, false, false, false
    local function Add(list, words)
        for _, one in ipairs(list) do if one == words then return end end
        list[#list + 1] = words
    end
    for line in its.text:gmatch("[^\n]+") do
        local command, rest = line:match("^/(%a+)%s*(.*)$")
        if command == "startattack" then
            attack = true
        elseif command == "p" or command == "raid" or command == "i" then
            says = true
        elseif command == "castsequence" then
            Add(parts, Sequence(rest))
        elseif command == "cast" then
            local all = Read(rest)
            local before = Before(all)
            if before and line ~= its.text and line ~= its.text:match("[^\n]+$") then
                Add(first, before)
            else
                Add(parts, Cast(all))
                -- Pressed again it would end what it began.
                if all[1].again then note = M.NOT_SHORT end
                if all[1].form or all[1].when == "nostealth" or all[1].sure and not all[2] then note = M.NOT_OFF end
            end
        elseif command == "use" then
            local slot = rest:match("^%d+$")
            use = true
            if rest:find("^%[button:2%]") then
                parts[1], note = M.MAIN_HAND:format(parts[1]), M.OFF_HAND
            else
                Add(parts, slot and (its.text:find("^#showtooltip %d") and M.TRINKETS[slot] or M.YOUR_TRINKET)
                    or Cast(Read(rest)))
            end
        elseif command == "equipslot" then
            if rest:find("%] " .. SHIELD) then Add(first, M.SHIELD_ON) elseif not rest:find("%] " .. MAIN) then
                Add(parts, rest)
            end
        elseif DOES[command] then
            local words, name = DOES[command](rest)
            if not name then
                Add(first, words)
            else
                if not dropped[1] then first[#first + 1] = words end
                dropped[#dropped + 1] = name
            end
        end
    end
    for i, words in ipairs(first) do
        if words == M.DROPS then first[i] = words:format(List(dropped)) end
    end
    -- The attack stands apart from what goes on one or else on another.
    local other = attack and List(parts):find(", ", 1, true) and not parts[2]
    if attack and not other then parts[#parts + 1] = M.AUTO_ATTACK end
    local does = other and W.AND:format(List(parts) .. ",", M.AUTO_ATTACK) or List(parts)
    if use and not first[1] and not parts[2] and not note then does = M.USES:format(does) end
    local words = first[1] and Large(table.concat(first, ", ")) or Large(does)
    if first[1] and parts[1] then words = M.THEN:format(words, does) end
    if says then words = words .. ", " .. M.TELLS_GROUP end
    return words .. "." .. (note and not parts[2] and " " .. note or "")
end
