local _, ns = ...
if not ns.NAME then return end

-- The page Guild: at the right everyone who runs this addon (Share.lua), of the guild, of the communities or among the
-- friends, as is picked, and on the PVP tab also those who do not, as far as he has seen what rank they have
-- (KnownPlayers.lua); the player is among them. On that tab the highest rank is first, or by the word over it the best gear;
-- on the PVE tab the best gear. At the left stands the one who is picked, in what he wears, every piece beside him, with how
-- far he is, and what gets the player hold of him. For one the game can not show in his own gear a stand-in is there
-- (StandIns.lua), or the emblem of his class. here.list: "guild", "club" or "friend"; here.pick: the one picked, by his
-- name; here.listed: he was picked in the list here; here.gear: the PVP tab's list goes by the gear.

local GuildPage = {}
ns.GuildPage = GuildPage
local W, Game, Character, Look, Style, Share = ns.W, ns.Game, ns.Character, ns.Look, ns.Style, ns.Share
local Rows, PersonRows, ContactButtons, Dates = ns.Rows, ns.PersonRows, ns.ContactButtons, ns.Dates

local KINDS = { "guild", "club", "friend" }         -- the lists, in their order
local VIA = { bnet = "friend", club = "club" }      -- whose one is, by the way he was heard, until the game has told that
local HE = { 255, 462, 336 }                        -- where he stands, and how tall
local CREST, HALF = 290, 96                         -- the middle of a class's emblem there, and half its size
local DIM, FALLS = { pvp = 0.6, pve = 0.47 }, 400   -- how bright what is behind him is, and where it begins to go dark
local NAME, FACTS, APART = 503, 533.7, 24           -- the middles of his name and of the figures; between two of these
local LEAST = 18                                    -- so small a very long name may get
local BUTTON, NEXT = { Style.LEFT, 552, 104, 32 }, 112  -- the first button, and from one to the next
local RISE = 381                                    -- in the minimal view: so far up it all is where nothing is over it
local MAIN, OFF = 16, 17                            -- the places of what one holds

local reach, list, kinds, shown = nil, nil, {}, nil -- how it stands with everyone (Queue.Reach); those in view, nil where
                                                    -- there is nobody; the lists there are; the one at the left
local asked = false                                 -- he is on the page, and the game was asked for the guild anew

local function Worth(one) return PersonRows.Of(one).level or 0 end

------------------------------------------------------------------ who there is

local function ByGear(some)
    local at = {}
    for _, one in ipairs(some) do
        local _, bosses = PersonRows.Raids(one)
        at[one] = { Worth(one), bosses, PersonRows.Level(one) or 0 }
    end
    table.sort(some, function(a, b)
        for i = 1, #at[a] do if at[a][i] ~= at[b][i] then return at[a][i] > at[b][i] end end
        return a.name < b.name
    end)
end

-- The lists, each with the player himself, and how many others are in it. One may be in several.
local function Lists()
    local lists, many, of = {}, {}, {}
    for _, kind in ipairs(KINDS) do lists[kind], many[kind], of[kind] = {}, 0, Share.Ties(kind) end
    for _, one in ipairs(Share.List(not ns.Pve() and ns.KnownPlayers.Others() or nil)) do
        local some = one.me
        local function Add(kind)
            table.insert(lists[kind], one)
            many[kind], some = many[kind] + (one.me and 0 or 1), true
        end
        for _, kind in ipairs(KINDS) do if one.me or of[kind][one.name] then Add(kind) end end
        if not some then Add(VIA[one.its.via] or "guild") end
    end
    return lists, many
end

local function Gather(here)
    local lists, many = Lists()
    list, kinds, shown = nil, {}, nil
    for _, kind in ipairs(KINDS) do
        if many[kind] > 0 then
            kinds[#kinds + 1] = kind
            -- Who was picked elsewhere is in the first list that has him.
            for _, one in ipairs(not here.list and here.pick and lists[kind] or ns.EMPTY) do
                if one.name == here.pick then here.list = kind end
            end
        end
    end
    here.list = here.list and many[here.list] > 0 and here.list or kinds[1]
    list = here.list and lists[here.list] or nil
    if list and (ns.Pve() or here.gear) then ByGear(list) end
    for _, one in ipairs(list or ns.EMPTY) do
        if not one.me and (one.name == here.pick or not shown) then shown = one end
    end
    -- One who is in none of them, from another page; one picked here who is gone since is not shown any more.
    if here.pick and not here.listed and here.pick ~= Share.Me() and not (shown and shown.name == here.pick) then
        shown = PersonRows.One(here.pick)
    end
end

------------------------------------------------------------------ at the left

-- What is known of him in a line: { figure, words, Tip } each.
local function Facts(one)
    local its, facts, with = one.its, {}, PersonRows.With(one)
    local function Add(figure, words, Tip) facts[#facts + 1] = { figure, words, Tip } end
    if ns.Pve() then
        local raids, bosses = PersonRows.Raids(one)
        local keys = PersonRows.Keys(one)
        if bosses > 0 then
            Add(bosses, W.SO_RAID[bosses == 1 and 1 or 2], function()
                local lines = { W.RAIDER_TIPS.bosses[1], W.RAIDER_TIPS.bosses[2], long = true }
                for _, raid in ipairs(raids) do
                    lines[#lines + 1] = { ns.Dungeons.Name(raid.its.key), W.OF:format(raid.killed, raid.its.usual) }
                end
                return lines
            end)
        end
        if keys[1] then
            Add(#keys, W.SO_KEYS[keys[2] and 2 or 1],
                function() return { W.KEYS, table.concat(keys, ", "), long = true } end)
        end
    else
        local into, need = Share.Progress(its)
        if into then
            Add(need - into, W.TO_RANK:format(Game.RankName(its.rank + 1, Share.Alliance(its))),
                function() return { W.POINTS, { W.IN_RANK, W.OF:format(ns.Thousands(into), ns.Thousands(need)) } } end)
        end
        if (its.kills or 0) > 0 then
            Add(its.kills, W.KILLS_SO[its.kills == 1 and 1 or 2], function() return W.PEOPLE_TIPS.kills end)
        end
    end
    if with then
        Add(ns.Pve() and with.won or Style.Record(with.won, with.lost), ns.Pve() and W.SO_CLEARED_WITH or W.WITH_HIM,
            function()
                return { W.WITH_YOU, ns.Pve() and W.TOGETHER_TIP or W.WITH_YOU_TIP,
                    { ns.Pve() and W.LAST_RUN or W.LAST_GAME, Dates.When(with.last) }, long = true }
            end)
    end
    return facts
end

local function Draw(pen)
    local one, items = shown, shown.its.items or ns.EMPTY
    local bare, up = next(items) == nil, 0
    if bare and ns.Minimal() then up = RISE end
    if one.crest and not ns.Minimal() then
        pen:Piece(ns.Art.Class(one.crest), HE[1] - HALF, CREST - HALF, 2 * HALF, 2 * HALF)
    end
    -- Of one of whom nothing is known there nobody knows whether a place is empty.
    if not bare then
        ns.GearSlots.Draw(pen, function(slot)
            if slot == OFF and not items[OFF] and items[MAIN] and Character.IsBoth(items[MAIN]) then return nil end
            return { id = items[slot] }
        end, function(its)
            local link = Share.Link(one.its, its.slot)
            return link and { link = link } or { W.PLACES[its.place] }
        end)
    end
    local wide = pen:Text(one.name, "LEFT", Style.LEFT, NAME - up, Style.TITLE, Style.Class(one.its.class),
        { wide = Style.LAST - Style.LEFT, least = LEAST })
    pen:Spot(Style.LEFT - 6, NAME - 17 - up, wide + 12, 32, { Tip = function()
        local lines = PersonRows.Tell(one)
        if one.extra then lines[#lines + 1] = { ns.Figure.Why(one.its), long = true } end
        return lines
    end })
    local x = Style.LEFT
    for _, its in ipairs(Facts(one)) do
        x = ns.Stage.Fact(pen, { its[1], its[2], Tip = its[3] }, x, FACTS - up) + APART
    end
    x = BUTTON[1]
    for _, button in ipairs({ ContactButtons.Whisper(one.name, reach) or false,
        ContactButtons.Friend(one.name, reach) or false }) do
        if button then
            pen:Button(button[1], x, BUTTON[2] - up, BUTTON[3], BUTTON[4],
                { Click = button[2], Tip = button[3], dim = button.dim })
            x = x + NEXT
        end
    end
    local join = ContactButtons.Join(one.name, reach)
    if join then ns.Stage.Button(pen, join, up) end
end

function GuildPage.Left(here)
    reach = PersonRows.Fresh()
    Gather(here)
    if not shown then return {} end
    local race, sex, class, extra, known = ns.Figure.Of(shown.name, shown.its, reach.there)
    shown.crest, shown.extra = not known and class or nil, extra
    return { x = HE[1], y = HE[2], high = HE[3], dim = DIM[ns.Pve() and "pve" or "pvp"], falls = FALLS, none = not known,
        who = { name = shown.name, race = race, sex = sex, extra = extra },
        wear = not extra and ns.Dress.Worn(shown.its.items) or nil, Draw = Draw }
end

------------------------------------------------------------------ the list

function GuildPage.Right(here)
    if not list then return { Rows.Nobody(W.NOBODY, W.NOBODY_HOW) } end
    local rows = { choices = {}, picked = here.list }
    for i, kind in ipairs(kinds) do rows.choices[i] = { kind, W.CIRCLES[kind] } end
    function rows.Pick(key) here.list, here.pick, here.listed = key, nil, nil end
    function rows.Tip(key) return { W.CIRCLES[key], ns.Pve() and W.CIRCLE_TIPS.pve or W.CIRCLE_TIPS.pvp, long = true } end
    local any = false
    for i, one in ipairs(list) do
        any = any or Worth(one) > 0
        rows[i] = PersonRows.Row(one, { lit = one == shown, figure = Worth(one) > 0 and Worth(one) or nil,
            Click = function()
                if one.me then return ns.Go("gear") end
                Look.Sound("IG_CHARACTER_INFO_TAB")
                here.pick, here.listed = one.name, true
                ns.Redraw()
            end })
    end
    rows.head = any and { W.FIGURES.level, not ns.Pve() and function()
        here.gear, here.offset = not here.gear or nil, 0
        ns.Redraw()
    end or nil, function()
        return { W.RAIDER_TIPS.worth[1], W.RAIDER_TIPS.worth[2], not ns.Pve() and (here.gear and W.BY_RANK_TIP or W.SORT_TIP)
            or nil, long = true }
    end, lit = here.gear } or nil
    return rows
end

-- The game is asked for the guild anew as the page comes into view.
function GuildPage.Show(on)
    if on and not asked then Share.Ask() end
    asked = on
end

ns.Pages.Add(GuildPage, { key = "people", menu = 60, keeps = { "list", "pick" } })
