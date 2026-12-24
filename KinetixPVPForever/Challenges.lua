local _, ns = ...

-- The page Challenges: everything there is to reach in the half of the window it is in (Feats.lua, Trials.lua), under a
-- heading for each kind, or one kind by the words at the top. A row for each: what it is, how far he is to the next step, a
-- mark for each step, lit for those he has,
-- and who of his guild, communities and friends has the most of it. On the stage is the one that is picked: its figure, its
-- steps with the day each was reached, and how far everyone else is.

local Challenges = {}
ns.Challenges = Challenges
local W, Game, Look, Art, Share, Totals, Feats = ns.W, ns.Game, ns.Look, ns.Art, ns.Share, ns.Totals, ns.Feats

local ACROSS = Look.RIGHT - Look.LEFT
-- The list: its top, how high a row and a heading are, how far a turn of the wheel goes; in a row: the icon's middle and
-- half its size, where the name begins, the bar's right end and its middle, the first mark, from one to the next and half
-- their size, and the right end of who leads.
local TOP, ROW, HEAD, WHEEL = 102, 46, 34, 138
local ICON, SIZE, NAME, BAR, LOW = 24, 15, 50, 252, 38
local MARKS, STEP, PIP, LAST = 282, 14, 4.5, ACROSS - 10
local ONE, TWO = 14, 29                             -- the middles of a row's two lines
-- On the stage: the middles of the name and the figure, of what it counts, and of the steps; the heading of everyone, the
-- first of them, from one to the next, and so many in each of two columns.
local TITLE, COUNTS, STEPS = 386, 415, 454
local HERE, FIRST, LINE, LINES = 502, 525, 20, 3
local WIDE = Look.END - Look.SIDE + 4
-- The icons, by what a challenge is called there; of a battleground its mark of honor.
local ICONS = { run = "Ability_Warrior_BattleShout", ours = "INV_Shirt_GuildTabard_01",
    bases = "INV_Misc_Key_14", held = "INV_Shield_05", blows = "Ability_Rogue_Eviscerate",
    kills = "INV_Misc_Bone_HumanSkull_02", best = "Ability_Warrior_Decisivestrike", alive = "Spell_Holy_DivineIntervention",
    world = "Ability_DualWield", zones = "INV_Misc_Map_01", arena = 133599, chests = 133608,
    helped = "Ability_Warrior_Charge", duels = "INV_Sword_27", streak = "Ability_Warrior_SavageBlow",
    classes = "INV_Misc_Book_09", mates = "Spell_Holy_PrayerofSpirit", guild = "INV_Shirt_GuildTabard_01",
    weeks = "INV_Scroll_03", rank = "Achievement_RankedPvP_07", exalted = "INV_Jewelry_Amulet_04",
    cleared = "INV_Misc_Bone_ElfSkull_01", kinds = "INV_Misc_Map_01", top = "INV_Misc_Head_Dragon_Black",
    flawless = "Spell_Holy_DivineIntervention", full = "Ability_Creature_Cursed_02", day = "INV_Misc_PocketWatch_01",
    bosses = "Spell_Shadow_DeathScream", heads = "INV_Misc_Head_Dragon_01", raids = "INV_Shield_06",
    guildruns = "INV_Shirt_GuildTabard_01", people = "Spell_Holy_PrayerofSpirit", keys = "INV_Misc_Key_13",
    epics = "INV_Chest_Plate16", factions = "INV_Jewelry_Amulet_04" }
-- And those that are another for each side, the Horde's first.
local SIDES = { won = { "INV_Jewelry_TrinketPVP_02", "INV_Jewelry_TrinketPVP_01" },
    flags = { "INV_BannerPVP_01", "INV_BannerPVP_02" } }

local page, switch, pane, view, name, tip, figure, left, steps, here, more
local rows, heads, people = {}, {}, {}
local only, picked, seek                            -- the kind in view, nil for all; the challenge picked, by its key; and
                                                    -- whether it is to be brought into view
local list, shown = {}, nil                         -- what is in the list, rows and headings; and the one on the stage

------------------------------------------------------------------ the list

-- How far one is, in words: "840 of 1,000", or all there is once every step is reached.
local function Far(its)
    if its.next then return W.OF:format(ns.Thousands(its.figure), ns.Thousands(its.next)) end
    return ns.Thousands(its.figure)
end

local function Tell(its)
    if not its then return nil end
    local lines = { Feats.Name(its.feat), Feats.Tip(its.feat), long = true }
    if its.next then
        lines[3] = { W.A_STEP, ns.Thousands(its.next) }
        lines[4] = { W.TO_GO, ns.Thousands(its.next - its.figure) }
    else
        lines[3] = W.ALL_STEPS
    end
    for i, one in ipairs(its.best or ns.EMPTY) do
        if i > 5 then break end
        lines[#lines + 1] = { one.name, ns.Thousands(one.figure) }
    end
    if its.feat.log then
        lines[#lines + 1] = { W.COUNTED_SINCE:format(Totals.Date(Game.DayOf(ns.char.since or Game.Time()))),
            tone = Look.GRAY }
    end
    return lines
end

local function Row(i)
    local row = CreateFrame("Button", nil, pane.content)
    Look.Ground(row)
    row.icon, row.name = Look.Picture(row, nil, "ARTWORK"), Look.Write(row, Look.PLAIN, Look.CREAM)
    row.far, row.check = Look.Write(row, Look.SMALL, Look.COLD), Look.Picture(row, Art.CHECK, "ARTWORK")
    row.back, row.fill = Look.Flat(row, "ARTWORK", 0, Look.WHITE, 0.14), Look.Flat(row, "ARTWORK", 1, Look.GOLD)
    row.marks, row.who, row.most = {}, Look.Write(row, Look.PLAIN, Look.CREAM), Look.Write(row, Look.SMALL, Look.COLD)
    for n = 1, 5 do
        row.marks[n] = Look.Picture(row, Art.WEEK, "ARTWORK")
        Look.Around(row.marks[n], MARKS + (n - 1) * STEP, ROW / 2, PIP)
    end
    Look.Around(row.icon, ICON, ROW / 2, SIZE)
    Look.Tip(row, function() return Tell(row.its) end)
    row:RegisterForClicks("LeftButtonUp")
    ns.Script(row, "OnClick", function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        picked = row.its.feat.key
        ns.Redraw()
    end)
    rows[i] = row
    return row
end

local function PutRow(row, its, faint)
    local feat, share = its.feat, its.next and its.figure / its.next or 1
    row.its = its
    row.Ground(ACROSS, ROW, shown == its, faint, 0.16)
    local icon = ICONS[feat.key] or SIDES[feat.key] and SIDES[feat.key][Game.Alliance() and 2 or 1]
    Look.Icon(row.icon, tonumber(icon) or icon and "Interface\\Icons\\" .. icon or Art.Face(feat.key).marks)
    row.icon:SetDesaturation(its.reached > 0 and 0 or 1)
    Look.Say(row.name, Feats.Name(feat), "LEFT", NAME, ONE, BAR - NAME, 11)
    Look.Tone(row.name, its.figure > 0 and Look.CREAM or Look.PALE)
    local long = Look.Say(row.far, Far(its), "LEFT", NAME, TWO)
    row.check:SetShown(not its.next)
    Look.Around(row.check, NAME + long + 12, TWO, 8)
    for _, piece in ipairs({ row.back, row.fill }) do piece:SetShown(its.next ~= nil) end
    if its.next then
        Look.Place(row.back, NAME, LOW, BAR - NAME, 3)
        row.fill:SetShown(share > 0)
        Look.Place(row.fill, NAME, LOW, math.max(1, (BAR - NAME) * share), 3)
    end
    for n, mark in ipairs(row.marks) do
        mark:SetShown(feat.steps[n] ~= nil)
        Look.Tint(mark, n <= its.reached and Look.GOLD or Look.WHITE, n <= its.reached and 1 or 0.18)
    end
    local best = its.best[1]
    local others = best and (its.best[2] or not best.me)
    row.who:SetShown(others == true)
    row.most:SetShown(others == true)
    if others then
        Look.Say(row.who, best.name, "RIGHT", LAST, ONE, LAST - MARKS - 5 * STEP - 6, 10)
        Look.Tone(row.who, Share.Tone(best.its))
        Look.Say(row.most, ns.Thousands(best.figure), "RIGHT", LAST, TWO)
    end
    row:Show()
end

local function DrawRows(offset)
    local n, m, at = 0, 0, 0
    for i, its in ipairs(list) do
        local high = its.title and HEAD or ROW
        if at + high > offset and at < offset + pane.high then
            if its.title then
                m = m + 1
                heads[m] = heads[m] or Look.Write(pane.content, Look.LARGE, Look.GOLD)
                Look.Say(heads[m], its.title, "LEFT", 2, at + HEAD / 2 + 2)
            else
                n = n + 1
                local row = rows[n] or Row(n)
                Look.Place(row, 0, at, ACROSS, ROW)
                PutRow(row, its, i % 2 == 1)
            end
        end
        at = at + high
    end
    for i = n + 1, #rows do rows[i]:Hide() end
    for i = m + 1, #heads do heads[i]:Hide() end
end

------------------------------------------------------------------ on the stage

local function Person(i)
    local one = Look.Over(view, function()
        local its = people[i].its
        return its and { its.name, { Feats.Name(shown.feat), ns.Thousands(its.figure) } }
    end)
    one.name, one.figure = Look.Write(one, Look.PLAIN, Look.CREAM), Look.Write(one, Look.PLAIN, Look.CREAM)
    people[i] = one
    return one
end

local function DrawStage()
    local its = shown
    local long = Look.Say(figure, ns.Thousands(its.figure), "RIGHT", Look.END, TITLE)
    Look.Say(name, Feats.Name(its.feat), "LEFT", Look.SIDE, TITLE, WIDE - long - 20, 18)
    -- Of a streak how long it is now, where that is not all of it.
    local now = Feats.Now(its.feat)
    long = 0
    left:SetShown(now ~= nil and now < its.figure)
    if now and now < its.figure then long = Look.Say(left, W.RIGHT_NOW:format(ns.Thousands(now)), "RIGHT", Look.END,
        COUNTS) end
    Look.Say(tip, Feats.Tip(its.feat), "LEFT", Look.SIDE, COUNTS, WIDE - long - 12, 11)
    local cells = {}
    for i, step in ipairs(its.feat.steps) do
        local on, at = i <= its.reached, its.at[i]
        cells[i] = { figure = ns.Thousands(step), best = on, dim = not on, word = on and (at
            and Totals.DateShort(Game.DayOf(at)) or W.REACHED)
            or step == its.next and W.TO_GO_ALONE:format(ns.Thousands(step - its.figure)) or " ",
            Tell = function()
                return { Feats.Did(its.feat, step), on and (at and Totals.DayName(Game.DayOf(at)) or W.BEFORE_COUNT)
                    or { W.TO_GO, ns.Thousands(step - its.figure) } }
            end }
    end
    steps.Put(cells, Look.SIDE, STEPS, { each = 5, wide = WIDE / 5, high = 0 })
    -- The others, he among them where there are any.
    local all = its.best
    local many = (all[2] or all[1] and not all[1].me) and math.min(#all, 2 * LINES) or 0
    here:SetShown(many > 0)
    more:SetShown(#all > many and many > 0)
    if many > 0 then
        Look.Say(here, W.HOW_OTHERS, "LEFT", Look.SIDE, HERE)
        if #all > many then Look.Say(more, W.MORE_OF:format(#all - many), "RIGHT", Look.END, HERE) end
    end
    for i = 1, math.max(#people, many) do
        local who, one = i <= many and all[i] or nil, people[i] or Person(i)
        one:SetShown(who ~= nil)
        one.its = who
        if who then
            local half = WIDE / 2 - 14
            one.Put(Look.SIDE + (i > LINES and WIDE / 2 + 6 or 0), FIRST - LINE / 2 + (i - 1) % LINES * LINE, half, LINE)
            local wide = Look.Say(one.figure, ns.Thousands(who.figure), "RIGHT", half, LINE / 2)
            Look.Say(one.name, W.IN_PLACE:format(i, who.name), "LEFT", 0, LINE / 2, half - wide - 10, 10)
            Look.Tone(one.name, Share.Tone(who.its))
        end
    end
end

------------------------------------------------------------------ the page

function Challenges.Make(window)
    page = ns.Stage.Page(window)
    view = page.caption
    switch = Look.Switch(page, Look.PLAIN, function(key)
        Look.Sound("IG_CHARACTER_INFO_TAB")
        only, picked = key ~= "all" and key or nil, nil
        pane.Set(pane.height or 0, 0)
        ns.Redraw()
    end, function(key) return { W.FEAT_KINDS[key], W.FEAT_KIND_TIPS[key], long = true } end)
    pane = ns.Pane(page, Look.LEFT, ACROSS, WHEEL, DrawRows)
    pane.high = Look.FOOT - TOP
    pane.Put(TOP, pane.high)
    name, tip = Look.Write(view, Look.BIG, { 1, 0.98, 0.94 }), Look.Write(view, Look.PLAIN, Look.PALE)
    figure, left = Look.Write(view, Look.BIG, Look.GOLD), Look.Write(view, Look.PLAIN, Look.CREAM)
    steps = ns.Facts(view)
    here, more = Look.Write(view, Look.PLAIN, Look.GOLD), Look.Write(view, Look.SMALL, Look.COLD)
end

function Challenges.Draw()
    local words, there = { { "all", W.FEAT_KINDS.all } }, false
    for _, kind in ipairs(Feats.Kinds()) do
        words[#words + 1], there = { kind, W.FEAT_KINDS[kind] }, there or kind == only
    end
    -- The other half has kinds of its own.
    only = there and only or nil
    switch.Put(words, only or "all", "LEFT", Look.LEFT, Look.FIRST, ACROSS)
    local all, before = Feats.All(only), nil
    list, shown = {}, nil
    for _, its in ipairs(all) do
        if not only and its.feat.kind ~= before then
            before = its.feat.kind
            list[#list + 1] = { title = W.FEAT_KINDS[before] }
        end
        its.best = Feats.Of(its.feat.key)
        list[#list + 1] = its
        if its.feat.key == picked then shown = its end
    end
    shown = shown or all[1]
    local high, at = 0, 0
    for _, its in ipairs(list) do
        if its == shown then at = high end
        high = high + (its.title and HEAD or ROW)
    end
    -- One that was clicked on elsewhere is brought into view.
    pane.Set(high, seek and at - (pane.high - ROW) / 2 or nil)
    seek = false
    DrawStage()
end

-- He stands where the challenge is; of the other half's in the dungeon, or raid, he was in last.
local PLACES = { world = "world", duel = "world", season = "quest" }
function Challenges.Stage()
    local feat = shown.feat
    local place = feat.pve and ns.Overview.Place(feat.kind == "raid")
        or Game.IsField(feat.key) and feat.key or PLACES[feat.kind]
    return { place = place, x = 234, y = 330, high = 235, top = TITLE }
end
function Challenges.Show(on) page.Turn(on) end

-- The list from its top, all of it, the first one on the stage; one of them by its key; and the page opened with that one.
function Challenges.Reset()
    only, picked = nil, nil
    pane.Set(pane.height or 0, 0)
end
function Challenges.Find(key)
    only, picked, seek = nil, key, true
end
function Challenges.Open(key)
    ns.Tabs.Turned(Feats.Get(key).pve and "pve" or "pvp")
    ns.Page("challenges")
    Challenges.Find(key)
    ns.Redraw()
end

-- Its pieces, for the tests.
function Challenges.Parts()
    return { page = page, switch = switch, pane = pane, rows = rows, heads = heads, list = list, view = view, name = name,
        tip = tip, figure = figure, left = left, steps = steps, here = here, more = more, people = people, only = only,
        picked = picked, shown = shown }
end
