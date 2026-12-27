local _, ns = ...
if not ns.NAME then return end

-- The words of the window's pages: of the half for PVP, and of what both halves have. A %s or %d is filled in where they are
-- used.

local W = ns.W

-- The pages.
W.PAGES = { summary = "Summary", history = "History", ranks = "Ranks", career = "Career", macros = "Macros",
    challenges = "Challenges", gear = "Gear", groups = "Groups", people = "Guild", settings = "Settings",
    mount = "Mount", dungeons = "All dungeons", look = "Look for a group", world = W.WORLD, quests = W.QUESTS,
    once = "One-time quests", climb = W.POINTS }
W.PAGE_TIPS = { summary = "Where your honor and Rank Points come from.",
    history = "Every game, quest and kill, day by day.", ranks = "What each rank takes and unlocks.",
    career = "Your totals, by the game's own count.",
    challenges = "What there is to reach in PVP, and who of your guild and friends is ahead.",
    macros = "PVP macros for your class. Drag them onto your bars.",
    gear = "Your gear, and the next upgrade for every slot.",
    groups = "Who's up for a battleground or World PVP right now.",
    people = "Your guild, communities and friends: their ranks, kills and gear.",
    settings = "The game's PVP settings, your profiles, and this addon's options.",
    mount = "The mount your character is shown with." }
-- In the lists at the right: what a part of one is called, what stands over its figures, and the words beside a figure;
-- those in braces are small and dim (Pen.lua).
W.FIELDS = "Battlegrounds"
W.FIGURES = { honor = "honor", week = "this week", cleared = "cleared", gold = "gold a run", gear = "upgrades",
    steps = "steps", points = "Rank Points", rep = "rep", best = "best time", run = "a run",
    level = "item level" }
W.OUT_OF = "%s {of} %s"
W.SO_KILLED = { "%s {kill}", "%s {kills}" }
W.SMALL = "{%s}"
-- A battleground's page: what a game won and one lost give; the words behind the share of those won; who is up for it; what
-- he can do there, and once he has said so.
W.GIVES = "What it gives"
W.A_WIN = "A win"
W.A_LOSS = "A loss"
W.SO_WON = "%s won"
W.UP_NOW = "Up for it"
W.UP_NOW_TIP = "Your guild, communities and friends who say so, are in its queue, or in it now"
W.ONLINE_PLAYED = "They have played it with you before"
W.KILLS_SO, W.DEATHS_SO = { "kill", "kills" }, { "death", "deaths" }
W.SO_DAMAGE = "damage a game"
W.BY_QUESTS = "from quests"
W.TO_NEXT = "To %s"
W.WINS_UNTIL = "Wins to %s"
W.ARE_UP = "You're up for it"
W.ARE_UP_TIP = "Click: all you're up for"
W.YOUR_GAMES = { "Your game", "Your %s games" }
W.YOUR_RUNS = { "Your run", "Your %s runs" }
-- World PVP.
W.FIGHTING = "Fighting now"
W.NEAR_YOU = "Near you"
W.FOUGHT = "Where you fought"
W.YOUR_FIGHTS = "Your fights"
W.SO_FOUGHT = "kills and deaths"
W.IN_A_DAY = "most in a day"
W.SPOT_TIP = "Click: where that is"
W.SO_DAYS = { "day there", "days there" }
W.SO_CHESTS = "arena chests"
-- The quests: what each week of the Field of Honor counts, behind the number it asks for; how many weeks, how many quests.
W.WEEK_COUNTS = { "duels won", "battles in Warsong Gulch", "players killed in Warsong Gulch", "battles in Arathi Basin",
    "players killed in Arathi Basin", "battles in Darkspear Islands", "players killed in Darkspear Islands",
    "players killed in the Battle Ring", "players killed in Alterac Valley", "wins, one in each battleground" }
W.WEEK_ALSO = "On week %d too"
W.SO_WEEKS = "%s {of} %s {weeks}"
W.SO_DONE = "%s of %s done"
W.IS_DONE = "done"
W.TURN_IN_TO = "Turn in: %s"
W.OPEN = "Open"
W.NOT_ENTERED = "not entered"
W.TO_ATTUNE = "%s {of} %s {steps to attune}"
W.BOSS_DEAD = "dead"
W.FOR_LEVEL = "level %s"
-- What a place tells under the pointer.
W.KILLS_DEATHS = "Kills and deaths"
W.WEEKLY = "Weekly"
W.ONE_TIMES = "One-time"
W.UPGRADES_FOR = "Upgrades for you"
W.OTHER_WAYS = "In other ways"
-- How many a group is, and what one is short of, after what it is for.
W.SIZES = { "group of %d", "raid of %d" }
W.NEEDS_LOW = "needs"
W.NOW_IN_LOW = "now in %s"
W.NEEDS_HELP = "%s, needs help"
-- What will be on a page that has nothing yet.
W.NOTHING_BY = { history = "Your battlegrounds, duels and PVP quests will show up here",
    career = "Your kills, wins and records will add up here" }
-- Since when a figure counts.
W.SINCE = "Since %s"

-- The figures under the character.
W.LIMIT_IS = "Weekly maximum"
W.HONOR_NOW = "%s honor"
W.AT_CAP = "at cap"
W.AT_CAP_TIP = "You can't earn more until you spend some."
W.HONOR_AVERAGE = "Average honor"
W.POINTS_WEEK = "Rank Points this week"
-- How long he waited in the queue, and how he did alone and with others.
W.USUAL_WAIT = "Average wait"
W.QUEUED_AS = { alone = "Queued alone", group = "Queued in a group" }
-- How a game ended; and that there was none.
W.LOST = "Lost"
W.LEFT = "Left early"
W.MANY_LEFT = "%d left early"
W.UNPLAYED = "Not played"
W.NONE_YET = "None yet"
-- The Call to Arms; and what a click on something leads to.
W.CALLED_TIP = "150 Rank Points a win this week, 35 a loss."
W.TO_GEAR = "Click: your gear"
W.TO_FIELD = "Click: its page"
-- The Summary's figures and a reputation, under the pointer.
W.RAISES = "They raise your rank."
W.HAVE_MARKS = "%s in your bags and the bank."

-- His best and his average in a game, and the most won in a row.
W.YOUR_BEST = "Your best"
W.AVERAGE_IN = "Your average in %s"
W.ROW = "Best win streak"

-- The PVP quests, and the weeks of the Field of Honor.
W.FIELD = "Field of Honor"
W.WEEKS_DONE = "Weeks done"
W.DONE = "Done"
-- A battleground's own page (BattlegroundPage.lua): what a game gives, its rewards, and who is up for it.
W.A_RESULT = { won = "Win", lost = "Loss" }
W.TURN_TIP = "%d of them can be turned in for %s honor."
W.TURN_IN = "Turn in"
W.UP_FOR_IT = "I'm up for it"
W.HERE_WITH_YOU = "%s here with you"
-- The page of World PVP (WorldPvpPage.lua).
W.LAST_THERE = "Last there"
W.NO_PLACES = "No kills or deaths out in the world yet."
W.MOST_KILLS = "Most kills in a day"
W.HELPED = "Calls answered"
W.CHESTS = "Arena chests"
W.CHESTS_TIP = "Trinkets from the chest in the Gurubashi Arena. Twelve of them make the better one."
W.DAYS_THERE = "Days there"
W.DEATHS_SINCE = "Deaths counted since %s."
W.MAP_TIP = "Click: its map, with every kill and death"
W.MAP_OFF_TIP = "Click: all places again"
-- The page of the quests (QuestsPage.lua).
W.AFTER_WEEK = "After week %d"
W.LEGACY = "Legacy Point"
W.LEGACIES = "Legacy Points"
W.LEGACY_TIP = "Weeks 4, 7 and 10 give one each."
W.FROM_WHOM = "From"
W.WEEK_LATER = "What it asks comes from the game's own files and may still change; what it gives isn't known yet."
W.WEEK_LEVEL = "For level 60."
W.ALL_FOUR_TIP = "%d marks of each battleground can be turned in together for %s honor."
W.TURN_INS_NOW = "Turn-ins now"
W.ONE_TIME = "One-time quests"
W.ONCE_DONE = "None left for your level."
W.LOADING = "Loading"
W.ABOUT = "For"
W.IN_LOG = "In your log"

-- The history: what it can show alone, how a game ended and when, the same quest several times in a row, and what was
-- before the log.
W.KINDS = { world = "World PVP", duel = "Duels", quest = "Quests" }
W.COUNTED_SINCE = "Counted since %s."
W.DUEL = "Duel"
W.DUELS_EVER = "All duels"
W.BY_THE_GAME = "By the game's own count."
W.IN_A_ROW = "Won in a row"
W.DUEL_ROW_TIP = "Duels won without a loss in between."
W.DUEL_WITH = "Duel vs %s"
W.AGAINST = "vs %s"
W.RESULTS = { won = "Won %s", lost = "Lost %s", draw = "Draw %s", left = "Left early" }
W.ENDS = { won = "Won", lost = "Lost", draw = "Draw", left = "Left early", over = "Over" }
W.ON_MAP = "On the map"
W.SO_HONOR, W.SO_MARKS, W.SO_BLOWS = { "honor", "honor" }, { "mark", "marks" }, { "killing blow", "killing blows" }
W.SO_DUELS, W.SO_ROW, W.SO_EVER = "won and lost", "won in a row", "all duels"
W.SO_TIMES, W.SO_OFTEN = "times", "%d times"
W.HANDED = "Turned in %s"
W.BEFORE_TIME = "before %s"
W.AFTER = "after %s"
W.BEFORE_TIP = "What you did before this log began, by the game's own count."
W.EARLIER_TIP = "Games from before this log began. The game keeps no honor for them."
W.EARLIER_QUEST_TIP = "Finished before this log began."
-- A day, and a place in the world, under the pointer.
W.TIME_IN = "Time in games"
W.HONOR_FROM = { bg = "Honor from games", quest = "Honor from quests", world = "Honor from World PVP",
    other = "Other honor" }
W.FROM_TILL = "When"
W.SPAN = "%s to %s"
W.HONOR_EACH = "Honor a kill"

-- More of a game.
W.LENGTH = "Length"
W.STAYED = "Left after"
W.UNDER_ONE = "<1 min"
W.IN_QUEUE = "In queue"
W.QUEUED_WITH = "Queued"
W.THEIR_GROUP = "Click: their group, to invite them again"
W.ALONE = "Alone"
W.GROUP_OF = "Group of %d"
W.WITH_THEM = "with %s"
W.WITH_PLACE = "%s, %s"
W.DAMAGE = "Damage"
W.HEALING = "Healing"
W.AND_PLACE = "%s (%s)"
W.MARKS = "Marks"
W.KILL_HONOR = "Honor from kills"
W.NONE = "None"
W.SAY_IT = "Shift-click: write it in the chat"

-- The ranks.
W.UNLOCKS = "Unlocks"
W.IT_UNLOCKS = "{unlocks} %s"
W.STILL_TO_COME = "Still to come"
W.OTHER_RANKS = "Other ranks"
W.REACHED = "Reached"
W.REACHED_ON = "Reached %s"
W.IN_RANK = "Rank Points it takes"
W.SEASON_TOTAL = "Season total"
W.SEASON_ENDS = "Season ends"
W.TO_GO = "To go"
W.GO_WINS = "%s to go, %s"
W.TO_GO_ALONE = "%s to go"
W.OPENS_AT = "Opens %s"
W.MANY_ARMS = "%d weapons"
W.SOME_MORE = "+%d"
W.WINS = "Wins"
-- How many wins the ranks to come take, and when each opens.
W.WINS_AT = "%s in %s"
W.WINS_EACH = "%s, %s each"
W.CALLED_AT = "%s, Call to Arms"
W.OPENS = "Opens"
W.OPENS_ON = "opens %s"
-- What the hover of one of them tells.
W.MANY_GAMES = "%s games"
W.ONE_GAME = "1 game"
W.NOT_NOW = "Past this week's maximum"
-- His Rank Points, and where they came from.
W.YOUR_POINTS = "Your Rank Points"
W.CAME_FROM = "Where they came from"
W.GIVES_NONE = "gives none"
W.BEFORE_ADDON = "Before the addon"

-- The Career: all he ever did, by the game's own count, in all, in a game and at best.
W.ALL = "All"
W.IN_ALL = "Total"
W.IN_ALL_TIP = "Everything you did there."
W.WIN_STREAK = "Win streak"
W.THE_BEST, W.THE_BEST_TIP = "Best", "The most you had in one game."
W.LAST_SO = "last %d"
W.RANK_UP = "New rank"
W.A_GAME = "Per game"
W.A_GAME_TIP = "Your average in one game."
W.REST_LOST = "Every game you didn't win counts as lost."
W.WORLD_TIP = "Kills outside of battlegrounds."

-- The macros: what they are for, the two lists of them and what is looked for, how one comes to the action bar, and why
-- one does not.
W.GROUPS = { reach = "Gap closer", hit = "Offensive", live = "Defensive", stop = "Crowd control", team = "Support",
    items = "Items", aim = "Targeting", other = "Other" }
W.GROUP_TIPS = { reach = "Gets you to your target.", hit = "Deals damage.", live = "Keeps you alive.",
    stop = "Stuns, slows, fears and interrupts.", team = "Heals and helps others.",
    items = "Trinkets, potions and bandages.", aim = "Who you target, and your focus.",
    other = "Everything else." }
W.BASIC = "Basic"
W.BASIC_TIP = "One macro for each of your abilities, and the essentials."
W.ADVANCED = "Advanced"
W.ADVANCED_TIP = "Focus and mouseover macros, and several abilities on one key."
W.SEARCH = "Search all macros"
W.SEARCH_TIP = "By name, or by what an ability does: stun, slow, heal."
W.NOT_FOUND = "Nothing found"
W.UNLEARNED = "Not learned yet"
W.FROM_LEVEL = "From level %d"
W.ON_KEY = "On your bar, %s"
W.ON_BAR = "On your bar"
W.IN_LIST = "In your macro list"
W.DRAG_IT = "Drag it onto your bars"
W.NO_KEY = "no key"
-- Whether they start the weapon swinging, and the weapons in them.
W.ATTACK = "/startattack"
W.ATTACK_TIP = "Every damaging ability also starts your auto attack, even when the ability itself can't go off."
W.WEAPONS = "Weapons"
W.WEAPONS_TIP = "Your macros that equip a shield or another weapon use these."
W.ANOTHER = "Click: the next one in your bags"
-- All of them onto the bars, the question before that, and everything as it was.
W.SWAP = "Replace all"
W.SWAP_TIP = "Puts these macros in place of the abilities on your bars. It asks first, and Undo puts everything back."
W.ASK = "Replace %d abilities with macros?"
W.ASK_ONE = "Replace 1 ability with its macro?"
W.ASK_NOTE = "Your keys stay the same. Undo puts everything back."
W.ROOM = "Uses %d of your %d free macro slots."
W.ROOM_ALL = "Uses your last %d free macro slots, plus %d general."
W.ROOM_LAST = "Uses your last free macro slot, plus %d general."
W.ROOM_GENERAL = "Uses %d of %d free general macro slots."
W.CANCEL = "Cancel"
W.UNDO = "Undo"

-- The mount: whose they are, and how he is seen with the one picked.
W.YOURS = "Collected"
W.YOURS_MOUNTS = "Click one to see your character with it."
W.TO_EARN = "Not collected"
W.TO_EARN_MOUNTS = "PVP mounts you can still get. Click one to try it."
W.WAYS = { foot = "On foot", beside = "Beside", ride = "Mounted" }
W.WAY_TIPS_MOUNT = { foot = "Your character without a mount.", beside = "The mount stands next to your character.",
    ride = "Your character sits on it." }

-- What there is to know of this addon itself: the text for who reports a problem (Report.lua), and its versions.
W.REPORT = "Report a problem"
W.REPORT_TIP = "A text to copy and send: your version, class, level, screen, options, the addon's own errors and your "
    .. "last games. No names."
W.REPORT_NOTE = "Press %s+C to copy it. Send it with a few words on what went wrong."
W.CLOSE = "Close"
W.VERSION = "Version %s"
W.VERSION_TIP = "An addon can't look it up. Once two others you share with have a newer one, the menu at the top says so."
W.IS_OUT = "%s is out"
W.GET_VERSION = "Get version %s"
W.GET_NOTE = "Press %s+C to copy it, or update in your addon app."
-- What could not be put back onto the action bars.
W.NOT_YET = "Your action bars aren't ready yet."
W.NOT_BACK_ONE = "One ability couldn't be put back."
W.NOT_BACK = "%d abilities couldn't be put back."

-- The gear: the places around him, the two sets and what so many of their pieces give, what is tried on, and all else.
W.PLACES = { head = "Head", neck = "Neck", shoulders = "Shoulders", cloak = "Cloak", chest = "Chest", wrist = "Wrist",
    main = "Main hand", off = "Off hand", ranged = "Ranged", hands = "Hands", waist = "Waist", legs = "Legs",
    feet = "Feet", ring = "Ring", trinket = "Trinket" }
-- What stands there in place of that where it depends on what he holds.
W.PLACE = { twohand = "Two-hand", onehand = "Main hand", offhand = "Off hand", shield = "Off hand",
    held = "Off hand", relic = "Relic" }
W.NEXT_STEP = "Next upgrade"
W.NO_STEP = "Nothing better for PVP at your level."
W.PLACE_TIP = "Click: every upgrade for this slot"
W.BUYS_TIP = "Click: all gear honor buys"
W.ROLE_TIP = "Set and upgrades for %s"
W.SETS = { Shadow = "Shadow", Healing = "Healing", Holy = "Holy", Retribution = "Retribution", Enhancement = "Enhancement",
    Elemental = "Elemental", Restoration = "Restoration", Feral = "Feral", Balance = "Balance" }
W.SO_MANY = "(%d)"
-- By the numbers of the game's abilities.
W.BONUS = { [14049] = "+40 Attack Power", [14384] = "+20 Agility", [14047] = "+23 Spell Power", [467550] = "+44 Healing",
    [14467] = "+20 Stamina", [22738] = "Intercept cooldown -5 sec", [23158] = "Concussive Shot cooldown -1 sec",
    [23025] = "Blink cooldown -1.5 sec", [23047] = "Immolate cast time -0.2 sec", [23048] = "Gouge cooldown -1 sec",
    [23044] = "Psychic Scream duration +1 sec", [23302] = "Hammer of Justice cooldown -10 sec",
    [22804] = "Shocks +2% crit", [23218] = "+15% movement speed in your forms" }
W.RARE_SET = "Rare set"
W.EPIC_SET = "Epic set"
W.RARE_OF = "rare set"
W.EPIC_OF = "epic set"
W.TRY_TIP = "Click: try it on"
W.OFF_TIP = "Click: take it off"
W.TAKE_OFF = "Take off"
W.TAKE_OFF_TIP = "Your character wears your own gear again."
W.ACCESSORIES = "Accessories"
-- One place's own view: what he wears there, what a piece gives, and what it takes.
W.WORN = "Equipped"
W.HIS = "Owned"
-- Where the pieces beside those of PVP come from, by what Upgrades.lua calls it, and who has them there where that is no
-- one by name; a quest; what the vendor in Booty Bay takes; and what a raid's token is, and who trades it.
W.FROM = { brd = "Blackrock Depths", lbrs = "Lower Blackrock Spire", ubrs = "Upper Blackrock Spire", st = "Sunken Temple",
    dme = "Dire Maul East", dmw = "Dire Maul West", dmn = "Dire Maul North", dm = "Dire Maul", scholo = "Scholomance",
    strat = "Stratholme", blackmaw = "Blackmaw Hold", shaper = "Shaper's Terrace", mara = "Maraudon",
    alcaz = "Alcaz Prison", zf = "Zul'Farrak", barrow = "Barrow Deeps", hyjal = "Hyjal Summit", onyxia = "Onyxia's Lair",
    booty = "Booty Bay", watchers = "The Watchers", made = "Crafted", sm = "Scarlet Monastery",
    brs = "Blackrock Spire" }
W.DROPS = { trash = "Trash drop", tribute = "Gordok Tribute", other = "Other drops", several = "Several bosses" }
W.QUEST_OF = "Quest: %s"
W.REALS = "%s Reals"
W.TOKEN = "Token"
W.TRADED = "Traded by"
W.STATS = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = "DPS", ITEM_MOD_CRIT_RATING_SHORT = "Crit",
    ITEM_MOD_MANA_REGENERATION_SHORT = "Mana per 5 sec", ITEM_MOD_EXTRA_ARMOR_SHORT = "Armor",
    ITEM_MOD_SPELL_HEALING_DONE_SHORT = "Healing", ITEM_MOD_HEALTH_REGENERATION_SHORT = "Health per 5 sec" }
-- The same where there is little room, as players write them.
W.STATS_SHORT = { ITEM_MOD_STRENGTH_SHORT = "Str", ITEM_MOD_AGILITY_SHORT = "Agi", ITEM_MOD_STAMINA_SHORT = "Sta",
    ITEM_MOD_INTELLECT_SHORT = "Int", ITEM_MOD_SPIRIT_SHORT = "Spi", ITEM_MOD_ATTACK_POWER_SHORT = "AP",
    ITEM_MOD_SPELL_POWER_SHORT = "SP", ITEM_MOD_MANA_REGENERATION_SHORT = "mp5", ITEM_MOD_HEALTH_REGENERATION_SHORT = "hp5",
    ITEM_MOD_DEFENSE_SKILL_RATING_SHORT = "Def", ITEM_MOD_SPELL_HEALING_DONE_SHORT = "Heal",
    ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = "Spell Dmg", ITEM_MOD_SPELL_PENETRATION_SHORT = "Piercing" }
-- Over all that a piece gives more and less than what he wears.
W.COMPARED = "Compared with what you wear"
-- What a trinket or a relic does, by its number, as its figures do not tell that.
W.FREES = "Breaks crowd control"
W.DOES = {
    [11810] = "Chance to take less damage", [11815] = "Chance of an extra attack", [11819] = "Restores mana",
    [11832] = "Cheaper spells on use", [12930] = "+15 Spell Power", [13515] = "Stuns the target",
    [13965] = "More crit against a target", [18537] = "+30 Attack Power, disarms an attacker",
    [18706] = "Less damage taken in the arena", [19024] = "Damage shield", [19287] = "Chance to heal you",
    [19288] = "Chance of more Spirit", [19289] = "Chance of lightning damage", [19290] = "Chance to resurrect you",
    [20071] = "Shield against physical damage", [20072] = "Shield against physical damage",
    [22321] = "Chance of fire damage", [272437] = "Damage shield", [272438] = "+5% Crit on use",
    [272439] = "+72 Spirit on use", [276744] = "Summons a whelp", [278304] = "Chance of extra damage",
    [278939] = "Negates a knockback", [280065] = "Heals you and an ally", [286556] = "Slows nearby enemies",
    [272428] = "More rage from Enrage", [272429] = "Swiftmend sooner", [272430] = "Longer Insect Swarm",
    [272431] = "Cheaper Healing Wave", [272433] = "Longer Flame Shock", [272435] = "More Judgement damage",
    [272436] = "Cheaper Holy Light", [279248] = "More crit with Holy Shock",
    [279249] = "More crit with Lesser Healing Wave", [279250] = "Swiftmend sooner",
}
W.TAKES = "Needs the rare piece and its seal"
W.TO_GET = "For the missing pieces"
W.TO_GET_ALL = "For the missing pieces, the rare ones with them"
W.AT_LEVEL = "Level %d"
W.LAST_ARMS = "Rank %d weapons"
W.MARKS_OF = "%s marks"
W.A_RANK = "Rank"
W.STANDS = "%s, %s"
W.CHEST = "Arena chest"

-- His goal: a piece of gear, and what he still lacks for it.
W.GOAL = "Goal"
W.SET_GOAL = "Set as goal"
W.SET_GOAL_TIP = "What you still need for it stays in view under your character."
W.NO_GOAL = "Remove goal"
W.YOUR_GOAL = "Your goal"
W.CAN_NOW = "You can buy it now"

-- The page Guild: what is told of one there, under the pointer.
W.PEOPLE_TIPS = { kills = { "Kills", "All they ever had, by the game's own count." },
    legend = { "Legendary", "In how many challenges they've reached the hardest steps." } }
W.THIS_WEEK = "This week"
-- Whether one is there now: himself, in a queue, in a battleground, and for how long; else when he was seen last.
W.YOU = "You"
W.QUEUED = "Queued"
W.QUEUED_SO = "Queued %s"
W.PLAYING = "In battle"
W.PLAYING_SO = "In battle %s"
W.SORT_TIP = "Click: sort by it"
W.SEEN = "Last seen"
-- Of one who does not run the addon: when he was seen as it says.
W.AS_OF = "As of"
-- Behind the games won and lost with one, and with groups of the guild.
W.WITH_HIM = "with you"
W.GUILD_GAMES = "With the guild"
W.MENU_TIP = "Right-click: whisper or invite"
-- The buttons that get him hold of another player (ContactButtons.lua).
W.WHISPER = "Whisper"
W.WHISPER_TIP = "Click: write to them"
W.FRIEND = "+ Friend"
W.FRIEND_ADDED = "Added"
W.FRIEND_TIP = "Click: add them to your friends. From then on you see when they're online."
W.STRANGER_TIP = "The game doesn't tell if they're online. An invitation finds out."
-- A group from before: what a click on its games does.
W.THEIR_GAMES_TIP = "Click: the games you played with this group, in History"
-- Why someone else stands on the stage for him.
W.STAND_INS = { gear = "The figure is a stand-in: their gear isn't known yet.", sex = "The figure is a stand-in: "
    .. "in their own gear the game only shows others of your character's sex." }
-- The page Challenges: its two lists, and the Legendary steps. The names of the challenges are in Words.lua (FEATS).
W.FEAT_PARTS = { hard = "Challenges", quiet = "Milestones" }
W.FEAT_PART_TIPS = { hard = "The hard ones. From a certain step on they are Legendary.",
    quiet = "Everything that adds up as you play, step by step." }
W.LEGENDARY_TIP = "The hardest steps. Everyone in your guild, communities and friends list who runs KinetixPVPForever "
    .. "hears when you reach one, and your guild chat does too."
W.LEGENDARY_NEXT = "Next step, Legendary"
-- What is left to the next step, and all of them; a step reached when nobody counted; the others under him.
W.A_STEP = "Next step"
W.ALL_STEPS = "Every step reached"
W.RIGHT_NOW = "%s right now"
W.BEFORE_COUNT = "Reached before the log began"

-- The lists of the page Guild, and who is in them; what else is said of one there.
W.CIRCLES = { guild = "Guild", club = "Communities", friend = "Friends" }
W.CIRCLE_TIPS = { pvp = "Everyone who runs KinetixPVPForever, and everyone else whose rank you've seen.",
    pve = "Everyone who runs KinetixPVPForever." }
W.ONLINE = "Online"
W.TO_RANK = "to %s"
W.BY_RANK_TIP = "Click: sort by rank"
W.NOBODY = "No one here yet"
W.NOBODY_HOW = { "Your guild, communities and friends who run KinetixPVPForever",
    "show up here once you've both been online." }
-- Under the empty list of the page Guild, or Groups, while he is in a battleground.
W.DEAF = "Nothing can be shared inside a battleground"
W.DEAF_HOW = { "Others show up here a few seconds after you leave." }

-- What a macro does (MacroWords.lua): on whom an ability goes, and what a command is about; when; what is done before;
-- and by a macro's name the lines of those whose text does not tell it.
W.MACRO = {
    WHOM = { focus = "on your focus, else your target", point = "on your mouseover, else your target",
        friend = "on your mouseover, else your target, else you", self = "on yourself", ground = "at your cursor" },
    AIM = { focus = "your focus, else your target", point = "your mouseover, else your target", only = "your focus",
        target = "your target" },
    WHEN = { combat = "in combat", nocombat = "out of combat", stealth = "in stealth", nostealth = "out of stealth",
        worn = "with a shield", noworn = "without a shield", swimming = "in water", indoors = "indoors",
        pet = "with your pet out", nopet = "without a pet" },
    ELSE = "else %s",
    THEN = "%s, then %s",
    AUTO_ATTACK = "auto attack",
    YOUR_TRINKET = "your trinket",
    TRINKETS = { ["13"] = "your top trinket", ["14"] = "your bottom trinket" },
    USES = "uses %s",
    MAIN_HAND = "%s on your main hand",
    OFF_HAND = "Right-click: off hand.",
    RIGHT_STANCE = "goes to the right stance",
    GOES_TO = "goes to %s",
    LEAVES = "leaves %s",
    LEAVES_FORM = "leaves your form",
    SHIELD_ON = "puts your shield on",
    STOPS_CAST = "stops your cast",
    STOPS_ATTACK = "stops your attack",
    DROPS = "drops %s",
    OFF_MOUNT = "gets you off your mount",
    PET_BACK = "calls your pet back",
    PET_SENT = "sends your pet at %s",
    NEAREST = "targets the nearest enemy player",
    NEAREST_NONE = "targets the nearest enemy player if you have no target",
    SETS_FOCUS = "sets your focus: %s",
    CLEARS_FOCUS = "clears your focus",
    ASSISTS = "takes the target of %s",
    MARKS_IT = "puts %s on %s",
    MARKS = { ["8"] = "the skull", ["7"] = "the cross", ["5"] = "the moon" },
    RANKS_UP = "A higher rank of %s with each press",
    IN_TURN = "%s, and with the next press %s",
    NOT_SHORT = "Pressing it again doesn't cut it short.",
    NOT_OFF = "Pressing it again doesn't turn it off.",
    DOES = {
        ["Sweep+Whirlwind"] = "Sweeping Strikes in Battle Stance, then goes to Berserker Stance for Whirlwind.",
        ["Cancel Heroic"] = "Takes back a Heroic Strike or Cleave that waits for your next swing.",
        ["Shield swap"] = "Switches between your two-hander and your one-hander with a shield.",
        ["Healthstone"] = "Uses the best healthstone you carry.",
        ["Last Stand+Stone"] = "Last Stand and the best healthstone you carry.",
        ["Stone + potion"] = "Your best healthstone and a healing potion.",
        ["Mana gem"] = "Uses the best mana gem you carry.",
        ["Mount"] = "Gets you on your mount, and off it again.",
        ["Drop the flag"] = "Drops the flag you're carrying.",
        ["Pet guard"] = "Your pet stays where it is and fights only what attacks you.",
        ["Pet dash"] = "Sends your pet at your mouseover, else your target, with Dash or Dive.",
        ["Mend Pet"] = "Mends your pet, calls it if it's away, revives it if it's dead.",
        ["Break snares"] = "Shifts you into the same form again, which breaks roots and slows.",
        ["Prowl"] = "Goes to Cat Form, and with the next press into Prowl.",
    },
}

-- The groups. How he stands, alone or with others where he looks for a group; how long he has waited, and how long he does
-- as a rule.
W.IS_NOW = { queue = "In queue", inside = "In battle" }
W.LOOKING = { "Looking for group", "Looking for more" }
W.USUALLY = "%s, you usually wait %s"
W.UP_WORLD = "Hunting, or helping out, anywhere in the world."
-- Where his alerts are off.
W.QUIET = "Alerts off"
W.QUIET_TIP = "Click: your settings"
W.YOUR_GROUP = "Your group"
-- What comes of the line he can say in the guild's chat (OpenSpots.lua).
W.TELL_INV = "Whoever whispers you \"inv\" in the next 15 minutes shows up here with an Invite button."
-- A battleground there: how long he waits, the levels it takes, how many can queue together, what a click does.
W.WAITED = "Time in queue"
W.USUAL = "Average wait"
W.TOGETHER = "Largest group"
W.LOOK_TIP = "Click: show your guild, communities and friends you're up for it"
W.LOOK_OFF_TIP = "Click: not up for it any more"
W.SHARES_NOTHING = "You're not sharing this, so no one would see it. Turn that on in Settings."
W.SHARE_FIRST = "Turn on sharing"
-- How many are online besides those in the list; the page where he says what he is up for: before anything is picked, over
-- what is no battleground, and what the button to it tells; that he is up for it already.
W.MORE_ONLINE, W.MANY_ONLINE = "%d more online", "%d online"
W.LOOK_PICK = "Pick what you want to do"
W.LOOK_WORLD = "World PVP and quests"
W.LOOK_PAGE_TIP = "Click: show your guild, communities and friends what you're up for"
-- The page's three lists; when one of the last two was last there.
W.LISTS = { now = "Now", past = "Past groups", players = "Players" }
W.LIST_TIPS = { now = "Who's up for a battleground, and who's online", past = "The groups you've queued with, and how you "
    .. "did together", players = "Everyone you've queued with, and how you did together" }
W.LAST_GAME = "Last game"
-- A group from before, or how he does alone: behind the large figure, the way to those games, and who was in it.
W.SO_TOGETHER, W.SO_ALONE = "together", "alone"
W.GAMES_TOGETHER = "Your games together"
W.AND_YOU = "%s and you"
W.NAMES_MORE = "%s {and %d more}"
W.NO_PAST = { past = "No groups yet", players = "No players yet" }
W.NO_PAST_HOW = { "Everyone you queue with from now on shows up here,", "with your record together." }
-- One's record with the player: in all, or in the one battleground there was; as a tooltip has it; one's games by
-- himself; and whoever heals.
W.WITH_YOU = "Together"
W.WITH_YOU_TIP = "Battlegrounds you won and lost together"
W.ALONE_TIP = "The battlegrounds you queued for alone"
W.HEALER = "Healer"
W.ROLE = "Role"
-- The button of a group from before: for how many of them.
W.WAYS_SOME = { invite = "Invite %d", suggest = "Suggest %d" }
-- One who asks to join.
W.ASKS_IN = "Asks to join"
W.ASKS_TIP = "They want to join your group."
-- A group: who is in it, and what for.
W.WITH = "With"
W.WHO = "Who"
W.FOR = "Playing for"
-- What an invitation comes to where the other one is queued already, alone or with his group.
W.LATE_TIPS = { "They're queued already: to be sure of the same game, they have to leave their queue and queue again once "
    .. "you're in.", "They're queued already: to be sure of the same game, their leader has to leave the queue and "
    .. "queue again once you're in." }
-- All who are up for what he is, invited at once; why there is nothing to click; and that there is nobody.
W.INVITE_ALL_TIP = "Click: invite everyone who's up for the same battleground as you"
W.WHY = { inside = "You're in a battleground.", range = "They're in another level bracket.", full = "The group is full.",
    own = "Your group is full.", both = "You're both in a group." }
W.NO_GROUPS = "No one else is up for anything right now"
W.NO_GROUPS_HOW = { "Your guild, communities and friends show up here", "as soon as they queue or look for more." }

-- What calls for help, and the line it writes in the guild's chat; one who calls, on a row and on the card.
W.HELP_IN = "Needs help in %s"
