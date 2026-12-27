local _, ns = ...
if not ns.NAME then return end

-- The page Macros: the macros of his class for the tab in front, against players or for dungeons and raids, in groups by
-- what they are for (MacroList.lua). They are two lists: the short one, Basic, has one for each of his abilities and what
-- everyone has on a key; the other, Advanced, those for his focus and for whom the pointer is on, and those that do several
-- things. What he has not learned is in neither. What is written in the field is looked for in both, and among that too.
-- One is dragged from here onto an action bar; with that it stands among the game's own macros as well, where it can be
-- changed like any other. Those that are on a bar have their key on the picture, as they have there.
-- At the left is the one that was clicked: what it does (MacroWords.lua) and its own text; beside that the weapons in those
-- that take one in hand (Weapons.lua), each of them changed by a click, and Replace all, which puts the macros in the place
-- of the abilities on all his bars after a question (Dialog.lua), and Undo, which puts those back (MacroKeys.lua): each
-- only while there is something for it to do.
-- here.pick: the one clicked, by its name; here.sought: what is looked for (Column.lua).

local MacrosPage = {}
ns.MacrosPage = MacrosPage
local W, Character, Weapons, ActionBars = ns.W, ns.Character, ns.Weapons, ns.ActionBars
local MacroMaker, MacroKeys = ns.MacroMaker, ns.MacroKeys
local Look, Style, Rows = ns.Look, ns.Style, ns.Rows

-- At the left: where he stands, how bright what is behind him is, and where that begins to go dark; the picked one's
-- picture, how large it is and where it begins, and where its name begins; the middles of its name, of whether he has it,
-- of what it does and of its own text. A second line of what it does moves all that is over it up by MORE. Of its text so
-- many lines, from one to the next, how wide; and so far up all of it is in the minimal view.
local HE, DIM, FALLS = { 250, 393, 282 }, { pvp = 0.7, pve = 0.55 }, 310
local FACE, FACE_Y, NAME = 56, 428, 112
local TITLE, STATE, DOES, TEXT, MORE, NEXT = 443, 471.7, 503.7, 530.5, 20, 21
local MOST, STEP, LONG, RISE = 3, 20, 310, 360       -- narrower where something stands beside it
local BUTTON, HAND, SIZE, APART = { 362, 552, 158, 32 }, 528.7, 24, 27   -- the button; the weapons over it, their middle
local HALF, REST = 98, 54                           -- the two buttons where there are both
-- In the list: so many to a line, from one to the next, how wide one is and how high; its picture and where its name begins.
local EACH, ACROSS, WIDE, HIGH, ICON, FROM = 3, 152, 145, 29, 23, 30
local WORD, HEAD, OVER, BOX, TOP = 15.5, 21, 8, 334, 101 -- its name's size; over each group its name, and how far under
                                                    -- the one before; the box beside one; where the list begins
-- The groups in their order. The four that everybody looks for always stand by their name, the others where there are
-- enough of them, else with the rest at the end; in the short list some always do.
local GROUPS = { "reach", "hold", "hit", "live", "stop", "team", "aim", "items", "lead", "other" }
local ALWAYS, ENOUGH = { reach = true, hit = true, live = true, stop = true }, 3
local NEVER = { items = true, aim = true, lead = true }

local groups, now = {}, nil                         -- what the list has: { key, list } each; the one at the left
local open, done = {}, {}                           -- what there is to change on the bars, and what was changed

------------------------------------------------------------------ a macro

-- One put in the pointer's hand. In a fight the game lets no one do this.
local function Take(its)
    if ns.InFight() then return Character.Refuse(ERR_NOT_IN_COMBAT or W.IN_FIGHT) end
    local number, why = MacroMaker.Ready(its)
    if not number then return Character.Refuse(why) end
    Character.Take(number)
    ns.Redraw()
end

-- Whether he has it, and where; or from when on he can.
local function State(its)
    if not its.known then return its.from and W.FROM_LEVEL:format(its.from) or W.UNLEARNED end
    if its.key then return W.ON_KEY:format(its.key) end
    return its.bar and W.ON_BAR or its.made and W.IN_LIST or W.DRAG_IT
end

-- One in the list, so far to the right.
local function Draw(pen, here, its, x)
    if its == now then pen:Flat(x, 1, WIDE, HIGH - 2, Style.PICKED, 0.17) end
    local top, middle = (HIGH - ICON) / 2, HIGH / 2
    pen:Icon(its.icon, x, top, ICON, { gray = not its.known })
    if its.key then pen:Key(its.key, x + ICON, top, ICON) end
    pen:Text(its.name, "LEFT", x + FROM, middle, WORD, not its.known and Style.LOW or nil,
        { wide = WIDE - FROM + 1, least = 12.5 })
    pen:Spot(x, 1, WIDE, HIGH - 2, { Drag = function() Take(its) end, Click = function()
        if its == now then return end
        here.pick = its.name
        Look.Sound("IG_CHARACTER_INFO_TAB")
        ns.Redraw()
    end, Tip = function()
        return { its.name, ns.MacroWords.Line(its), { State(its), tone = Style.GOLD }, long = true }
    end })
end

------------------------------------------------------------------ which of them

-- What one is found by: its name, its group's, and the abilities and things in its text. The game's own words for what a
-- line does, and when, are in all of them; only whom it is for is of use, his focus or who is under the pointer.
local WHOM = { focus = true, mouseover = true }
local function Words(its)
    local text = its.text:gsub("@(%a+)", function(whom) return WHOM[whom] and "] " .. whom .. " [" end)
    return its.name .. " " .. W.GROUPS[its.group] .. " " .. text:gsub("%b[]", " "):gsub("[/#]%a+", " ")
end

-- The list picked; or, while something is looked for, all that are found by it, and where there is none, those whose ability
-- has it in what the game says of it: a word like "stun" is in no macro.
local function Found(list, sought)
    local found, short = {}, not ns.char.advanced
    local function Try(Fits)
        for _, its in ipairs(list) do
            if Fits(its) then found[#found + 1] = its end
        end
        return found[1] ~= nil
    end
    if not sought then
        Try(function(its) return its.known and its.basic == short end)
    elseif not Try(function(its) return Character.HasWords(Words(its), sought) end) then
        Try(function(its) return Character.HasWords(Character.SpellWords(its.id) or "", sought) end)
    end
    return found
end

-- Whether each of his macros is on a bar, and the key it is on.
local function Keys()
    local on = {}
    for place, its in pairs(ActionBars.Read() or ns.EMPTY) do
        on[its] = on[its] or {}
        on[its][place] = true
    end
    return function(macro)
        local places = on[ActionBars.Macro(macro)]
        local _, first = ActionBars.Keys(places or ns.EMPTY)
        return places ~= nil, first
    end
end

-- All that the page has, as it is now.
local function Fresh(here)
    local list, Key, by, rest = MacroMaker.List(), Keys(), {}, {}
    open, done, groups, now = MacroKeys.Open(list), MacroKeys.Done(), {}, nil
    for _, its in ipairs(Found(list, here.sought)) do
        if its.made then its.bar, its.key = Key(its.made) end
        if its.name == here.pick then now = its end
        by[its.group] = by[its.group] or {}
        table.insert(by[its.group], its)
    end
    for _, key in ipairs(GROUPS) do
        local some = by[key] or {}
        local with = key == "other" or not ALWAYS[key]
            and (#some < ENOUGH or not here.sought and not ns.char.advanced and NEVER[key])
        for _, its in ipairs(with and some or ns.EMPTY) do rest[#rest + 1] = its end
        if with then some = key == "other" and rest or {} end
        if some[1] then groups[#groups + 1] = { key = key, list = some } end
    end
    -- The one clicked, or the first he can use.
    for _, group in ipairs(groups) do
        for _, its in ipairs(group.list) do now = now or its.known and its or nil end
    end
    now = now or groups[1] and groups[1].list[1]
end

------------------------------------------------------------------ all of them at once

-- The room so many new ones take in the game's list, in words: of his own as far as there is any, then of that for all his
-- characters. nil for none.
local function Takes(new, own, general)
    if new == 0 then return nil end
    if own <= 0 then return W.ROOM_GENERAL:format(new, general) end
    if new <= own then return W.ROOM:format(new, own) end
    return own == 1 and W.ROOM_LAST:format(new - own) or W.ROOM_ALL:format(own, new - own)
end

-- The question before they take the abilities' places: which abilities, and their keys, and the room it takes.
local function Question()
    if ns.InFight() then return Character.Refuse(ERR_NOT_IN_COMBAT or W.IN_FIGHT) end
    local new, room, own, general = MacroKeys.New(open), Character.Room()
    if new > room then return Character.Refuse(W.FULL_MACROS) end
    local list = {}
    for i, one in ipairs(open) do
        local _, first = ActionBars.Keys(one.places)
        list[i] = { name = one.its.ability, icon = one.its.icon, key = first }
    end
    ns.Dialog.Open({ question = #list == 1 and W.ASK_ONE or W.ASK:format(#list), list = list,
        takes = Takes(new, own, general), note = W.ASK_NOTE, answer = W.SWAP }, MacroKeys.All)
end

-- That everything that does damage begins his auto attack too.
local function Switch()
    if ns.InFight() then return Character.Refuse(ERR_NOT_IN_COMBAT or W.IN_FIGHT) end
    local on = not MacroMaker.Attack()
    if on then ns.char.attack = nil else ns.char.attack = false end
    Look.Sound(on and "IG_MAINMENU_OPTION_CHECKBOX_ON" or "IG_MAINMENU_OPTION_CHECKBOX_OFF")
    MacroMaker.Renew(true)
    ns.Redraw()
end

------------------------------------------------------------------ at the left

-- beside: whether something stands beside its text.
local function Picked(pen, its, up, beside)
    local told = pen:Split(ns.MacroWords.Line(its), Style.LAST - Style.LEFT, Style.LINE)
    local over = up + (#told - 1) * MORE
    pen:Icon(its.icon, Style.LEFT, FACE_Y - over, FACE, { tone = Style.BRONZE, gray = not its.known })
    pen:Spot(Style.LEFT, FACE_Y - over, FACE, FACE, { Drag = function() Take(its) end,
        Tip = function() return { its.name, its.known and W.DRAG_IT or State(its) } end })
    pen:Text(its.name, "LEFT", NAME, TITLE - over, Style.TITLE, Style.GOLD, { wide = Style.LAST - NAME })
    pen:Text(State(its), "LEFT", NAME, STATE - over, Style.LINE, Style.DIM)
    for i, line in ipairs(told) do pen:Text(line, "LEFT", Style.LEFT, DOES - over + (i - 1) * NEXT, Style.LINE) end
    -- Its text, but for what only says which picture it has; under the pointer all of it.
    local lines, whole, wide = {}, { its.name }, beside and LONG or Style.LAST - Style.LEFT
    for line in its.text:gmatch("[^\n]+") do
        whole[#whole + 1] = line
        local parts = line:find("^#") and ns.EMPTY or pen:Split(line, wide, Style.SMALL)
        for _, part in ipairs(parts) do lines[#lines + 1] = part end
    end
    local many = math.min(#lines, MOST)
    for i = 1, many do
        pen:Text(lines[i] .. (i == MOST and #lines > MOST and " ..." or ""), "LEFT", Style.LEFT, TEXT - up + (i - 1) * STEP,
            Style.SMALL, Style.DIM, { wide = wide + 12 })
    end
    pen:Spot(Style.LEFT - 4, TEXT - up - STEP / 2, wide + 8, many * STEP, { Tip = function() return whole end })
end

-- The weapons and the buttons beside it, as far as there are any; whether there are.
local function Beside(pen, up)
    local list, his, many = {}, Weapons.Now()
    for _, kind in ipairs(Weapons.Has() and Weapons.KINDS or ns.EMPTY) do
        if his[kind] then list[#list + 1] = kind end
    end
    local long = 0
    if list[1] then
        long = pen:Text(W.WEAPONS, "LEFT", BUTTON[1], HAND - up, Style.LINE)
        pen:Spot(BUTTON[1] - 4, HAND - up - 13, long + 6, 26,
            { Tip = function() return { W.WEAPONS, W.WEAPONS_TIP, long = true } end })
    end
    for i, kind in ipairs(list) do
        local x, y, more = BUTTON[1] + long + 5 + (i - 1) * APART, HAND - up - SIZE / 2, many[kind] > 1
        pen:Item(his[kind], x, y, SIZE)
        pen:Spot(x, y, SIZE, SIZE, { Click = more and function()
            if ns.InFight() then return Character.Refuse(ERR_NOT_IN_COMBAT or W.IN_FIGHT) end
            Weapons.Next(kind)
            ns.Redraw()
        end or nil, Tip = function() return { item = his[kind], more and W.ANOTHER or nil } end })
    end
    local all, back = open[1] ~= nil, next(done) ~= nil
    if all then
        pen:Button(W.SWAP, BUTTON[1], BUTTON[2] - up, back and HALF or BUTTON[3], BUTTON[4],
            { Click = Question, Tip = function() return { W.SWAP, W.SWAP_TIP, long = true } end })
    end
    if back then
        pen:Button(W.UNDO, all and BUTTON[1] + BUTTON[3] - REST or BUTTON[1], BUTTON[2] - up,
            all and REST or BUTTON[3], BUTTON[4], { Click = MacroKeys.Back, Tip = function()
                local tip = MacroKeys.Lines(done)
                table.insert(tip, 1, W.UNDO)
                return tip
            end })
    end
    return list[1] ~= nil or all or back
end

function MacrosPage.Left(here)
    Fresh(here)
    return { x = HE[1], y = HE[2], high = HE[3], pose = "ready", dim = DIM[ns.Pve() and "pve" or "pvp"], falls = FALLS,
        Draw = function(pen)
            local up = ns.Minimal() and RISE or 0
            local beside = Beside(pen, up)
            if now then Picked(pen, now, up, beside) end
        end }
end

------------------------------------------------------------------ the list

local function Name(key)
    return { high = HEAD, gap = OVER, bare = true, heads = true, Draw = function(pen)
        local long = pen:Text(W.GROUPS[key], "LEFT", 0, HEAD / 2 + 1, Style.SMALL, Style.GOLD)
        pen:Spot(0, 0, long + 4, HEAD, { Tip = function() return { W.GROUPS[key], W.GROUP_TIPS[key], long = true } end })
        if key ~= "hit" or not MacroMaker.Hits() then return end
        local till = Style.WIDE - Style.INSET
        pen:Check(BOX, 0, MacroMaker.Attack() and "on" or "off")
        pen:Text(W.ATTACK, "RIGHT", till, HEAD / 2, Style.SMALL)
        pen:Spot(BOX - 4, 0, till - BOX + 8, HEAD, { Click = Switch,
            Tip = function() return { W.ATTACK, W.ATTACK_TIP, long = true } end })
    end }
end

function MacrosPage.Right(here)
    local rows = { top = TOP, choices = { { "basic", W.BASIC }, { "advanced", W.ADVANCED } },
        picked = not here.sought and (ns.char.advanced and "advanced" or "basic") or nil,
        search = { Tip = function() return { W.SEARCH, W.SEARCH_TIP, long = true } end } }
    -- One of the two lists; what was looked for is done with.
    function rows.Pick(key) ns.char.advanced, here.sought = key == "advanced" or nil, nil end
    function rows.Tip(key)
        if key == "advanced" then return { W.ADVANCED, W.ADVANCED_TIP, long = true } end
        return { W.BASIC, W.BASIC_TIP, long = true }
    end
    for _, group in ipairs(groups) do
        rows[#rows + 1] = Name(group.key)
        for from = 0, #group.list - 1, EACH do
            rows[#rows + 1] = { high = HIGH, gap = 0, bare = true, Draw = function(pen)
                for n = 1, EACH do
                    if group.list[from + n] then Draw(pen, here, group.list[from + n], (n - 1) * ACROSS) end
                end
            end }
        end
    end
    if not rows[1] then rows[1] = Rows.Plain({ words = W.SMALL:format(W.NOT_FOUND), inset = 0, bare = true }) end
    return rows
end

------------------------------------------------------------------ the page

-- As it is opened, what was made here before is brought up to date.
local shown = false
function MacrosPage.Show(on)
    if on and not shown then ns.Soon(MacroMaker.Renew) end
    shown = on
end
-- What the game says of an ability may come only after it was asked for.
ns.On({ "SPELL_TEXT_UPDATE" }, function()
    if shown and ns.Menu.At().here.sought then ns.Soon(ns.Again) end
end)

ns.Pages.Add(MacrosPage, { key = "macros", menu = 90, keeps = { "pick" } })
