local _, ns = ...

-- The alert: one of his guild, communities or friends has just entered a queue, or looks for a group (Queue.lua tells
-- it). A card at the top of the screen, over the battleground's painting: who, what for, how many they are, and the button
-- that gets him together with them; a click elsewhere on it opens the page Groups. One after the other, each once, and none
-- in a fight, in a battleground or behind a loading screen: what is still new after that is told then. No two come within a
-- minute, but for the same card asking him where someone wants to join his group and the game itself did not. Which
-- battlegrounds they come for, and each other kind of card, has a switch of its own (Switches.lua). Beside the
-- battleground's name: whether there is a Call to Arms for it this week.
-- A group forming is one card: who comes for a battleground a card is about, in view or waiting, makes it a card of that
-- battleground, which counts all who are up for it, in place. However many come, the next one about it waits a minute, the
-- one after that two, and each from then on five: who comes sooner is on it, with all the others. As he begins one himself,
-- a queue, or what he says he is up for or lists himself for in the game's group finder, such a card shows him at once who
-- of them is up for it already, where there is anyone; of several at once, the one most of them are up for.
-- The same card tells a guild member's news (News.lua): a new rank, Exalted with a battleground's faction, or so many won in
-- a row, over the painting of the world or of that battleground, with a button that congratulates him; a click on it opens
-- the page Guild. News he had hardly any time to see before a fight comes again after it, and so does what he is told but
-- once himself: a step he has reached, who is on his week too, a later version. Several who have won as many in a row, as a
-- group does, are one card; none is about one of his own group where he has done the same himself. A Legendary step of a
-- challenge has the game's own sound for that, and orange around the card and on what was reached: another one's, and his
-- own. What is about a challenge has that one's picture in place of the emblem.
-- So are those who have cleared a raid for the first time; that, and an attunement, stand over the painting of the raid,
-- with the ring of one's class, and lead to the page Guild of the half for dungeons and raids. One who is up for a dungeon
-- or raid (pve, DungeonGroups.lua) has the same card, over that one's painting, with the ring of his class in place of
-- his rank's emblem: as what he goes, or whom his group still needs. So come the cards about getting together, whose
-- words GroupUpCards.lua has: the question to one who plays alone, that a group has come together, and who of it is in
-- for one more. They wait for no minute. Whose question he closes is not asked again. And those about fights out in the
-- world, whose words WorldFightCards.lua has: that one of his has begun to fight, which is an alert like those for a
-- battleground; that one calls for help; whether he wants to; and who is on his way to him. A click on one of these opens
-- the page of World PVP.

local Alerts = {}
ns.Alerts = Alerts
local W, Look, Art, Share, Queue, Game = ns.W, ns.Look, ns.Art, ns.Share, ns.Queue, ns.Game

local WIDE, HIGH = 344, 84                          -- its size
local LEFT, RIGHT, FACE = 62, WIDE - 14, 34         -- where its writing begins and its button ends; the emblem's middle,
local ICON = 18                                     -- and half as large as a challenge's picture there
local FIRST, SECOND, THIRD = 22, 43, 63             -- the middles of its three lines
local COME, STAY, ASKED, GO = 0.3, 12, 30, 1        -- seconds: coming into view; there in all, and as a question; fading
local HOLD = 2                                      -- those it still stays after the pointer was on it
local WAIT = 3                                      -- while it can not be shown it is tried again after so long
local ENOUGH = 15                                   -- one about getting together does not come again after a fight once it
                                                    -- was in view for so long
-- the game's own for a friend who queues; for something Legendary; and
Alerts.SOUND = "UI_71_SOCIAL_QUEUEING_TOAST"
local LEGEND, ASKS = "UI_LEGENDARY_LOOT_TOAST", "READY_CHECK"   -- where he is asked something
local PACE = 60                                     -- from one alert to the next at least; a question is over after as long
local MOST = 3                                      -- so many wait at most, what matters most and the latest of it: the
                                                    -- rest are on the page. As many news besides. Not counted: a
                                                    -- battleground's next card, and the steps he has reached himself
local GAPS = { 60, 120, 300 }                       -- from the first card about a battleground to the next, from that to the
                                                    -- third, and between any two after it
local LULL = 600                                    -- after so long without one they begin anew
local STILL = 480                                   -- who came for it so lately is news on the next one
local NAMES, APART = 2, 8                           -- so many names on a card of several groups; from a name to its label

local frame
local waiting = {}                                  -- { name, asks, at, news } each: the group's leader, who asks to
                                                    -- join, or whose news it is: { rank }, { force }, { run }, { raid }
                                                    -- (its key), { got } (one of Attunements.LIST) or { feat, step } (a
                                                    -- step of a challenge: Challenges.lua), with names (all of whom it
                                                    -- is), mate (of his guild) and pressed; or { field, new, mine, soon,
                                                    -- after }: a battleground's card, of those who came for it (new: by
                                                    -- name), or of one he has just begun (mine); what waits for no minute
                                                    -- (soon), or till then (after: GetTime); or { kind, names, mark }:
                                                    -- one of GroupUpCards.lua or WorldFightCards.lua, mark: which of
                                                    -- several of its kind; seen: how long it was in view before a fight
                                                    -- took it away. greet: a group with room for him, as he has logged in
local shown, last                                   -- the one in view; when the last alert came
local lately = {}                                   -- the cards about each battleground, by its key: { at: when the last was
                                                    -- drawn (GetTime), many: so many without a lull, card: the last }
local time, stood = 0, 0                            -- how long the one in view has stood: since it last came to count
                                                    -- another, and in all
local trying = false
local Next
local function Kind(its) return its.kind and ns.GroupUp.CARDS[its.kind] end
-- Whether one is a question to him, or what comes of one, not an alert (calm: a kind of card that is one).
local function Asking(its) return its.asks or its.kind ~= nil and not Kind(its).calm end

-- The switch a kind of card goes by, where that has another name (Switches.lua); a step he has reached is of a challenge or
-- a Milestone.
local SWITCHES = { week = "own:week", release = "own:out" }
function Alerts.Switch(kind, feat)
    if kind == "step" then return feat.quiet and "own:mile" or "own:step" end
    return SWITCHES[kind] or kind
end
-- Whether he wants a card of this kind. Which battlegrounds an alert may be for: Queue.Quiet.
local function Wanted(its)
    if its.news then return ns.News.Wanted(its.news) end
    if its.asks then return ns.Wants("asks") end
    if its.greet then return ns.Wants("room") end
    if not its.kind then return true end
    -- One who wants to group up with him asks him, whether or not he is asked about others who play alone.
    return ns.Wants(Alerts.Switch(its.kind, its.mark)) or its.kind == "pair" and its.wants == true and ns.Wants("asks")
end

-- Whose news it is: of a run of games won not those of his own group where his own is as long, nor of a step of a challenge
-- he has as well, or of a raid he was in with them.
local function Whose(its)
    local news = its.news
    local feat = news.feat
    if not (news.run and (ns.Teammates.Runs()).now == news.run or news.raid and ns.RunTotals.Of(news.raid)
        or feat and ns.Challenges.Figure(feat.key) >= feat.steps[news.step]) then
        return its.names
    end
    local own, names = {}, {}
    for _, one in ipairs(Queue.Mine().names) do own[one.name] = true end
    for _, name in ipairs(its.names) do names[#names + 1] = not own[name] and name or nil end
    return names
end

-- What it shows now; nil where that no longer holds. Of who asks to join: that he is still online, not in the group by now,
-- and has not asked long ago.
local function Group(its)
    if not Wanted(its) then return nil end
    if its.kind then return Kind(its).Now(its) end
    if its.news then return Whose(its)[1] and its.news or nil end
    if its.field then
        if Queue.Quiet(its.field) then return nil end
        local list = Queue.For(its.field)
        return list[1] and list or nil
    end
    if its.asks then
        for _, one in ipairs(Queue.Mine().names) do
            if one.name == its.name then return nil end
        end
        return GetTime() - its.at < PACE and Share.There()[its.name]
            and { leader = its.name, names = {}, many = 1, fields = {} } or nil
    end
    local group = Queue.Group(its.name, its.pve)
    return group and group.state ~= "online" and group or nil
end

-- Whether he can be told of anything now.
local function Free()
    local card = ns.ResultCard.Frame()
    return not (ns.Loading() or ns.InFight() or Queue.Inside() or card and card:IsShown() or ns.InView() == "rise")
end

local function Its(name) return ns.KnownPlayers.Facts(name) end

-- The painting behind it: of a battleground, by its key, or of the world, which is brighter: there is some night over it.
-- legend: it is about a Legendary step, which its edge shows.
local function Paint(key, legend)
    frame.painting.Put(key or "world", "wide", 0, 0, WIDE, HIGH, 0.9)
    frame.dusk:SetShown(key == nil or key == Game.WORLD)
    frame.rim.Put(WIDE, HIGH, 0.95, legend and Look.LEGENDARY or Look.BRONZE)
    Look.Tone(frame.field, legend and Look.LEGENDARY or Look.GOLD)
end

-- Whether a battleground's card still tells something new: of one he has begun himself, while he is still up for it or in
-- its queue; else one of those who came for it is still up for it, and that is still news.
local function Holds(its, list)
    local mine = its.mine and Queue.Mine() or nil
    for _, own in ipairs(mine and { mine.queues, mine.looking, mine.runs } or ns.EMPTY) do
        for _, one in ipairs(own) do
            if one.key == its.field then return true end
        end
    end
    for _, group in ipairs(list) do
        for _, name in ipairs(group.names) do
            if its.new[name] and Queue.Calls(group, its.field, its.after and STILL) then return true end
        end
    end
    return false
end

-- Whether a card is the alert about one group.
local function Alone(its) return its.name ~= nil and not (its.asks or its.news or its.field) end
-- Whether it is about dungeons and raids.
local function Pve(its) return its.pve == true or ns.Dungeons.Is(its.field) end

-- Whether a card is about a battleground: one of it, or of a group up for it.
local function About(its, key)
    if its.field then return its.field == key end
    if its.asks or its.news or its.kind or (its.pve == true) ~= ns.Dungeons.Is(key) then return false end
    local group = Queue.Group(its.name, its.pve)
    for _, one in ipairs(group and group.fields or ns.EMPTY) do
        if one.key == key then return true end
    end
    return false
end

-- The card in view is about a battleground; and from when on there may be another one about it.
local function Seen(key)
    local its = lately[key]
    if not its or GetTime() - its.at > LULL then its = { many = 0 } end
    if its.card ~= shown then its.card, its.many = shown, its.many + 1 end
    its.at, lately[key] = GetTime(), its
end
local function Open(key)
    local its = lately[key]
    return its and its.at + GAPS[math.min(its.many, #GAPS)] or 0
end

-- What waits from this place on and is about this battleground goes: a card of it shows them all. Who came for it, by
-- name, to that card, where it is given.
local function Absorb(key, from, new)
    for i = #waiting, from, -1 do
        local its = waiting[i]
        if About(its, key) then
            table.remove(waiting, i)
            if new then
                for name in pairs(its.new or { [its.name] = true }) do new[name] = true end
            end
        end
    end
end

------------------------------------------------------------------ the card

-- What stands at its left: an emblem, or the picture of the challenge it is about.
local function Face(art, feat, legend)
    frame.emblem:SetShown(feat == nil)
    for _, piece in ipairs({ frame.edge, frame.icon }) do piece:SetShown(feat ~= nil) end
    if not feat then return Look.Cut(frame.emblem, art) end
    Look.Icon(frame.icon, ns.Challenges.Icon(feat))
    Look.Tint(frame.edge, legend and Look.LEGENDARY or Look.BRONZE)
    Look.Around(frame.edge, FACE, HIGH / 2, ICON + Game.Dot(frame))
end
-- The emblem of one's rank; for dungeons and raids the ring of his class.
local function Emblem(name, pve, rank)
    local its = Its(name)
    return pve and its.class and Art.Class(its.class) or Art.Emblem(rank or its.rank)
end

-- It goes, and the next one has its turn. Hidden with the whole interface it only waits for that to come back.
local function Away()
    shown = nil
    frame:Hide()
    Look.Retell()
    ns.Soon(Next)
end

-- Its first line: one by his whole name in his class's color, of several two by their first names; and how many more they
-- are.
local function Title(names, people)
    local words, tone, some = names[1], Share.Tone(Its(names[1])), {}
    for i = 1, math.min(NAMES, #names) do some[i] = names[i] end
    if some[2] then
        local firsts = ns.GroupText.Firsts(some)
        for i, name in ipairs(firsts) do firsts[i] = ns.GroupText.Colored(name, Its(some[i])) end
        words, tone = table.concat(firsts, ", "), Look.CREAM
    end
    local long = Look.Say(frame.name, words, "LEFT", LEFT, FIRST, RIGHT - LEFT - 56, 12)
    frame.name:SetTextColor(tone[1], tone[2], tone[3])
    frame.more:SetShown(people > #some)
    if people > #some then Look.Say(frame.more, ("+%d"):format(people - #some), "LEFT", LEFT + long + 6, FIRST + 1) end
end

-- A guild member's news: his name, what he reached, and that rank, that faction or how many in gold, over the painting of
-- the battleground the faction is fought for, or of the world; and the button.
local function Tell(news)
    local names = Whose(shown)
    local its, key = Its(names[1]), news.force and Game.ForceField(news.force)
        or news.feat and Game.IsField(news.feat.key) and news.feat.key or news.raid or news.got and news.got.key or nil
    local legend = ns.News.Legend(news)
    frame.group, frame.all = nil, nil
    Paint(key, legend)
    Face(Emblem(names[1], shown.pve, news.rank), news.feat, legend)
    Title(names, #names)
    frame.called:Hide()
    local what = legend and W.NEWS_LEGEND or news.force and W.NEWS_BEST:format(Game.StandingName(Game.BEST) or "")
        or news.raid and W.NEWS_FIRST or news.got and (news.got.all and W.NEWS_KEY or W.NEWS_HAS) or W.NEWS
    -- Whoever is not of his guild is whispered to, and has to be there for it.
    local room, open = RIGHT - LEFT, shown.mate
    for _, name in ipairs(names) do open = open or Share.There()[name] ~= nil end
    frame.chip:SetShown(open)
    if open then
        frame.chip.Put(W.GRATS, "RIGHT", RIGHT, THIRD, { least = ns.GroupText.BUTTON, pad = 10, lit = not shown.pressed })
        Look.Dim(frame.chip, shown.pressed == true)
        room = room - frame.chip.wide - 10
    end
    local name = news.rank and ns.News.Rank(news.rank, Share.Alliance(its)) or news.run and W.RUN_OF:format(news.run)
        or news.feat and ns.Challenges.Did(news.feat, news.feat.steps[news.step]) or news.got
            and ns.Attunements.Name(news.got)
        or news.raid and ns.Dungeons.Name(news.raid) or Game.ForceName(news.force)
    frame.field:Show()
    -- The words for a Legendary step are long: they stand on the second line, over the button, what it is under them.
    if legend then
        Look.Say(frame.field, name, "LEFT", LEFT, SECOND - 3, RIGHT - LEFT, 9)
        return Look.Say(frame.what, what, "LEFT", LEFT, THIRD, room, 9)
    end
    Look.Say(frame.what, what, "LEFT", LEFT, SECOND, RIGHT - LEFT, 9)
    Look.Say(frame.field, name or Game.FieldName(key), "LEFT", LEFT, THIRD, room, 9)
end
-- Under the pointer on its button: what it says, and to whom.
local function Congratulates()
    local names, lines = Whose(shown), { W.GRATS, long = true }
    local line = ns.News.GratsWords(names)
    if line then
        lines[2] = { ("\"%s\""):format(line), tone = Look.WHITE }
        lines[3] = ns.GuildChat.Can() and W.TELL_TIP or W.TELL_FIELD_TIP
    else
        lines[2] = names[2] and W.GRATS_TIPS[2] or W.GRATS_TIPS[1]
    end
    return lines
end

-- The battlegrounds on its last line, in the room the button leaves; beside one, where it has a Call to Arms this week, says
-- so.
local function Fields(fields, room)
    local on = fields[1] and not fields[2] and Game.CallToArms()[fields[1].key]
    frame.field:SetShown(fields[1] ~= nil)
    frame.called:SetShown(on == true)
    if not fields[1] then return end
    local gap = on and Look.Say(frame.called, W.CALLED, "LEFT", LEFT, THIRD + 1) + APART or 0
    -- A week of the Field of Honor rather smaller than in short: "Week 8" by itself says little.
    local week = not fields[2] and Game.QuestWeek(fields[1].key) ~= nil
    local long = Look.Say(frame.field, Queue.Brief(fields), "LEFT", LEFT, THIRD, week and room or nil, 12)
    if long > room - gap then
        local _, names = Queue.Brief(fields, true)
        long = ns.GroupText.Some(frame.field, names, LEFT, THIRD, room - gap, 9)
    end
    if on then Look.Say(frame.called, W.CALLED, "LEFT", LEFT + long + APART, THIRD + 1, room - long - APART, 8) end
end

-- Of a group up for several battlegrounds, the one with a Call to Arms this week alone, where he wants alerts for it and it
-- is of his level; else all of them. Of one up for several dungeons or raids, those that are for him.
local function Called(group)
    local mine = Queue.Mine()
    if group.pve then
        local some = ns.DungeonGroups.Suiting(group, mine)
        return some[1] and some or group.fields
    end
    local called, level = Game.CallToArms(), mine.level
    for _, its in ipairs(group.fields) do
        if called[its.key] and not Queue.Quiet(its.key) and Queue.Same(its.key, group, level) then return { its } end
    end
    return group.fields
end

-- A card about getting together, or about a fight, by its words (GroupUpCards.lua, WorldFightCards.lua).
local function Words(card)
    local first = card.fields and card.fields[1]
    frame.group, frame.all = nil, nil
    Paint(first and first.key, card.legend)
    Face(Emblem(card.names[1], Pve(shown), card.rank), card.feat, card.legend)
    if card.title then
        Look.Say(frame.name, card.title, "LEFT", LEFT, FIRST, RIGHT - LEFT - 16, 12)
        Look.Tone(frame.name, card.legend and Look.LEGENDARY or Look.CREAM)
        frame.more:Hide()
    else
        Title(card.names, #card.names)
    end
    Look.Say(frame.what, card.what, "LEFT", LEFT, SECOND, RIGHT - LEFT, 9)
    local room = RIGHT - LEFT
    frame.chip:SetShown(card.button ~= nil)
    if card.button then
        frame.chip.Put(card.button, "RIGHT", RIGHT, THIRD, { least = ns.GroupText.BUTTON, pad = 10, lit = not card.pressed })
        Look.Dim(frame.chip, card.pressed == true)
        room = room - frame.chip.wide - 10
    end
    -- What comes next has changed: there is as long again to read it.
    if card.step ~= shown.step then shown.step, time = card.step, math.min(time, COME) end
    if card.fields then return Fields(card.fields, room) end
    frame.called:Hide()
    frame.field:Show()
    Look.Say(frame.field, card.line, "LEFT", LEFT, THIRD, room, 9)
end

-- The card of a battleground: who leads each group up for it, by his first name, two at most, and how many more they are;
-- whether all of them are in its queue; one button for all where he would invite each of them, else that of the first. Of
-- one group alone, as its own card has it.
local function Gather(list)
    local key, first, people, queued, leaders = shown.field, list[1], 0, true, {}
    for i, group in ipairs(list) do
        people, queued, leaders[i] = people + group.many, queued and group.state == "queue", group.leader
    end
    Seen(key)
    frame.group, frame.all = first, nil
    Paint(key)
    Face(Emblem(first.leader, Pve(shown)))
    Title(leaders, people)
    Look.Say(frame.what, queued and W.QUEUED_FOR or W.LOOKS_FOR[people > 1 and 2 or 1], "LEFT", LEFT, SECOND,
        RIGHT - LEFT, 9)
    local wide, some = 0, Queue.Others(list, Queue.Mine(), { { key = key } })
    if list[2] and #some == #list then
        frame.all = some
        frame.chip.Put(W.INVITE_ALL_OF:format(#some), "RIGHT", RIGHT, THIRD, { least = ns.GroupText.BUTTON, lit = true })
        Look.Dim(frame.chip, false)
        wide = frame.chip.wide
    elseif ns.GroupText.Button(frame.chip, first, RIGHT, THIRD) then
        wide = frame.chip.wide
    end
    Fields({ { key = key } }, RIGHT - LEFT - wide - 10)
end

-- Under the pointer on the card's "Invite all": whom it invites, and how many at once.
local function Everyone()
    local names, mine = {}, Queue.Mine()
    for i, group in ipairs(frame.all) do names[i] = group.leader end
    local lines = { W.INVITE_ALL, { table.concat(names, ", "), tone = Look.WHITE }, W.THEM_TIPS.invite, long = true }
    local _, places = Queue.Others(frame.all, mine, { { key = shown.field } })
    if #frame.all > places and not mine.raid then lines[#lines + 1] = W.PARTY_TIP end
    if mine.queues[1] and not Pve(shown) then lines[#lines + 1] = W.LATE_OWN.invite end
    return lines
end

-- How a group is up for what it is: as what one alone goes, whom one still needs.
local function How(group)
    local roles = group.pve and (group.many > 1 and ns.Roles.Needed(group.roles) or group.many == 1 and group.roles) or ""
    if roles == "" then return W.LOOKS_FOR[group.many > 1 and 2 or 1] end
    if group.many > 1 then return W.NEED_FOR:format(ns.Roles.Words(roles, W.A_ROLE, W.AND)) end
    return W.LOOKS_AS:format(ns.Roles.Words(roles, W.ROLES, W.OR))
end

local function Draw()
    local group = shown and Group(shown)
    if not group then return Away() end
    if shown.kind then return Words(group) end
    if shown.news then return Tell(group) end
    if shown.field then return Gather(group) end
    local asks, fields = shown.asks, Called(group)
    frame.group, frame.all = group, nil
    local first = fields[1]
    for _, one in ipairs(asks and ns.EMPTY or fields) do Seen(one.key) end
    Paint(first and first.key)
    Face(Emblem(shown.name, Pve(shown)))
    Title({ shown.name }, group.many)
    Look.Say(frame.what, asks and W.WANTS_IN or group.state == "queue" and W.QUEUED_FOR or How(group), "LEFT", LEFT,
        SECOND, RIGHT - LEFT, 9)
    local wide = 0
    if asks then
        frame.chip.Put(W.WAYS_IN.invite, "RIGHT", RIGHT, THIRD, { least = ns.GroupText.BUTTON, lit = true })
        Look.Dim(frame.chip, false)
        wide = frame.chip.wide
    elseif ns.GroupText.Button(frame.chip, group, RIGHT, THIRD) then
        wide = frame.chip.wide
    end
    Fields(fields, RIGHT - LEFT - wide - 10)
end

local function Step(_, passed)
    if ns.Loading() then return end
    local stay = Asking(shown) and ASKED or STAY
    time, stood = time + math.min(passed, 0.1), stood + math.min(passed, 0.1)
    if frame:IsMouseOver() then time = math.min(time, stay - HOLD) end
    if time >= stay + GO then return Away() end
    if not Free() then
        -- A question he had no time to answer comes again; so does news he had hardly any time to see, as soon as he is
        -- free for it.
        shown.seen = shown.kind and (shown.seen or 0) + stood
        local once = shown.news or shown.kind and Kind(shown).once
        if shown.asks or Asking(shown) and shown.seen < ENOUGH
            or once and not (shown.pressed or shown.told) and time < STAY / 2 then
            shown.again = once and true or nil
            table.insert(waiting, 1, shown)
        end
        return Away()
    end
    frame:SetAlpha(time < COME and time / COME or time > stay and 1 - (time - stay) / GO or 1)
end

local function Make()
    frame = CreateFrame("Button", nil, UIParent)
    frame:Hide()
    frame:SetSize(WIDE, HIGH)
    ns.CardSpot.Hang(frame)
    frame:SetFrameStrata("HIGH")
    Look.Place(Look.Flat(frame, "BACKGROUND", -8, Look.NIGHT), 0, 0, WIDE, HIGH)
    frame.painting = Look.Painting(frame, "BACKGROUND", -7)
    frame.dusk = Look.Flat(frame, "BACKGROUND", -5, Look.NIGHT, 0.5)
    Look.Place(frame.dusk, 0, 0, WIDE, HIGH)
    Look.Place(Look.Shade(frame, "BACKGROUND", -4, "HORIZONTAL", Look.NIGHT, 0.88, Look.NIGHT, 0.25), 0, 0, WIDE, HIGH)
    frame.rim = Look.Rim(frame, "BORDER", Look.BRONZE)
    frame.emblem = Look.Picture(frame, nil, "ARTWORK", 0)
    Look.Around(frame.emblem, FACE, HIGH / 2, 23)
    frame.edge, frame.icon = Look.Flat(frame, "ARTWORK", 0, Look.WHITE), Look.Picture(frame, nil, "ARTWORK", 1)
    Look.Around(frame.icon, FACE, HIGH / 2, ICON)
    frame.name, frame.more = Look.Write(frame, Look.LARGE, Look.CREAM), Look.Write(frame, Look.PLAIN, Look.PALE)
    frame.what, frame.field = Look.Write(frame, Look.SMALL, Look.PALE), Look.Write(frame, Look.PLAIN, Look.GOLD)
    frame.called = Look.Write(frame, Look.SMALL, Look.BRIGHT)
    frame.chip = Look.Chip(frame, function()
        Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
        if shown.asks then
            Queue.Invite(shown.name)
            return Away()
        end
        if shown.news then
            if not shown.pressed then ns.News.Grats(Whose(shown)) end
            shown.pressed, time = true, math.max(time, STAY - HOLD)
            return Draw()
        end
        if shown.kind then
            if Group(shown) and not Group(shown).pressed then Kind(shown).Press(shown) end
            return Draw()
        end
        if frame.all then
            local some, places = Queue.Others(Queue.For(shown.field), Queue.Mine(), { { key = shown.field } })
            for i = 1, math.min(places, #some) do Queue.Act(some[i], true) end
        else
            Queue.Act(frame.group)
        end
        time = math.max(time, STAY - HOLD)
        Draw()
    end, function()
        if shown.asks then return nil end
        if shown.news then return Congratulates() end
        if shown.kind then return Kind(shown).Tell(shown) end
        if frame.all then return Everyone() end
        local way = Queue.Way(frame.group)
        return { W.WAY_TIPS[way], Pve(shown) and way == "ask" and Queue.Mine().queues[1] and W.LATE_RUN or nil, long = true }
    end)
    local cross = CreateFrame("Button", nil, frame)
    frame.cross = cross
    Look.Place(cross, WIDE - 26, 4, 22, 22)
    cross.art = Look.Picture(cross, Art.CROSS, "ARTWORK")
    Look.Around(cross.art, 11, 11, 4.5)
    Look.Tint(cross.art, Look.PALE)
    ns.Script(cross, "OnEnter", function() Look.Tint(cross.art, Look.WHITE) end)
    ns.Script(cross, "OnLeave", function() Look.Tint(cross.art, Look.PALE) end)
    ns.Script(cross, "OnClick", function()
        local kind = shown and Kind(shown)
        if kind and kind.Close then kind.Close(shown) end
        Away()
    end)
    frame:RegisterForClicks("LeftButtonUp")
    ns.Script(frame, "OnUpdate", Step)
    ns.Script(frame, "OnClick", function()
        local its = shown
        local news, kind = its and its.news, its and Kind(its)
        Away()
        if kind and kind.Open then return kind.Open(its) end
        -- What it is about: a challenge's step, or games won in a row, stand on the page Challenges.
        local feat = news and (news.feat or news.run and ns.Challenges.Get("run"))
        if feat then return ns.OpenChallenge(feat.key) end
        -- In the half it is about; who asks to join his group is in both.
        ns.Page(news and "people" or "groups", its and not its.asks and (Pve(its) and "pve" or "pvp") or nil)
    end)
end

-- The next one that still holds and has not to wait any longer, as soon as he is free for it.
local function First()
    for i, its in ipairs(waiting) do
        if not its.after or its.after <= GetTime() then return i, its end
    end
end
function Next()
    local place, its = First()
    local soon = its and (Asking(its) or its.again or its.soon)     -- waits for no minute
    if shown or not its or trying and not (soon and Free()) then return end
    if not Free() or not soon and last and GetTime() - last < PACE then
        trying = true
        return ns.After(WAIT, function()
            trying = false
            Next()
        end)
    end
    table.remove(waiting, place)
    local group = Group(its)
    -- Who plays alone as he does by now is asked about on another card, where he wants that one.
    if group and Alone(its) and ns.Wants("pair") and Queue.Way(group) == "pair" then
        ns.GroupUp.Ask(its.pve)
        return Next()
    end
    if not group or its.field and not Holds(its, group) or its.kind and Kind(its).New and not Kind(its).New(its)
        or not (its.asks or its.news or its.field or its.kind or its.greet) and not Queue.Calls(group) then
        return Next()
    end
    if not frame then Make() end
    shown, time, stood = its, 0, 0
    if not Asking(its) then last = GetTime() end
    Draw()
    if not shown then return end
    if its.kind and Kind(its).Shown then Kind(its).Shown(its) end
    frame:SetAlpha(0)
    frame:Show()
    if its.asks or its.wants then return Look.Sound(ASKS, "ask") end
    local legend = its.news and ns.News.Legend(its.news) or its.kind == "step" and group.legend
    Look.Sound(legend and LEGEND or Alerts.SOUND, "alert")
end

-- Whether two are about the same: of one person, a group or a question; of a battleground; or news of his, of the same kind,
-- or the same news.
local function Same(one, other, whole)
    if one.kind or other.kind then
        return one.kind == other.kind and one.mark == other.mark and one.pve == other.pve
    end
    if one.field or other.field then return one.field == other.field end
    if one.name ~= other.name or one.asks ~= other.asks or (one.news == nil) ~= (other.news == nil)
        or one.pve ~= other.pve then
        return false
    end
    local news, more = one.news, other.news
    if not news then return true end
    if news.run or more.run then return news.run == more.run end
    if news.raid or more.raid then return news.raid == more.raid end
    if news.got or more.got then return news.got == more.got end
    if news.feat or more.feat then return news.feat == more.feat and (not whole or news.step == more.step) end
    if whole then return news.rank == more.rank and news.force == more.force end
    return (news.rank == nil) == (more.rank == nil) and news.force == more.force
end

-- What matters most of what waits: questions to him, and what comes of them; then what he has just begun himself, or a group
-- forming, and a Legendary step of his own; then the others who are up for one; news last, the Legendary first.
local function Rank(its)
    if Asking(its) then return 1 end
    if its.soon or its.kind == "step" and ns.Challenges.Legendary(its.mark, its.mark.steps[its.nth]) then return 2 end
    if not its.news then return 3 end
    return ns.News.Legend(its.news) and 4 or 5
end

local function Add(its)
    for i = #waiting, 1, -1 do
        if Same(waiting[i], its) then table.remove(waiting, i) end
    end
    if shown and Same(shown, its, true) then return end
    -- Too many wait: of what matters least, the oldest goes; where all of it matters more than this, this does not wait. A
    -- battleground's next card has its own time, and there is one of each at most. News is counted for itself.
    local rank, many = Rank(its), 0
    local function Counts(other)
        return not other.after and other.kind ~= "step" and (other.news == nil) == (its.news == nil)
    end
    for _, other in ipairs(waiting) do many = many + (Counts(other) and 1 or 0) end
    if many >= MOST and rank > 1 and not its.after and its.kind ~= "step" then
        local drop
        for i, other in ipairs(waiting) do
            if Counts(other) and Rank(other) >= rank and (not drop or Rank(other) > Rank(waiting[drop])) then drop = i end
        end
        if not drop then return end
        table.remove(waiting, drop)
    end
    -- A question to him comes first, the latest first; the rest after what matters as much, each in its turn.
    local at = 1
    while not its.asks and waiting[at] and Rank(waiting[at]) <= rank do at = at + 1 end
    table.insert(waiting, at, its)
    if its.after then ns.After(math.max(0, its.after - GetTime()) + 0.1, Next) end
    Next()
end

-- A card about a battleground counts all who are up for it from now on, in place, and stays in view as long again; but not
-- without end where one comes after the other.
local function Count(key)
    shown.field, shown.name = key, nil
    if stood < STAY then time = math.min(time, COME) end
    Absorb(key, 1)
    Draw()
end

-- A group has just come to a queue, or looks for more, by who leads it, and the battleground that calls for it. Where a card
-- is about it already, or about another one of theirs that calls for an alert too, in view or waiting, that card counts them
-- all. Where there was one too lately, they are on the next, as soon as there may be one; but for a battleground of theirs
-- that may have one there is a card now, whatever else waits for its time.
function Alerts.Put(name, key)
    local pve = ns.Dungeons.Is(key) or nil
    local its, group, keys = { name = name, pve = pve }, key and Queue.Group(name, pve), { key }
    for _, one in ipairs(group and group.fields or ns.EMPTY) do
        if one.key ~= key and Queue.Calls(group, one.key) then keys[#keys + 1] = one.key end
    end
    for _, at in ipairs(keys) do
        if shown and not Same(shown, its) and About(shown, at) then return Count(at) end
    end
    local open, later = nil, nil
    for _, at in ipairs(keys) do
        local due = Open(at)
        if due <= GetTime() then
            open = open or at
        elseif not later or due < later.after then
            later = { field = at, after = due, new = { [name] = true } }
        end
    end
    for _, at in ipairs(keys) do
        for i, other in ipairs(waiting) do
            if not Same(other, its) and About(other, at) and not (open and other.after and other.after > GetTime()) then
                local card = other.field and other or { field = at, new = { [other.name] = true } }
                card.new[name], waiting[i] = true, card
                Absorb(at, i + 1, card.new)
                return Next()
            end
        end
    end
    if later and open then later = { field = open, new = { [name] = true } } end
    Add(later or its)
end
-- He has just begun some himself: who of the others is up for one of them already, at once. One card is enough for several:
-- that of the one most of them are up for.
function Alerts.Match(keys)
    if not ns.Wants("match") then return end
    local key, most = nil, 0
    for _, one in ipairs(keys) do
        local many = 0
        for _, group in ipairs(Queue.Quiet(one) and ns.EMPTY or Queue.For(one)) do many = many + group.many end
        if many > most then key, most = one, many end
    end
    if not key then return end
    if shown and About(shown, key) then return Count(key) end
    local new = {}
    Absorb(key, 1, new)
    Add({ field = key, soon = true, mine = true, new = new })
end
-- Someone asks to join his group.
function Alerts.Asks(name) Add({ name = name, asks = true, at = GetTime() }) end
-- A group with room for him, by who leads it, as he has logged in.
function Alerts.Greet(name, pve) Add({ name = name, greet = true, pve = pve or nil }) end

-- Those who play alone as he does, or one who wants to group up with him (wants): on the card that asks already, where there
-- is one, the latest who wants it before the others. pve: for a dungeon or raid, which has a card of its own.
function Alerts.Pair(names, wants, pve)
    pve = pve or nil
    -- What has told of one of them asks from now on, in place.
    local function Pair(other) return other and other.kind == "pair" and other.pve == pve and other or nil end
    local its, new = Pair(shown), false
    for _, name in ipairs(names) do
        for i = #waiting, 1, -1 do
            if Alone(waiting[i]) and waiting[i].pve == pve and waiting[i].name == name then table.remove(waiting, i) end
        end
        if shown and Alone(shown) and shown.pve == pve and shown.name == name then
            shown.kind, shown.names, shown.name = "pair", { name }, nil
            its, new = shown, true
        end
    end
    for _, other in ipairs(waiting) do its = its or Pair(other) end
    if not its then return Add({ kind = "pair", names = names, wants = wants, pve = pve }) end
    local there = {}
    for i, name in ipairs(its.names) do there[name] = i end
    for _, name in ipairs(names) do
        new = new or wants or not there[name]
        if wants and there[name] then table.remove(its.names, there[name]) end
        if wants or not there[name] then table.insert(its.names, wants and 1 or #its.names + 1, name) end
    end
    if its ~= shown then
        its.wants = its.wants or wants
        if new then its.seen = nil end
        return Next()
    end
    if not new then return end
    if stood < 2 * ASKED then time = math.min(time, COME) end
    if wants then Look.Sound(ASKS, "ask") end
    Draw()
end
-- His group has come together, for a dungeon or raid (pve) or something else: what asked him about it goes.
function Alerts.Made(pve)
    for i = #waiting, 1, -1 do
        if waiting[i].kind == "pair" then table.remove(waiting, i) end
    end
    if shown and shown.kind == "pair" then Away() end
    Add({ kind = "made", pve = pve or nil })
end
-- A card of a kind that counts those it is about itself: in view it is drawn anew and stays as long again.
local function Counts(kind)
    if shown and shown.kind == kind then
        if stood < 2 * ASKED then time = math.min(time, COME) end
        return Draw()
    end
    Add({ kind = kind })
end
-- Somebody of his group is in for one more; somebody is on his way to him, who has called for help.
function Alerts.More() Counts("more") end
function Alerts.Comes() Counts("comes") end

-- One of his has begun to fight out in the world, on that map: on the card there is about a fight there, in view or
-- waiting, or on one of his own. Not one of his group, whom he sees himself.
function Alerts.Fight(name, map)
    if not ns.Wants("fight") then return end
    for _, one in ipairs(Queue.Mine().names) do
        if one.name == name then return end
    end
    local its = shown and shown.kind == "fight" and shown.mark == map and shown or nil
    for _, other in ipairs(waiting) do its = its or other.kind == "fight" and other.mark == map and other or nil end
    if not its then return Add({ kind = "fight", mark = map, names = { name } }) end
    for _, one in ipairs(its.names) do
        if one == name then return end
    end
    its.names[#its.names + 1] = name
    if its ~= shown then return end
    if stood < STAY then time = math.min(time, COME) end
    Draw()
end
-- One of his calls for help; and whether he wants to himself.
function Alerts.Help(name) Add({ kind = "help", mark = name, wants = true }) end
function Alerts.Offer() Add({ kind = "offer" }) end
-- A step of a challenge he has reached himself; and those who are at the week of the Field of Honor he has just begun, too.
function Alerts.Step(feat, step) Add({ kind = "step", mark = feat, nth = step }) end
function Alerts.Week(week) Add({ kind = "week", mark = week }) end
-- There is a later version of the addon (NewVersion.lua).
function Alerts.Release(version) Add({ kind = "release", mark = version }) end
-- A guild member's news: { rank } a new one, { force } Exalted with that faction, by its number, { run } so many won in a
-- row, { raid } a raid cleared for the first time, { got } an attunement, { feat, step } a Legendary step. Who has won as
-- many, cleared the same or come to the same step is on the card there is about that already, in view or waiting; but those
-- of his guild and the others are not on one, as each is congratulated in another way.
function Alerts.News(name, news)
    local mate, pve = Share.Tie(name) == "guild", (news.raid or news.got or news.feat and news.feat.pve) and true or nil
    local function Alike(other)
        local its = other and other.news
        return its and (news.run and its.run == news.run or news.raid and its.raid == news.raid
            or news.feat and its.feat == news.feat and its.step == news.step) and other.mate == mate and not other.pressed
    end
    local its = Alike(shown) and shown or nil
    for i = #waiting, 1, -1 do
        local other = waiting[i]
        its = its or Alike(other) and other or nil
        -- He has won more than that by now.
        if news.run and other.news and other.news.run and other.news.run < news.run then
            for k = #other.names, 1, -1 do
                if other.names[k] == name then table.remove(other.names, k) end
            end
            if other.names[1] then other.name = other.names[1] else table.remove(waiting, i) end
        end
    end
    if not its then return Add({ name = name, names = { name }, news = news, mate = mate, pve = pve }) end
    for _, one in ipairs(its.names) do
        if one == name then return end
    end
    its.names[#its.names + 1] = name
    if its ~= shown then return end
    if stood < STAY then time = math.min(time, COME) end
    Draw()
end

-- Some of them are turned off, or on: what is in view goes, where he wants none of it any more. What waits is looked at
-- again as its turn comes.
function Alerts.Off()
    if not shown then return end
    if not Group(shown) then return Away() end
    if not Alone(shown) then return end
    -- An alert for a group goes where it is about no battleground that is left; else it shows which those are.
    for _, its in ipairs(frame.group.fields) do
        if not Queue.Quiet(its.key) then return Draw() end
    end
    Away()
end

-- What it shows may have changed, or be over.
function Alerts.Again()
    if shown then Draw() end
end

-- The card, nil before its first one, what it shows and what waits; for the tests.
function Alerts.Parts() return { frame = frame, shown = shown, waiting = waiting } end
