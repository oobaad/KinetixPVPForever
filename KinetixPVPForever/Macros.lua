local _, ns = ...

-- The page Macros: the macros of the character's class for the half in view, against players or for dungeons and raids, in
-- groups by what they are for (MacroList.lua). It has two lists: the short
-- one, Basic, has one for each of his abilities and what everyone has on a key; the other one, Advanced, those for his focus
-- and for whom the pointer is on, and those that do several things. What is written in the field is looked for in both. One
-- is dragged from here onto an action bar; with that it stands among the game's own macros too, where it can be changed like
-- any other. Those he has already are lit, whoever made them, with the key they are on.
-- On the stage stands the one that was clicked: what it does (MacroTell.lua) and its own text; and beside that the weapons
-- in those that take one in hand (Hands.lua), each of them changed by a click, and Replace all, which puts the macros in the
-- place of the abilities on all his bars after a question (Ask.lua), and Undo, which puts those back (Swap.lua): each only
-- while there is something for it to do.

local Macros = {}
ns.Macros = Macros
local W, Kit, Hands, Bars, MacroMake, Swap, Look, Art, Columns = ns.W, ns.Kit, ns.Hands, ns.Bars, ns.MacroMake, ns.Swap,
    ns.Look, ns.Art, ns.Columns

local LINE = Look.FIRST                             -- the middle of the first line: the lists' names, and the field
local TOP, END = 102, Look.FOOT + 2                 -- the list's top, and where it ends
local BEFORE, ACROSS, EACH = 4, 172, 3              -- a row's ground before its picture; from column to column; how many
local WIDE, ROW, LOW, WHEEL = 164, 24, 22, 72       -- a row, and the lowest it may be; how far the wheel goes
local WORD, HEAD = 9, 19                            -- a group's word: its middle, and the room for it
local APART, CLOSE = 7, 2                           -- the room after a group, and the least it may be
local ICON, NAME, KEY = 21, 33, 158                 -- in a row: its picture, where the name begins, where the key ends
local FIELD, INSET = 160, 12                        -- the field to search in, and where its first letter stands
local X, FACE, FACE_Y = Look.SIDE, 44, 408          -- on the stage: its left, the picked one's picture, where that begins
local TITLE, STATE, DOES, NEXT = 421, 445, 474, 17  -- the middles of its name, of whether he has it, of what it does; a line
local TEXT, STEP, MOST = { 28, 21, 18 }, 16, 5       -- from there to its text, by how many lines it takes; the text's own
local LAST = 574                                    -- lines, so many, and as far down as that
local HELD, SIZE, HAND, FAR = 508, 30, 518, 36      -- the word over the weapons; how large one is, where they begin; apart
local FOOT = 567                                    -- the middle of the plates under them
local GROUPS = { "reach", "hold", "hit", "live", "stop", "team", "items", "aim", "lead", "other" }
local FEW = { items = "other", aim = "other" }      -- in the short list the few of these stand with the others

local window, page, caption, all, back, kinds, field, cross, box, pane, none
local face, title, state, does, over, arms, heads
local held, rows, lines = {}, {}, {}
local open, done = {}, {}                           -- what there is to change on the bars, and what was changed
local top, half = true, nil                         -- whether the list is to be seen from its beginning; which half's it is
local chosen, now                                   -- the name of the one clicked; the one on the stage

------------------------------------------------------------------ a macro

-- One put in the pointer's hand. In a fight the game lets no one do this.
local function Take(its)
    if ns.InFight() then return Kit.Refuse(ERR_NOT_IN_COMBAT or W.IN_FIGHT) end
    local number, why = MacroMake.Ready(its)
    if not number then return Kit.Refuse(why) end
    Kit.Take(number)
    ns.Redraw()
end
-- What is dragged from a piece is its macro, not the window.
local function Dragged(piece, Its)
    ns.Script(piece, "OnDragStart", function() Take(Its()) end)
    ns.Script(piece, "OnDragStop", nil)
end

-- Whether he has it, and where; or from when on he can.
local function State(its)
    if not its.known then return its.from and W.FROM_LEVEL:format(its.from) or W.UNLEARNED end
    if its.key then return W.ON_KEY:format(its.key) end
    return its.bar and W.ON_BAR or its.made and W.IN_LIST or W.DRAG_IT
end

local function Row()
    local row = CreateFrame("Button", nil, pane.content)
    Look.Ground(row)
    row.icon = Look.Picture(row, nil, "ARTWORK")
    row.name, row.key = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Write(row, Look.SMALL, Look.GOLD)
    Look.Tip(row, function()
        local its = row.its
        return { its.name, ns.MacroTell.Line(its), { State(its), tone = Look.GOLD }, long = true }
    end)
    row:RegisterForClicks("LeftButtonUp")
    ns.Script(row, "OnClick", function()
        if row.its == now then return end
        chosen = row.its.name
        Look.Sound("IG_CHARACTER_INFO_TAB")
        ns.Redraw()
    end)
    Dragged(row, function() return row.its end)
    rows[#rows + 1] = row
    return row
end

-- So high; at its end the key it is on.
local function Put(number, its, x, y, high)
    local row = rows[number] or Row()
    row.its = its
    Look.Place(row, x, y, WIDE, high)
    row.Ground(WIDE, high, its == now, false, 0.2)
    if its.icon then Look.Icon(row.icon, its.icon) else row.icon:Hide() end
    Look.Place(row.icon, BEFORE, (high - ICON) / 2, ICON, ICON)
    Look.Tone(row.name, its.made and Look.BRIGHT or Look.CREAM)
    Look.Pair(row.name, its.name, row.key, its.key, NAME, KEY, high / 2, 5, 11)
    row:SetAlpha(its.known and 1 or 0.45)
    row:Show()
end

------------------------------------------------------------------ which of them

-- In small letters, with one space before each word and nothing else between them.
local function Plain(text) return " " .. (text:lower():gsub("[%s%p]+", " ")) end

-- Whether each of the words is in a text, where a word of that begins: "sh" is in Shout and not in Crush. In a language with
-- other letters than these, which may write without spaces, it may be anywhere.
local function Has(text, words)
    text = Plain(text)
    for word in Plain(words):gmatch("%S+") do
        if not text:find(word:find("[\128-\255]") and word or " " .. word, 1, true) then return false end
    end
    return true
end

-- What one is found by: its name, its group's, and the abilities and things in its text. The game's own words for what a
-- line does, and when, are in all of them; only whom it is for is of use, his focus or who is under the pointer.
local WHOM = { focus = true, mouseover = true }
local function Words(its)
    local text = its.text:gsub("@(%a+)", function(whom) return WHOM[whom] and "] " .. whom .. " [" end)
    return its.name .. " " .. W.GROUPS[its.group] .. " " .. text:gsub("%b[]", " "):gsub("[/#]%a+", " ")
end

local function Searched() return field:GetText():find("%S") ~= nil end

-- The list picked; or, while something is looked for, all that are found by it, and where there is none, those whose ability
-- has it in what the game says of it: a word like "stun" is in no macro.
local function Pick(list)
    local words, picked = field:GetText(), {}
    local function Try(Fits)
        for _, its in ipairs(list) do
            if Fits(its) then picked[#picked + 1] = its end
        end
        return picked[1] ~= nil
    end
    if not Searched() then
        local short = not ns.char.advanced
        Try(function(its) return its.basic == short end)
    elseif not Try(function(its) return Has(Words(its), words) end) then
        Try(function(its) return Has(Kit.SpellWords(its.id) or "", words) end)
    end
    return picked
end

-- One of the two lists, from its beginning; what was looked for is done with.
local function Turn(advanced)
    ns.char.advanced = advanced or nil
    top = true
    Look.Sound("IG_CHARACTER_INFO_TAB")
    field:SetText("")
    field:ClearFocus()
    ns.Redraw()
end

-- Whether each of his macros is on a bar, and the key it is on.
local function Keys()
    local on = {}
    for place, its in pairs(Bars.Read() or ns.EMPTY) do
        on[its] = on[its] or {}
        on[its][place] = true
    end
    return function(macro)
        local places = on[Bars.Macro(macro)]
        local _, first = Bars.Keys(places or ns.EMPTY)
        return places ~= nil, first
    end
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
    if ns.InFight() then return Kit.Refuse(ERR_NOT_IN_COMBAT or W.IN_FIGHT) end
    local new, room, own, general = Swap.New(open), Kit.Room()
    if new > room then return Kit.Refuse(W.FULL_MACROS) end
    local list = {}
    for i, one in ipairs(open) do
        local _, first = Bars.Keys(one.places)
        list[i] = { name = one.its.ability, icon = one.its.icon, key = first }
    end
    ns.Ask.Open(window, { question = #list == 1 and W.ASK_ONE or W.ASK:format(#list), list = list,
        takes = Takes(new, own, general), note = W.ASK_NOTE, answer = W.SWAP }, Swap.All)
end

------------------------------------------------------------------ the options

local function Switch()
    if ns.InFight() then return Kit.Refuse(ERR_NOT_IN_COMBAT or W.IN_FIGHT) end
    local on = not MacroMake.Attack()
    if on then ns.char.attack = nil else ns.char.attack = false end
    Look.Sound(on and "IG_MAINMENU_OPTION_CHECKBOX_ON" or "IG_MAINMENU_OPTION_CHECKBOX_OFF")
    MacroMake.Renew(true)
    ns.Redraw()
end

-- A weapon in the macros that take one in hand, with the game's tooltip of it.
local function Weapon(i)
    local arm = CreateFrame("Button", nil, caption)
    arm.thing = Look.Thing(arm)
    Look.Tip(arm, function() return { item = arm.its.item, arm.its.many > 1 and W.ANOTHER or nil } end)
    arm:RegisterForClicks("LeftButtonUp")
    ns.Script(arm, "OnClick", function()
        if arm.its.many < 2 then return end
        if ns.InFight() then return Kit.Refuse(ERR_NOT_IN_COMBAT or W.IN_FIGHT) end
        Hands.Next(arm.its.hand)
        ns.Redraw()
    end)
    held[i] = arm
    return arm
end

-- Those there are, for a class whose macros name any.
local function Weapons()
    local list, his, many = {}, Hands.Now()
    for _, kind in ipairs(Hands.Has() and Hands.KINDS or ns.EMPTY) do
        if his[kind] then list[#list + 1] = { hand = kind, item = his[kind], many = many[kind] } end
    end
    return list
end

------------------------------------------------------------------ on the stage

-- The weapons and the plates at its right, as far as there are any. How far to the right there is room beside them, at a
-- height.
local function DrawRight()
    local list, x, left = Weapons(), Look.END, Look.END
    arms:SetShown(list[1] ~= nil)
    arms.over:SetShown(list[1] ~= nil)
    local long = list[1] and Look.Say(arms, W.WEAPONS, "RIGHT", x, HELD) or 0
    if list[1] then arms.over.Put(x - long, HELD - 9, long, 18) end
    for i, its in ipairs(list) do
        local arm = held[i] or Weapon(i)
        arm.its = its
        Look.Place(arm, x - (#list - i + 1) * FAR + FAR - SIZE, HAND, SIZE, SIZE)
        arm.thing.Put(Kit.ItemIcon(its.item), 0, 0, SIZE, ns.Tone(its.item))
        arm:Show()
    end
    for i = #list + 1, #held do held[i]:Hide() end

    all:SetShown(open[1] ~= nil)
    if open[1] then
        all.Put(W.SWAP, "RIGHT", left, FOOT, { least = 98, pad = 10 })
        left = left - all.wide - 8
    end
    back:SetShown(next(done) ~= nil)
    if next(done) then
        back.Put(W.UNDO, "RIGHT", left, FOOT, { least = 62 })
        left = left - back.wide - 8
    end
    return function(y)
        local right, near = x, STEP / 2
        if list[1] and math.abs(y - HELD) < 9 + near then right = x - long - 8 end
        if list[1] and y > HAND - near and y < HAND + SIZE + near then right = math.min(right, x - #list * FAR - 4) end
        return y > FOOT - Look.PLATE / 2 - near and math.min(right, left) or right
    end
end

-- The macro's own text, a line to each of its lines; where it has more than there is room for, the last one says so, and all
-- of it is in its tooltip, which is no wider than the room beside the weapons and the plates.
local function DrawText(its, y, Right)
    local many, first, wide, room = 0, y, 0, Look.END - X
    local most = math.min(MOST, math.floor((LAST - y) / STEP) + 1)
    for line in its.text:gmatch("[^\n]+") do
        many = many + 1
        local more = many == most and select(2, its.text:gsub("\n", "")) >= most
        if many <= most then
            lines[many] = lines[many] or Look.Write(caption, Look.SMALL, Look.COLD)
            room = math.min(room, Right(y) - X)
            wide = math.max(wide, (Look.Say(lines[many], more and "..." or line, "LEFT", X, y, Right(y) - X)))
            y = y + STEP
        end
    end
    for i = math.min(many, most) + 1, #lines do lines[i]:Hide() end
    over.Put(X, first - STEP / 2, math.min(wide, room), math.min(many, most) * STEP)
end

local function DrawPicked()
    local Right = DrawRight()
    for _, piece in ipairs({ face, title, state, over }) do piece:SetShown(now ~= nil) end
    if not now then
        does.Hide()
        for _, line in ipairs(lines) do line:Hide() end
        return
    end
    Look.Place(face, X, FACE_Y, FACE, FACE)
    face.thing.Put(now.icon, 0, 0, FACE, nil, not now.known)
    Look.Say(title, now.name, "LEFT", X + FACE + 14, TITLE, Look.END - X - FACE - 14, Look.LARGE)
    Look.Say(state, State(now), "LEFT", X + FACE + 14, STATE)
    Look.Tone(state, now.key and Look.GOLD or Look.COLD)
    local y = does.Put(ns.MacroTell.Line(now), X, DOES, Look.END - X, NEXT)
    DrawText(now, y + TEXT[math.min(#TEXT, math.floor((y - DOES) / NEXT + 0.5) + 1)], Right)
end

------------------------------------------------------------------ the page

function Macros.Make(its)
    window = its
    page = ns.Stage.Page(window)
    caption = page.caption
    all = Look.Chip(caption, Question, function() return { W.SWAP, W.SWAP_TIP, long = true } end)
    back = Look.Chip(caption, Swap.Back, function()
        local tip = Swap.Lines(done)
        table.insert(tip, 1, W.UNDO)
        return tip
    end)
    face = CreateFrame("Button", nil, caption)
    face.thing = Look.Thing(face)
    Look.Tip(face, function() return now and { now.name, now.known and W.DRAG_IT or State(now) } end)
    Dragged(face, function() return now end)
    title, state = Look.Write(caption, Look.BIG, Look.GOLD), Look.Write(caption, Look.SMALL, Look.COLD)
    does, over = Look.Lines(caption, Look.PLAIN, Look.CREAM), Look.Over(caption, function()
        if not now then return nil end
        local tip = { now.name }
        for line in now.text:gmatch("[^\n]+") do tip[#tip + 1] = line end
        return tip
    end)
    arms = Look.Write(caption, Look.SMALL, Look.COLD)
    arms.over = Look.Over(caption, function() return { W.WEAPONS, W.WEAPONS_TIP, long = true } end)

    kinds = Look.Switch(page, Look.PLAIN, Turn, function(advanced)
        return { advanced and W.ADVANCED or W.BASIC, advanced and W.ADVANCED_TIP or W.BASIC_TIP, long = true }
    end)
    field = Look.Field(page, 24, INSET)
    Look.Tip(field, function() return not field:HasFocus() and { W.SEARCH, W.SEARCH_TIP, long = true } or nil end)
    ns.Script(field, "OnTextChanged", function()
        top = true
        ns.Soon(ns.Again)
    end)
    cross = CreateFrame("Button", nil, field)
    cross.art = Look.Picture(cross, Art.CROSS, "ARTWORK")
    ns.Script(cross, "OnEnter", function() Look.Tint(cross.art, Look.WHITE) end)
    ns.Script(cross, "OnLeave", function() Look.Tint(cross.art, Look.PALE) end)
    ns.Script(cross, "OnClick", function() field:SetText("") end)

    pane = ns.Pane(page, Look.LEFT - BEFORE, Look.RIGHT - Look.LEFT + BEFORE, WHEEL, function() end)
    heads = Columns.Heads(pane.content, function(group) return { group.word, group.tip, long = true } end)
    box = Columns.Tick(pane.content, function() return { W.ATTACK, W.ATTACK_TIP, long = true } end, Switch)
    none = Look.Write(page, Look.PLAIN, Look.GRAY)
end

-- The groups one under the other, each in three columns: it reads from left to right, then down. A little closer together,
-- and the rows a little less high, where that is enough to have them all in view. How many rows that were.
local function Lay(groups)
    local many, room, number, y = 0, END - TOP - #groups * HEAD, 0, 0
    for _, group in ipairs(groups) do many = many + math.ceil(#group.list / EACH) end
    local breaks = math.max(1, #groups - 1)
    local high = math.min(ROW, (room - breaks * CLOSE) / math.max(1, many))
    if high < LOW then high = ROW end
    local apart = math.min(APART, (room - many * high) / breaks)
    if apart < CLOSE then apart = APART end
    for i, group in ipairs(groups) do
        heads.Put(i, group, BEFORE, y + WORD)
        if group.key == "hit" and MacroMake.Hits() then
            box.Ends(W.ATTACK, MacroMake.Attack(), Look.RIGHT - Look.LEFT + BEFORE - 8, y - 2, 22)
        end
        y = y + HEAD
        for n, its in ipairs(group.list) do
            number = number + 1
            Put(number, its, (n - 1) % EACH * ACROSS, y + math.floor((n - 1) / EACH) * high, high)
        end
        y = y + math.ceil(#group.list / EACH) * high + apart
    end
    heads.Hide(#groups + 1)
    return number, y - apart
end

function Macros.Draw()
    local list = MacroMake.List()
    open, done = Swap.Open(list), Swap.Done()
    if half ~= ns.Pve() then top, half = true, ns.Pve() end
    local searched = Searched()
    local lit
    if not searched then lit = ns.char.advanced == true end
    kinds.Put({ { false, W.BASIC }, { true, W.ADVANCED } }, lit, "LEFT", Look.LEFT, LINE)
    field.Put(Look.RIGHT - FIELD, LINE, FIELD)
    Look.Say(field.hint, W.SEARCH_HERE, "LEFT", INSET, Look.PLATE / 2, FIELD - 2 * INSET, Look.SMALL)
    field.hint:SetShown(field:GetText() == "")
    cross:SetShown(field:GetText() ~= "")
    Look.Place(cross, FIELD - Look.PLATE, 0, Look.PLATE, Look.PLATE)
    Look.Around(cross.art, Look.PLATE / 2, Look.PLATE / 2, 4)
    Look.Tint(cross.art, cross:IsMouseOver() and Look.WHITE or Look.PALE)

    local Key, found = Keys(), Pick(list)
    local by, groups, first = {}, {}, nil
    now = nil
    for _, its in ipairs(found) do
        its.bar, its.key = nil, nil
        if its.made then its.bar, its.key = Key(its.made) end
        if its.name == chosen then now = its end
        local key = lit == false and FEW[its.group] or its.group
        by[key] = by[key] or {}
        table.insert(by[key], its)
    end
    for _, key in ipairs(GROUPS) do
        if by[key] then
            groups[#groups + 1] = { key = key, word = W.GROUPS[key], tip = W.GROUP_TIPS[key], list = by[key] }
            for _, its in ipairs(by[key]) do first = first or its.known and its end
        end
    end
    -- The one clicked, or the first he can use.
    now = now or first or groups[1] and groups[1].list[1]
    box:Hide()
    local many, long = Lay(groups)
    for i = many + 1, #rows do rows[i]:Hide() end
    none:SetShown(many == 0)
    if many == 0 then Look.Say(none, W.NOT_FOUND, "LEFT", Look.LEFT, TOP + HEAD) end
    pane.Put(TOP, END - TOP)
    pane.Set(long, top and 0 or nil)
    top = false
    DrawPicked()
end

function Macros.Stage()
    return { x = 234, y = 380, high = 277, pose = "ready", ride = true, mount = { 432, 344 }, top = TITLE }
end

-- As it is opened, what was made here before is brought up to date; as it is left, what was looked for is done with.
local shown = false
function Macros.Show(on)
    page.Turn(on)
    if on and not shown then ns.Soon(MacroMake.Renew) end
    if not on then Macros.Off() end
    shown = on
end
function Macros.Off()
    shown = false
    if field and field:GetText() ~= "" then field:SetText("") end
    if field then field:ClearFocus() end
end

-- What the game says of an ability may come only after it was asked for.
ns.On({ "SPELL_TEXT_UPDATE" }, function()
    if shown and Searched() then ns.Soon(ns.Again) end
end)

-- Its pieces, for the tests.
function Macros.Parts()
    return { page = page, caption = caption, all = all, back = back, kinds = kinds, field = field, cross = cross, box = box,
        held = held, pane = pane, none = none, heads = heads, rows = rows, face = face, title = title, state = state,
        does = does, lines = lines, over = over, arms = arms, now = now }
end
