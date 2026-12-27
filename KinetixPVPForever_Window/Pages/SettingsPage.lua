local _, ns = ...
if not ns.NAME then return end

-- The page Settings: the addon's own switches (Switches.lua), the game's settings that help (GameSettings.lua) and the
-- profiles (Profiles.lua), one of these three at a time. The first two are built alike: at the left their groups, each with
-- a box for all of it, but where that makes no sense; at the right what is in the one that is picked, a line each; what it
-- does is under the pointer. Only what is about the tab in front stands there, and what is about both. The field looks
-- through all three, and tells where what it finds stands. Beside the groups one click puts everything of the addon's back
-- to how it came, where anything is not, and asks first; of the game's settings it turns on all that are still off, and
-- another click takes that back, for as long as nothing has changed since, after a /reload too.
-- here.part: "addon", "game" or "profiles"; here.group: the one picked, by its key; here.lit: a switch he was led to;
-- here.sought: what is looked for (Column.lua); here.writing: a name is being written, for that profile, or true: for a new
-- one.

local SettingsPage = {}
ns.SettingsPage = SettingsPage
local W, Game, Character, GameSettings, Profiles, Switches = ns.W, ns.Game, ns.Character, ns.GameSettings, ns.Profiles,
    ns.Switches
local Look, Style, Rows = ns.Look, ns.Style, ns.Rows

local PARTS = { "addon", "game", "profiles" }
-- How bright what is behind the groups is, and where it begins to go dark.
local DIM, FALLS = { pvp = 0.35, pve = 0.25 }, 300
-- The groups: the top of the first, from one to the next, of the game's few further; the ground of the one picked; the box
-- and the name.
local FIRST, STEP, FURTHER = 66, 39.6, 54
local GROUND, TALL = { 30, 320 }, 34
local BOX, NAME = Style.LEFT, 74
local BUTTON = { 362, 552, 158, 32 }                -- the button beside them
local ABOUT, SAID, LINE = 432, 469.7, 24            -- of the profiles: their name, what they are, from one line to the next
-- A line of the list: how high, how far apart; its box and its words; a plate at its end; the first one.
local HIGH, GAP, WORDS, PLATE, TOP = 37, 4, 48, { Style.WIDE - 104, 92, 28 }, 106
local SIZES, UNDER = 24, 12.5                       -- between two words to choose from; the line under the picked one
local CARD, APART = 60, 6                           -- a profile
local FIELD, WIDE = 38, 150                         -- where a name is written: its left, and how wide
local ASKED = 24                                    -- so many the question names at most

local part, groups, group                           -- what is in view: the part, its groups, the one that is picked
local shown, name = false, nil                      -- whether the page is in view; the field a name is written in

local function Side() return ns.Pve() and "pve" or "pvp" end
-- What the game forbids in a fight is not begun there.
local function Free()
    if not ns.InFight() then return true end
    Character.Refuse(ERR_NOT_IN_COMBAT or W.IN_FIGHT)
end
local function Ticked(on) Look.Sound(on and "IG_MAINMENU_OPTION_CHECKBOX_ON" or "IG_MAINMENU_OPTION_CHECKBOX_OFF") end
local function Tab() Look.Sound("IG_CHARACTER_INFO_TAB") end

------------------------------------------------------------------ what there is

-- Of a switch of the guild's chat, the very line that is posted: with a rank, a faction and names as there might be.
local WITH = { "Velka", "Mortis" }
local SAYS = {
    rank = function() return W.TELL_RANK:format(ns.News.Rank(11)) end,
    exalted = function()
        local force = Game.Reputation(Game.FIELDS[1])
        return force and force.name and W.TELL_BEST:format(Game.StandingName(Game.BEST) or "", force.name)
    end,
    run = function() return W.WON_RUN:format(10) end,
    legend = function()
        local feat = ns.Challenges.Get("best")
        return W.LEGEND_SAY:format("", ns.Challenges.Did(feat, feat.steps[feat.legend]))
    end,
    key = function() return W.TELL_KEY:format(ns.Dungeons.Name(ns.Dungeons.Key(839)) or "") end,
    raid = function() return W.TELL_FIRST:format(ns.Dungeons.Name(ns.Dungeons.Key(838)) or "") end,
    wins = function() return ns.Wins.Field(Game.FieldName(Game.FIELDS[2]) or "", { 2000, 1480 }, WITH, 3) end,
    clears = function() return ns.Wins.Run(ns.Dungeons.Name(ns.Dungeons.Key(797)) or "", 48 * 60, WITH) end,
}

-- What the plate at the end of a line does, by the key of that: its word, nil where there is nothing to do; Do(); its
-- tooltip; dim: whether it can not be done now. Or what is written there, says.
local ACTS = {
    middle = { Word = function() return W.CENTER end, tip = W.CENTER_TIP, Dim = function() return not ns.char.place end,
        Do = function()
            ns.char.place = nil
            ns.Resize()
        end },
    place = { Word = function() return ns.CardSpot.Moving() and W.DONE_MOVING or W.MOVE_IT end, tip = W.MOVE_TIP,
        Do = function() ns.CardSpot.Move(not ns.CardSpot.Moving()) end },
    version = { Word = function() return ns.NewVersion.Newest() and W.GET_IT end, tip = W.GET_IT_TIP,
        Do = function() ns.OpenUpdate() end },
    report = { Word = function() return W.REPORT_IT end, tip = W.REPORT_TIP,
        Do = function()
            ns.Dialog.Copy(W.REPORT, ns.Report.Words(), W.REPORT_NOTE:format(ns.Report.Mac() and "Cmd" or "Ctrl"))
        end },
    commands = { says = "/kpp" },
}

-- One of the addon's own: { key, group, name, line: what it does, tone: that one's color, tip and also: what more there is
-- to say of it, find: other words it is found by, half: the tab it is about, where it is about one alone }.
local function Own(key, its)
    local club, kind = key:match("^club:(.+)$"), key:match("^post:(%a+)$")
    local told = W.SWITCHES[club and "club" or key] or ns.EMPTY
    local one = { key = key, group = its, name = told[1], line = told[2], tip = told.tip, find = told.find,
        half = told.half }
    if club then
        club = ns.Share.Community(club)
        local side = club and club.both and Game.Ask(UnitFactionGroup, "player")
        one.name, one.also = club and club.name or "", side and W.SIDE_ONLY:format(side) or nil
    elseif key:find("^bg:") then
        one.name, one.tip, one.find, one.half = Game.FieldName(key), W.UP_FOR_FIELD, "card alert popup", "pvp"
    elseif kind then
        one.line, one.tone = SAYS[kind](), Style.GREEN
    elseif key == "version" then
        local newest = ns.NewVersion.Newest()
        one.name, one.line = W.VERSION:format(ns.VERSION), newest and W.VERSION_OUT:format(newest) or W.NO_NEWER
        one.tip = W.VERSION_TIP
    end
    return one
end

-- The groups of a part, for one of the tabs: { key, name, tip, box, own or game, list: all there are in it, words: the small
-- word over one of them, by its place in the list } each. What is about the other tab alone is left out; without a tab,
-- nothing is.
local function OfAddon(side)
    local list = {}
    for _, own in ipairs(Switches.GROUPS) do
        local told = W.SWITCH_GROUPS[own.key]
        local its = { key = own.key, name = told[1], tip = told[2], box = own.box, own = own, list = {}, words = {} }
        for _, some in ipairs(Switches.Parts(own)) do
            local word = some.word and W.SWITCH_PARTS[some.word]
            for _, key in ipairs(some) do
                local one = Own(key, its)
                -- On a small screen there is only one size.
                if (not side or (one.half or side) == side) and (key ~= "size" or ns.Window.Sizes()[2]) then
                    its.list[#its.list + 1] = one
                    its.words[#its.list], word = word, nil
                end
            end
        end
        if its.list[1] then list[#list + 1] = its end
    end
    return list
end
local function OfGame(side)
    local list = {}
    for i, own in ipairs(GameSettings.Groups(side)) do
        local its = { key = own.key, name = W.OPTION_GROUPS[own.key][1], tip = W.OPTION_GROUPS[own.key][2], box = true,
            game = true, list = {}, words = {} }
        for n, option in ipairs(own.list) do
            local told = W.OPTIONS[option[1]]
            its.list[n] = { key = option[1], group = its, option = option, name = told[1], tip = told[2], half = option.half,
                also = GameSettings.Own(option) and W.OWN_SETTING or nil }
        end
        list[i] = its
    end
    return list
end

local function IsSwitch(its) return its.option ~= nil or not its.profile and Switches.Is(its.key) end
local function On(its)
    if its.option then return GameSettings.On(its.option) end
    return Switches.On(its.key)
end
local function Many(its)
    local many = 0
    for _, one in ipairs(its.list) do many = many + (On(one) and 1 or 0) end
    return many, #its.list
end

-- What is in view, as it is now.
local function Fresh(here)
    if here.group and not here.part then here.part = "addon" end
    part = here.part or "addon"
    groups, group = part == "game" and OfGame(Side()) or part == "addon" and OfAddon(Side()) or {}, nil
    if here.sought then here.writing = nil return end
    for _, its in ipairs(groups) do if its.key == here.group then group = its end end
    group = group or groups[1]
end

------------------------------------------------------------------ the groups, at the left

local function Turn(its)
    if not its.game then
        local keys = {}
        for i, one in ipairs(its.list) do keys[i] = one.key end
        Switches.Turn(its.own, keys)
    elseif Free() then
        local on = Many(its) == 0
        for _, one in ipairs(its.list) do GameSettings.Switch(one.option, on) end
        if Many(its) ~= (on and #its.list or 0) then Character.Refuse(W.UNCHANGED) end
    else
        return
    end
    Ticked(Many(its) > 0)
    ns.Redraw()
end

local function DrawGroups(pen, here)
    for i, its in ipairs(groups) do
        local y, on, of = FIRST + (i - 1) * (part == "game" and FURTHER or STEP), nil, nil
        local middle = y - 1 + TALL / 2
        if its == group then pen:Flat(GROUND[1], y - 1, GROUND[2], TALL, Style.PICKED, 0.2, -1) end
        if its.box then
            on, of = Many(its)
            pen:Check(BOX, middle - 10, on == of and "on" or on > 0 and "some" or "off")
            pen:Spot(GROUND[1], y - 1, NAME - 6 - GROUND[1], TALL, { Click = function() Turn(its) end,
                Tip = function() return { its.name, on > 0 and W.GROUP_OFF or W.GROUP_ON } end })
        end
        pen:Text(its.name, "LEFT", NAME, middle, Style.NAME, its == group and Style.GOLD or nil)
        pen:Spot(NAME - 6, y - 1, GROUND[1] + GROUND[2] - NAME + 6, TALL, { Click = its ~= group and function()
            Tab()
            here.group, here.sought, here.lit, here.offset = its.key, nil, nil, 0
            ns.Redraw()
        end or nil, Tip = function() return { its.name, its.tip, on and W.MANY_ON:format(on, of) or nil, long = true } end })
    end
end

------------------------------------------------------------------ all of them at once

-- Whether what "Turn all on" did can be taken back: on this tab, in the profile it was done in, with nothing changed since.
-- What it did is kept with the character (char.undo: the profile, what all and what he alone had before, what all had after
-- it, the tab).
local function Undo()
    local undo = ns.char.undo
    return undo ~= nil and undo[1] == Profiles.Used() and undo[4] == GameSettings.Print() and (undo[5] or Side()) == Side()
end

-- All of the game's on; or, once that was done and nothing else since, back to what they held before.
local function TurnAll()
    if not Free() then return end
    if Undo() then
        local undo = ns.char.undo
        ns.char.undo = nil
        GameSettings.Write(undo[2], undo[3])
        Ticked(false)
    else
        local all, mine = GameSettings.Read()
        for _, its in ipairs(GameSettings.Left(Side())) do GameSettings.Switch(its, true) end
        if GameSettings.Left(Side())[1] then Character.Refuse(W.UNCHANGED) end
        ns.char.undo = { Profiles.Used(), all, mine, GameSettings.Print(), Side() }
        Ticked(true)
    end
    ns.Redraw()
end

-- The question before the addon's own are as they came: each of those that change, with its group.
local function Back()
    local list, changed = {}, Switches.Changed()
    for i, key in ipairs(changed) do
        list[i] = { name = Own(key).name, key = W.SWITCH_GROUPS[Switches.Group(key).key][1] }
    end
    if #list > ASKED then
        list[ASKED] = { name = W.MORE_OF_THEM:format(#list - ASKED + 1) }
        for i = #list, ASKED + 1, -1 do list[i] = nil end
    end
    ns.Dialog.Open({ question = #changed == 1 and W.DEFAULTS_ASK_ONE or W.DEFAULTS_ASK:format(#changed), list = list,
        note = W.DEFAULTS_NOTE, answer = W.PUT_BACK }, function()
            Switches.Reset()
            Ticked(true)
            ns.Redraw()
        end)
end

-- The button beside the groups: its word, what it does, its tooltip; nil where there is nothing for it to do.
local function Whole()
    if part == "addon" then
        return Switches.Changed()[1] and W.DEFAULTS, Back, function() return { W.DEFAULTS, W.DEFAULTS_TIP, long = true } end
    end
    local undo = Undo()
    return undo and W.UNDO or GameSettings.Left(Side())[1] and W.ALL_ON, TurnAll, function()
        return { undo and W.UNDO or W.ALL_ON, undo and W.ALL_ON_UNDO or W.ALL_ON_TIP, long = true }
    end
end

function SettingsPage.Left(here)
    Fresh(here)
    return { none = true, dim = DIM[Side()], falls = FALLS, Draw = function(pen)
        if part ~= "profiles" then
            DrawGroups(pen, here)
            local word, Do, Tip = Whole()
            if word then pen:Button(word, BUTTON[1], BUTTON[2], BUTTON[3], BUTTON[4], { Click = Do, Tip = Tip }) end
        else
            local up = ns.Minimal() and ABOUT - 122 or 0
            pen:Text(W.SETTINGS.profiles, "LEFT", Style.LEFT, ABOUT - up, Style.TITLE, Style.GOLD)
            pen:Lines(W.PROFILE_TIP, Style.LEFT, SAID - up, Style.LAST - Style.LEFT, LINE, Style.LINE)
        end
    end }
end

------------------------------------------------------------------ a line of the list

local function Told(its)
    local told = { its.name, long = true }
    if its.line then told[2] = its.tone and { its.line, tone = its.tone } or its.line end
    told[#told + 1] = its.tip
    told[#told + 1] = its.also
    return told[2] and told or nil
end

-- One switch, or what else can be set; place: where one that was found stands, a word that leads there: { words, Click }.
local function Line(its, here, place)
    local tick, act = IsSwitch(its), ACTS[its.key] or ns.EMPTY
    local on = tick and On(its)
    local row = { high = HIGH, gap = GAP, lit = here.lit == its.key, Tip = function() return Told(its) end }
    row.Click = tick and function()
        if its.option and not Free() then return end
        Ticked(not on)
        if not its.option then
            Switches.Set(its.key, not on)
        elseif not GameSettings.Switch(its.option, not on) then
            Character.Refuse(W.UNCHANGED)
        end
        ns.Redraw()
    end or nil
    function row.Draw(pen)
        local middle, till, from = HIGH / 2, Style.WIDE - Style.INSET, tick and WORDS or Style.INSET
        if tick then pen:Check(Style.INSET, middle - 10, on and "on" or "off") end
        if place then
            till = till - 14 - pen:Word(place[1], "RIGHT", till, middle, Style.SMALL,
                { tone = Style.DIM, Click = place[2], Tip = function() return { W.GO_THERE } end })
        end
        local word = act.Word and act.Word()
        if word and not place then
            pen:Button(word, PLATE[1], middle - PLATE[3] / 2, PLATE[2], PLATE[3], { Click = function()
                Tab()
                act.Do()
                ns.Redraw()
            end, Tip = function() return { act.tip, long = true } end, dim = act.Dim and act.Dim() })
            till = PLATE[1] - 10
        end
        if act.says then till = till - 14 - pen:Text(act.says, "RIGHT", till, middle, Style.LINE) end
        if its.key == "size" and not place then
            local sizes = ns.Window.Sizes()
            for i = #sizes, 1, -1 do
                till = till - SIZES - pen:Word(("%.0f%%"):format(sizes[i] * 100), "RIGHT", till, middle, Style.LINE,
                    { lit = sizes[i] == ns.Window.Size(), line = UNDER, tone = Style.MENU, Click = function()
                        Tab()
                        ns.Resize(sizes[i])
                        ns.Redraw()
                    end })
            end
        end
        -- What is off is an empty box, and quieter; it is not gray, as it can be clicked.
        pen:Text(its.name, "LEFT", from, middle, Style.LINE, tick and not on and Style.DIM or nil, { wide = till - from })
    end
    return row
end

-- The small word over some of them.
local function Word(words)
    return { high = 20, gap = 12, bare = true, Draw = function(pen)
        pen:Text(words, "LEFT", 0, 8.6, Style.SMALL, Style.GOLD)
    end }
end

------------------------------------------------------------------ what is found

-- In all three parts, one after the other: those whose name has it first, then those where only what it does, its group or
-- another word has. What is about the other tab alone is only counted.
local function Found(here)
    local by, sought, other = { {}, {} }, here.sought, 0
    local function Try(its, place, rest, Go)
        local how = Character.HasWords(its.name, sought) and 1
            or Character.HasWords(its.name .. " " .. (its.line or "") .. " " .. (its.tip or "") .. " " .. rest, sought) and 2
        if not how then return end
        if (its.half or Side()) ~= Side() then other = other + 1 return end
        table.insert(by[how], Line(its, here, { place, function()
            Tab()
            here.sought, here.lit, here.find, here.offset = nil, its.key, true, 0
            Go()
            ns.Redraw()
        end }))
    end
    for _, kind in ipairs({ { "addon", OfAddon() }, { "game", OfGame() } }) do
        for _, one in ipairs(kind[2]) do
            for _, its in ipairs(one.list) do
                Try(its, kind[1] == "game" and W.IN_GAME:format(one.name) or one.name, one.name .. " " .. (its.find or ""),
                    function() here.part, here.group = kind[1], one.key end)
            end
        end
    end
    for _, its in ipairs(Profiles.List()) do
        Try({ key = "profile:" .. its.name, name = its.name, profile = true }, W.SETTINGS.profiles, W.PROFILE_FIND,
            function() here.part = "profiles" end)
    end
    local rows = by[1]
    for _, its in ipairs(by[2]) do rows[#rows + 1] = its end
    if other > 0 and ns.Menu.Both() then
        local side = ns.Pve() and "pvp" or "pve"
        rows[#rows + 1] = Rows.Links({ gap = 10, { W.FOUND_THERE:format(other, W.SIDES[side]), function()
            Tab()
            ns.Menu.Turned(side)
            ns.Redraw()
        end } })
    end
    if not rows[1] then rows[1] = Rows.Plain({ words = W.SMALL:format(W.NO_SETTING), inset = 0, bare = true }) end
    return rows
end

------------------------------------------------------------------ the profiles

local function Written(here)
    here.writing = nil
    ns.Soon(ns.Again)
end
-- The field, where a name is written: for a new one (true), or anew for one.
local function Write(here, whose)
    here.writing, here.fresh = whose, true
    ns.Redraw()
end
local function Enter()
    local here = ns.Menu.At().here
    local its, whose = Profiles.Clean(name:GetText()), here.writing
    if its == "" then return Written(here) end
    if whose == true and Profiles.Add(its) or whose and whose ~= true and Profiles.Rename(whose, its) then Written(here) end
end

local function Card(its, here)
    local used, now = its.name == Profiles.Shown(), here.writing == its.name
    local row = { high = CARD, gap = APART, lit = used or here.lit == "profile:" .. its.name, writes = now }
    row.Tip = not now and function()
        return { its.name, used and W.PROFILE_USED or Profiles.Known(its.name) and W.PROFILE_OTHER or W.PROFILE_FRESH }
    end or nil
    function row.Draw(pen)
        local middle, right = CARD / 2, Style.WIDE - Style.INSET
        local function Plate(words, wide, how)
            pen:Button(words, right - wide, middle - 14, wide, 28, how)
            right = right - wide - 8
        end
        if used then pen:Tick(26, middle, 20) end
        if now then
            Plate(W.CANCEL, 70, { Click = function() Written(here) end })
            return Plate(W.SAVE, 68, { lit = true, Click = Enter })
        end
        -- The one in use can not be deleted.
        if not used then
            Plate(W.DELETE, 70, { Click = function()
                local ask = { question = W.DELETE_ASK:format(its.name), list = {}, note = W.DELETE_NOTE, answer = W.DELETE }
                ns.Dialog.Open(ask, function() Profiles.Drop(its.name) end)
            end })
        end
        Plate(W.RENAME, 76, { Click = function() Write(here, its.name) end })
        if not used then
            Plate(W.USE_IT, 68, { lit = true, Click = function()
                if Profiles.Switch(its.name) then Tab() end
                ns.Redraw()
            end })
        end
        pen:Text(its.name, "LEFT", WORDS, used and 21.4 or middle, Style.NAME, used and Style.GOLD or nil,
            { wide = right - WORDS - 4, least = 12 })
        if used then pen:Text(W.IN_USE, "LEFT", WORDS, 43.5, Style.SMALL, Style.DIM) end
    end
    return row
end

local function Cards(here)
    local rows = {}
    for _, its in ipairs(Profiles.List()) do rows[#rows + 1] = Card(its, here) end
    local new = here.writing == true
    rows[#rows + 1] = { high = 32, gap = APART + 4, bare = true, writes = new, Draw = function(pen)
        if not new then
            pen:Button(W.NEW_PROFILE, 0, 0, 138, 32, { Click = function() Write(here, true) end,
                Tip = function() return { W.NEW_PROFILE, W.PROFILE_NEW } end })
        else
            pen:Button(W.CREATE, WIDE + 8, 2, 68, 28, { lit = true, Click = Enter })
            pen:Button(W.CANCEL, WIDE + 84, 2, 70, 28, { Click = function() Written(here) end })
        end
    end }
    return rows
end

------------------------------------------------------------------ the page

function SettingsPage.Right(here)
    local rows = {}
    if here.sought then
        rows = Found(here)
    elseif part == "profiles" then
        rows = Cards(here)
    else
        for i, its in ipairs(group and group.list or ns.EMPTY) do
            if group.words[i] then rows[#rows + 1] = Word(group.words[i]) end
            rows[#rows + 1] = Line(its, here)
        end
    end
    rows.top, rows.choices, rows.picked = TOP, {}, not here.sought and part or nil
    for i, key in ipairs(PARTS) do rows.choices[i] = { key, W.SETTINGS[key] } end
    function rows.Pick(key) here.part, here.group, here.sought, here.lit, here.writing = key, nil, nil, nil, nil end
    function rows.Tip(key)
        return { W.SETTINGS[key], W.SETTINGS_TIPS[key], key == "game" and W.IN_PROFILE:format(Profiles.Shown()) or nil,
            long = true }
    end
    rows.search = { Tip = function() return { W.SEARCH_ALL, W.SEARCH_ALL_TIP, long = true } end }
    -- Where the name is written, over the row it is for.
    for _, row in ipairs(rows) do if row.writes then rows.field = row end end
    here.rows = rows
    return rows
end

function SettingsPage.Make()
    local content = ns.Column.Parts().pane.content
    name = ns.Fields.New(content, Profiles.LONGEST, 10, nil, Enter)
    name:SetFrameLevel(content:GetFrameLevel() + 4)
    name:Hide()
    ns.Script(name, "OnTextChanged", function()
        local its, whose = Profiles.Clean(name:GetText()), ns.Menu.At().here.writing
        name.tone = whose and its ~= "" and Profiles.Taken(its, whose) and Look.RED or nil
        name.Light()
    end)
    ns.Script(name, "OnEscapePressed", function() Written(ns.Menu.At().here) end)
end

function SettingsPage.Draw(here)
    local row = here.rows.field
    here.rows = nil
    name:SetShown(row ~= nil)
    if not row then return name:ClearFocus() end
    name.Put(here.writing == true and 0 or FIELD, row.y + row.high / 2, WIDE)
    if not here.fresh then return end
    here.fresh = nil
    name:SetText(here.writing ~= true and here.writing or "")
    name:SetFocus()
    if here.writing ~= true then name:HighlightText() end
end

-- What was begun is done with as the page is left, or the window is closed.
function SettingsPage.Show(on)
    if shown and not on then
        name:ClearFocus()
        name:Hide()
        ns.CardSpot.Off()
    end
    shown = on
end

ns.Pages.Add(SettingsPage, { key = "settings", menu = 100, stays = true, keeps = { "part", "group", "sought" } })
