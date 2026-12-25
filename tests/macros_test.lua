-- KinetixPVPForever's page Macros: every macro of every class, its two lists and the search, the line /startattack, the weapons
-- in those that take one in hand, the one picked on the stage and what it says of itself, how one comes onto a bar, and all of
-- them at once: the question before it and the way back.
-- With pve behind it the list for dungeons and raids, with all that goes over every macro of every class; without it that for
-- fights against players, and all the page does.
-- usage (from the project's folder): lua tests/macros_test.lua KinetixPVPForever [stop | write | -] [pve]
local addonDir = arg[1] or "KinetixPVPForever"
local PVP = arg[3] ~= "pve"
local Scenes = dofile("tests/scenes.lua")
local Places = dofile("tests/places.lua")
local Read = dofile("tests/read_window.lua")
local THINGS = dofile("tests/things.lua")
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

local CLASSES = { "WARRIOR", "ROGUE", "HUNTER", "MAGE", "WARLOCK", "PRIEST", "DRUID", "PALADIN", "SHAMAN" }
local RED = "You can't do that while in combat"
-- Two weapons for one hand, one for both, two shields: "Legionnaire's Cleaver" and so on.
local AXE, MACE, BLADE, SWORD, SHIELD, OTHER = 272592, 272600, 272452, 272604, 272591, 278469
local function Char(w) return w.env.KinetixPVPForeverChar end
local function Frame(w) return w.env.KinetixPVPForeverFrame end
local function Parts(w) return w.ns.MacrosPage.Parts() end
-- The word one of the two lists is picked with: 1 Basic, 2 Advanced.
local function Kind(w, which) return Parts(w).kinds.choices[which] end
local function Name(id) return THINGS.items[id][1] end
local function Lines(...) return table.concat({ ... }, "\n") end
-- One of the logs of scenes.lua, its window open on the page; game: the made-up game's figures; char: what is kept of him.
local function Open(game, char)
    local w = Scenes.day(addonDir, { game = game })
    for key, value in pairs(char or {}) do Char(w)[key] = value end
    Char(w).tab, Char(w).side = "macros", not PVP and "pve" or nil
    w.ns.Toggle()
    return w
end
local function Click(w, piece, what) check(piece and w.click(piece), "a click on " .. what) end
local function TabOf(w, key)
    for _, word in ipairs(w.ns.Tabs.Parts().words) do if word.key == key then return word end end
end
-- The tooltip's lines, a word and its figure with a colon between.
local function Tip(w, piece)
    w.enterFrame(piece)
    local words = {}
    for i, line in ipairs(w.tooltip.shown and w.tooltip.lines or {}) do
        words[i] = line.right and line.text .. ": " .. line.right or line.text
    end
    w.leaveFrame(piece)
    check(not w.tooltip.shown, "the tooltip goes with the pointer")
    return table.concat(words, " | ")
end
-- Nothing wrong in how what is in view stands; what was cut short, if anything, in a line. Only a line of the picked macro's
-- own text may be, where the weapons stand beside it, and then all of that is under the pointer.
local function Stands(w, what)
    local at, parts = Places(w), Parts(w)
    for _, wrong in ipairs(at.wrong) do check(false, what .. ": " .. wrong) end
    count = count + 1
    local own, cut, short = {}, {}, false
    for _, line in ipairs(parts.now and parts.lines or {}) do if line.shown then own[line.text] = true end end
    for _, words in ipairs(at.cut) do
        if own[words] then short = true else cut[#cut + 1] = words end
    end
    if short then
        same(Tip(w, parts.over), parts.now.name .. " | " .. parts.now.text:gsub("\n", " | "), what .. ": all of its text under the pointer")
    end
    return table.concat(cut, ", ")
end
-- The macros there are for him, by their names.
local function All(w)
    local list, by = (w.ns.MacroMaker.List()), {}
    for _, its in ipairs(list) do by[its.name] = its end
    return by, list
end
local function Text(w, name) return (All(w)[name] or {}).text end
-- The page's list, without the sign for the one picked: there is always one, and that one stands on the stage; none where
-- nothing is found.
local function Macros(w)
    local words, picked = Read.Macros(w):gsub("%*", "")
    local parts = Parts(w)
    if parts.none.shown then
        same(picked .. " " .. Read.Picked(w), "0 nobody", "none found: none picked")
        return words
    end
    same(picked .. " " .. parts.title.text, "1 " .. parts.now.name, "one is picked, and stands on the stage")
    return words
end
-- Both lists, as they are read on the page.
local function Both(w)
    local lists = {}
    for i, chip in ipairs({ Kind(w, 1), Kind(w, 2) }) do
        Click(w, chip, "one of the two lists")
        lists[i] = Macros(w)
    end
    Click(w, Kind(w, 1), "Basic")
    return lists[1], lists[2]
end
-- What is written in the field, letter for letter, and read once the page has been drawn after it.
local function Search(w, words)
    Parts(w).field:SetFocus()
    w.typeIn(Parts(w).field, words)
    w.pass(0.1)
    return Macros(w)
end
local function Listed(w)
    local words = {}
    for _, key in ipairs({ "general", "own" }) do
        local names = {}
        for i, its in ipairs(w.game.macros[key]) do names[i] = its.name end
        words[#words + 1] = key .. ": " .. table.concat(names, ", ")
    end
    return table.concat(words, "; ")
end

------------------------------------------------------------------ the macros of every class

-- Each is one the game takes: a name of sixteen letters at most, no two of one name, 255 letters at most, nothing left open
-- in its text, its picture one there is, every line a command the game has with conditions it has, every ability and item in
-- it named as the client names it. And the page stands as it should, nothing cut.
local COMMANDS, ALONE = {}, {}
for word in ("cast use equip equipslot cancelaura castsequence"):gmatch("%a+") do COMMANDS[word] = true end
-- No ability is named behind these.
for word in ("startattack stopattack stopcasting cancelform petattack petfollow petstay petpassive petdefensive focus "
    .. "clearfocus assist targetenemyplayer targetenemy tm dismount readycheck countdown p petautocasttoggle"):gmatch("%a+") do
    COMMANDS[word], ALONE[word] = true, true
end
-- Behind these stands no ability, but a word or a number.
local WORDS = { tm = true, countdown = true, p = true, petautocasttoggle = true }
local CONDITIONS = {}
for word in ("harm noharm help dead nodead exists noexists combat nocombat stance nostance form noform stealth nostealth "
    .. "worn noworn pet nopet nochanneling mounted nomounted swimming indoors button @cursor @focus @mouseover @pet @player "
    .. "@targettarget")
    :gmatch("%S+") do CONDITIONS[word] = true end
local named = {}
for _, list in ipairs({ THINGS.spells, THINGS.items }) do for _, its in pairs(list) do named[its[1]] = true end end
for _, its in pairs(MOUNTS) do named[its[1]] = true end
for slot = 13, 17 do named[tostring(slot)] = true end
-- What stands behind the words in brackets of a line, part by part, without a slot's number and an ability's rank.
local function Names(line)
    local word, rest = line:match("^[#/](%a+)%s*(.*)$")
    local parts = {}
    for part in rest:gsub("%b[]", ""):gsub("^reset=%S+ ", ""):gsub("^%s*reset=%S+ ", ""):gmatch(word == "castsequence" and "[^,;]+" or "[^;]+") do
        part = part:gsub("%(Rank %d+%)%s*$", ""):match("^%s*(.-)%s*$")
        if word == "equipslot" then part = part:gsub("^1[67] ", "") end
        part = part:gsub("^!", "")
        if part ~= "" then parts[#parts + 1] = part end
    end
    return parts
end

-- The abilities that are cast for a while, by their names; and those after which the next one is not.
local LONG, AT_ONCE = {}, {}
for id in pairs(dofile("tests/casts.lua")) do LONG[THINGS.spells[id] and THINGS.spells[id][1] or id] = true end
for _, id in ipairs({ 12043, 17116, 16188 }) do AT_ONCE[THINGS.spells[id][1]] = true end
-- Whether a text stops his own cast and then begins one: pressed twice it would never be done.
local function Stops(text)
    local stopped = false
    for line in text:gmatch("[^\n]+") do
        if line == "/stopcasting" then stopped = true end
        for _, part in ipairs(stopped and line:find("^/cast") and Names(line) or {}) do
            if AT_ONCE[part] then stopped = false elseif LONG[part] then return true end
        end
    end
    return false
end
check(Stops("/stopcasting\n/cast Fear") and not Stops("/stopcasting\n/cast Presence of Mind\n/cast Polymorph")
    and not Stops("/cast Fear") and not Stops("/stopcasting\n/cast Counterspell"), "what is told from what")

-- What the stage says a macro does: a sentence in plain words, with nothing of the text's own signs in it. It tells of the
-- auto attack where the text begins it, and nowhere else; those with a line of their own (Words.lua) may say it otherwise.
local function Sentence(w, its, what)
    local line = w.ns.MacroWords.Line(its):gsub("Eureka!", "Eureka")    -- the one name with such a sign in it
    check(line:find("^%u") and line:find("[%l%d]%)?%.$") and not line:find("[%[%]/{}@#;!%%\n]") and not line:find("  ", 1, true)
        and not line:find(" [.,]") and not line:find("item:", 1, true) and not line:find("nil", 1, true), what .. ": in plain words, " .. line)
    check(w.ns.W.MACRO.DOES[its.name] or (its.text:find("/startattack", 1, true) ~= nil) == (line:find("auto attack", 1, true) ~= nil),
        what .. ": whether it swings, " .. line)
    return line
end

local texts, tells = {}, {}                         -- all of them, for the file they are compared with; what each says it does
for _, class in ipairs(CLASSES) do                                                                      -- all of it in each part
    for _, side in ipairs({ "Horde", "Alliance" }) do
        for _, attack in ipairs({ true, false }) do
            local w = Open({ class = class, faction = side, worn = { [16] = AXE, [17] = SHIELD, [18] = 3108 }, bags = { SWORD },
                mounts = { [12] = true } }, { attack = attack })
            local names, many, short = {}, 0, 0
            for _, its in ipairs(select(2, All(w))) do
                local what = class .. ", " .. side .. ", " .. its.name
                many, short = many + 1, short + (its.basic and 1 or 0)
                check(#its.name <= 16 and its.name:find("%S") and not names[its.name], what .. ": a name of its own")
                names[its.name] = true
                check(#its.text <= 255 and not its.text:find("[{}]") and not its.text:find("\n\n") and not its.text:find("\n$"),
                    what .. ": a text the game takes")
                check(type(its.icon) == "number", what .. ": its picture")
                local tell = its.name .. ": " .. Sentence(w, its, what)
                if side == "Horde" and attack then
                    tells[class] = tells[class] and tells[class] .. " | " .. tell or tell
                end
                check(its.known and not its.made, what .. ": learned, and none there yet")
                for line in its.text:gmatch("[^\n]+") do
                    local word = line:match("^/(%l+)")
                    check(COMMANDS[word] or line:match("^#showtooltip"), what .. ": " .. line)
                    for _, part in ipairs(ALONE[word] and {} or Names(line)) do check(named[part], what .. ": nothing of the name " .. part) end
                    if ALONE[word] and not WORDS[word] and line ~= "/assist focus" then same(#Names(line), 0, what .. ": nothing behind " .. line) end
                    for brackets in line:gmatch("%b[]") do
                        for part in brackets:sub(2, -2):gmatch("[^,]+") do
                            check(CONDITIONS[part:match("^@?%l+")], what .. ": a condition the game has, " .. part)
                        end
                    end
                end
                check(select(2, its.text:gsub("#showtooltip", "")) <= 1 and not its.text:find(".#"), what .. ": its first line first")
                check(not Stops(its.text), what .. ": his own cast is not cut off by the next press")
                check(not its.text:find("petpassive", 1, true), what .. ": the pet is called back, not kept passive")
                check(not its.text:lower():find("mod"), what .. ": on every key, whatever is held with it")
                same(select(2, its.text:gsub("%[", "")), select(2, its.text:gsub("%]", "")), what .. ": its brackets")
                local alone = its.text:match("^#showtooltip ([^\n]+)\n/cast ([^\n]+)$")
                check(not alone or alone:find("[", 1, true) or its.text ~= ("#showtooltip %s\n/cast %s"):format(alone, alone), what
                    .. ": more than its ability alone")
                check(attack or not its.text:find("/startattack", 1, true) or its.name == "Cancel BoP", what .. ": no swinging unasked")
                if side == "Horde" then
                    local line = ("%s%s | %s | %s%s | %s"):format(class, attack and "" or ", no /startattack", its.group, its.name,
                        its.basic and "" or " (Advanced)", (its.text:gsub("\n", " / ")))
                    -- Without that line only those that are different.
                    if attack then
                        texts[#texts + 1] = line
                        texts[class .. its.name] = its.text
                    elseif texts[class .. its.name] ~= its.text then
                        texts[#texts + 1] = line
                    end
                end
            end
            check(many >= 44 and short >= 15 and many - short >= 20, ("%s has so many: %d, %d of them Basic"):format(class, many, short))
            -- On the page every one of them is in one of the two lists.
            local shown = {}
            for i, chip in ipairs({ Kind(w, 1), Kind(w, 2) }) do
                w.click(chip)
                local pane = Parts(w).pane
                check(i == 2 or not pane.knob.shown, class .. ": Basic is all in view")
                while true do
                    same(Stands(w, class .. "'s macros, " .. side), "", "nothing cut")
                    local before = pane.offset
                    pane.Move(250)
                    if pane.offset == before then break end
                end
                for _, row in ipairs(Parts(w).rows) do
                    if row.shown then
                        check(not shown[row.its.name], class .. ": once, " .. row.its.name)
                        shown[row.its.name] = true
                        same(row.icon.file, row.its.icon, class .. ": its picture, " .. row.its.name)
                    end
                end
            end
            for name in pairs(names) do check(shown[name], class .. ": on the page, " .. name) end
        end
    end
end

-- Every text as it was read and approved (macro_texts.txt, for dungeons and raids macro_texts_pve.txt); written anew by "write".
do
    local NAME = PVP and "tests/macro_texts.txt" or "tests/macro_texts_pve.txt"
    if arg[2] == "write" then
        local file = assert(io.open(NAME, "wb"))
        file:write(table.concat(texts, "\n"), "\n")
        file:close()
    end
    local wanted, other = {}, 0
    for line in io.lines(NAME) do wanted[#wanted + 1] = line:gsub("\r$", "") end
    same(#texts, #wanted, "as many macros as were read")
    for i, line in ipairs(texts) do
        if line ~= wanted[i] then
            other = other + 1
            if other <= 3 then print(("  now    [%s]\n  wanted [%s]"):format(line, tostring(wanted[i]))) end
        end
    end
    same(other, 0, "each as it was read")
end

------------------------------------------------------------------ as he would write them himself

-- Knowing all there is but those.
local function Without(...)
    local not_ = {}
    for _, id in ipairs({ ... }) do not_[id] = true end
    return setmetatable({}, { __index = function(_, id) return not_[id] == nil or nil end })
end
if PVP then
    local w = Open({ worn = { [16] = SWORD }, bags = { AXE, SHIELD, 14530 }, knows = Without(1310317) })
    local HAND, ARM = "/equipslot [noworn:Shields] 16 " .. Name(AXE), "/equipslot [noworn:Shields] 17 " .. Name(SHIELD)
    for name, text in pairs({
        Charge = Lines("#showtooltip Charge", "/startattack", "/cast [nostance:1] Battle Stance", "/cast Charge"),
        Intercept = Lines("#showtooltip Intercept", "/startattack", "/cast [nostance:3] Berserker Stance", "/cast Intercept"),
        ["Charge focus"] = Lines("#showtooltip Charge", "/cast [nostance:1] Battle Stance", "/cast [@focus,harm,nodead][] Charge"),
        ["Charge/Intercept"] = Lines("#showtooltip [combat] Intercept; Charge", "/startattack",
            "/cast [nocombat,nostance:1] Battle Stance", "/cast [combat,nostance:3] Berserker Stance", "/cast [combat] Intercept; Charge"),
        Kick = Lines("#showtooltip [worn:Shields] Shield Bash; Pummel", "/stopcasting",
            "/cast [worn:Shields,stance:3] Defensive Stance; [noworn:Shields,nostance:3] Berserker Stance",
            "/cast [worn:Shields] Shield Bash; Pummel"),
        ["Kick focus"] = Lines("#showtooltip Pummel",
            "/cast [worn:Shields,stance:3] Defensive Stance; [noworn:Shields,nostance:3] Berserker Stance",
            "/cast [@focus,harm,nodead,worn:Shields][worn:Shields] Shield Bash; [@focus,harm,nodead][] Pummel"),
        ["Shield Bash"] = Lines("#showtooltip Shield Bash", HAND, ARM, "/cast [stance:3] Defensive Stance", "/cast Shield Bash"),
        Hamstring = Lines("#showtooltip Hamstring", "/startattack", "/cast [stance:2] Battle Stance", "/cast Hamstring"),
        ["Mortal Strike"] = Lines("#showtooltip Mortal Strike", "/startattack", "/cast Mortal Strike"),
        Overpower = Lines("#showtooltip Overpower", "/startattack", "/cast [nostance:1] Battle Stance", "/cast Overpower"),
        Execute = Lines("#showtooltip Execute", "/startattack", "/cast [stance:2] Berserker Stance", "/cast Execute"),
        ["Shield Slam"] = Lines("#showtooltip Shield Slam", "/startattack", HAND, ARM, "/cast Shield Slam"),
        ["Shield Wall"] = Lines("#showtooltip Shield Wall", HAND, ARM, "/cast [nostance:2] Defensive Stance", "/cast Shield Wall"),
        ["Last Stand+Wall"] = Lines("#showtooltip Shield Wall", "/cast Last Stand", HAND, ARM, "/cast [nostance:2] Defensive Stance",
            "/cast Shield Wall"),
        ["Shield swap"] = Lines("#showtooltip " .. Name(SHIELD), "/stopcasting",
            ("/equipslot [noworn:Shields] 16 %s; 16 %s"):format(Name(AXE), Name(SWORD)), ARM),
        ["Battle Stance"] = Lines("#showtooltip Battle Stance", "/cast Battle Stance", "/equip [worn:Shields] " .. Name(SWORD)),
        ["Bandage self"] = "#showtooltip\n/use [@player] Heavy Runecloth Bandage", Insignia = "#showtooltip\n/use Greater Insignia of the Horde",
        Healthstone = "#showtooltip\n/use Major Healthstone\n/use Greater Healthstone\n/use Healthstone\n/use Lesser Healthstone\n"
            .. "/use Minor Healthstone",
        ["Healing potion"] = "#showtooltip\n/use Major Healing Draught", ["Cancel BoP"] = "/cancelaura Blessing of Protection\n/startattack",
        ["Set focus"] = "/focus [@mouseover,harm,nodead][]", ["Nearest player"] = "/targetenemyplayer",
        ["Cancel Heroic"] = "/stopcasting" }) do
        same(Text(w, name), text, name)
    end
    -- With shorter names there is room for the picture of what it takes next. However long they are, none is missing: the
    -- longest there is of every kind.
    local HIS, DEFLECTOR, REAPER = 2244, 12602, 12784
    w = Open({ worn = { [16] = REAPER }, bags = { HIS, DEFLECTOR } })
    same(Text(w, "Shield swap"), Lines("#showtooltip [noworn:Shields] Draconian Deflector; Arcanite Reaper", "/stopcasting",
        "/equipslot [noworn:Shields] 16 Krol Blade; 16 Arcanite Reaper", "/equipslot [noworn:Shields] 17 Draconian Deflector"), "shorter names")
    local long = {}
    for id, its in pairs(THINGS.items) do
        local kind = ({ INVTYPE_WEAPON = 1, INVTYPE_WEAPONMAINHAND = 1, INVTYPE_SHIELD = 2, INVTYPE_2HWEAPON = 3 })[its[3]]
        if kind and not (long[kind] and #Name(long[kind]) >= #its[1]) then long[kind] = id end
    end
    for class, many in pairs({ WARRIOR = 81, PALADIN = 54, SHAMAN = 50 }) do
        w = Open({ class = class, worn = { [16] = long[3], [18] = 3108 }, bags = { long[1], long[2] }, mounts = { [12] = true } })
        same(#select(2, All(w)), many, class .. ": all of them with the longest names, " .. Name(long[3]))
        check(Text(w, "Shield swap") ~= nil, class .. ": the swap too")
    end
    -- Words as long as other languages have them: Pummel alone, where there is no room for both.
    w = Open({ shields = "Schilde und Schildchen aus Holz" })
    same(Text(w, "Kick focus"), Lines("#showtooltip Pummel", "/cast [nostance:3] Berserker Stance", "/cast [@focus,harm,nodead][] Pummel"),
        "longer words")
    -- Who has the talent Vanguard charges from Defensive Stance too; without a shield none is put on.
    w = Open({ worn = { [16] = SWORD }, bags = { AXE } })
    same(Text(w, "Charge"), Lines("#showtooltip Charge", "/startattack", "/cast [stance:3] Defensive Stance", "/cast Charge"), "with Vanguard")
    same(Text(w, "Shield Bash"), Lines("#showtooltip Shield Bash", "/cast [stance:3] Defensive Stance", "/cast Shield Bash"),
        "no shield to bash with")
    same(Text(w, "Shield Wall"), Lines("#showtooltip Shield Wall", "/cast [nostance:2] Defensive Stance", "/cast Shield Wall"), "nor for the wall")
    same(Text(w, "Shield Slam"), Lines("#showtooltip Shield Slam", "/startattack", "/cast Shield Slam"), "nor for the slam")
    for _, name in ipairs({ "Shield swap", "Last Stand+Wall", "Defensive Stance" }) do same(Text(w, name), nil, "none without one: " .. name) end
    -- Without /startattack, of the plain ones nothing is left.
    w = Open({ worn = { [16] = SWORD }, bags = { AXE, SHIELD } }, { attack = false })
    same(Text(w, "Execute"), Lines("#showtooltip Execute", "/cast [stance:2] Berserker Stance", "/cast Execute"), "not wanted")
    same(Text(w, "Mortal Strike"), nil, "nothing but the ability itself")

    -- The other classes: what is filled in for them, and what only they have.
    for _, its in ipairs({
        { "ROGUE", "Gouge", "#showtooltip Gouge\n/stopattack\n/cast Gouge" },
        -- One press does both; a line for each of them, as a sequence stops at the first that has to cool down.
        { "ROGUE", "Trinket + Vanish", "#showtooltip Vanish\n/stopattack\n/use Greater Insignia of the Horde\n/cast Vanish" },
        { "ROGUE", "Opener", "#showtooltip [stealth] Cheap Shot; Sinister Strike\n/cast [stealth] Cheap Shot; Sinister Strike\n"
            .. "/startattack [nostealth]" },
        { "ROGUE", "Opener", "#showtooltip [stealth] Cheap Shot; Sinister Strike\n/cast [stealth] Cheap Shot; Sinister Strike", attack = false },
        { "HUNTER", "Multi-Shot", "#showtooltip Multi-Shot\n/cast Multi-Shot\n/cast !Auto Shot" },
        { "HUNTER", "Wing Clip", "#showtooltip Wing Clip\n/startattack\n/cast Wing Clip" },
        { "HUNTER", "Wing Clip", nil, attack = false }, { "HUNTER", "Multi-Shot", nil, attack = false },
        { "HUNTER", "Aimed Shot", "#showtooltip Aimed Shot\n/cast Aimed Shot\n/cast !Auto Shot" },
        { "HUNTER", "Auto Shot", "#showtooltip Auto Shot\n/targetenemyplayer [noexists][help]\n/cast !Auto Shot" },
        { "WARRIOR", "Execute", "#showtooltip Execute\n/startattack\n/cast [stance:2] Battle Stance\n/cast Execute", knows = Without(2458) },
        { "WARRIOR", "Rage potion", "#showtooltip Mighty Rage Potion\n/use Mighty Rage Potion", knows = Without(2687) },
        { "MAGE", "Ice Block", "#showtooltip Ice Block\n/stopcasting\n/cast Ice Block" },
        { "MAGE", "Arcane Missiles", "#showtooltip Arcane Missiles\n/cast [nochanneling:Arcane Missiles] Arcane Missiles" },
        { "WARLOCK", "Spell Lock", "#showtooltip Spell Lock\n/cast [@focus,harm,nodead][] Spell Lock" },
        { "PRIEST", "Dispel", "#showtooltip Dispel Magic\n/cast [@mouseover,exists,nodead][exists,nodead][@player] Dispel Magic" },
        { "DRUID", "Bash", "#showtooltip Bash\n/cast [noform:1] Dire Bear Form\n/cast Bash" },
        { "DRUID", "Bash", "#showtooltip Bash\n/cast [noform:1] Bear Form\n/cast Bash", knows = Without(9634) },
        { "PALADIN", "Freedom", "#showtooltip Blessing of Freedom\n/cast [@mouseover,help,nodead][help,nodead][@player] Blessing of Freedom" },
        { "SHAMAN", "Grounding", "#showtooltip Grounding Totem\n/stopcasting\n/cast Grounding Totem" } }) do
        w = Open({ class = its[1], knows = its.knows }, { attack = its.attack })
        same(Text(w, its[2]), its[3], its[1] .. "'s " .. its[2])
    end
    -- The bow, gun, crossbow or throwing weapon he wears decides which of the four he shoots with; none without one.
    for id, name in pairs({ [3108] = "Throw", [2504] = "Shoot Bow", [2508] = "Shoot Gun", [15807] = "Shoot Crossbow" }) do
        w = Open({ worn = { [18] = id } })
        same(Text(w, name), ("#showtooltip %s\n/cast [@mouseover,harm,nodead][] %s"):format(name, name), "he wears one: " .. name)
        w = Open({ class = "ROGUE", worn = { [18] = id } })
        same(Text(w, "Ranged focus"), ("#showtooltip %s\n/cast [@focus,harm,nodead][] %s"):format(name, name), "a rogue's: " .. name)
    end
    w = Open({ worn = {} })
    for _, name in ipairs({ "Throw", "Shoot Bow", "Shoot Gun", "Shoot Crossbow" }) do same(Text(w, name), nil, "nothing to shoot with") end

    -- What he has with him, the best of it; what he wears before what is in his bags; nothing of it: the best there is.
    for _, its in ipairs({ { { 8544, 6451 }, "Horde", 8544, 274444 }, { { 14529, 14530 }, "Alliance", 14530, 274445 },
        { { 18834 }, "Horde", 14530, 18834 }, { { 18834, 274444 }, "Horde", 14530, 274444 }, { { 18854 }, "Alliance", 14530, 18854 },
        { { 274444 }, "Horde", 14530, 18834, worn = { [13] = 18834 } }, { { 274445 }, "Alliance", 14530, 18863, worn = { [14] = 18863 } },
        { { 8544, 18851 }, "Horde", 8544, 18851, bank = { [14530] = 20, [274444] = 1 } } }) do
        w = Open({ bags = its[1], faction = its[2], worn = its.worn, bank = its.bank })
        same(Text(w, "Bandage self") .. " / " .. Text(w, "Insignia"), ("#showtooltip\n/use [@player] %s / #showtooltip\n/use %s"):format(Name(its[3]),
            Name(its[4])), its[2] .. ", with " .. table.concat(its[1], " "))
    end
    -- Of what he carries only what he can use at his level; what he could have, where he carries none of that. A bandage asks for
    -- skill instead: the best he carries, at any level.
    for _, its in ipairs({ { 20, { 13446, 858 }, "Lesser Healing Potion", "Wool Bandage" }, { 20, { 13446 }, "Healing Potion", "Wool Bandage" },
        { 45, { 13446, 858 }, "Major Healing Potion", "Heavy Mageweave Bandage" }, { 40, { 14530, 8544, 1710 }, "Greater Healing Potion",
            "Heavy Runecloth Bandage" } }) do
        w = Open({ level = its[1], bags = its[2] })
        same(Text(w, "Healing potion"):gsub("^.+/use ", "") .. ", " .. Text(w, "Bandage self"):gsub("^.+%] ", ""), its[3] .. ", " .. its[4],
            ("at level %d with %s"):format(its[1], table.concat(its[2], " ")))
    end
    for _, its in ipairs({ { "Bandage self", "Horde", { 14530, 14529, 8545, 8544, 6451, 6450, 3531, 3530, 2581, 1251 } },
        { "Insignia", "Horde", { 18834, 18845, 18846, 18849, 18850, 18851, 18852, 18853 } },
        { "Insignia", "Alliance", { 18854, 18856, 18857, 18858, 18859, 18862, 18863, 18864 } },
        { "Healing potion", "Horde", { 17348, 13446, 17349, 3928 } }, { "Grenade", "Horde", { 15993, 4390 } } }) do
        for _, id in ipairs(its[3]) do
            w = Open({ bags = { id }, faction = its[2] })
            same(Text(w, its[1]):gsub("^.+/use ", ""):gsub("^%[@%l+%] ", ""), Name(id), its[1] .. " with the one he has: " .. id)
        end
    end

    -- A trinket's picture is that of what he wears there; the burst takes the one that is not his insignia; nothing worn: the
    -- game's question mark.
    w = Open({ worn = { [13] = 274444, [14] = 20072 } })
    same(All(w)["Top trinket"].icon .. " " .. All(w)["Bottom trinket"].icon, THINGS.items[274444][2] .. " " .. THINGS.items[20072][2], "as they are")
    check(Text(w, "Burst"):find("\n/use 14\n", 1, true) ~= nil, "the lower one to burst with")
    w = Open({ worn = { [13] = 20072, [14] = 274444 } })
    check(Text(w, "Burst"):find("\n/use 13\n", 1, true) ~= nil, "the upper one, where the insignia is the lower")
    w = Open({ worn = {} })
    same(All(w)["Top trinket"].icon, 134400, "none")

    -- The mount is the one picked for him (Mounts.lua), else one of those he has; without any there is no such macro.
    w = Open({ mounts = { [12] = true, [82] = true }, knows = Without(783, 2645) }, { mount = 82 })
    same(Text(w, "Mount") .. " " .. All(w).Mount.icon, "#showtooltip Black War Wolf\n/cast [nomounted] Black War Wolf\n/dismount [mounted] "
        .. MOUNTS[82][3], "the one picked")
    w = Open({ class = "DRUID", mounts = { [12] = true } }, { mount = 82 })
    check(Text(w, "Mount"):find("/cancelform\n", 1, true) and Text(w, "Mount"):find("Black Wolf", 1, true), "one he has, out of his form first")
    same(Text(Open({ mounts = {} }), "Mount"), nil, "none")

    -- What takes several abilities is there only with all of them; what is a talent's or a race's only with it.
    for _, its in ipairs({ { "MAGE", "Instant Pyro", { 12043 }, false }, { "MAGE", "Instant Pyro", { 11366 }, false },
        { "MAGE", "Instant Pyro", { 12043, 11366 }, true }, { "WARRIOR", "Sweep+Whirlwind", { 1680 }, false },
        { "WARRIOR", "Sweep+Whirlwind", { 1680, 12292 }, true }, { "WARRIOR", "Shield Slam", {}, false },
        { "DRUID", "War Stomp", {}, false }, { "DRUID", "War Stomp", { 20549 }, true } }) do
        local knows = {}
        for _, id in ipairs(its[3]) do knows[id] = true end
        same(Text(Open({ class = its[1], knows = knows, bags = { SHIELD, AXE } }), its[2]) ~= nil, its[4], its[2] .. " with " .. table.concat(its[3],
            " "))
    end
    -- One that is there for all of a class is not his yet with half of what is in it.
    for _, its in ipairs({ { "WARRIOR", "Charge/Intercept", 100, 20252 }, { "WARRIOR", "Charge + slow", 100, 1715 },
        { "WARRIOR", "Rage + Shout", 6673, 2687 }, { "ROGUE", "Cheap/Kidney", 1833, 408 }, { "ROGUE", "Vanish + Cheap", 1856, 1833 },
        { "ROGUE", "Stealth/Sap", 1784, 2070 }, { "ROGUE", "Stealth/Vanish", 1784, 1856 }, { "ROGUE", "Evasion + Sprint", 5277, 2983 },
        { "HUNTER", "Melee", 2973, 1495 } }) do
        local function Known(...)
            local knows = {}
            for _, id in ipairs({ ... }) do knows[id] = true end
            return tostring(All(Open({ class = its[1], knows = knows }))[its[2]].known)
        end
        same(Known(its[3]) .. " " .. Known(its[4]) .. " " .. Known(its[3], its[4]), "false false true", its[2] .. ": with either, and with both")
    end
    -- What a pet has only from a level on, and a sequence that wants every rank there is.
    for _, its in ipairs({ { "WARLOCK", "Sacrifice", 16 }, { "WARLOCK", "Seduce", 26 }, { "WARLOCK", "Spell Lock", 36 },
        { "HUNTER", "Pet dash", 30 }, { "MAGE", "Sheep by rank", 60 } }) do
        local before, after = All(Open({ class = its[1], level = its[3] - 1 }))[its[2]], All(Open({ class = its[1], level = its[3] }))[its[2]]
        same(tostring(before.known) .. " " .. tostring(before.from) .. " " .. tostring(after.known) .. " " .. tostring(after.from),
            ("false %d true nil"):format(its[3]), its[2] .. ": from its level on")
    end
    -- The picture of one for several abilities is that of the first he has.
    same(All(Open({ knows = Without(12328) })).Burst.icon .. " " .. All(Open()).Burst.icon, THINGS.spells[2687][2] .. " " .. THINGS.spells[12328][2],
        "by what he has")
end

------------------------------------------------------------------ for every race, level and form

do
    -- What belongs to his race, over what anybody has: once in the list, whatever his class. With all the weapons there are
    -- macros for, and all of it is in view on the shorter list.
    local ARMED = { [16] = AXE, [17] = SHIELD }
    for _, its in ipairs({ { "Orc", "Horde", "Racial + trinket, Shatter Curse" }, { "Troll", "Horde", "Racial + trinket, Rapid Regen" },
        { "Scourge", "Horde", "Will of Forsaken, Cannibalize" }, { "Tauren", "Horde", "War Stomp" },
        { "Human", "Alliance", PVP and "Will to Survive, Perception" or "Will to Survive" }, { "Dwarf", "Alliance", "Stoneform" },
        { "NightElf", "Alliance", "Racial + trinket, Shadowmeld" }, { "Gnome", "Alliance", "Racial + trinket, Escape Artist" },
        { "Skyborne", "Horde", "Walk on Air" } }) do                                                            -- in parts
        for _, class in ipairs(CLASSES) do
            local others, more = All(Open({ class = class, race = "Nobody", faction = its[2], worn = ARMED, bags = { SWORD } })), {}
            local w = Open({ class = class, race = its[1], faction = its[2], worn = ARMED, bags = { SWORD } })
            for _, one in ipairs(select(2, All(w))) do
                if not others[one.name] then
                    more[#more + 1] = one.name
                    check(#one.name <= 16 and not Stops(one.text), its[1] .. ": " .. one.name)
                    Sentence(w, one, its[1] .. ", " .. one.name)
                    check(not one.ability or one.name == "War Stomp", its[1] .. ": it takes no ability's place, " .. one.name)
                end
            end
            -- A stomp alone is only its ability, for who does not swing.
            local want = its[1] == "Tauren" and ({ MAGE = true, WARLOCK = true, PRIEST = true })[class] and "" or its[3]
            same(table.concat(more, ", "), want, its[1] .. " " .. class)
            same(Stands(w, its[1] .. " " .. class), "", "nothing cut")
            check(not Parts(w).pane.knob.shown, its[1] .. " " .. class .. ": Basic is all in view")
        end
    end
end
if PVP then
    local w = Open({ race = "Troll" })
    check(Text(w, "Burst"):find("/cast Berserking\n", 1, true) and not Text(w, "Burst"):find("Blood Fury", 1, true), "a troll's burst")
    same(Text(w, "Racial + trinket"), "#showtooltip Berserking\n/startattack\n/use 14\n/cast Berserking", "and what is only his")
    same(Text(Open({ class = "MAGE", race = "Troll", worn = { [14] = 274444 } }), "Racial + trinket"),
        "#showtooltip Berserking\n/use 13\n/cast Berserking", "a mage's, whose insignia is the lower one")
    same(Text(Open({ class = "DRUID", race = "Tauren" }), "War Stomp"), "#showtooltip War Stomp\n/cancelform\n/cast War Stomp", "out of a form first")
    same(Text(Open({ race = "Tauren" }), "War Stomp"), "#showtooltip War Stomp\n/startattack\n/cast War Stomp", "a warrior's")
    same(Text(Open({ race = "Tauren" }, { attack = false }), "War Stomp"), nil, "nothing but the ability itself")
    -- Who can hide swings only while he does not.
    same(Text(Open({ race = "NightElf" }), "Mortal Strike"), "#showtooltip Mortal Strike\n/startattack [nostealth]\n/cast Mortal Strike",
        "a night elf")
    same(Text(Open({ class = "ROGUE" }), "Backstab"), "#showtooltip Backstab\n/startattack [nostealth]\n/cast Backstab", "a rogue")
    same(Text(Open({ class = "PALADIN" }), "Judgement"), "#showtooltip Judgement\n/startattack\n/cast Judgement", "nobody else")

    -- With none of it in his bags, the best for his level; the carried one before that, whatever its level.
    for _, its in ipairs({ { 1, "Minor Healing Potion", "Linen Bandage" }, { 12, "Healing Potion", "Heavy Linen Bandage" },
        { 21, "Greater Healing Potion", "Wool Bandage" }, { 34, "Greater Healing Potion", "Silk Bandage" },
        { 35, "Superior Healing Draught", "Heavy Silk Bandage" }, { 45, "Major Healing Draught", "Heavy Mageweave Bandage" },
        { 60, "Major Healing Draught", "Heavy Runecloth Bandage" } }) do
        w = Open({ level = its[1] })
        same(Text(w, "Healing potion"), "#showtooltip\n/use " .. its[2], "a potion for level " .. its[1])
        same(Text(w, "Bandage self"), "#showtooltip\n/use [@player] " .. its[3], "a bandage for level " .. its[1])
        same(Text(w, "Insignia"), "#showtooltip\n/use " .. (its[1] == 60 and "Greater " or "") .. "Insignia of the Horde", "his insignia")
        local id
        for one, thing in pairs(THINGS.items) do if thing[1] == its[2] then id = one end end
        same(All(w)["Healing potion"].icon, THINGS.items[id][2], "with its picture")
    end
    same(Text(Open({ level = 60, bags = { 929 } }), "Healing potion"), "#showtooltip\n/use Healing Potion", "the one he has")
    -- Level by level, which of several it is: the levels the game's own tables ask for.
    for _, its in ipairs({
        { "WARRIOR", "Healing potion", "1 Minor Healing Potion, 3 Lesser Healing Potion, 12 Healing Potion, 21 Greater Healing Potion, "
            .. "35 Superior Healing Draught, 45 Major Healing Draught" },
        { "WARRIOR", "Bandage self", "1 Linen Bandage, 10 Heavy Linen Bandage, 20 Wool Bandage, 25 Heavy Wool Bandage, 30 Silk Bandage, "
            .. "35 Heavy Silk Bandage, 40 Mageweave Bandage, 45 Heavy Mageweave Bandage, 50 Runecloth Bandage, 55 Heavy Runecloth Bandage" },
        { "WARRIOR", "Rage potion", "1 Rage Potion, 25 Great Rage Potion, 46 Mighty Rage Potion" },
        { "WARRIOR", "Grenade", "1 Iron Grenade, 50 Thorium Grenade" },
        { "WARRIOR", "Insignia", "1 Insignia of the Horde, 60 Greater Insignia of the Horde" },
        { "PALADIN", "Insignia", "1 Insignia of the Alliance, 60 Greater Insignia of the Alliance", "Alliance" },
        { "WARLOCK", "Soulstone", "1 Minor Soulstone, 30 Lesser Soulstone, 40 Soulstone, 50 Greater Soulstone, 60 Major Soulstone" },
        { "ROGUE", "Crippling Poison", "1 Crippling Poison, 50 Crippling Poison II" },
        { "ROGUE", "Wound Poison", "1 Wound Poison, 40 Wound Poison II, 48 Wound Poison III, 56 Wound Poison IV" },
        { "ROGUE", "Mind-numbing", "1 Mind-numbing Poison, 38 Mind-numbing Poison II, 52 Mind-numbing Poison III" },
    }) do
        local steps, last = {}, nil
        w = Open({ class = its[1], faction = its[4] })
        for level = 1, 60 do
            w.game.level = level
            local which = Text(w, its[2]):match("/use ([^\n]+)"):gsub("%b[]", ""):gsub("^%s+", "")
            if which ~= last then steps[#steps + 1] = level .. " " .. which end
            last = which
        end
        same(table.concat(steps, ", "), its[3], its[2] .. ", level by level")
    end
    -- One he carries and can not use yet is not the one it names; from its level on it is.
    for id, level in pairs({ [18839] = 35, [3928] = 35, [13446] = 45, [929] = 12, [858] = 3 }) do
        for _, at in ipairs({ level - 1, level }) do
            w = Open({ level = at, bags = { id } })
            same(Text(w, "Healing potion"):match("/use (.+)$") == Name(id), at == level, Name(id) .. ", carried at " .. at)
        end
    end
    same(Text(Open({ class = "WARLOCK", level = 31 }), "Soulstone"):match("([^%]\n]+)$"), " Lesser Soulstone", "a stone for his level")
    -- What he can not use yet is there at less than half its strength, and says from when on.
    w = Open({ level = 19 }, { advanced = true })
    same(Tip(w, Read.Macro(w, "Free Action")):match("[^|]+$"), " From level 20", "one level short")
    check(Read.Macro(w, "Free Action").alpha == 0.45 and Read.Macro(w, "Swiftness").alpha == 1, "and only that")
    w = Open({ level = 20 }, { advanced = true })
    check(Read.Macro(w, "Free Action").alpha == 1 and not Tip(w, Read.Macro(w, "Free Action")):find("level", 1, true), "there")
    same(Text(Open({ class = "ROGUE", level = 40 }), "Wound Poison"):match("^[^\n]+"), "#showtooltip Wound Poison II", "a poison for his level")

    -- A druid's forms by the numbers the game has them under: he may lack one, or have one more.
    local BEAR, SEA, CAT, TRAVEL, MOON = 9634, 1066, 768, 783, 24858
    local function Forms(forms, class) return Open({ class = class or "DRUID", forms = forms }) end
    w = Forms({ BEAR, SEA, CAT, TRAVEL, MOON })
    same(Text(w, "Break snares"), "/cast [form:1] !Dire Bear Form; [form:2] !Aquatic Form; [form:3] !Cat Form; [form:4] !Travel Form; "
        .. "[form:5] !Moonkin Form", "all five")
    same(Text(w, "Dash"), "#showtooltip Dash\n/cast [noform:3] Cat Form\n/cast Dash", "the cat is the third")
    w = Forms({ BEAR, CAT, TRAVEL })
    same(Text(w, "Break snares"), "/cast [form:1] !Dire Bear Form; [form:2] !Cat Form; [form:3] !Travel Form", "without the sea lion")
    same(Text(w, "Dash"), "#showtooltip Dash\n/cast [noform:2] Cat Form\n/cast Dash", "the cat is the second")
    same(Text(w, "Prowl"), "#showtooltip Prowl\n/cast [noform:2] Cat Form; [nostealth] Prowl", "for prowling too")
    check(Text(w, "Feral Charge"):find("[noform:1/2]", 1, true) and Text(w, "Bash"):find("[noform:1]", 1, true), "and the bear")
    same(Text(Forms({ 5487 }), "Bash"):match("%[.-%]"), "[noform:1]", "a bear he has just learned")
    same(Text(Forms(nil), "Dash"), "#showtooltip Dash\n/cast [noform:3] Cat Form\n/cast Dash", "as it is for most, where the game does not tell")

    -- A rank by the game's own word for it, in any language; its word for ranks and the number, before it has that at hand.
    same(Text(Open({ class = "SHAMAN" }), "Shock rank 1"):match("[^\n]+$"), "/cast Earth Shock(Rank 1)", "in English")
    same(Text(Open({ class = "SHAMAN", rankword = "Rang" }), "Shock rank 1"):match("[^\n]+$"), "/cast Earth Shock(Rang 1)", "in German")
    same(Text(Open({ class = "MAGE", words = { [118] = "1 rango", [12824] = "2 rango", [12825] = "3 rango", [12826] = "4 rango" } }),
        "Sheep by rank"):match("[^\n]+$"),
        "/castsequence reset=15/target Polymorph(1 rango), Polymorph(2 rango), Polymorph(3 rango), Polymorph(4 rango)",
        "as the game says it")

    -- What he made is brought up to date as he learns, goes up a level, runs out: a moment later, once for all of it.
    w = Open({ level = 12, bags = { 2581 } })
    for _, name in ipairs({ "Healing potion", "Bandage self" }) do
        local row = Read.Macro(w, name)
        row.scripts.OnDragStart(row, "LeftButton")
    end
    w.pass(0.1)
    local function Own() return w.game.macros.own[1].body:match("[^\n]+$") .. " " .. w.game.macros.own[2].body:match("[^\n]+$") end
    w.ns.Toggle()                                       -- the window is closed all the while
    same(Own(), "/use [@player] Heavy Linen Bandage /use Healing Potion", "as they were made")
    local asked, List = 0, w.ns.MacroMaker.List
    w.ns.MacroMaker.List = function(...) asked = asked + 1 return List(...) end
    w.game.level = 21
    w.fire("PLAYER_LEVEL_UP", 21)
    w.pass(1)
    same(Own(), "/use [@player] Heavy Linen Bandage /use Healing Potion", "not at once")
    for _ = 1, 20 do w.fire("BAG_UPDATE_DELAYED") end
    w.pass(3)
    same(Own() .. " " .. asked, "/use [@player] Heavy Linen Bandage /use Greater Healing Potion 1", "for his level now, asked for once")
    w.game.bags = { 3530, 858 }
    w.fire("BAG_UPDATE_DELAYED")
    w.pass(3.5)
    same(Own(), "/use [@player] Wool Bandage /use Lesser Healing Potion", "with what he has now")
    w.fight()
    w.game.bags = {}
    w.fire("BAG_UPDATE_DELAYED")
    w.pass(3.5)
    same(Own() .. #w.blocked, "/use [@player] Wool Bandage /use Lesser Healing Potion0", "not in a fight")
    w.peace()
    w.pass(0.1)
    same(Own(), "/use [@player] Wool Bandage /use Greater Healing Potion", "but after it")
    -- A name the game has yet to ask for: as soon as it has it.
    w.game.strange[8544] = true
    w.game.bags = { 8544 }
    w.fire("BAG_UPDATE_DELAYED")
    w.pass(3.5)
    same(Own(), "/use [@player] Wool Bandage /use Greater Healing Potion", "no number in its place")
    w.named()
    w.pass(3.5)
    same(Own(), "/use [@player] Mageweave Bandage /use Greater Healing Potion", "its name, as it comes")
    asked = 0
    for _ = 1, 5 do w.fire("GET_ITEM_INFO_RECEIVED", 1, true) w.pass(4) end
    same(asked, 0, "nothing is done for other names")
    -- The trinkets changed about: the one that frees him is never the one a macro uses with something else.
    w = Open({ worn = { [13] = 274444, [14] = 20072 } }, { advanced = true })
    Read.Macro(w, "Burst").scripts.OnDragStart(Read.Macro(w, "Burst"), "LeftButton")
    w.pass(0.1)
    check(w.game.macros.own[1].body:find("\n/use 14\n", 1, true), "the lower one, while the insignia is the upper")
    w.game.worn[13], w.game.worn[14] = 20072, 274444
    w.fire("PLAYER_EQUIPMENT_CHANGED", 13, false)
    w.pass(3.5)
    check(w.game.macros.own[1].body:find("\n/use 13\n", 1, true), "changed about: the upper one, a moment later")
    -- One an older version made that would cut off his own cast: mended, though the page has it no more.
    local OLD = "#showtooltip Howl of Terror\n/stopcasting\n/cast Howl of Terror"
    w = Open({ class = "WARLOCK", macros = { general = {}, own = { { name = "Howl of Terror", icon = 1, body = OLD } } } },
        { macros = { ["Howl of Terror"] = OLD } })
    Click(w, TabOf(w, "macros"), "Macros")
    w.pass(0.1)
    same(w.game.macros.own[1].body, "#showtooltip Howl of Terror\n/cast Howl of Terror", "it cuts off nothing any more")
    local basic, advanced = Both(w)
    check(not (basic .. advanced):find("Howl", 1, true), "and is on neither list")
    -- Who has made none here is not asked about anything.
    w = Open({})
    w.pass(0.1)
    asked, List = 0, w.ns.MacroMaker.List
    w.ns.Toggle()
    w.ns.MacroMaker.List = function(...) asked = asked + 1 return List(...) end
    w.fire("SPELLS_CHANGED")
    w.pass(4)
    same(asked, 0, "none made, nothing to do")
end

------------------------------------------------------------------ the two lists, and the search

if PVP then
    local w = Open({ worn = { [16] = SWORD }, bags = { AXE, SHIELD, 14530 }, mounts = { [12] = true } })
    same(Read.Over(w), ("[Basic] Advanced | - | Search | [/startattack] | %d %d %d"):format(AXE, SHIELD, SWORD),
        "what stands over them")
    local BASIC = Lines("Gap closer: Charge, Intercept",
        "Offensive: Mortal Strike, Bloodthirst, Shield Slam, Overpower, Execute, Whirlwind, Spearing Strike, Sweeping Strikes, Slam, Heroic Strike, "
        .. "Cleave, Sunder Armor, Victory Rush, Reckless Swings, Rend, Mocking Blow, Revenge, Recklessness",
        "Defensive: Berserker Rage, Shield Wall, Shield Block, Retaliation, Insignia, Bandage self, Shatter Curse",
        "Crowd control: Kick, Shield Bash, Hamstring, Disarm, Intimidate, Concussion Blow, Thunder Clap",
        "Other: Shield swap, Healthstone, Healing potion, Nearest player, Mount")
    local ADVANCED = Lines("Gap closer: Charge focus, Intercept focus, Charge/Intercept, Charge + slow, Intercept + slow",
        "Offensive: MS mouseover, Sweep+Whirlwind, Rend mouseover, Burst, Rage + Shout, Cancel Heroic, Racial + trinket",
        "Defensive: Last Stand+Wall, Last Stand+Stone",
        "Crowd control: Kick focus, Kick mouseover, Slow mouseover, Disarm focus, Intimidate focus",
        "Items: Rage potion, Stone + potion, Free Action, Living Action, Invulnerability, Restorative, Swiftness, Grenade, Sapper Charge, "
        .. "Net-o-Matic, Top trinket, Bottom trinket", "Targeting: Set focus, Clear focus, Assist, Assist focus, Skull mark",
        "Other: Battle Stance, Defensive Stance, Berserker Stance, Cancel BoP, Drop the flag")
    same(Macros(w), BASIC, "Basic, which it begins with")
    same(Tip(w, Kind(w, 1)), "Basic | One macro for each of your abilities, and the essentials.", "what that is")
    same(Tip(w, Kind(w, 2)), "Advanced | Focus and mouseover macros, and several abilities on one key.", "and the other one")
    local pane = Parts(w).pane
    pane.Move(90)
    same(pane.offset .. tostring(pane.knob.shown), "0false", "all of it in view: nothing to scroll")
    Click(w, Kind(w, 2), "Advanced")
    same(Macros(w), ADVANCED, "Advanced")
    same(pane.offset .. " " .. Read.Over(w):match("^([^|]+) |"), "0 Basic [Advanced]", "from its beginning, and lit")
    pane.Move(90)
    check(pane.offset > 0 and pane.knob.shown, "there is more than fits")
    Click(w, Kind(w, 1), "Basic")
    Click(w, Kind(w, 2), "Advanced")
    same(pane.offset, 0, "from its beginning again")
    local next = w.again().ready()
    next.ns.Toggle()
    Click(next, TabOf(next, "macros"), "Macros: the window opens on Summary")
    Click(next, TabOf(next, "macros"), "Macros: the window opens on Summary")
    same(Macros(next), ADVANCED, "the same at the next login")
    Click(w, Kind(w, 1), "Basic")
    same(Macros(w) .. tostring(Char(w).advanced), BASIC .. "nil", "and back")

    -- What is looked for is found in both: in the name, in the text, in the group's word; every word of it, in whatever letters.
    local field = Parts(w).field
    same(Search(w, "focus"), Lines("Gap closer: Charge focus, Intercept focus", "Crowd control: Kick focus, Disarm focus, Intimidate focus",
        "Targeting: Set focus, Clear focus, Assist focus"), "a word")
    local lists, written = Read.Over(w):match("^([^|]+) | [^|]+ | ([^|]+) | [%d ]+$")
    same(lists .. " | " .. written, "Basic Advanced | focus x", "neither of the two lists is lit then")
    same(Search(w, "KICK mouse"), "Crowd control: Kick mouseover", "two words, in large letters")
    same(Search(w, "  gap "), Lines("Gap closer: Charge, Intercept, Charge focus, Intercept focus, Charge/Intercept, Charge + slow, Intercept + "
        .. "slow"),
        "a group")
    same(Search(w, "healthstone"), Lines("Defensive: Last Stand+Stone", "Items: Healthstone, Stone + potion"), "a word of their texts")
    -- Where a word begins, and not within one. What is in all of them, the game's own words for what a line does, finds none.
    same(Search(w, "sh"), Lines("Offensive: Shield Slam, Rage + Shout", "Defensive: Shield Wall, Last Stand+Wall, Shield Block, Shatter Curse",
        "Crowd control: Kick, Kick focus, Kick mouseover, Shield Bash, Intimidate, Intimidate focus", "Other: Defensive Stance, Shield swap"),
        "two letters")
    same(Search(w, "out"), "Nothing found", "the end of one")
    for _, word in ipairs({ "#showtooltip", "stopcasting", "noworn", "harm", "stance:3", "startattack", "equipslot" }) do
        same(Search(w, word), "Nothing found", "in no name: " .. word)
    end
    same(Search(w, "warlord s clea") == "Nothing found", false, "a weapon in them, with the sign in its name left out")
    same(Search(w, "mouseover"), Lines("Offensive: MS mouseover, Rend mouseover", "Crowd control: Kick mouseover, Slow mouseover, Concussion Blow",
        "Targeting: Set focus, Assist, Skull mark"), "for whom one is")
    same(Search(w, "xyz"), "Nothing found", "nowhere")
    same(Stands(w, "nothing found"), "", "nothing cut")
    same(Search(w, "   "), BASIC, "nothing but spaces: the list picked")
    -- A word the game says of an ability, which no macro has in it.
    w.game.says = { [100] = "Charge an enemy, generate 15 rage, and stun it for 1 sec.", [12809] = "Stuns the opponent for 5 sec.",
        [72] = "Interrupts." }
    same(Search(w, "stun"), Lines("Gap closer: Charge, Charge focus, Charge/Intercept, Charge + slow", "Crowd control: Concussion Blow"),
        "by what the abilities do")
    same(Search(w, "stun 15 sec"), "Gap closer: Charge, Charge focus, Charge/Intercept, Charge + slow", "every word of it")
    w.game.says[78] = "It is no thunder."
    same(Search(w, "thunder"), "Crowd control: Thunder Clap", "nor is that asked for where a single one is called so")
    w.game.mumbles = true
    w.ns.MacroMaker.List()
    same(Search(w, "opponent"), "Nothing found", "the game has not got its words at hand")
    check(w.spoken() > 20, "but is asked for them")
    w.pass(0.1)
    same(Macros(w), "Crowd control: Concussion Blow", "found as they come")
    same(w.spoken(), 0, "each asked for once")

    -- The cross, the other list, the next page, the window closed: each is done with it.
    Click(w, Parts(w).cross, "the cross")
    w.pass(0.1)
    same(Macros(w) .. field:GetText(), BASIC, "the cross clears it")
    Search(w, "focus")
    Click(w, Kind(w, 2), "Advanced")
    same(Macros(w) .. field:GetText() .. tostring(field:HasFocus()), ADVANCED .. "false", "so does a click on a list")
    for _, Leave in ipairs({ function() Click(w, TabOf(w, "summary"), "the Summary") Click(w, TabOf(w, "macros"), "Macros") end,
        function() w.ns.Toggle() w.ns.Toggle() Click(w, TabOf(w, "macros"), "Macros") end }) do
        Search(w, "focus")
        Leave()
        w.pass(0.1)
        same(Macros(w) .. field:GetText() .. tostring(field:HasFocus()), ADVANCED .. "false", "gone, and the keyboard is free")
    end
    -- Escape gives the keyboard back, and leaves the words; only the next one closes the window. A click elsewhere too.
    Search(w, "focus")
    local function Edge() return field.rim[1].color[4] end
    local bright = Edge()
    Frame(w).scripts.OnKeyDown(Frame(w), "ESCAPE")
    check(Frame(w).shown and field:HasFocus(), "while he writes, no key is the window's")
    w.write(field, "ESCAPE")
    Frame(w).scripts.OnKeyDown(Frame(w), "ESCAPE")
    same(tostring(Frame(w).shown) .. tostring(field:HasFocus()) .. field:GetText(), "truefalsefocus", "Escape in the field")
    check(Edge() < bright, "its edge is bright only while he writes")
    w.pass(0.1)
    Frame(w).scripts.OnKeyDown(Frame(w), "ESCAPE")
    check(not Frame(w).shown, "the next one closes the window")
    w.ns.Toggle()
    Click(w, TabOf(w, "macros"), "Macros: the window opens on Summary")
    field:SetFocus()
    w.fire("GLOBAL_MOUSE_DOWN", "LeftButton")
    check(not field:HasFocus(), "a click elsewhere")
    same(field.most .. " " .. tostring(field.grabs), "24 false", "so many letters, and it takes the keyboard only when asked")
    -- A new search begins at its top; a macro taken from the middle of a list leaves it where it is.
    Click(w, Kind(w, 2), "Advanced")
    pane.Move(30)
    local row = Read.Macro(w, "Drop the flag")
    row.scripts.OnDragStart(row, "LeftButton")
    same(pane.offset, 30, "still there")
    Search(w, "e")
    same(pane.offset, 0, "at its top")
end

-- What he has not learned is there at less than half its strength, and says so; a talent's is not, and nothing that is its
-- ability alone.
if PVP then
    local KNOWN = { [100] = true, [2457] = true, [71] = true, [6552] = true, [12292] = true, [78] = true }
    local w = Open({ knows = KNOWN })
    local basic, advanced = Both(w)
    same(basic, Lines("Gap closer: Charge, (Intercept)",
        "Offensive: (Overpower), (Execute), (Whirlwind), Sweeping Strikes, Heroic Strike, (Rend), (Mocking Blow), (Revenge), (Recklessness)",
        "Defensive: (Berserker Rage), (Shield Wall), (Shield Block), (Retaliation), Insignia, Bandage self",
        "Crowd control: Kick, (Shield Bash), (Hamstring), (Disarm), (Intimidate), (Thunder Clap)",
        "Other: Healthstone, Healing potion, Nearest player"), "what he knows")
    check(advanced:find("Cancel BoP, Drop the flag", 1, true) ~= nil, "what anyone can take off himself is never gray")
    same(Tip(w, Read.Macro(w, "Disarm")):match("[^|]+$"), " Not learned yet", "and why it is gray")
    KNOWN[12292], KNOWN[676] = nil, true
    w.fire("SPELLS_CHANGED")
    w.pass(0.1)
    check(Macros(w):find("(Whirlwind), Heroic", 1, true) and Macros(w):find("(Hamstring), Disarm,", 1, true),
        "a talent given up, an ability learned")
    check(not Tip(w, Read.Macro(w, "Disarm")):find("learned", 1, true), "and no word of it any more")

    -- A higher rank, which the game knows by the name alone; one it tells of by its number alone.
    w = Open({})
    local Spell, Book = w.env.C_Spell, w.env.C_SpellBook
    local Info, Known = Spell.GetSpellInfo, Book.IsSpellKnown
    local function Gray()
        w.ns.Redraw()
        return Macros(w):find("(", 1, true) ~= nil
    end
    Book.IsSpellKnown = function() return false end
    check(not Gray(), "by their names")
    Spell.GetSpellInfo = function() return nil end
    check(Gray(), "by neither")
    Book.IsSpellKnown = Known
    check(not Gray(), "by their numbers")
    Spell.GetSpellInfo = Info
end

-- Another class's, and one nobody knows: what everyone has.
if PVP then
    local w
    w = Open({ class = "ROGUE", worn = { [16] = SWORD }, bags = { AXE, SHIELD } })
    same(Macros(w):match("^[^:]+: [^,]+"), "Offensive: Sinister Strike", "a rogue's")
    same(Read.Over(w):match("[^|]+$"), " [/startattack]", "no weapons in a rogue's")
    same(Stands(w, "another class"), "", "nothing cut")
    w = Open({ class = "NOBODY", worn = { [16] = SWORD }, bags = { AXE, SHIELD } })
    same(Macros(w), Lines("Defensive: Insignia, Bandage self, Shatter Curse", "Other: Healthstone, Healing potion, Nearest player"),
        "a class it does not know: those of all, and of his race")
end

------------------------------------------------------------------ /startattack

if PVP then
    local function Mine(w)
        local words = {}
        for i, its in ipairs(w.game.macros.own) do words[i] = its.name .. ": " .. its.body:gsub("#showtooltip ?[^\n]*\n", ""):gsub("\n", " / ") end
        return table.concat(words, "; ")
    end
    for _, class in ipairs(CLASSES) do
        local w = Open({ class = class, mounts = { [12] = true } })
        local has = not ({ MAGE = true, WARLOCK = true, PRIEST = true })[class]
        same(Parts(w).box.shown, has, class .. ": whether there is a box for it")
        local top = Parts(w).pane.scroll.points[1]
        same(-top[5], 107, class .. ": the list under the line over it")
        local many = 0
        for _, its in ipairs(select(2, All(w))) do
            check(has or not its.text:find("/startattack", 1, true), class .. ": no wand and no staff unasked, " .. its.name)
            if its.text:find("/startattack", 1, true) or its.text:find("/cast !Auto Shot", 1, true) then many = many + 1 end
        end
        check((many > 2) == has, class .. ": so many of them swing or shoot: " .. many)
    end
    -- What he made here follows it; what he wrote or changed himself, and what is all his characters', stays as it is.
    local w = Open({ worn = { [16] = SWORD }, bags = { AXE, SHIELD }, macros = { general = { { name = "Slam", icon = 1,
        body = "/startattack\n/cast Slam" } },
        own = { { name = "zz", icon = 1, body = "/startattack\n/cast Rend" } } } })
    for _, name in ipairs({ "Mortal Strike", "Execute", "Overpower", "Disarm" }) do
        local row = Read.Macro(w, name)
        row.scripts.OnDragStart(row, "LeftButton")
    end
    for _, its in ipairs(w.game.macros.own) do if its.name == "Overpower" then its.body = its.body .. "\n/yell Over!" end end
    local BEFORE = "Disarm: /cast [nostance:2] Defensive Stance / /cast Disarm; "
        .. "Execute: /startattack / /cast [stance:2] Berserker Stance / /cast Execute; Mortal Strike: /startattack / /cast Mortal Strike; "
        .. "Overpower: /startattack / /cast [nostance:1] Battle Stance / /cast Overpower / /yell Over!; zz: /startattack / /cast Rend"
    same(Mine(w), BEFORE, "as they were made")
    same(Tip(w, Parts(w).box), "/startattack | Every damaging ability also starts your auto attack, even when the ability itself can't go "
        .. "off.",
        "what it is")
    local shut = 0
    w.env.MacroFrame = { shown = true, IsShown = function(self) return self.shown end, Hide = function(self) self.shown, shut = false, shut + 1 end }
    Click(w, Parts(w).box, "Add /startattack")
    same(Mine(w), BEFORE:gsub("(Execute: )/startattack / ", "%1"):gsub("(Mortal Strike: )/startattack / ", "%1"), "taken out of those he made here")
    same(shut, 1, "the game's window for macros closed before it, so that it keeps what is written there")
    w.env.MacroFrame = nil
    same(w.game.macros.general[1].body, "/startattack\n/cast Slam", "not all characters'")
    same(Read.Over(w):match("| (%[?/startattack%]?)") .. " " .. tostring(Char(w).attack), "/startattack false", "no longer lit")
    local list = Macros(w)
    check(not list:find("Mortal Strike") and not list:find(", Slam,") and list:find("[Execute]", 1, true) ~= nil,
        "none that would be its ability alone")
    Click(w, Parts(w).box, "Add /startattack")
    same(Mine(w) .. tostring(Char(w).attack), BEFORE .. "nil", "and in again")
    check(Macros(w):find("[Mortal Strike]", 1, true) ~= nil, "each of them there again")
    -- A hunter's bow goes on, or not.
    local hunter = Open({ class = "HUNTER" })
    for _, name in ipairs({ "Multi-Shot", "Aimed Shot" }) do
        local row = Read.Macro(hunter, name)
        row.scripts.OnDragStart(row, "LeftButton")
    end
    same(Mine(hunter), "Aimed Shot: /cast Aimed Shot / /cast !Auto Shot; Multi-Shot: /cast Multi-Shot / /cast !Auto Shot",
        "the bow goes on")
    Click(hunter, Parts(hunter).box, "Add /startattack")
    same(Mine(hunter), "Aimed Shot: /cast Aimed Shot; Multi-Shot: /cast Multi-Shot", "or waits")
    -- In a fight the game lets no one change a macro: the red line, and all as it was.
    w.fight()
    Click(w, Parts(w).box, "Add /startattack")
    same(Mine(w) .. tostring(Char(w).attack) .. table.concat(w.errors) .. #w.blocked, BEFORE .. "nil" .. RED .. "0", "not in a fight")
    w.peace()

    -- As the page is opened, what was made here by an older version is brought up to date: one he changed is not, nor one of
    -- which the game has yet to ask for the item's name.
    local OLDER = "#showtooltip Charge\n/cast [nostance:1] Battle Stance\n/cast Charge\n/startattack"
    w = Scenes.day(addonDir, { game = { knows = Without(1310317), macros = { general = {}, own = { { name = "Charge", icon = 1, body = OLDER },
        { name = "Disarm", icon = 1, body = "/cast Disarm\n/wave" } } } } })
    Char(w).macros = { Charge = OLDER, Disarm = "/cast Disarm" }
    w.ns.Toggle()
    w.pass(0.1)
    same(w.game.macros.own[1].body, OLDER, "not before the page is opened")
    Click(w, TabOf(w, "macros"), "Macros")
    w.pass(0.1)
    same(w.game.macros.own[1].body .. " | " .. w.game.macros.own[2].body,
        "#showtooltip Charge\n/startattack\n/cast [nostance:1] Battle Stance\n/cast Charge"
        .. " | /cast Disarm\n/wave", "as it is now, and his own as he has it")
    same(#w.game.macros.own, 2, "no new one")
end

-- Every ability and item the list tells of by its number is one there is.
if PVP then
    for _, class in ipairs({ "WARRIOR", "ROGUE", "MAGE", "WARLOCK", "HUNTER", "PRIEST", "DRUID", "PALADIN", "SHAMAN", "ALL" }) do
        local w = Open({ class = class })
        for other in pairs(w.ns.MacroList) do
            check(other == "ALL" or other == class or not table.concat(CLASSES, " "):find(other), "none of another class's in memory")
        end
        for _, its in ipairs(w.ns.MacroList[class]) do
            local ids = type(its.knows) == "table" and its.knows or { its.knows }
            for _, id in ipairs(ids) do check(id == 0 or THINGS.spells[id] ~= nil, ("%s: %s knows %d"):format(class, its[2] or its[3], id)) end
            check(type(its.item) ~= "number" or THINGS.items[its.item] ~= nil, ("%s: the picture of %s"):format(class, its[2] or its[3]))
        end
    end
end

------------------------------------------------------------------ the weapons in them

if PVP then
    local function Arms(game, char)
        local w = Open(game, char)
        return Read.Over(w):match("| ([%d ]+)$") or "none", w
    end
    -- What he holds, else the best of what he has with him, one of each kind: out of every bag, not out of the bank; none that
    -- is held for a trade, and none he can not use.
    local POLE, PICK, HAMMER = 6256, 2901, 5956
    for _, its in ipairs({
        { { worn = { [16] = SWORD }, bags = { AXE, MACE, SHIELD, OTHER } }, { MACE, SHIELD, SWORD },
            "the best of those for one hand, and of the shields" },
        { { worn = { [16] = AXE, [17] = OTHER }, bags = { MACE, SWORD, SHIELD } }, { AXE, OTHER, SWORD }, "what he holds before what is better" },
        { { worn = { [16] = BLADE, [17] = AXE }, bags = { SHIELD, SWORD } }, { BLADE, SHIELD, SWORD }, "one in either hand: the right one" },
        { { pockets = { { AXE }, { SWORD }, {}, { PICK, SHIELD } } }, { AXE, SHIELD, SWORD }, "out of every bag" },
        { { bags = { AXE, SWORD }, pockets = { [5] = { SHIELD } } }, { AXE, SWORD }, "not out of the bank" },
        { { worn = { [16] = POLE }, bags = { PICK, HAMMER, SWORD, AXE, SHIELD } }, { AXE, SHIELD, SWORD }, "fishing" },
        { { worn = { [16] = PICK }, bags = { POLE, SHIELD } }, { SHIELD }, "nothing to fight with" },
        { { bags = { MACE, AXE, SWORD, SHIELD }, useless = { [MACE] = true } }, { AXE, SHIELD, SWORD }, "one he can not use" },
        { {}, {}, "nothing at all" } }) do
        same((Arms(its[1])), its[3] and (its[2][1] and table.concat(its[2], " ") or "none"), its[3])
    end
    for _, class in ipairs(CLASSES) do
        local has = ({ WARRIOR = true, PALADIN = true, SHAMAN = true })[class]
        same((Arms({ class = class, worn = { [16] = AXE, [17] = SHIELD } })), has and AXE .. " " .. SHIELD or "none", class
            .. ": whose macros name any")
    end
    -- The game's word for shields in the player's language, else the English one.
    for word, its in pairs({ Schilde = "Schilde", [false] = "Shields" }) do
        local w = select(2, Arms({ shields = word, bags = { AXE, SWORD, SHIELD } }))
        same(Text(w, "Shield Bash"), Lines("#showtooltip Shield Bash", ("/equipslot [noworn:%s] 16 %s"):format(its, Name(AXE)),
            ("/equipslot [noworn:%s] 17 %s"):format(its, Name(SHIELD)), "/cast [stance:3] Defensive Stance", "/cast Shield Bash"), "shields: " .. its)
        check(Text(w, "Kick"):find("\n/cast [worn:" .. its .. "] Shield Bash; Pummel", 1, true) ~= nil, "in the others too")
    end

    -- A click takes the next one he carries; what was made here follows; it is his pick from then on, over the next login too,
    -- until he takes another one in hand or has it no longer with him.
    local w = Open({ worn = { [16] = SWORD }, bags = { AXE, MACE, SHIELD } })
    local function Now() return (Read.Over(w):match("| ([%d ]+)$")) end
    local function Made() return (w.game.macros.own[1].body:match("/equipslot %[noworn:Shields%] 16 ([^\n]+)")) end
    local row = Read.Macro(w, "Shield Bash")
    row.scripts.OnDragStart(row, "LeftButton")
    local one, shield, both = table.unpack(Parts(w).held)
    same(Tip(w, one), Name(MACE) .. " | Click: the next one in your bags", "which it is, and what a click does")
    same(Tip(w, shield) .. "; " .. Tip(w, both), Name(SHIELD) .. "; " .. Name(SWORD), "one alone: nothing to click for")
    same(Tip(w, Parts(w).arms.over), "Weapons in your macros | Macros that equip a shield or another weapon use these.", "what they are")
    same(Now() .. Made(), ("%d %d %d%s"):format(MACE, SHIELD, SWORD, Name(MACE)), "to begin with")
    Click(w, one, "the main hand")
    same(Now() .. Made(), ("%d %d %d%s"):format(AXE, SHIELD, SWORD, Name(AXE)), "the next one")
    Click(w, one, "the main hand")
    same(Now() .. Made(), ("%d %d %d%s"):format(MACE, SHIELD, SWORD, Name(MACE)), "and round")
    Click(w, both, "the two-hander")
    same(Now(), ("%d %d %d"):format(MACE, SHIELD, SWORD), "one alone stays")
    Click(w, one, "the main hand")
    w = w.again().ready()
    w.ns.Toggle()
    Click(w, TabOf(w, "macros"), "Macros: the window opens on Summary")
    w.pass(0.1)
    one = Parts(w).held[1]
    same(Now() .. Made(), ("%d %d %d%s"):format(AXE, SHIELD, SWORD, Name(AXE)), "after the next login")
    local function Bags(list)
        w.game.bags = list
        w.fire("BAG_UPDATE_DELAYED")
        w.pass(0.1)
    end
    Bags({ MACE, SHIELD })
    same(Now(), ("%d %d %d"):format(MACE, SHIELD, SWORD), "one he has no longer with him")
    Bags({ MACE, SHIELD, AXE })
    same(Now(), ("%d %d %d"):format(AXE, SHIELD, SWORD), "and has again")
    local function Hold(slot, id)
        w.game.worn[slot] = id
        w.fire("PLAYER_EQUIPMENT_CHANGED", slot)
        w.pass(0.1)
    end
    Hold(16, MACE)
    same(Now() .. Made(), ("%d %d%s"):format(MACE, SHIELD, Name(MACE)), "taken in hand, which made it his; the sword went into no bag here")
    Hold(17, OTHER)
    Hold(16, BLADE)
    same(Now() .. Made(), ("%d %d%s"):format(BLADE, OTHER, Name(BLADE)), "and a shield")
    Hold(17, AXE)
    Hold(16, nil)
    same(Now(), ("%d %d"):format(AXE, SHIELD), "a weapon in the left hand is no shield")
    -- In a fight he may take another one in hand, and his macros follow after it; a click on the page has to wait.
    Hold(17, nil)
    Hold(16, MACE)
    w.fight()
    Hold(16, AXE)
    Click(w, one, "the main hand")
    same(Made() .. table.concat(w.errors) .. #w.blocked, Name(MACE) .. RED .. "0", "not in a fight")
    w.peace()
    w.pass(0.1)
    same(Made(), Name(AXE), "but after it")
    -- While he has the game's window for macros open, they are left until the next time: he may be writing there.
    w.env.MacroFrame = { shown = true, IsShown = function(self) return self.shown end, Hide = function() check(false, "closed unasked") end }
    Hold(16, MACE)
    same(Made(), Name(AXE), "while that is open")
    w.env.MacroFrame.shown = false
    Click(w, TabOf(w, "summary"), "the Summary")
    Click(w, TabOf(w, "macros"), "Macros")
    w.pass(0.1)
    same(Made(), Name(MACE), "once the page is opened again")
    w.env.MacroFrame.shown = true
    Hold(16, AXE)
    same(Made(), Name(MACE), "open once more")
    w.env.MacroFrame.shown = false
    w.ns.Toggle()
    w.ns.Toggle()
    Click(w, TabOf(w, "macros"), "Macros: the window opens on Summary")
    w.pass(0.1)
    same(Made(), Name(AXE), "or the window itself")

    -- What he picked stays his pick, though he holds another one as he comes back; and what he held as he came is the one he
    -- has from then on, in a bag as well, where a better one lies beside it.
    w = Open({ worn = { [16] = MACE }, bags = { AXE } })
    Click(w, Parts(w).held[1], "the main hand")
    w = w.again().ready()
    w.ns.Toggle()
    Click(w, TabOf(w, "macros"), "Macros: the window opens on Summary")
    w.pass(0.1)
    same(Now(), tostring(AXE), "his pick, with the other one in his hand")
    w = Open({ worn = { [16] = AXE }, bags = { MACE } })
    w.game.bags = { MACE, AXE }
    Hold(16, nil)
    same(Now(), tostring(AXE), "what he held as he came")
end

------------------------------------------------------------------ the ones he has already

if PVP then
    local GENERAL = { { name = "Attack", icon = 1, body = "/startattack" }, { name = "x", icon = 1, body = "" } }
    local OWN = { { name = "chrg", icon = 1, body = "#showtooltip\n/cast [stance:3]  defensive stance\n/cast charge" },
        { name = "Disarm", icon = 1, body = "/cast Disarm" },
        { name = "Int", icon = 1, body = "#show Intercept\r\n/cast [nostance:3] Berserker Stance\r\n/cast Intercept\r\n/startattack\r\n" },
        { name = "ms", icon = 1, body = "/cast Mortal Strike" }, { name = "slam", icon = 1, body = "/startattack\n/cast Slam" } }
    local w = Open({ macros = { general = GENERAL, own = OWN } })
    local basic = Macros(w)
    same(basic:match("^[^\n]+"), "Gap closer: [Charge], [Intercept]", "lit where one does the same, whatever it is called")
    check(basic:find(" Disarm,", 1, true) ~= nil, "not where it does something else")
    check(basic:find(": Mortal Strike,", 1, true) and basic:find("[Slam]", 1, true), "one that is there for /startattack only with it")
    w.env.EditMacro(122, nil, nil, "/cast [nostance:2] Defensive Stance\n/cast Disarm")
    w.pass(0.1)
    check(Macros(w):find("[Disarm]", 1, true) ~= nil, "lit as soon as it is written so")
    -- Dragged, it is his own that goes into the hand.
    local row = Read.Macro(w, "Charge")
    row.scripts.OnDragStart(row)
    same(w.held.name .. " " .. #OWN .. " " .. #GENERAL, "chrg 5 2", "no second one")
end

------------------------------------------------------------------ one onto the action bar

local function Drag(w, name)
    w.held = nil
    local row = Read.Macro(w, name)
    check(row ~= nil and row.drags and row.drags[1] == "LeftButton", "there to be dragged: " .. name)
    row.scripts.OnDragStart(row, "LeftButton")
    check(row.scripts.OnDragStop == nil and not Frame(w).moving, "and the window stays where it is")
    return w.held and w.held.name .. " " .. w.held.icon .. " " .. w.held.body or "nothing"
end
if PVP then
    local CHARGE = "#showtooltip Charge\n/startattack\n/cast [stance:3] Defensive Stance\n/cast Charge"
    local w = Open({})
    same(tostring(w.ns.Character.IsOwn(120)) .. " " .. tostring(w.ns.Character.IsOwn(121)), "false true", "the first 120 are those of all characters")
    same(Drag(w, "Charge"), "Charge 134400 " .. CHARGE, "in the pointer's hand, its picture the game's to show")
    same(Listed(w), "general: ; own: Charge", "and among the character's own macros")
    check(Macros(w):find("[Charge]", 1, true) ~= nil, "lit from then on")
    same(Drag(w, "Charge"), "Charge 134400 " .. CHARGE, "dragged again")
    same(Listed(w), "general: ; own: Charge", "the same one")
    -- What the game has no picture for keeps its own.
    same(Drag(w, "Nearest player"):match("^Nearest player (%d+)"), "132212", "the nearest player's")
    same(Drag(w, "Bandage self"):match("^Bandage self (%d+)"), "134400", "the bandage's the game shows")
    Click(w, Kind(w, 2), "Advanced")
    same(Drag(w, "Cancel BoP"):match("^Cancel BoP (%d+)"), tostring(THINGS.spells[1022][2]), "the blessing's")
    same(Listed(w), "general: ; own: Bandage self, Cancel BoP, Charge, Nearest player", "each once")
    same(#w.errors + #w.blocked, 0, "no word against it")
    Click(w, Kind(w, 1), "Basic")

    -- In a fight the game lets no one do it: its own red line, and nothing else.
    w.fight()
    same(Drag(w, "Kick") .. " " .. table.concat(w.errors, ", "), "nothing " .. RED, "not in a fight")
    same(w.red, "1 0.1 0.1 1", "in red")
    same(Drag(w, "Charge") .. " " .. #w.errors .. " " .. #w.blocked, "nothing 2 0", "nor one that is there")
    w.env.ERR_NOT_IN_COMBAT = nil
    Drag(w, "Kick")
    same(w.errors[3], "You can't do that in combat.", "in words of its own where the game has none")
    w.peace()
    same(Drag(w, "Kick"):match("^Kick 134400"), "Kick 134400", "after it")

    -- The game's list of macros open: closed before a new one comes into it, so that what is being written there is kept;
    -- left open for one that is there.
    local shut = 0
    w.env.MacroFrame = { shown = true, IsShown = function(self) return self.shown end,
        Hide = function(self) self.shown, shut = false, shut + 1 end }
    Drag(w, "Kick")
    same(shut, 0, "open as it was")
    Drag(w, "Disarm")
    same(shut .. " " .. Listed(w), "1 general: ; own: Bandage self, Cancel BoP, Charge, Disarm, Kick, Nearest player", "closed for a new one")
    Drag(w, "Hamstring")
    same(shut, 1, "not where it is not open")
    w.env.MacroFrame = nil

    -- After the next login the same ones are there.
    local next = w.again().ready()
    next.ns.Toggle()
    Click(next, TabOf(next, "macros"), "Macros: the window opens on Summary")
    same(Macros(next):match("Crowd control: [^\n]+"), "Crowd control: [Kick], Shield Bash, [Hamstring], [Disarm], Intimidate, Concussion Blow, "
        .. "Thunder Clap",
        "kept by the game")
end

-- His own list full: among those of all characters; both full, or the game refusing: the red line.
local function Many(many)
    local list = {}
    for i = 1, many do list[i] = { name = ("m%03d"):format(i), icon = 1, body = "/dance " .. i } end
    return list
end
if PVP then
    local w = Open({ macros = { general = Many(119), own = Many(29) } })
    local function So() return #w.game.macros.general .. " " .. #w.game.macros.own .. " " .. (w.held and w.held.name or "nothing") end
    Drag(w, "Charge")
    same(So(), "119 30 Charge", "the last of his own")
    Drag(w, "Intercept")
    same(So(), "120 30 Intercept", "then one of all characters'")
    Drag(w, "Kick")
    same(So() .. " " .. table.concat(w.errors, ", "), "120 30 nothing Your macro list is full.", "then none")
    Drag(w, "Intercept")
    same(So(), "120 30 Intercept", "those there are still taken")
    w = Open({})
    w.env.CreateMacro = function() error("not now") end
    same(Drag(w, "Kick") .. " " .. table.concat(w.errors, ", "), "nothing The game didn't create this macro.", "refused")
    check(not Macros(w):find("[", 1, true), "none lit")
    w.env.UIErrorsFrame = nil
    same(Drag(w, "Kick"), "nothing", "and no red line to say it in")
end

-- One made here before that says something else now, as with a new weapon, comes into the hand brought up to date; one the
-- player has changed is his, and a new one is made beside it.
if PVP then
    local w = Open({ worn = { [16] = AXE, [17] = SHIELD }, bags = { SWORD, MACE } })
    Drag(w, "Shield Bash")
    Drag(w, "Charge")
    local its = w.game.macros.own[2]
    same(its.name, "Shield Bash", "made")
    local function Has(id) return its.body:find("] 16 " .. Name(id), 1, true) ~= nil end
    -- What it would be now is found by who drags it, even where it was not brought up to date before: in a fight.
    w.fight()
    w.game.worn[16] = MACE
    w.fire("PLAYER_EQUIPMENT_CHANGED", 16)
    w.pass(0.1)
    check(Has(AXE) and not Macros(w):find("[Shield Bash]", 1, true), "the old one is not what it would be now")
    w.inFight = false
    Drag(w, "Shield Bash")
    check(w.held == its and Has(MACE) and #w.game.macros.own == 2, "the same one, with the new weapon in it")
    -- The game may give a text back with other line ends than it was given.
    its.body = its.body:gsub("\n", "\r\n") .. "\r\n"
    w.game.worn[16] = AXE
    w.fire("PLAYER_EQUIPMENT_CHANGED", 16)
    w.pass(0.1)
    check(Has(AXE), "the same one, whatever its line ends")
    its.body = its.body .. "\n/say Shield!"
    w.game.worn[16] = MACE
    w.fire("PLAYER_EQUIPMENT_CHANGED", 16)
    w.pass(0.1)
    Drag(w, "Shield Bash")
    check(w.held ~= its and #w.game.macros.own == 3 and its.body:find("/say Shield!", 1, true) and Has(AXE), "one he changed is his")
    same(w.held.name, "Shield Bash 2", "with a name of its own, as the bars tell them by their names")

    -- One among those of all his characters may be another's too: it is left as it is.
    local OLD = "#showtooltip\n/use " .. Name(18834)
    w = Open({ macros = { general = { { name = "Insignia", icon = 1, body = OLD } }, own = {} }, bags = { 18834 } }, { macros = { Insignia = OLD } })
    same(Drag(w, "Insignia") .. " / " .. Listed(w), "Insignia 1 " .. OLD .. " / general: Insignia; own: ", "taken as long as it is the same")
    w.game.bags = { 274444 }
    w.fire("BAG_UPDATE_DELAYED")
    w.pass(0.1)
    Drag(w, "Insignia")
    same(Listed(w) .. " / " .. w.game.macros.general[1].body, "general: Insignia; own: Insignia 2 / " .. OLD, "with another trinket one of his own")

    -- A name the game has yet to ask for: by its number until it comes; what was made here is not changed for that.
    for _, quiet in ipairs({ false, true }) do
        w = Open({ strange = { [14530] = true, [274444] = true }, bags = { 14530 } })
        local function Two() return Text(w, "Bandage self") .. " / " .. Text(w, "Insignia") end
        same(Two(), "#showtooltip\n/use [@player] item:14530 / #showtooltip\n/use item:274444", "by their numbers")
        w.ns.Redraw()
        w.quiet = quiet
        -- Other pages ask for others, the pieces of the ways up of the gear.
        local times = {}
        for _, id in ipairs(w.wanted) do times[id] = (times[id] or 0) + 1 end
        same(times[14530] .. " " .. times[274444], "1 1", "each asked for once")
        w.named()
        w.pass(0.1)
        same(Two(), "#showtooltip\n/use [@player] Heavy Runecloth Bandage / #showtooltip\n/use Greater Insignia of the Horde",
            "by their names, whichever of the two events tells of them")
    end
    local BAND = "#showtooltip\n/use [@player] Heavy Runecloth Bandage"
    w = Open({ strange = { [14530] = true }, bags = { 14530 }, macros = { general = {}, own = { { name = "Bandage self", icon = 1,
        body = BAND } } } },
        { macros = { ["Bandage self"] = BAND } })
    w.pass(0.1)
    same(w.game.macros.own[1].body, BAND, "not for a moment by its number")

    -- A text longer than a macro can be, with such names in it, is not there.
    local ByID = w.env.C_Item.GetItemNameByID
    w.game.strange = {}
    local room = 255 - #"#showtooltip\n/use [@player] "
    for _, long in ipairs({ room, room + 1 }) do
        w.env.C_Item.GetItemNameByID = function(id) return id == 14530 and ("x"):rep(long) or ByID(id) end
        w.ns.Redraw()
        same(#(Text(w, "Bandage self") or ""), long == room and 255 or 0, "a name of " .. long .. " letters")
    end
end

-- Every macro of every class comes to the hand as it stands here, with the picture the game is to show, where its text asks
-- for one, else its own; and is lit after that.
for _, class in ipairs(CLASSES) do
    local w = Open({ class = class, worn = { [16] = AXE, [17] = SHIELD }, bags = { SWORD }, mounts = { [12] = true } })
    for _, chip in ipairs({ Kind(w, 1), Kind(w, 2) }) do
        w.click(chip)
        local list = {}
        for _, row in ipairs(Parts(w).rows) do if row.shown then list[#list + 1] = row.its end end
        for _, its in ipairs(list) do
            same(Drag(w, its.name), its.name .. " " .. (its.text:find("#showtooltip", 1, true) and 134400 or its.icon) .. " " .. its.text,
                class .. "'s " .. its.name)
        end
        local page = Macros(w)
        for _, its in ipairs(list) do check(page:find("[" .. its.name .. "]", 1, true) ~= nil, class .. "'s " .. its.name .. " is lit") end
    end
    same(#w.errors, 0, "all taken")
end

-- A light under the pointer, gone with it; the name keeps its color, which says whether he has it.
if PVP then
    local w = Open({})
    local row, ground = Read.Macro(w, "Intercept"), nil
    for _, picture in ipairs(w.textures) do
        if picture.parent == row and picture.layer == "BACKGROUND" and picture.sub == 1 then ground = picture end
    end
    local function Lit(what, tone, light)
        same(Read.Tone(row.name) .. " " .. tostring(ground.shown), tone .. " " .. tostring(light), what)
    end
    w.enterFrame(row)
    Lit("lit under the pointer", "f6ecd9", true)
    local at, off = Places(w), 0
    local light, its = at.Rect(ground), at.Rect(row)
    for n = 1, 4 do off = math.max(off, math.abs(light[n] - its[n])) end
    check(off <= 1, "all over it, but for " .. off)
    w.leaveFrame(row)
    Lit("and back", "f6ecd9", false)
    Drag(w, "Intercept")
    w.enterFrame(row)
    w.leaveFrame(row)
    Lit("brighter where it is one of his", "ffdf9a", false)
end

------------------------------------------------------------------ the one picked, on the stage

if PVP then
    local CHARGE = "Leaves Berserker Stance, then Charge and auto attack. | #showtooltip Charge / /startattack / "
        .. "/cast [stance:3] Defensive Stance / /cast Charge"
    local INTERCEPT = "Goes to Berserker Stance, then Intercept and auto attack. | #showtooltip Intercept / /startattack / "
        .. "/cast [nostance:3] Berserker Stance / /cast Intercept"
    local KEYS = { ACTIONBUTTON1 = "F3" }
    local w = Open({ bags = { SHIELD, AXE }, keys = KEYS })
    same(Read.Picked(w), "Charge | Drag it onto your bars | " .. CHARGE, "the first one, picked by itself")
    check(Read.Macros(w):find("^Gap closer: Charge%*, Intercept\n") and select(2, Read.Macros(w):gsub("%*", "")) == 1, "its row is lit, and no other")
    -- A click picks another one, with a sound; the same one again does nothing. Dragged, one goes into the hand, and is not
    -- picked.
    local heard = #w.sounds
    Click(w, Read.Macro(w, "Intercept"), "Intercept")
    same(Read.Picked(w), "Intercept | Drag it onto your bars | " .. INTERCEPT, "the one clicked")
    check(Read.Macros(w):find("^Gap closer: Charge, Intercept%*\n"), "its row is lit now")
    Click(w, Read.Macro(w, "Intercept"), "Intercept again")
    same(#w.sounds - heard, 1, "one sound, for the first of the two clicks")
    same(Tip(w, Read.Macro(w, "Charge")), "Charge | Leaves Berserker Stance, then Charge and auto attack. | Drag it onto your bars",
        "a row's tooltip")
    Read.Macro(w, "Charge").scripts.OnDragStart(Read.Macro(w, "Charge"), "LeftButton")
    same(w.held.name .. ", " .. Parts(w).now.name, "Charge, Intercept", "one taken by its row, the other one still picked")
    -- The large picture is taken as a row is, and the window stays where it is.
    local face = Parts(w).face
    w.held = nil
    same(face.drags[1] .. tostring(face.scripts.OnDragStop), "LeftButtonnil", "it can be dragged")
    same(Tip(w, face), "Intercept | Drag it onto your bars", "and says so")
    face.scripts.OnDragStart(face, "LeftButton")
    same(w.held.name .. " " .. w.held.body:gsub("\n", " / ") .. tostring(Frame(w).moving),
        "Intercept " .. INTERCEPT:match("| (.+)$") .. "nil", "in the pointer's hand")
    -- Where it is: in the game's list, on a bar, on a key of that.
    local function State() return Parts(w).state.text .. " " .. Read.Tone(Parts(w).state) end
    same(State(), "In your macro list b0a8bd", "made, and on no bar")
    w.game.bars[74] = { "macro", w.held }
    w.fire("ACTIONBAR_SLOT_CHANGED", 74)
    w.pass(0.1)
    same(State(), "On your bar b0a8bd", "on a bar, without a key")
    w.game.bars[73] = { "macro", w.held }
    w.fire("ACTIONBAR_SLOT_CHANGED", 73)
    w.pass(0.1)
    same(State(), "On your bar, F3 ffd27d", "with its key")
    -- The other list has its own first one; this one is there again after it, and as long as a search finds it.
    Click(w, Kind(w, 2), "Advanced")
    same(Parts(w).title.text, "Charge focus", "the first of the other list")
    Click(w, Kind(w, 1), "Basic")
    same(Parts(w).title.text, "Intercept", "picked still")
    Search(w, "berserker")
    same(Parts(w).title.text, "Intercept", "among what is found")
    Search(w, "kick")
    same(Parts(w).title.text, "Kick", "not among it: the first one found")
    Search(w, "xyz")
    same(Read.Picked(w) .. " " .. tostring(face.shown) .. tostring(Parts(w).over.shown), "nobody falsefalse", "none found: no one stands there")
    for _, line in ipairs({ "state", "title" }) do check(not Parts(w)[line].shown, "nothing left of it: " .. line) end
    same(Stands(w, "none picked"), "", "nothing cut")
    Search(w, "")
    same(Parts(w).title.text, "Intercept", "and there again")

    -- The first he can use, in the order they are read in; where he can use none of them, the first there is, in gray.
    for _, its in ipairs({ { { [20252] = true }, "Intercept", true }, { { [5308] = true }, "Execute", true },
        { { [1715] = true, [676] = true }, "Insignia", true } }) do
        w = Open({ knows = its[1] })
        same(Parts(w).title.text .. " " .. tostring(Parts(w).now.known), its[2] .. " " .. tostring(its[3]), "the first he can use")
        check(Parts(w).face.thing.icon.gray == nil, "in its colors")
    end
    w = Open({ knows = {} })
    Search(w, "charge focus")
    same(Read.Picked(w):match("^[^|]+| [^|]+") .. tostring(Parts(w).face.thing.icon.gray), "Charge focus | Not learned yet 1", "gray, and why")
    same(Tip(w, Parts(w).face), "Charge focus | Not learned yet", "under the pointer too")
    w = Open({ level = 19 }, { advanced = true })
    Click(w, Read.Macro(w, "Free Action"), "Free Action")
    same(Parts(w).state.text, "From level 20", "from when on he can")

    -- Up to five lines of its text stand there, of a longer one the first four; all of it is under the pointer.
    w = Open({})
    for name, want in pairs({ Healthstone = { 5, "..." }, Charge = { 4, "/cast Charge" } }) do
        Click(w, Read.Macro(w, name), name)
        local many, last = 0, nil
        for _, line in ipairs(Parts(w).lines) do if line.shown then many, last = many + 1, line.text end end
        same(many .. " " .. last, want[1] .. " " .. want[2], name .. ": so many lines")
        same(Tip(w, Parts(w).over), name .. " | " .. Parts(w).now.text:gsub("\n", " | "), name .. ": all of it")
    end
end

-- What is written of the one picked never runs into the weapons and the plates at the stage's right foot, nor out of the
-- stage or into each other, whichever it is: with three weapons, without a plate and with both.
do
    -- What each class has on its bars: one macro in the place of an ability already, and one ability more.
    local BARS = { WARRIOR = { 100, 1715 }, PALADIN = { 853, 20271 }, SHAMAN = { 8042, 370 }, DRUID = { 5211, 339 }, ROGUE = { 1766, 2094 } }
    local function Clear(a, b, by) return a[1] >= b[3] or b[1] >= a[3] or a[2] >= b[4] - by or b[2] >= a[4] - by end
    local function Each(w, class, plates, many)
        local under, arms = {}, ({ WARRIOR = 3, PALADIN = 3, SHAMAN = 3 })[class] or 0
        for i = 1, 2 do
            Click(w, Kind(w, i), "one of the two lists")
            local names = {}
            for _, row in ipairs(Parts(w).rows) do if row.shown then names[#names + 1] = row.its.name end end
            for _, name in ipairs(names) do
                w.click(Read.Macro(w, name))
                local at, parts, what = Places(w), Parts(w), class .. ", " .. name
                same(parts.title.text, name, class .. ": picked")
                local things, written = { parts.face }, { parts.title, parts.state }
                for _, plate in ipairs({ parts.all, parts.back }) do if plate.shown then things[#things + 1] = plate end end
                for _, arm in ipairs(parts.held) do if arm.shown then things[#things + 1] = arm end end
                if parts.arms.shown then things[#things + 1] = parts.arms end
                for _, list in ipairs({ parts.does, parts.lines }) do
                    for _, line in ipairs(list) do if line.shown and line.text ~= "" then written[#written + 1] = line end end
                end
                same(#things, 1 + plates + arms + (arms > 0 and 1 or 0), what .. ": all of them there")
                local foot, over, hit = 0, at.Rect(parts.over), false
                for n, text in ipairs(written) do
                    local a = at.Rect(text)
                    foot = math.max(foot, a[4])
                    check(a[1] >= w.ns.Look.SIDE - 0.01 and a[3] <= w.ns.Look.END + 0.01 and a[4] <= w.ns.Look.FOOT + 2.01, ("%s: on the stage, %s: "
                        .. "%.0f to %.0f, down to %.0f"):format(what, text.text, a[1], a[3], a[4]))
                    for _, thing in ipairs(things) do
                        check(Clear(a, at.Rect(thing), 0), what .. ": beside the weapons and the plates, " .. text.text)
                    end
                    -- The lines of one text may touch.
                    for m = 1, n - 1 do check(Clear(a, at.Rect(written[m]), 1), what .. ": clear of " .. written[m].text) end
                end
                -- The text's tooltip comes over all of it, and over no weapon and no plate: those are clicked.
                check(over[4] >= foot - 4, what .. ": the pointer finds all of its text")
                for _, thing in ipairs(things) do
                    if thing ~= parts.arms and not Clear(over, at.Rect(thing), 0.5) then hit = true end
                end
                if hit then under[#under + 1] = name end
                same(Stands(w, what), "", what .. ": nothing cut")
                many = many + 1
            end
        end
        same(table.concat(under, ", "), "", class .. ", " .. plates .. " plates: whose text's tooltip lies over a weapon or a plate")
        return many
    end
    for class, ids in pairs(BARS) do                                                                                -- in parts
        local its = { class = class, worn = { [16] = SWORD, [18] = 3108 }, bags = { AXE, SHIELD }, mounts = { [12] = true } }
        local many = Each(Open(its), class, 0, 0)
        its.bars = { [73] = { "spell", ids[1] } }
        local w = Open(its)
        Click(w, Parts(w).all, "Replace all")
        Click(w, w.ns.Dialog.Parts().yes, "yes")
        w.game.bars[74] = { "spell", ids[2] }
        w.fire("ACTIONBAR_SLOT_CHANGED", 74)
        w.pass(0.1)
        same(Read.Over(w):match("| ([^|]+) | Search"), "Undo Replace all", class .. ": both plates")
        many = Each(w, class, 2, many)
        check(many >= 88, class .. ": every one of them, " .. many)
    end
end

------------------------------------------------------------------ all of them at once

-- What stands in a place of his bars: "Charge", a macro's name in brackets, "item 14530"; nil for nothing.
local function Word(w, place)
    local its = w.game.bars[place]
    if not its then return nil end
    if its[1] == "spell" then
        local of = w.game.ranks[its[2]]
        return (THINGS.spells[of or its[2]] or { "spell " .. its[2] })[1] .. (of and " #" .. its[2] or "")
    end
    if its[1] == "macro" then return "[" .. its[2].name .. "]" end
    return its[1] .. " " .. its[2]
end
local function Bars(w)
    local words = {}
    for place = 1, 180 do
        local word = Word(w, place)
        if word then words[#words + 1] = place .. " " .. word end
    end
    return table.concat(words, ", ")
end
-- By hand, as the player drags something onto a bar or off it.
local function Put(w, place, its)
    w.game.bars[place] = its
    w.fire("ACTIONBAR_SLOT_CHANGED", place)
    w.pass(0.1)
end
local function Spells(list)
    local bars = {}
    for place, id in pairs(list) do bars[place] = { "spell", id } end
    return bars
end
local KEYS = {}
for i, key in ipairs({ "1", "2", "3", "4", "5", "6", "7", "8", "T", "0", "-", "=" }) do KEYS["ACTIONBUTTON" .. i] = key end
for i = 1, 5 do KEYS["MULTIACTIONBAR1BUTTON" .. i] = "F" .. i end
KEYS.MULTIACTIONBAR2BUTTON6, KEYS.MULTIACTIONBAR2BUTTON11 = "BUTTON3", "SHIFT-W"
-- The buttons at the right of the top line, "-" for none.
local function Two(w) return (Read.Over(w):match("^[^|]+ | ([^|]+) |")) end
-- The question, and its answer.
local function Replace(w, answer)
    Click(w, Parts(w).all, "Replace all")
    local asked = Read.Asked(w)
    local parts = w.ns.Dialog.Parts()
    if answer ~= nil then Click(w, answer and parts.yes or parts.no, "the answer") end
    return asked
end
local function Back(w) Click(w, Parts(w).back, "Undo") end

-- The places there are, as the game numbers them.
local PLACES = {}
for place = 1, 180 do if place <= 120 or place >= 145 then PLACES[#PLACES + 1] = place end end
-- A macro that takes an ability's place does that ability: its last line casts it. What else is in it is only to get there:
-- a stance or a form, what is put on; these are the few that do more, or that have two abilities for one key.
local AND = { Pummel = "Shield Bash; Pummel", ["Aimed Shot"] = "!Auto Shot", ["Multi-Shot"] = "!Auto Shot", Prowl = "Cat Form; Prowl",
    ["Arcane Shot"] = "!Auto Shot", ["Serpent Sting"] = "!Auto Shot", ["Auto Shot"] = "!Auto Shot" }
-- And those whose names are not the ability's own.
local CALLED = {
    WARRIOR = { Pummel = "Kick", ["Intimidating Shout"] = "Intimidate" }, ROGUE = {}, HUNTER = { ["Auto Shot"] = "Auto Shot on" },
    MAGE = { Polymorph = "Sheep", ["Remove Lesser Curse"] = "Decurse" },
    WARLOCK = { Seduction = "Seduce", ["Curse of Tongues"] = "Tongues" }, PRIEST = {}, DRUID = {}, PALADIN = {}, SHAMAN = {},
}
-- Of those in the place of an ability the ones that are not on the short list for dungeons and raids.
local SELDOM = { Claw = true, Hurricane = true, Tranquility = true, ["Mark of the Wild"] = true, Thorns = true,
    ["Arcane Intellect"] = true, Fortitude = true }
for _, class in ipairs(CLASSES) do
    -- Every ability any macro of any class names on the bars, over all the places there are.
    local ids, bars = {}, {}
    for id in pairs(THINGS.spells) do ids[#ids + 1] = id end
    table.sort(ids)
    local over = #ids - #PLACES + 20                  -- more of them than places: the rest at a second time
    for round = 0, over > 0 and 1 or 0 do
        for i = 1, #PLACES - 20 do bars[PLACES[i + 20]] = ids[i + round * over] and { "spell", ids[i + round * over] } or nil end
        local its_bars = {}
        for place, its in pairs(bars) do its_bars[place] = its end
        local w = Open({ class = class, bars = its_bars, keys = KEYS, worn = { [16] = AXE, [17] = SHIELD }, bags = { SWORD } })
        local before, texts_, stands = {}, {}, {}
        for place in pairs(bars) do before[place] = Word(w, place) end
        for _, its in ipairs(select(2, All(w))) do
            texts_[its.name] = its.text
            if its.ability then
                same(stands[its.ability], nil, class .. ": no two macros for one ability, " .. its.ability)
                stands[its.ability] = its.name
                same(its.basic, PVP or not SELDOM[its.name], class .. ": on the short list, as each that is an ability: " .. its.name)
                local last = its.text:match("[^\n]+$"):gsub("^/cast ", ""):gsub("%b[] ?", "")
                check(last == (AND[its.ability] or its.ability),
                    ("%s: %s does %s, and then %s"):format(class, its.name, its.ability, last))
            end
        end
        same(Two(w), "Replace all", class .. ": something to change")
        local asked = Replace(w, true)
        local done, many, listed = {}, 0, {}
        for place, was in pairs(before) do
            local now, its = Word(w, place), w.game.bars[place]
            if now ~= was then
                many = many + (done[was] and 0 or 1)
                done[was] = its[1] == "macro" and its[2].name or now
                same(its[1] == "macro" and its[2].body, texts_[done[was]], class .. ": the macro in the place of " .. was)
                same(done[was], stands[was], class .. ": which takes whose place, " .. was)
                check(done[was] == was or done[was] == CALLED[class][was] or was:find(done[was], 1, true) or #was > 16,
                    ("%s: %s is called %s"):format(class, was, done[was]))
            end
        end
        local question, list = asked:match("^([^|]+) | ([^|]*) | ")
        same(question, ("Replace %d abilities with macros?"):format(many), class .. ": how many, asked before it")
        for name in (list .. ", "):gmatch("(.-), ") do listed[#listed + 1] = name end
        same(#listed, many, class .. ": each in the list")
        for _, name in ipairs(listed) do
            check(done[name] or done[name:match("^(.+) [^ ]+$")], class .. ": none that is not changed, " .. name)
        end
        same(Two(w) .. #w.errors .. #w.blocked .. tostring(w.cursor), "Undo00nil", class
            .. ": done, and nothing left in the pointer's hand")
        Back(w)
        for place, was in pairs(before) do same(Word(w, place), was, class .. ": put back") end
        same(Two(w) .. " " .. Listed(w), "Replace all general: ; own: ", class .. ": and its macros gone out of the game's list again")
    end
end

-- A warrior's stances, the other bars, items and what is no macro's business.
local ANKLE = { name = "Ankle", icon = 1, body = "/cast [stance:2] battle stance\n/cast hamstring" }
local NOTE = "Your keys stay the same. Undo puts everything back."
local function Warrior()
    local w = Open({ keys = KEYS, worn = { [16] = SWORD }, bags = { AXE, SHIELD }, macros = { general = {}, own = { ANKLE } },
        bars = Spells({ [1] = 1715, [13] = 5308, [73] = 100, [74] = 1715, [76] = 5308, [85] = 676, [86] = 1715, [97] = 20252, [98] = 1715,
            [99] = 1680, [101] = 6552, [61] = 18499, [54] = 871, [25] = 1719, [169] = 12292, [72] = 72 }) })
    for place, its in pairs({ [75] = { "item", 14530 }, [100] = { "macro", ANKLE }, [102] = { "flyout", 8 }, [62] = { "equipmentset", "PVP" } }) do
        w.game.bars[place] = its
    end
    w.game.items, w.game.sets = { [14530] = 5 }, { "PVE", "PVP" }
    w.ns.Redraw()
    return w
end
if PVP then
    local w = Warrior()
    local BEFORE = "1 Hamstring, 13 Execute, 25 Recklessness, 54 Shield Wall, 61 Berserker Rage, 62 equipmentset PVP, "
        .. "72 Shield Bash, 73 Charge, 74 Hamstring, 75 item 14530, 76 Execute, 85 Disarm, 86 Hamstring, 97 Intercept, "
        .. "98 Hamstring, 99 Whirlwind, 100 [Ankle], 101 Pummel, 102 flyout 8, 169 Sweeping Strikes"
    same(Bars(w), BEFORE, "as they are")
    same(Macros(w):match("Crowd control: [^\n]+"),
        "Crowd control: Kick, Shield Bash, [Hamstring 4], Disarm, Intimidate, Concussion Blow, Thunder Clap",
        "his own one that does the same, with its key")

    -- The question before it: every ability, with the key it is on. No is no: by its plate, by Escape, by another page, by
    -- closing the window.
    local ASKED = "Replace 12 abilities with macros? | Charge 1, Intercept 1, Pummel 5, Shield Bash, Hamstring 2, Disarm 1, Execute 4, "
        .. "Whirlwind 3, Sweeping Strikes, Recklessness, Berserker Rage F1, Shield Wall M3 | Uses 11 of your 29 free macro slots. | "
        .. NOTE .. " | Replace all, Cancel"
    same(Replace(w, false), ASKED, "what is asked")
    same(Read.Asked(w), "", "answered")
    local function Untouched(what) same(Read.Asked(w) .. Bars(w) .. w.moves .. Listed(w), BEFORE .. "0general: ; own: Ankle", what) end
    Untouched("Cancel")
    Replace(w)
    local plate = w.ns.Dialog.Parts()
    local at = Places(w)
    local room, whole = at.Rect(plate.room), at.Rect(Frame(w))
    check(plate.room.mouse and room[1] <= whole[1] and room[2] == whole[2] + w.ns.Look.MENU and room[3] >= whole[3] and room[4] >= whole[4],
        "nothing under it can be clicked but the menu, which it leaves free")
    for _, f in ipairs(w.frames) do
        local inside = f
        while inside and inside ~= plate.room do inside = inside.parent end
        if not inside and f:IsVisible() and at.Inside(f) and f.level >= plate.room.level then check(false, "above the question: " .. f.kind) end
    end
    same(Stands(w, "the question"), "", "nothing cut")
    Frame(w).scripts.OnKeyDown(Frame(w), "ESCAPE")
    Untouched("Escape")
    check(Frame(w).shown, "which does not close the window with it")
    Replace(w)
    Click(w, TabOf(w, "summary"), "the Summary")
    Click(w, TabOf(w, "macros"), "Macros")
    Untouched("another page")
    -- The word that is lit already asks for nothing new: the question stays.
    Replace(w)
    Click(w, TabOf(w, "macros"), "Macros, which is in view")
    same(Read.Asked(w), ASKED, "still asked")
    w.ns.Changed()
    w.pass(1)
    same(Read.Asked(w), ASKED, "and through a redraw of the window")
    w.ns.Toggle()
    w.ns.Toggle()
    Click(w, TabOf(w, "macros"), "Macros: the window opens on Summary")
    Untouched("the window closed")
    same(Two(w), "Replace all", "still to be done")

    Replace(w, true)
    local AFTER = "1 [Ankle], 13 [Execute], 25 [Recklessness], 54 [Shield Wall], 61 [Berserker Rage], 62 equipmentset PVP, "
        .. "72 [Shield Bash], 73 [Charge], 74 [Ankle], 75 item 14530, 76 [Execute], 85 [Disarm], 86 [Ankle], 97 [Intercept], "
        .. "98 [Ankle], 99 [Whirlwind], 100 [Ankle], 101 [Kick], 102 flyout 8, 169 [Sweeping Strikes]"
    same(Bars(w), AFTER, "in every stance and on every bar")
    same(Listed(w), "general: ; own: Ankle, Berserker Rage, Charge, Disarm, Execute, Intercept, Kick, Recklessness, Shield Bash, "
        .. "Shield Wall, Sweeping Strikes, Whirlwind", "made once each, and his own taken for the one it does the same as")
    same(Macros(w):match("^(.-)\nOther"), Lines("Gap closer: [Charge 1], [Intercept 1]",
        "Offensive: Mortal Strike, Bloodthirst, Shield Slam, Overpower, [Execute 4], [Whirlwind 3], Spearing Strike, [Sweeping Strikes], Slam, "
        .. "Heroic Strike, Cleave, Sunder Armor, Victory Rush, Reckless Swings, Rend, Mocking Blow, Revenge, [Recklessness]",
        "Defensive: [Berserker Rage F1], [Shield Wall M3], Shield Block, Retaliation, Insignia, Bandage self, Shatter Curse",
        "Crowd control: [Kick 5], [Shield Bash], [Hamstring 2], [Disarm 1], Intimidate, Concussion Blow, Thunder Clap"),
        "each with its key, a check mark where it is on none")
    same(Two(w), "Undo", "nothing more to change, but to undo")
    local PUT = "Undo | Berserker Rage: F1 | Charge: 1 | Disarm: 1 | Execute: 4 | Hamstring: 2 | Intercept: 1 | Pummel: 5 | Recklessness: no key"
        .. " | Shield Bash: no key | Shield Wall: Middle Mouse | Sweeping Strikes: no key | Whirlwind: 3"
    same(Tip(w, Parts(w).back), PUT, "what it will put back")
    same(Tip(w, Parts(w).all), "Replace all | Puts these macros in place of the abilities on your bars. It asks first, and Undo puts "
        .. "everything back.", "what the other one does")
    same(Stands(w, "with their keys"), "", "nothing cut")

    -- Kept over a login. What he changes by hand stays as he left it.
    w = w.again().ready()
    w.ns.Toggle()
    Click(w, TabOf(w, "macros"), "Macros: the window opens on Summary")
    same(Bars(w) .. Two(w), AFTER .. "Undo", "still there, and still to be undone")
    Put(w, 73, { "spell", 1680 })
    Put(w, 74, nil)
    Put(w, 2, { "macro", w.game.bars[100][2] })
    same(Two(w), "Undo Replace all", "both: another one to change")
    same(Replace(w, false):match("^[^|]+| [^|]+"), "Replace 1 ability with its macro? | Whirlwind 1 ", "one alone")
    Put(w, 73, { "item", 14530 })
    same(tostring(Tip(w, Parts(w).back):match("Charge")) .. Two(w), "nilUndo", "what was changed but not what he has put there since")
    -- One of those made here he changed himself, another one he has on a bar of his own too: both stay in the game's list.
    for _, its in ipairs(w.game.macros.own) do
        if its.name == "Execute" then its.body = its.body .. "\n/cheer" end
        if its.name == "Kick" then Put(w, 3, { "macro", its }) end
    end
    w.env.MacroFrame = { shown = true, IsShown = function(self) return self.shown end, Hide = function(self) self.shown = false end }
    Back(w)
    check(not w.env.MacroFrame.shown, "the game's list of macros is closed before any goes from it")
    w.env.MacroFrame = nil
    same(Bars(w), "1 Hamstring, 2 [Ankle], 3 [Kick], 13 Execute, 25 Recklessness, 54 Shield Wall, 61 Berserker Rage, 62 equipmentset PVP, 72 "
        .. "Shield Bash, "
        .. "73 item 14530, 75 item 14530, 76 Execute, 85 Disarm, 86 Hamstring, 97 Intercept, 98 Hamstring, 99 Whirlwind, 100 [Ankle], "
        .. "101 Pummel, 102 flyout 8, 169 Sweeping Strikes", "each back, but where he put something else since")
    same(Listed(w), "general: ; own: Ankle, Execute, Kick", "those made for it gone again, but for what is his now")
    same(#w.errors + #w.blocked, 0, "no word against any of it")
    same(Two(w), "Replace all", "and to be done again")
end

-- Nothing to change and nothing to undo: neither button stands there. One he made here himself before is his: it is taken
-- for the bars, and stays after Undo.
if PVP then
    local w = Open({ bars = Spells({ [73] = 1160 }) })
    same(Two(w), "-", "no ability on them that has a macro")
    check(not Parts(w).all.shown and not Parts(w).back.shown, "nothing to click")
    local row = Read.Macro(w, "Charge")
    row.scripts.OnDragStart(row, "LeftButton")
    Put(w, 73, { "spell", 100 })
    same(Two(w), "Replace all", "there as soon as one has")
    Replace(w, true)
    same(Bars(w), "73 [Charge]", "his own")
    Back(w)
    same(Bars(w) .. "; " .. Listed(w), "73 Charge; general: ; own: Charge", "which stays")
    Put(w, 73, nil)
    same(Two(w), "-", "bars with nothing on them")
end

-- Another page of the bars: his other profile has the macro too. It is not taken from there.
if PVP then
    local w = Open({ bars = Spells({ [73] = 100, [74] = 1715 }) })
    Replace(w, true)
    local other = {}
    for place, its in pairs(Char(w).profiles) do other[#other + 1] = { place, its } end
    check(other[1] ~= nil, "a profile")
    Char(w).profiles.Other = { { bars = { [80] = w.ns.ActionBars.Read()[73] } } }
    Back(w)
    same(Listed(w), "general: ; own: Charge", "the one another profile has on its bars stays")
end

-- A lower rank stays where it is for who casts with mana, as it is there on purpose; a warrior's or a rogue's does not.
for class, its in pairs(not PVP and {} or { PRIEST = { 2061, "73 [%s], 74 Flash Heal #902061" }, SHAMAN = { 8042, "73 [%s], 74 Earth Shock #908042" },
    WARRIOR = { 1715, "73 [%s], 74 [%s]" }, ROGUE = { 2070, "73 [%s], 74 [%s]" } }) do
    -- The same ability under another number: its first rank.
    local low = 900000 + its[1]
    local w = Open({ class = class, keys = KEYS, bars = Spells({ [73] = its[1], [74] = low }), ranks = { [low] = its[1] }, low = { [low] = true } })
    local before, name = Bars(w), nil
    for _, one in pairs(All(w)) do if one.ability == THINGS.spells[its[1]][1] then name = one.name end end
    local AFTER = its[2]:gsub("%%s", name)
    Replace(w, true)
    same(Bars(w), AFTER, class .. ": a lower rank")
    Back(w)
    same(Bars(w), before, class .. ": each in its rank again")
    -- Where the game says of every one that it is not the highest, the one it has under the name is.
    w.env.C_ActionBar.IsHighestSpellRank = function() return false end
    w.ns.Redraw()
    Replace(w, true)
    same(Bars(w), AFTER, class .. ": by its name")
    Back(w)
    -- Where the game does not tell the ranks, all of them.
    w.env.C_ActionBar.IsHighestSpellRank = nil
    w.ns.Redraw()
    Replace(w, true)
    same(Bars(w), ("73 [%s], 74 [%s]"):format(name, name), class .. ": ranks not told")
end

-- A warrior is always in a stance: what stands in the main bar for who is in none is on no key of his; a mage's is.
for class, its in pairs(not PVP and {} or { WARRIOR = { 100, "Charge", "no key" }, MAGE = { 1953, "Blink", "=" } }) do
    local w = Open({ class = class, keys = KEYS, bars = Spells({ [12] = its[1] }) })
    same(Replace(w, true):match("| ([^|]+) |"), its[3] == "no key" and its[2] or its[2] .. " " .. its[3], class .. ": the key")
    same(Tip(w, Parts(w).back), "Undo | " .. its[2] .. ": " .. its[3], class .. ": the key as it is undone")
    local Spell = w.env.C_Spell.GetSpellName
    w.env.C_Spell.GetSpellName = function() end
    same(Tip(w, Parts(w).back), "Undo | " .. its[2] .. ": " .. its[3], class .. ": the macro's name where the ability's is not told")
    w.env.C_Spell.GetSpellName = Spell
    -- Put back, and then the macro put there by hand: nothing to undo any more.
    local macro = w.game.bars[12]
    local row = Read.Macro(w, its[2])
    row.scripts.OnDragStart(row, "LeftButton")
    Back(w)
    w.env.CreateMacro(macro[2].name, 134400, macro[2].body)
    Put(w, 12, { "macro", w.game.macros.own[1] })
    same(Two(w), "-", class .. ": by hand")
end

-- The game's list is full, but all that are needed are in it, one of them in the words it had in an older build: it is
-- brought up to date, and takes no room.
if PVP then
    local OLD = "/cast Charge\n/say Charge"
    local own = { { name = "Charge", icon = 1, body = OLD }, { name = "Hamstring", icon = 1, body = ANKLE.body } }
    for i = 3, 30 do own[i] = { name = ("o%03d"):format(i), icon = 1, body = "/sit " .. i } end
    local w = Open({ bars = Spells({ [73] = 100, [74] = 1715 }), macros = { general = Many(120), own = own } }, { macros = { Charge = OLD } })
    Replace(w, true)
    same(Bars(w) .. #w.errors .. #w.game.macros.own, "73 [Charge], 74 [Hamstring]030", "all in it already")
    check(w.game.bars[73][2].body ~= OLD, "brought up to date")
end

-- No room for all of them in the game's list: nothing is asked, and nothing is changed at all; nor where another one has been
-- made since it was asked.
if PVP then
    local BARS = { [73] = 100, [74] = 1715, [97] = 20252 }
    local w = Open({ bars = Spells(BARS), macros = { general = Many(119), own = Many(29) } })
    same(Replace(w), "", "no room: not asked")
    local FULL = "73 Charge, 74 Hamstring, 97 Intercept; 119 29 Your macro list is full."
    local function So()
        return Bars(w) .. "; " .. #w.game.macros.general .. " " .. #w.game.macros.own .. " " .. table.concat(w.errors, ", ")
    end
    same(So(), FULL, "two places for three")
    w = Open({ bars = Spells(BARS), macros = { general = Many(118), own = Many(29) } })
    Replace(w)
    w.env.CreateMacro("late", 1, "/dance", false)
    Click(w, w.ns.Dialog.Parts().yes, "the answer")
    same(So(), FULL, "one less by the time it is answered")
    -- The room it takes, said before it.
    for _, its in ipairs({ { 0, 0, "Uses 3 of your 30 free macro slots." }, { 0, 27, "Uses 3 of your 3 free macro slots." },
        { 100, 28, "Uses your last 2 free macro slots, plus 1 general." }, { 118, 29, "Uses your last free macro slot, plus 2 general." },
        { 100, 30, "Uses 3 of 20 free general macro slots." } }) do
        w = Open({ bars = Spells(BARS), macros = { general = Many(its[1]), own = Many(its[2]) } })
        same(Replace(w), "Replace 3 abilities with macros? | Charge, Intercept, Hamstring | " .. its[3] .. " | " .. NOTE .. " | Replace all, Cancel",
            "the room it takes: " .. its[1] .. ", " .. its[2])
        same(Stands(w, "the room"), "", "nothing cut, nothing on another: " .. its[1] .. ", " .. its[2])
    end
    -- Those in the list already take none.
    Click(w, w.ns.Dialog.Parts().yes, "the answer")
    Put(w, 73, { "spell", 100 })
    same(Replace(w), "Replace 1 ability with its macro? | Charge | " .. NOTE .. " | Replace all, Cancel", "nothing to make: not a word of it")
    w = Open({ bars = Spells(BARS), macros = { general = Many(118), own = Many(29) } })
    Replace(w, true)
    same(Bars(w) .. "; " .. #w.game.macros.general .. " " .. #w.game.macros.own .. " " .. #w.errors,
        "73 [Charge], 74 [Hamstring], 97 [Intercept]; 120 30 0", "three for three")
    Back(w)
    same(Bars(w) .. "; " .. #w.game.macros.general .. " " .. #w.game.macros.own, "73 Charge, 74 Hamstring, 97 Intercept; 118 29",
        "and back: those he had no room for among his own are gone from all characters' too")
    -- Those among all characters' are brought up to date as his own are, as long as nobody else of his uses them.
    w = Open({ bars = Spells(BARS), macros = { general = Many(118), own = Many(29) } })
    Replace(w, true)
    local function Swinging()
        local list = {}
        for _, from in ipairs({ w.game.macros.general, w.game.macros.own }) do
            for _, its in ipairs(from) do
                if its.body:find("/cast", 1, true) then list[#list + 1] = its.name .. (its.body:find("/startattack", 1, true) and "+" or "-") end
            end
        end
        return table.concat(list, " ")
    end
    same(Swinging(), "Hamstring+ Intercept+ Charge+", "one of his own, two among all characters'")
    w.ns.char.attack = false
    w.ns.MacroMaker.Renew(true)
    same(Swinging(), "Hamstring- Intercept- Charge-", "all three without /startattack")
    w.ns.db.common.Intercept["Grimtusk Madeup"] = true
    w.ns.char.attack = nil
    w.ns.MacroMaker.Renew(true)
    same(Swinging(), "Hamstring+ Intercept- Charge+", "not the one another of his uses as well")
    same(#w.errors + #w.blocked, 0, "nothing red")
    -- Another of his characters has it on a bar by now, by Replace all or by his own hand: it stays until nobody uses it. The
    -- list is one for both, as the game has it, and so is the account's saved table.
    for _, how in ipairs({ "all", "hand", "nobody" }) do
        local first = Open({ bars = Spells(BARS), macros = { general = Many(118), own = Many(29) } })
        Replace(first, true)
        local _, shared = first.logout()
        local list = first.game.macros.general
        local other = Scenes.empty(addonDir, { shared = shared, game = { name = "Grimtusk", bars = how == "all" and Spells({ [97] = 20252 }) or {},
            macros = { general = list, own = Many(30) } } })
        Char(other).tab = "macros"
        other.ns.Toggle()
        Click(other, TabOf(other, "macros"), "Macros")
        if how == "all" then Replace(other, true) end
        for _, its in ipairs(how == "hand" and list or {}) do
            if its.name == "Intercept" then Put(other, 97, { "macro", its }) end
        end
        same(Bars(other), how == "nobody" and "" or "97 [Intercept]", "on the other one's bar: " .. how)
        _, shared = other.logout()
        for key, value in pairs(shared) do first.env.KinetixPVPForeverDB[key] = value end
        first.ns.db = first.env.KinetixPVPForeverDB
        Back(first)
        same(Bars(first) .. "; " .. #first.game.macros.general, "73 Charge, 74 Hamstring, 97 Intercept; " .. (how == "nobody" and 118 or 119),
            "and Undo: " .. how)
        if how == "all" then
            other.env.KinetixPVPForeverDB.common = first.ns.db.common
            Back(other)
            same(Bars(other) .. "; " .. #list .. " " .. tostring(next(first.ns.db.common)), "97 Intercept; 118 nil", "with the last of them it goes")
        end
        same(#first.errors + #first.blocked + #other.errors + #other.blocked, 0, "nothing red: " .. how)
    end
    -- One that 0.12.0 made there, which kept him by his first name alone: it goes as well.
    w = Open({ bars = Spells(BARS), macros = { general = Many(118), own = Many(29) } })
    Replace(w, true)
    for called, who in pairs(w.ns.db.common) do
        same(table.concat({ next(who) and tostring((next(who))), tostring(next(who, (next(who)))) }, " "), "Odoba Madeup nil",
            called .. ": kept by his whole name")
        who["Odoba Madeup"], who["Odoba"] = nil, true
    end
    Back(w)
    same(#w.game.macros.general .. " " .. #w.game.macros.own .. " " .. tostring(next(w.ns.db.common)), "118 29 nil", "made by 0.12.0")
    -- One an older version made there: nobody knows who uses it, so it stays.
    w = Open({ bars = Spells(BARS), macros = { general = Many(118), own = Many(29) } })
    Replace(w, true)
    w.ns.db.common = {}
    Back(w)
    same(#w.game.macros.general .. " " .. #w.game.macros.own, "120 29", "made before that was kept")
    -- The game refusing to make one: the others are done.
    w = Open({ bars = Spells(BARS) })
    local Create = w.env.CreateMacro
    w.env.CreateMacro = function(name, ...)
        if name == "Hamstring" then error("not this one") end
        return Create(name, ...)
    end
    Replace(w, true)
    same(Bars(w) .. "; " .. table.concat(w.errors, ", "), "73 [Charge], 74 Hamstring, 97 [Intercept]; The game didn't create this macro.",
        "all but that one")
    same(Two(w), "Undo Replace all", "still to be done")
end

-- Macros of his own with the names these would have: the new ones are called otherwise, as the bars tell them by their names.
if PVP then
    local DANCE, SWEEP = { name = "Charge", icon = 1, body = "/dance" }, { name = "Sweeping Strikes", icon = 1, body = "/dance" }
    local SECOND = { name = "Charge 2", icon = 1, body = "/sit" }
    local w = Open({ bars = Spells({ [73] = 100, [74] = 12292, [75] = 1715 }), macros = { general = { DANCE, SWEEP }, own = { SECOND } } })
    Put(w, 76, { "macro", DANCE })
    Replace(w, true)
    same(Bars(w), "73 [Charge 3], 74 [Sweeping Strik 2], 75 [Hamstring], 76 [Charge]", "each with a name of its own")
    Back(w)
    same(Bars(w) .. "; " .. Listed(w), "73 Charge, 74 Sweeping Strikes, 75 Hamstring, 76 [Charge]; general: Charge, Sweeping Strikes; own: Charge 2",
        "and his left alone")
end

-- In a fight, or while the game keeps from addons what stands on the bars: nothing.
if PVP then
    local w = Open({ bars = Spells({ [73] = 100 }) })
    w.fight()
    same(Replace(w), "", "not even asked in a fight")
    same(Bars(w) .. #w.blocked .. table.concat(w.errors), "73 Charge0" .. RED, "but told")
    w.peace()
    Replace(w)
    w.fight()
    Click(w, w.ns.Dialog.Parts().yes, "yes")
    same(Bars(w) .. #w.blocked .. #w.errors, "73 Charge02", "one that begins before the answer")
    w.peace()
    Replace(w, true)
    w.fight()
    Back(w)
    same(Bars(w) .. #w.blocked .. #w.errors, "73 [Charge]03", "nor back")
    w.env.ERR_NOT_IN_COMBAT = nil
    Back(w)
    same(w.errors[4], "You can't do that in combat.", "in words of its own")
    w.peace()
    w.game.secret = true
    Parts(w).back.scripts.OnClick(Parts(w).back)
    same(Bars(w) .. #w.errors, "73 [Charge]5", "kept from addons")
    w.ns.Redraw()
    same(Two(w), "-", "then there is nothing to offer")
    same(Macros(w):match("^[^\n]+"), "Gap closer: [Charge], Intercept", "and no key to show")
    w.game.secret = nil
    w.ns.Redraw()
    Back(w)
    same(Bars(w), "73 Charge", "told again")
end

-- An ability that can not be picked up any more: the macro stays in its place, and in the game's list.
if PVP then
    local w = Open({ bars = Spells({ [73] = 100, [74] = 1715 }) })
    Replace(w, true)
    w.game.heavy[100] = true
    Back(w)
    same(Bars(w) .. tostring(w.cursor) .. Listed(w), "73 [Charge], 74 Hamstringnilgeneral: ; own: Charge", "the key is not left empty")
    -- And a macro that can not.
    w = Open({ bars = Spells({ [73] = 100, [74] = 1715 }) })
    local Hold = w.env.PickupMacro
    w.env.PickupMacro = function(number)
        local name = w.env.GetMacroInfo(number)
        if name ~= "Charge" then Hold(number) end
    end
    Replace(w, true)
    same(Bars(w) .. "; " .. Two(w), "73 Charge, 74 [Hamstring]; Undo Replace all", "nor lost, and still to be done")
    w.env.PickupMacro = Hold
    Replace(w, true)
    same(Bars(w), "73 [Charge], 74 [Hamstring]", "done")
    Back(w)
    same(Bars(w) .. "; " .. Listed(w), "73 Charge, 74 Hamstring; general: ; own: ", "and all of it put back")
end

------------------------------------------------------------------ the keys, in few letters

if PVP then
    local w = Open({ bars = Spells({ [73] = 100 }) })
    for key, its in pairs({ ["1"] = { "1" }, F12 = { "F12" }, ["-"] = { "-" }, ["SHIFT--"] = { "s--" }, ["SHIFT-W"] = { "s-W" }, TAB = { "Tab" },
        HOME = { "Home" }, BUTTON3 = { "M3", "Middle Mouse" }, ["SHIFT-BUTTON3"] = { "s-M3", "s-Middle Mouse" },
        BUTTON12 = { "M12", "Mouse Button 12" }, ["ALT-CTRL-SHIFT-MOUSEWHEELDOWN"] = { "a-c-s-MwD", "a-c-s-Mouse Wheel Down" },
        NUMPAD7 = { "N7", "Num Pad 7" }, ["CTRL-NUMPADPLUS"] = { "c-N+", "c-Num Pad +" }, SPACE = { "Space", "Spacebar" } }) do
        w.game.keys = { ACTIONBUTTON1 = key }
        local all, first = w.ns.ActionBars.Keys({ [73] = true })
        same(first .. ", " .. all, its[1] .. ", " .. (its[2] or its[1]), "the key " .. key)
    end
    w.game.keys = { ACTIONBUTTON1 = "BUTTON4", ACTIONBUTTON2 = "Q" }
    same(table.concat({ w.ns.ActionBars.Keys({ [73] = true, [85] = true, [98] = true, [13] = true }) }, "; "), "Mouse Button 4, Q; M4", "each once")
    same(#{ w.ns.ActionBars.Keys({ [13] = true }) }, 0, "on none")
end
-- No name is cut short for a key, on the page or in the question, whatever it is on: both get smaller, and one there is no
-- room for is left out. The keys most have fit beside all names but the very longest.
for _, class in ipairs(CLASSES) do
    for _, key in ipairs({ "ALT-CTRL-SHIFT-MOUSEWHEELDOWN", "ALT-CTRL-SHIFT-PRINTSCREEN", "SHIFT-F4", "5" }) do
        local w = Open({ class = class, keys = setmetatable({}, { __index = function() return key end }), worn = { [16] = AXE, [17] = SHIELD } })
        local n, ids = 0, {}
        for id in pairs(THINGS.spells) do ids[#ids + 1] = id end
        table.sort(ids)
        local stands = {}
        for _, its in pairs(All(w)) do if its.ability then stands[its.ability] = true end end
        for _, id in ipairs(ids) do
            if stands[THINGS.spells[id][1]] and n < 20 then
                stands[THINGS.spells[id][1]] = nil          -- one rank of each
                n = n + 1
                w.game.bars[PLACES[60 + n]] = { "spell", id }
            end
        end
        w.ns.Redraw()
        local asked = Replace(w)
        check(asked ~= "", class .. ": asked")
        same(Stands(w, class .. ": the question"), "", class .. ": nothing cut in the question")
        local parts = w.ns.Dialog.Parts()
        local lines, bare = 0, 0
        for _, line in ipairs(parts.lines) do
            if line.name.shown then lines, bare = lines + 1, bare + (line.key.shown and 0 or 1) end
        end
        check(lines == 2 * n or lines == n, class .. ": a line for each")
        check(bare <= (({ ["5"] = 0, ["SHIFT-F4"] = 2 })[key] or lines), ("%s on %s: %d of %d without their key"):format(class, key, bare, lines))
        Click(w, parts.yes, "yes")
        same(Stands(w, class .. "'s macros with long keys"), "", class .. ": nothing cut on the page")
    end
end

------------------------------------------------------------------ everything on screen, as it was drawn and looked at

-- Every piece of the page Macros (shape.lua), and by which ability each macro is told to be his, compared with
-- tests/macros_shape.txt, which is written anew by "write".
do
    local shape = dofile("tests/shape.lua")()
    local ids = {}
    for id in pairs(THINGS.spells) do ids[#ids + 1] = id end
    table.sort(ids)
    for _, class in ipairs(CLASSES) do
        local w = Open({ class = class, worn = { [16] = SWORD }, bags = { AXE, SHIELD } })
        local told, names = {}, {}
        local function Told(id)
            w.game.knows = { [id] = true }
            for _, its in ipairs((w.ns.MacroMaker.List())) do
                if not told[its.name] then told[its.name], names[#names + 1] = {}, its.name end
                local words = told[its.name]
                if id == 0 then
                    words[1] = its.known and "all" or "for all"
                elseif its.known and words[1] ~= "all" then
                    words[#words + 1] = id
                end
            end
        end
        Told(0)
        for _, id in ipairs(ids) do Told(id) end
        table.sort(names)
        for i, name in ipairs(names) do names[i] = name .. " (" .. table.concat(told[name], " ") .. ")" end
        shape.Say(class .. ", learned with: " .. table.concat(names, ", "))
        w.game.level, names = 1, {}
        for _, its in ipairs((w.ns.MacroMaker.List())) do if its.from then names[#names + 1] = its.name .. " " .. its.from end end
        table.sort(names)
        shape.Say(class .. ", from a level on: " .. table.concat(names, ", "))
        shape.Say(class .. ", in plain words: " .. tells[class])
    end

    -- The page is faded in first: what is still clear is on no list of what is seen.
    local function Seen(title, its)
        its.watch(1)
        shape.Add(title, its)
    end
    local w = Warrior()
    Seen("a warrior's everyday ones, with their keys", w)
    Click(w, Kind(w, 2), "Advanced")
    Parts(w).pane.Move(120)
    Seen("the other list, scrolled", w)
    Search(w, "sh")
    Seen("what the search finds", w)
    Search(w, "xyz")
    Seen("nothing found", w)
    Parts(w).field:SetText("")
    w.pass(0.1)
    Click(w, Kind(w, 1), "Basic")
    Click(w, Read.Macro(w, "Shield Bash"), "one of them")
    Seen("another one picked", w)
    Click(w, Parts(w).all, "Replace all")
    Seen("the question", w)
    Click(w, w.ns.Dialog.Parts().yes, "yes")
    Seen("all of them on his bars", w)
    for _, class in ipairs({ "DRUID", "MAGE", "HUNTER" }) do Seen("a " .. class:lower() .. "'s", Open({ class = class })) end
    shape.Compare(same, PVP and "tests/macros_shape.txt" or "tests/macros_shape_pve.txt", arg[2] == "write")
end

------------------------------------------------------------------ in other letters, and with nothing found

-- The game's word for shields in the letters of another language: every macro says on the stage and under the pointer what it
-- does, as in English.
do
    local function Says(word)
        local w = Open({ class = "WARRIOR", shields = word, worn = { [16] = AXE, [17] = SHIELD }, bags = { SWORD } })
        local lines = {}
        for i = 1, 2 do
            Click(w, Kind(w, i), "a list")
            for n = 1, #Parts(w).rows do
                local row = Parts(w).rows[n]
                if row.shown then
                    local tip = Tip(w, row)
                    Click(w, row, "one of them")
                    lines[#lines + 1] = Parts(w).now.name .. ": " .. w.ns.MacroWords.Line(Parts(w).now) .. " / " .. #tip
                    same(Parts(w).title.text, Parts(w).now.name, word .. ": on the stage")
                end
            end
        end
        same(#w.errors, 0, word .. ": no error")
        return table.concat(lines, "\n"), #lines
    end
    local english, many = Says("Shields")
    check(many > 40, "every macro of a warrior: " .. many)
    for _, word in ipairs({ "Schilde", "\208\169\208\184\209\130\209\139", "\235\176\169\237\140\168", "\231\155\190\231\137\140" }) do
        same((Says(word)), english, word .. ": the same words")
    end
end

-- The pointer on what stands on the stage as the search finds nothing: that goes, and its tooltip with it.
for _, part in ipairs({ "face", "over" }) do
    local w = Open({ class = "WARRIOR", worn = { [16] = SWORD } })
    w.enterFrame(Parts(w)[part])
    check(w.tooltip.shown, "a tooltip on it: " .. part)
    same(Search(w, "xyzzy"), "Nothing found", "nothing found: " .. part)
    check(not Parts(w)[part].shown and not w.tooltip.shown, "it is gone, and its tooltip: " .. part)
    same(#w.errors, 0, "no error: " .. part)
    w.leaveFrame(Parts(w)[part])
end

-- A bar beside a list only where that scrolls, not for what is a hair higher than its room.
if PVP then
    local w = Open({ class = "WARRIOR" })
    local pane = Parts(w).pane
    local high = pane.scroll:GetHeight()
    for _, case in ipairs({ { 0, false }, { 1e-9, false }, { 0.9, false }, { 1.5, true }, { 40, true } }) do
        pane.Set(high + case[1])
        same(pane.knob:IsShown() and pane.line:IsShown(), case[2], "higher than its room by " .. case[1])
    end
end

------------------------------------------------------------------ the two halves

if not PVP then
    -- Turned from one half to the other the page has that one's list, from its beginning, in the same order; the one picked
    -- stays where that half has it too.
    local w = Open({ worn = { [16] = SWORD }, bags = { AXE, SHIELD } })
    local function Turn(side, what)
        Click(w, w.ns.Tabs.Parts().sides[side == "pvp" and 1 or 2], what)
        w.pass(0.1)
    end
    Click(w, Kind(w, 2), "Advanced")
    Parts(w).pane.Move(120)
    check(Parts(w).pane.offset > 0, "scrolled")
    local pve = Macros(w)
    Turn("pvp", "PVP")
    same(Parts(w).pane.offset, 0, "the other half's list from its beginning")
    local pvp = Macros(w)
    check(pvp:find("Charge focus", 1, true) and not pve:find("Charge focus", 1, true) and pve:find("Taunt focus", 1, true)
        and not pvp:find("Taunt focus", 1, true), "each half its own")
    Turn("pve", "PVE")
    same(Macros(w), pve, "and back")
    Click(w, Kind(w, 1), "Basic")
    Click(w, Read.Macro(w, "Shield Slam"), "one both have")
    Turn("pvp", "PVP")
    same(Parts(w).title.text, "Shield Slam", "one both have stays picked")
    Turn("pve", "PVE")
    Click(w, Read.Macro(w, "Taunt"), "one this half has alone")
    Turn("pvp", "PVP")
    same(Parts(w).title.text, "Charge", "else the first")

    -- What was made is kept up to date whichever half is in view.
    local function Made(name)
        for _, its in ipairs(w.game.macros.own) do if its.name == name then return its.body end end
    end
    w = Open({ knows = Without(1310317), worn = { [16] = SWORD } })
    Turn("pvp", "PVP")
    Click(w, Kind(w, 2), "Advanced")
    local row = Read.Macro(w, "Charge focus")
    row.scripts.OnDragStart(row, "LeftButton")
    same(Made("Charge focus"), "#showtooltip Charge\n/cast [nostance:1] Battle Stance\n/cast [@focus,harm,nodead][] Charge", "made against players")
    Turn("pve", "PVE")
    w.game.knows = nil
    w.fire("SPELLS_CHANGED")
    w.pass(5)
    same(Made("Charge focus"), "#showtooltip Charge\n/cast [stance:3] Defensive Stance\n/cast [@focus,harm,nodead][] Charge",
        "and renewed in the other")

    -- What tells his group speaks to his party, his raid, or those the game put him together with.
    w = Open({ class = "WARLOCK" })
    row = Read.Macro(w, "Summon + say")
    row.scripts.OnDragStart(row, "LeftButton")
    local SAYS = "#showtooltip Ritual of Summoning\n/cast Ritual of Summoning\n/%s Summoning %%t, please click the portal"
    same(Made("Summon + say"), SAYS:format("p"), "alone or in a party")
    local GROUP = { { name = "Grimtusk Ironjaw", class = "PRIEST" }, { name = "Velka Stormhoof", class = "SHAMAN" } }
    w.joins(GROUP)
    w.pass(5)
    same(Made("Summon + say"), SAYS:format("p"), "in a party")
    w.joins(GROUP, nil, true)
    w.pass(5)
    same(Made("Summon + say"), SAYS:format("raid"), "his party is a raid")
    w.joins(GROUP)
    w.pass(5)
    same(Made("Summon + say"), SAYS:format("p"), "and a party again")

    -- Over both halves no two of one name, as what was made is known by it; and both together are all there are.
    for _, class in ipairs(CLASSES) do
        w = Open({ class = class, worn = { [16] = AXE, [17] = SHIELD, [18] = 3108 }, bags = { SWORD }, mounts = { [12] = true } })
        local seen, both = {}, {}
        for _, its in ipairs((w.ns.MacroMaker.List(true))) do
            same(both[its.name], nil, class .. ": one name once, " .. its.name)
            both[its.name] = its.text
        end
        for _, side in ipairs({ "pve", "pvp" }) do
            w.ns.char.side = side == "pve" and side or nil
            for _, its in ipairs((w.ns.MacroMaker.List())) do
                seen[its.name] = true
                same(its.text, both[its.name], class .. ": the same in both, " .. its.name)
            end
        end
        for name in pairs(both) do check(seen[name], class .. ": in one of the halves, " .. name) end
    end
end

if failed > 0 then
    print(("pvp macros%s: %d of %d FAILED"):format(PVP and "" or " for dungeons", failed, count))
    os.exit(1)
end
print(("pvp macros%s: ok (%d checks)"):format(PVP and "" or " for dungeons", count))
