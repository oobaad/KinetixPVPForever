local ADDON, ns = ...

-- KinetixPVPForever: where the character's honor and Rank Points came from. This file holds what the other files lean on.
-- All of them share one table, ns; the window's files, which have a folder of their own (Loader.lua), find it by the addon's
-- name.

KinetixPVPForever = ns
ns.NAME = "KinetixPVPForever"
ns.VERSION = "3.0.0"

-- A list that stays empty: what a missing list reads as.
ns.EMPTY = setmetatable({}, { __newindex = function() error("ns.EMPTY stays empty", 2) end })

------------------------------------------------------------------ what goes wrong

-- Everything the game calls of the addon's goes through here: what fails is told to the game, as it ever was, and the last
-- few are kept for who reports a problem (Report.lua): { words, from (where it was), many (how often), at (last) } each.
local MOST, LONG = 5, 900
local errors = {}
function ns.Errors() return errors end
local function Keep(message)
    local words = not ns.Hidden(message) and tostring(message):sub(1, LONG) or "?"
    local its
    for i = #errors, 1, -1 do if errors[i].words == words then its = table.remove(errors, i) end end
    if not its then
        local from = type(debugstack) == "function" and debugstack(4, 5, 0)
        its = { words = words, many = 0, from = not ns.Hidden(from) and type(from) == "string" and from:sub(1, LONG) or nil }
    end
    its.many, its.at = its.many + 1, time()
    errors[#errors + 1] = its
    if #errors > MOST then table.remove(errors, 1) end
end
local function Wrong(message)
    pcall(Keep, message)
    return geterrorhandler()(message)
end

-- fn as the game may call it; nil stays nil.
function ns.Safe(fn)
    return fn and function(...) xpcall(fn, Wrong, ...) end
end
function ns.Script(piece, event, fn) piece:SetScript(event, ns.Safe(fn)) end

------------------------------------------------------------------ what the game tells

-- Whether the game is holding addons back because of a fight.
function ns.InFight()
    return InCombatLockdown ~= nil and InCombatLockdown() == true
end

-- fn(event, ...) on each of the events named.
local ear, heard = CreateFrame("Frame"), {}
ear:SetScript("OnEvent", function(_, event, ...)
    local list = heard[event]
    for i = 1, list and #list or 0 do xpcall(list[i], Wrong, event, ...) end
end)
function ns.On(events, fn)
    for _, event in ipairs(events) do
        if not heard[event] then
            heard[event] = {}
            ear:RegisterEvent(event)
        end
        heard[event][#heard[event] + 1] = fn
    end
end

-- fn() after so many seconds.
function ns.After(seconds, fn) C_Timer.After(seconds, ns.Safe(fn)) end

-- Whether a loading screen hides the world.
local loading = false
ns.On({ "LOADING_SCREEN_ENABLED", "LOADING_SCREEN_DISABLED" }, function(event)
    loading = event == "LOADING_SCREEN_ENABLED"
end)
function ns.Loading() return loading end

-- fn() once, on the next frame, however often it is asked for until then.
local due = {}
function ns.Soon(fn)
    if due[fn] then return end
    due[fn] = true
    ns.After(0, function()
        due[fn] = nil
        fn()
    end)
end

-- What the game may keep addons from, by a word for it (what): fn(...), and whether that was done, as far as the game has
-- told by then; it may do so a moment later. Once it has said no to one of these that is not tried again in this version of
-- the game, as it may ask the player each time whether to turn the addon off. again: it is tried anew in each session, as
-- it depends on where he is.
local LATELY = 1
local tried, shut = nil, {}             -- the one tried last: { what, again, at (GetTime) }; those of this session
local function Build()
    local ok, _, build = pcall(GetBuildInfo or ns.EMPTY)
    return ok and tostring(build) or "?"
end
function ns.Shut(what) return shut[what] == true or ns.db.shut ~= nil and ns.db.shut[what] == Build() end
function ns.Attempt(what, again, fn, ...)
    if type(fn) ~= "function" or ns.Shut(what) then return false end
    tried = { what = what, again = again, at = GetTime() }
    return pcall(fn, ...) and not ns.Shut(what)
end
ns.On({ "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN" }, function(_, name)
    if name ~= ADDON and name ~= ADDON .. "_Window" or not tried or GetTime() - tried.at > LATELY then return end
    shut[tried.what] = true
    if tried.again then return end
    ns.db.shut = ns.db.shut or {}
    ns.db.shut[tried.what] = Build()
end)

-- Whether the game keeps a value from addons (its "secret" values): such a value is never compared or shown.
function ns.Hidden(value)
    return type(issecretvalue) == "function" and issecretvalue(value) == true
end

-- A number as it is; nil for anything else, and for one the game keeps from addons.
function ns.Number(value)
    if ns.Hidden(value) or type(value) ~= "number" then return nil end
    return value
end

-- A count written with thousands separators (61,200), as the game writes a large number.
function ns.Thousands(n)
    if type(BreakUpLargeNumbers) == "function" then return BreakUpLargeNumbers(n) end
    local text = tostring(math.floor(n))
    local done
    repeat text, done = text:gsub("^(-?%d+)(%d%d%d)", "%1,%2") until done == 0
    return text
end

-- fn() each time what the log holds has changed: the window draws itself again.
local listeners = {}
function ns.OnChange(fn) listeners[#listeners + 1] = fn end
function ns.Changed()
    for i = 1, #listeners do listeners[i]() end
end

-- The character's own saved table (KinetixPVPForeverChar), as ns.char once the game has loaded it; nil before. It holds
--   since    when the log began (the game's time)
--   log      the history: every battleground game, every quest handed in, and what else each day brought (History.lua)
--   done     the quests finished before the log began: { honor, points } each, by quest number; walked: whether all there
--            were then have been gone through (EarlierQuests.lua)
--   seen     the quests handed in while it was, by number; asked: those whose data the game was asked for (true once it
--            answered, else how often)
--   names    the rows' names, by their keys, and those of what a battleground's scoreboard counts
--   held     the honor on hand, total, the season's Rank Points, and kills, the honorable kills, as far as they are
--            recorded; season: { number, at (when it began), base, before, was, last } (Recorder.lua); off: when the
--            interface was last closed; unseen: the Rank Points that came while nobody watched, { at (when they were found),
--            points } each
--   waits    since when he is in the queue for each battleground, and with how many (QueueTimes.lua)
--   match    the battleground the player is in: { key, entry (its number in the log), on (it ran when last looked at), over,
--            got: when its reward's first honor and first Rank Points came, asked, told, stood: its scoreboard, with: who
--            queued with him for it, did: what they did in it, near: who else of those he knows was in it (KnownPlayers.lua)
--            }; left: the one left last, and time, when (Recorder.lua)
--   marks    how many marks of honor there were when they were last counted, by the number of their item
--   feats    how many steps of each challenge he had as it was looked at last, and when each was reached; fair: true where
--            that is by the rules that leave out what is too easy (Challenges.lua)
--   esteem   what each battleground's side thought of him when it was last looked at, by the battleground's key
--            (Recorder.lua)
--   duels    his duels, one by one; wild: what the game's own statistics had of deaths, duels and killing blows when they
--            were last looked at, the chests won in the Gurubashi Arena, the killing blows since a player killed him last,
--            the most of them, and whom he has beaten in a duel and whom killed today (WorldPvp.lua), and helped: how many
--            calls for help he has answered (WorldFights.lua)
--   runs     his runs through dungeons and raids, one by one, with the gold each gave: coins, and worth, what a vendor gives
--            for what was looted; run: the one that may go on (Runs.lua)
--   side     "pve" while the window's other tab is in front, the one for dungeons and raids (Menu.lua)
--   raw      the last gains as the game told them, to check the sorting by
--   refused  the pictures the game would not show (Look.lua); figure: how the window's figure came to stand (Figure.lua);
--            figures: why several side by side did not, where that is so (Party.lua)
--   place    where the window was moved to
--   macros   the macros made by the window, as they were made, by what they are (MacroMaker.lua)
--   advanced true where the page Macros shows its long list; attack: false where the macros do not start the weapon
--            swinging; hands: the weapon of each kind he took in hand last, or picked for them (Weapons.lua)
--   mount    the mount picked, by its number in the game's journal, and way, how it is seen: "beside" him, or he upon it
--            ("ride"); nil: not at all (Mounts.lua); moves: the last one he made after a game won, and after one lost, by
--            their place in the list, and done: which of the two he made in the game itself last (Emotes.lua)
--   profile, profiles   the profile in use, and what this character has in each: { settings, [1], [2] } by its name, { bars,
--            held, swapped, made } for either of his specializations; whose: the profile whose bars the game has in each of
--            them; spec: the one he was in as the interface was last closed; own: the profile whose settings the game has of
--            those it keeps for each character alone (Profiles.lua); lost: the one he was in, by the name it had last, where
--            another character deleted it, until he is told of it; undo: what "Turn all on" changed, for as long as it can
--            be taken back (SettingsPage.lua)
--   goal     the piece of gear he is after, by its number (GearGoal.lua)
--   set      which set of the class's the page Gear shows, role: which role there in the other half (GearPage.lua); prices:
--            what the game's vendors ask for the gear, { honor, the item of the marks, how many } by the item's number;
--            neck: the numbers of the necklaces they have (Prices.lua)
--   tried    what came of the last piece put on the figure, where the game would not (Figure.lua)
--   mended, scored   true once what older versions had got wrong is put right, and the final scores they kept without
--            showing them are in the history (Repairs.lua)
--   people   the guild members and friends who share, as they told it last, by name; called: when he last asked all of them
--            for it (Share.lua)
--   party    his group as it was last seen outside a battleground (Queue.lua)
--   met      those he has queued with, and those of his guild, communities and friends who do not run the addon but have a
--            rank: a list, by their places in it the history has who queued with him (KnownPlayers.lua)
--   yes, no  until his next login, by name: when he said that he wants to group up with one, and true for whom he does not
--            want to be asked about (GroupUp.lua)
--   looking  the battlegrounds he says he is up for, true by their keys, at: since when, leader: whose group he was in as he
--            said it (Queue.lua); up: when each of the others was up for one last, by name, for half an hour: who was is no
--            news again so soon
--   seeks    the same of dungeons and raids, with needs: the roles his group lacks, where he has said so
--            (DungeonGroups.lua); sought: when each of the others was up for one of these last; plays: the roles he plays
--            (Roles.lua)
--   moved    true once what he had chosen before 0.12.0 is the account's (share, card, alerts and angle are what is left)
--   keyed    the attunements and keys whose news is out, by their places in the list (News.lua)
--   told     his own news as it was told the guild, and seen: { ranks: the highest of each season, by when it began as the
--            log knows it ("-" the first), seen: the rank seen last, stand: the level of each battleground's faction, by its
--            number }; lines: what waits for the guild's chat to be free, { the line, the key of its switch } each
--            (News.lua); due: the Legendary steps that are still to be told there, { the challenge's number, the step's }
--            each (Wins.lua)
--   rise     the new rank whose screen is still to come (NewRankPage.lua)
-- What all characters have in common (KinetixPVPForeverDB) is ns.db:
--   profiles the profiles in their order, { name, id, settings } each; last: the one in use last, whose settings the game
--            has; renamed: the name each one that was renamed has now, by the one it had; made: the number the last one made
--            was given (Profiles.lua)
--   off      true by the key of each switch that is turned off (Switches.lua, where the next two are explained as well);
--            quiet: the same by the keys of the battlegrounds, "world", "week", "dungeon" and "raid" he wants no alerts for,
--            hushed: "week" once the last three of these were looked at, true where only the last two were; clubs: by the
--            number of a community, and rest
--   minimal  true where he wants nothing in the window but what it tells; scale: how large it is, as a share of its first
--            size (Window.lua); spot: where the cards come up, if not in the middle of the top (CardSpot.lua); button: false
--            where there is no minimap button, angle: where it stands (MinimapButton.lua)
--   share, card, post, news, wins, emote, silent   the boxes of the versions before 2.1.0, for who goes back to one of them;
--            kept: how this one left them (Switches.lua)
--   shut     what the game does not let the addon do, by a word for it: the game's version that said so (ns.Attempt)
--   fights   the bosses whose numbers were learned as they were fought, by those: { name, map } (Dungeons.lua); hundred:
--            true once the game has told a boss's health out of a hundred (Runs.lua)
--   told     the later version of the addon he was told of last by a card (NewVersion.lua)
--   errors   the addon's own last errors, and version, the one they are of
-- ns.new is true from the first time the addon is loaded on this account until it has said how it is opened (Commands.lua).
ns.On({ "ADDON_LOADED" }, function(_, name)
    if name ~= ADDON then return end
    if type(KinetixPVPForeverChar) ~= "table" then KinetixPVPForeverChar = {} end
    local char = KinetixPVPForeverChar
    for _, key in ipairs({ "log", "done", "seen", "asked", "names", "raw", "marks", "macros", "prices", "neck",
        "profiles", "whose", "hands", "moves", "people", "up", "met", "esteem", "duels", "wild",
        "feats", "runs", "sought" }) do
        if type(char[key]) ~= "table" then char[key] = {} end
    end
    char.folded, char.tab = nil, nil     -- the groups of a list, and the page in view, older versions had
    ns.new = type(KinetixPVPForeverDB) ~= "table" or nil
    if ns.new then KinetixPVPForeverDB = {} end
    if type(KinetixPVPForeverDB.profiles) ~= "table" then KinetixPVPForeverDB.profiles = {} end
    local db = KinetixPVPForeverDB
    if type(db.renamed) ~= "table" then db.renamed = nil end
    if type(db.made) ~= "number" then db.made = nil end
    if type(char.undo) ~= "table" then char.undo = nil end
    if type(char.lost) ~= "string" then char.lost = nil end
    if type(char.called) ~= "number" then char.called = nil end
    local told = char.told
    if type(told) ~= "table" or type(told.seen) ~= "number" or type(told.ranks) ~= "table" then char.told = nil end
    if char.told and type(told.stand) ~= "table" then told.stand = {} end
    if type(char.lines) ~= "table" then char.lines = nil end
    if type(char.due) ~= "table" then char.due = nil end
    char.tell = nil                      -- the lines that waited in a version before 2.1.0
    if type(char.rise) ~= "number" then char.rise = nil end
    if type(char.run) ~= "table" or not char.runs[char.run.n or 0] then char.run = nil end
    if type(char.seeks) ~= "table" or type(char.seeks.at) ~= "number" then char.seeks = nil end
    if type(db.quiet) ~= "table" then db.quiet = {} end
    -- Whoever wanted no alerts at all before there were any for dungeons and raids, or for the week's quest, gets none of
    -- these either.
    if db.hushed ~= "week" then
        local all = true
        for _, key in ipairs(ns.Game.UPS) do all = all and db.quiet[key] == true end
        if all and not db.hushed then db.quiet.dungeon, db.quiet.raid = true, true end
        if all then db.quiet.week = true end
        db.hushed = "week"
    end
    if type(db.clubs) ~= "table" then db.clubs = nil end
    if type(db.shut) ~= "table" then db.shut = nil end
    if type(db.scale) ~= "number" then db.scale = nil end
    local spot = db.spot
    if type(spot) ~= "table" or type(spot[1]) ~= "number" or type(spot[2]) ~= "number" then db.spot = nil end
    if type(db.told) ~= "string" then db.told = nil end
    for _, key in ipairs({ "yes", "no" }) do
        if type(char[key]) ~= "table" then char[key] = nil end
    end
    db.newer = nil                       -- a later version older versions had heard of, which may never have been one
    -- The errors of this version, those before the saved table was there with them.
    if type(db.errors) ~= "table" or db.errors.version ~= ns.VERSION then db.errors = { version = ns.VERSION } end
    for _, its in ipairs(errors) do db.errors[#db.errors + 1] = its end
    errors = db.errors
    if type(db.common) ~= "table" then db.common = {} end
    -- What each character had chosen for himself is chosen for all of them: turned off for one it is off. So is what he has
    -- turned off in a version before 0.12.0 since this one left it with him (moved).
    local moved = type(char.moved) == "table" and char.moved or ns.EMPTY
    if char.alerts == false and moved.alerts ~= false then
        for _, key in ipairs(ns.Game.UPS) do db.quiet[key] = true end
    end
    ns.Switches.Take(db)
    for _, key in ipairs({ "share", "card" }) do
        if char[key] == false and moved[key] ~= false then ns.Switches.Old(db, key) end
    end
    db.angle = db.angle or char.angle
    ns.char, ns.db = char, db
end)

-- A version before 0.12.0 asks each character for them: they are left with him as they are now.
ns.On({ "PLAYER_LOGOUT" }, function()
    local char, db = ns.char, ns.db
    if not char then return end
    ns.Switches.Keep(db)
    char.share, char.card, char.alerts, char.angle = db.share, db.card, false, db.angle
    for _, key in ipairs(ns.Game.FIELDS) do
        if not db.quiet[key] then char.alerts = nil end
    end
    char.moved = { share = char.share, card = char.card, alerts = char.alerts }
end)
