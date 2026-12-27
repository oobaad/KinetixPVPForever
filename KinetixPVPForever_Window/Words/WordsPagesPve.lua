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

-- The Summary: its headings, and what a row tells.
W.RUN_KINDS = { raid = "Raids", now = "Dungeons" }
W.GOLD_RUN = "Gold per run"
W.BEST_TIME_TIP = "From going in to the last boss, with at least half of the other bosses killed."
W.EVER = "By the game's own count."
-- A dungeon's page: over the bosses with something better for him, all of those with it, and all there are; how far he is
-- with what lets him in; behind the large figure.
W.WITH_UPGRADES = "Bosses with upgrades"
W.UPGRADES = "Upgrades"
W.ALL_BOSSES = "All %d bosses"
W.STEPS_DONE = { "%d of %d step", "%d of %d steps" }
W.IS_CLEARED = "cleared"
W.SO_GOLD, W.SO_XP, W.SO_BEST = "gold", "XP", "%s, best time"
W.AND_ALSO = "and %s"
W.SO_WIPES = { "wipe", "wipes" }
W.SO_BOSSES, W.SO_CLEARED = { "boss", "bosses" }, { "dungeon cleared", "dungeons cleared" }
W.PLAYERS = "Players"
W.AT_LEAST = "from level %d"
W.RESETS = "resets %s"
W.RESETS_ON = "Resets"
W.LAST_IN = "Last there"
W.RUNS = "Runs"
W.AVERAGE_TIME = "Average time"
W.ITEM_LEVEL = "Item level %d"
W.ITEM_LEVEL_TIP = { "Item level", "The average of everything you wear." }
W.WITH_BAGS = "With the best in your bags"
W.TO_LEVEL = "%s to level %d"

-- A dungeon's or raid's own page.
W.CLEARS_SO = { "%s clear", "%s clears" }
W.OF_RUNS = "of %s runs"
W.WIPES_TIP = { "Wipes", "Fights that were lost." }
W.BETTER = "Upgrade"
W.CLOSEST = "Closest wipe"
W.LAST_KILLED = "Last killed"
W.DEAD_WEEK = "Dead this week"
W.ALIVE_WEEK = "Alive this week"
W.DEAD_NOW = "Dead in this run"
W.SOMETIMES = "Not there every time"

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
W.BARE = "Not enchanted"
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

-- The History: its words at the top, and a run at the left.
W.RUN_WORDS = { all = "All", raid = "Raids", dungeon = "Dungeons" }
W.NO_RUNS = "Your dungeon and raid runs will show up here"
W.WENT_WITH = "With"
W.ITS_PAGE = "Click: its page"

-- The Attunements: how far he is, its steps, what the thing does, and the others.
W.KEYS, W.SO_STEPS = "Attunements and keys", { "step", "steps" }
W.EVERY_STEP, W.ALL_KEYS = "All %d steps", "All attunements"
W.IN_PLACE_NAMED = "in %s"
W.ON_STEP = "On this step"
W.WHO_HAS = "Who has it"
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
W.SAME_STEP = "On the same step"
W.ATTUNEMENT = "Attunement: %s"
W.OPEN_RUN = "Click: that run"
W.BOSSES_EVER = "The last bosses by the game's own count, the others by this log."

-- The Career: the raids, the table, and the best in one run.
W.RAID_BOSSES = "Raid bosses you ever killed"
W.A_RUN = "Per run"
W.A_RUN_TIP = "Your average in one run."
W.THE_BEST_RUN_TIP = "The best there was in one run."
W.DUNGEONS_CLEARED, W.RAIDS_CLEARED = "Dungeons cleared", "Raids cleared"
W.SO_RAID_BOSSES = "raid bosses"
-- What was in one run.
W.IN_A_RUN = { bosses = "Bosses", deaths = "Deaths", wipes = "Wipes", spent = "Time", gold = "Gold", xp = "Experience" }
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
    gold = { "Most gold", "The coins, and what a vendor gives for everything you looted." },
    bosses = { "Most bosses", "The most you killed without starting over." .. NOT_LOW },
    loot = { "Rare and epic items", "Rare and epic pieces you got." },
    day = { "Cleared in a day", "Different dungeons and raids together." .. NOT_LOW },
    streak = { "Deathless streak", "Cleared one after another without dying. The same one counts once a day." .. NOT_LOW },
    xp = { "Most experience", "The most you earned in a single run." } }

-- The groups: what one plays, by the letters of Roles.lua, and what a group is short of; the line over the dungeons, with
-- the roles at its end; who is up for what; and the groups of before.
W.ROLE_NAMES = { T = "Tank", H = "Healer", D = "Damage" }
W.WE_NEED = "We need"
W.PLAY_TIPS = { on = "Click: not my role any more", off = "Click: one of my roles" }
W.NEED_TIPS = { on = "Click: we have one", off = "Click: we need one" }
W.PLAY_TIP = "Your guild, communities and friends see it next to your name."
W.ROLES_LISTED = "You're listed in the game's group finder: these are the roles you ticked there."
W.ITEM_LEVEL_LOW, W.LEVEL_LOW = "item level %d", "level %d"
W.PLAYS = "Plays"
W.NEEDS_WORD = "Needs"
W.GROUP_FULL = "Your group is too large for it."
W.LISTED = "Your group is listed for it in the game's group finder."
W.PVE_LIST_TIPS = { now = "Who's up for a dungeon or raid, and who's online", past = "The groups you did dungeons and raids "
    .. "with", players = "Everyone you did a dungeon or raid with" }
W.NO_SEEKERS = "No one is up for a dungeon or raid right now"
W.NO_SEEKERS_HOW = { "Your guild, communities and friends show up here", "as soon as they say what they're up for." }
W.NO_TILES = "The first dungeons are for level %d and up."
W.ONLINE_CLEARED = "They have cleared it with you before"
W.CLEARS_WITH = { "1 clear with you", "%d clears with you" }
W.LAST_RUN = "Last run"
W.NO_ALLIES_HOW = { "Everyone you do a dungeon or raid with from now on", "shows up here, with what you cleared together." }
W.CLEARED_TOGETHER, W.CLEARED_ALONE = "cleared together", "cleared alone"
W.TRIED_TOGETHER, W.TRIED_ALONE = { "run together", "runs together" }, { "run alone", "runs alone" }
W.SO_CLEARED_MANY = "%s {cleared}"
W.RUNS_TOGETHER = "Your runs together"
W.YOU_PLAY = "You play"
W.THEIR_RUNS_TIP = "Click: the runs you did with this group, in History"
W.ALONE_RUNS_TIP = "The dungeons you did alone"
W.TOGETHER_TIP = "Dungeons and raids you cleared together"
W.INVITE_ALL_RUN_TIP = "Click: invite everyone who's up for the same dungeon or raid as you"
W.WHY.low = "One of you is too low in level for it."
W.WHY.busy = "They're in a battleground right now."

-- The page Guild: what is told of one there.
W.RAIDER_TIPS = { worth = { "Item level", "The average of everything they wear." },
    bosses = { "Raid bosses", "How many different ones they ever killed." } }
W.ATTUNED_TO = "Attunements: %s"
W.SO_RAID, W.SO_KEYS = { "raid boss", "raid bosses" }, { "attunement", "attunements" }
W.SO_CLEARED_WITH = "cleared with you"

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
