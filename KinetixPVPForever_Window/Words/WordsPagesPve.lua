local _, ns = ...
if not ns.NAME then return end

-- The words of the window's other half, the one for dungeons and raids, as those in WordsPages.lua are for PVP. What its
-- cards and messages say, with the window closed too, is in the other folder (WordsPve.lua).

local W = ns.W

-- The two halves, and what each page is there.
W.SIDES = { pvp = "PVP", pve = "PVE" }
W.SIDE_TIPS = { pvp = "Battlegrounds, World PVP, duels and ranks.", pve = "Dungeons, raids and attunements." }
W.PAGES.attune = "Attunements"
W.PVE_TIPS = { summary = "Every raid and dungeon: what you cleared, and how fast.",
    history = "Every run, day by day.",
    attune = "The keys and attunements, step by step.",
    career = "Your totals in dungeons and raids.",
    challenges = "What there is to reach in PVE, and who of your guild and friends is ahead.",
    people = "Your guild, communities and friends: their gear, raids and attunements.",
    groups = "Who's up for a dungeon or a raid right now.",
    gear = "Your gear, and the next PVE upgrade for every slot.",
    macros = "PVE macros for your class. Drag them onto your bars.",
    settings = "The game's PVE settings, your profiles, and this addon's options." }

-- The Summary: the figures over it, the columns, and what a row tells.
W.RUN_KINDS = { raid = "Raids", done = "Cleared dungeons", now = "Dungeons", past = "Lower levels", ahead = "Higher levels" }
W.RUN_LEFT = "Not cleared yet"
W.RUN_HEADS = { cleared = "Cleared", best = "Best time", gold = "Gold per run", gear = "Upgrades" }
W.RUN_HEAD_TIPS = { cleared = { "Cleared", "How often you killed the last boss." },
    best = { "Best time", "From going in to the last boss, with at least half of the other bosses killed." },
    gold = { "Gold per run", "Your average: the coins, and what a vendor gives for everything you looted, sold or not." },
    gear = { "Upgrades", "Pieces from there that beat what you wear." } }
W.RUN_ALL = { cleared = "Dungeons and raids cleared", bosses = "Bosses killed", deaths = "Deaths inside" }
W.EVER = "By the game's own count."
W.PLAYERS = "Players"
W.AT_LEAST = "from level %d"
W.DEAD = "Dead"
W.ALIVE = "Alive"
W.RESETS = "resets %s"
W.RESETS_ON = "Resets"
W.NOW_IN = "in it now, %s of %s"
W.LAST_IN = "Last there"
W.RUNS = "Runs"
W.AVERAGE_TIME = "Average time"
W.ITEM_LEVEL = "Item level %d"
W.ITEM_LEVEL_TIP = { "Item level", "The average of everything you wear." }
W.WITH_BAGS = "With the best in your bags"
W.TO_LEVEL = "%s to level %d"

-- A dungeon's or raid's own page.
W.KIND_TIPS.run = "Every run in %s."
W.CLEARS = { "clear", "clears" }
W.CLEARS_SO = { "%s clear", "%s clears" }
W.NOT_CLEARED = "Not cleared yet"
W.OF_RUNS = "of %s runs"
W.WEEK_DEAD = "%s of %s this week"
W.BOSS_HEAD_TIPS = { kills = { "Killed", "How often you were there when it died." },
    lost = { "Wipes", "Fights with it that were lost." },
    pieces = { "For you",
        "What it drops for your class and role. In color: better than what you wear. Click one to try it on." } }
W.BETTER = "Upgrade"
W.CLOSEST = "Closest wipe"
W.LAST_KILLED = "Last killed"
W.DEAD_WEEK = "Dead this week"
W.ALIVE_WEEK = "Alive this week"
W.DEAD_NOW = "Dead in this run"
W.SOMETIMES = "Not there every time"
W.RUN_WITH = "Run it with"

-- The page Gear: what one plays, and what counts for that; what stands at his feet; and what a trinket or a relic does,
-- beside those in WordsPages.lua.
W.SPECS = { Tank = "Tank", Healer = "Healer", Damage = "Damage", Shadow = "Shadow", Enhancement = "Enhancement",
    Elemental = "Elemental", Cat = "Cat", Balance = "Balance" }
W.SPEC_TIPS = { Tank = "Upgrades by stamina, armor and defense.",
    Healer = "Upgrades by healing, intellect and mana per 5 seconds.",
    Damage = "Upgrades by weapon damage, strength, hit and crit.",
    Shadow = "Upgrades by spell power, hit and crit.",
    Enhancement = "Upgrades by weapon damage, strength, hit and crit.",
    Elemental = "Upgrades by spell power, hit and crit.",
    Cat = "Upgrades by strength, agility, hit and crit.",
    Balance = "Upgrades by spell power, hit and crit." }
W.NO_SPOIL = "Nothing better from dungeons and raids at your level."
W.GEAR_LEVEL = "item level"
W.NEXT_FROM = "Next upgrade from"
W.BARE = "Not enchanted"
W.BARE_TIP = "What you wear that has no enchantment."
W.SCHOOLS = { [2] = "Fire", [3] = "Nature", [4] = "Frost", [5] = "Shadow", [6] = "Arcane" }
W.RESIST = "%s Resistance"
for id, does in pairs({ [10455] = "Poison cloud on use", [13171] = "Breathes fire on use",
    [13209] = "+78 Attack Power against Undead", [19812] = "+46 Spell Damage against Undead",
    [13213] = "Frees an ally of a disarm",
    [13382] = "Summons a cannon", [13966] = "+620 health on use", [13968] = "+7% spell hit on use",
    [14022] = "Summons three servants", [14023] = "Summons three servants", [15867] = "+27 to all resistances on use",
    [15873] = "+40 Stamina, less physical damage on use", [17744] = "Removes a poison",
    [17774] = "Chance of more of every stat",
    [18354] = "Restores your imp's mana", [18370] = "+20% dodge on use", [18371] = "Restores mana over time",
    [18467] = "+18 Spell Power, twice that against demons", [18471] = "+18 Spell Power, twice that against demons",
    [18469] = "+16 Spirit underground", [18470] = "+16 Spirit in forests and grassland",
    [18472] = "9 mana per 5 sec in haunted places", [20130] = "Heals over time, then Strength",
    [20503] = "Summons a mana spring totem",
    [22268] = "Chance of more Spell Power", [278208] = "+252 healing received on use",
    [278990] = "Chance of shadowflame against demons", [280060] = "+5% dodge on use", [280074] = "+14% speed on use",
    [272440] = "+8% block on use", [22400] = "Purify and Cleanse cost 10% less", [22401] = "Seals last 4 sec longer",
    [23201] = "Judgement heals your party", [272434] = "Swift Judgement 10 sec sooner",
    [279247] = "+15 block value with Holy Shield", [22397] = "Claw and Rake cost 2 less energy",
    [22398] = "Regrowth +5% on a target with Rejuvenation", [23198] = "Maul and Swipe cost 2 less rage",
    [279251] = "Lacerate can reset Primal Bite", [22345] = "Riptide costs 5% less",
    [22395] = "Shocks +2% damage", [23200] = "Water Shield has one more charge",
    [272432] = "Lightning Bolt can trigger Maelstrom Weapon" }) do
    W.DOES[id] = W.DOES[id] or does
end

-- The History: its words at the top, the columns, a run on the stage.
W.RUN_WORDS = { all = "All", raid = "Raids", dungeon = "Dungeons" }
W.RUN_WORD_TIPS = { all = "Every run, day by day.", raid = "Your evenings in raids.", dungeon = "Your dungeon runs." }
W.FASTEST_FIRST = "Click: fastest first"
W.NO_RUNS = "Your dungeon and raid runs will show up here"
W.MANY_CLEARED = "%s cleared"
W.ONLY_HERE = { dungeon = "Only this dungeon", raid = "Only this raid" }
W.ONLY_HERE_TIP = "Show just the runs through %s."
W.WENT_WITH = "With"
W.ITS_PAGE = "Click: its page"
W.NOBODY_RUN = "No one you know is up for it right now"

-- The Attunements: how far he is, its steps, what the thing does, and the others.
W.ONE_STEP = "Not yet"
-- By the number of the dungeon it is told of (Attunements.lua).
W.KEY_DOES = { [838] = "Lets you into Onyxia's Lair.", [837] = "Opens the door to Upper Blackrock Spire.",
    [797] = "Opens the door to Scholomance.", [811] = "Opens the locked doors and gates inside.",
    [1983] = "A way into Dalaran through the sewers.", [814] = "Opens the doors to the west and north wings.",
    [1603] = "Opens the service gate.", [827] = "Opens the Armory and the Cathedral.",
    [808] = "Calls Gahz'rilla at the gong.", [809] = "Opens a portal to the inner part.",
    [839] = "Lets you into Molten Core from Blackrock Depths.", [840] = "Lets you into Blackwing Lair.",
    [841] = "Lets you into Naxxramas." }
W.STEP_STATES = { done = "Done", log = "In your quest log", next = "Open to pick up", later = "After the steps before it" }
W.PROGRESS = "Progress"
W.TO_PAGE = "Click: its page"
W.KEY_PICK = "Click: its steps"
W.ON_IT = "Who else is on it"
W.SAME_STEP = "same step"
W.STEPS_BEHIND = { "1 step behind", "%d steps behind" }
W.STEPS_AHEAD = { "1 step ahead", "%d steps ahead" }
W.HAS_IT = { [true] = "attuned", [false] = "has it" }
W.AT_STEP = "%d of %d"
W.STEPS_SHORT = "%d/%d"
W.ATTUNEMENT = "Attunement: %s"
W.OPEN_RUN = "Click: that run"
W.BOSSES_EVER = "The last bosses by the game's own count, the others by this log."

-- The Career: the raids, the table, and the best in one run.
W.RAID_BOSSES = "of %d raid bosses killed"
W.SO_OFTEN = "%d times"
W.KILLED_ONCE = "Once"
W.DEAD_ONCE = "Killed"
W.A_RUN = "Per run"
W.A_RUN_TIP = "Your average in one run."
W.RUN_ALL_TIP = "Everything you did in dungeons and raids."
W.DEEDS = { entered = "Entered", cleared = "Cleared", bosses = "Bosses killed", wipes = "Wipes", deaths = "Deaths",
    spent = "Time inside", gold = "Gold", loot = "Rare and epic items", xp = "Experience", TANK = "Runs as tank",
    HEALER = "Runs as healer", DAMAGER = "Runs as damage" }
W.DEED_TIPS = { entered = "How often you went into a new one.", cleared = "The last boss killed.",
    bosses = "Every boss you were there for.", wipes = "Boss fights that were lost.", deaths = "Yours alone.",
    spent = "From going in to leaving.", gold = "The coins, and what a vendor gives for everything you looted.",
    loot = "Those you got yourself.", xp = "Everything you earned in there.",
    TANK = "What your role was in the group.", HEALER = "What your role was in the group.",
    DAMAGER = "What your role was in the group." }
local NOT_LOW = " A dungeon below the level of your group's highest player doesn't count."
W.DEED_BEST = { fastest = { "Fastest clear", "From going in to the last boss." .. NOT_LOW },
    gold = { "Gold in one run", "The coins, and what a vendor gives for everything you looted." },
    bosses = { "Bosses in one run", "The most you killed without starting over." .. NOT_LOW },
    loot = { "Items in one run", "Rare and epic pieces you got." },
    day = { "Cleared in a day", "Different dungeons and raids together." .. NOT_LOW },
    streak = { "Deathless streak", "Cleared one after another without dying. The same one counts once a day." .. NOT_LOW },
    xp = { "Experience in one run", "The most you earned in a single run." } }

-- The groups: what one plays, by the letters of Roles.lua, and what a group is short of; the line over the dungeons, with
-- the roles at its end; who is up for what; and the groups of before.
W.ROLE_NAMES = { T = "Tank", H = "Healer", D = "Damage" }
W.I_PLAY = "I play"
W.WE_NEED = "We need"
W.PLAY_TIPS = { on = "Click: not my role any more", off = "Click: one of my roles" }
W.NEED_TIPS = { on = "Click: we have one", off = "Click: we need one" }
W.PLAY_TIP = "Your guild, communities and friends see it next to your name."
W.NEEDS = "Needs %s"
W.ITEM_LEVEL_OF = "%s, item level %d"
W.ITEM_LEVEL_LOW, W.LEVEL_LOW = "item level %d", "level %d"
W.LEVEL_OF = "Level %d %s"
W.RUNNING = "On a run"
W.PLAYS = "Plays"
W.PLAYS_TIP = { "What they say they play.", "What you play. Click your roles under Groups to change it." }
W.PLAYS_AS = "As %s"
W.NEEDS_WORD = "Needs"
W.UP_RUN_TIP = "Click one to show your guild, communities and friends you're up for it. It ends once your group is full or "
    .. "has killed a boss."
W.GROUP_FULL = "Your group is too large for it."
W.LISTED = "Your group is listed for it in the game's group finder."
W.PVE_LIST_TIPS = { now = "Who's up for a dungeon or raid, and who's online", past = "The groups you did dungeons and raids "
    .. "with", players = "Everyone you did a dungeon or raid with" }
W.NO_SEEKERS = "No one is up for a dungeon or raid right now"
W.NO_SEEKERS_HOW = { "Your guild, communities and friends show up here", "as soon as they say what they're up for." }
W.NO_TILES = "The first dungeons are for level %d and up."
W.CLEARS_WITH = { "1 clear with you", "%d clears with you" }
W.RUNS_HEADS = { record = "Cleared", last = "Last run" }
W.RUNS_TIPS = { record = { "Cleared", "Dungeons and raids you cleared together. Sorted by it, the most come first." },
    last = { "Last run", "When you were last in one together." } }
W.NO_ALLIES_HOW = { "Everyone you do a dungeon or raid with from now on", "shows up here, with what you cleared together." }
W.THEIR_RUNS = "Your runs"
W.RUNS_WITH = "Runs together"
W.THEIR_RUNS_TIP = "Click: the runs you did with this group, in History"
W.LAST_RUN = "Last run %s"
W.ALONE_RUNS_TIP = "The dungeons you did alone"
W.GROUPED_RUNS_TIP = "The dungeons and raids you did in a group"
W.HOW_CLEARED = { alone = "Cleared alone", group = "Cleared in a group" }
W.TOGETHER_TIP = "Dungeons and raids you cleared together"
W.INVITE_ALL_RUN_TIP = "Click: invite everyone who's up for the same dungeon or raid as you"
W.WHY.low = "One of you is too low in level for it."
W.WHY.busy = "They're in a battleground right now."

-- The page Guild: its columns, and what else is said of one there.
W.RAIDER_HEADS = { worth = "Item level", bosses = "Bosses", keys = "Attuned", legends = "" }
W.RAIDER_TIPS = { worth = { "Item level", "The average of everything they wear." },
    bosses = { "Raid bosses", "How many different ones they ever killed." },
    keys = { "Attuned", "How many attunements and keys they have." }, legends = W.PEOPLE_TIPS.legend }
W.ATTUNED_TO = "Attunements: %s"
W.BOSSES_KILLED = "Bosses killed"
W.GUILD_RUNS_TIP = "Dungeons and raids you cleared in a group with at least 3 of your guild, more than half of it yours"

-- The macros of dungeons and raids: two groups more, and what is said of what they do.
W.GROUPS.hold, W.GROUPS.lead = "Threat", "Leading"
W.GROUP_TIPS.hold, W.GROUP_TIPS.lead = "Taunts, and what makes enemies let go of you.",
    "Raid marks, ready check and pull timer."
W.MACRO.NEXT_NONE = "targets the nearest enemy if you have no target"
W.MACRO.ASKS_READY = "asks everyone if they're ready"
W.MACRO.STARTS_TIMER = "starts a pull timer of %s seconds"
W.MACRO.STOPS_TIMER = "stops the pull timer"
W.MACRO.UNMARKS_IT = "takes the mark off %s"
W.MACRO.TELLS_GROUP = "and tells your group"
W.MACRO.DOES["Heal the tank"] = "Heals your focus, else whoever your target is hitting, else your target. "
    .. "Make the tank your focus."
W.MACRO.DOES["Charge + Defense"] = "Charge out of combat, and with the next press Defensive Stance."
W.MACRO.DOES["Growl on/off"] = "Turns your pet's Growl on or off: off when someone else tanks."
