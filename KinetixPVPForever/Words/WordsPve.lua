local _, ns = ...

-- The words for dungeons and raids of all that goes on while the window is closed, as those in Words.lua. The pages' own are
-- in the window's folder (WordsPagesPve.lua).

local W = ns.W

-- A run's figures: on its card, and as they are told.
W.BOSSES = "Bosses"
W.WIPES = "Wipes"
W.XP = "Experience"
W.BEST_TIME = "Best time"
W.METALS = { "g", "s", "c" }
W.COINS = "Coins"
W.LOOTED = "Looted items"
W.MOST_GOLD = "Most gold"
W.MOST_RUN = "Your most gold in one run"
W.BOSS_HEADS = { kills = "Killed", lost = "Wipes", pieces = "For you" }
W.PLUS = "+%d"
W.LEFT_OF_IT = "%d%% left"

-- What each figure of a run is called, over the History's columns too, and what it counts.
W.JOURNAL_HEADS = { bosses = "Bosses", took = "Time", gold = "Gold", deaths = "Deaths", rep = "Rep", loot = "Drops" }
W.JOURNAL_TIPS = { bosses = { "Bosses",
        "How many you killed, and +1 for one that isn't there every time. Green: the last one too, so it's cleared." },
    took = { "Time", "From going in to the last boss, or to when you left." },
    gold = { "Gold", "The coins, and what a vendor gives for everything you looted, sold or not." },
    deaths = { "Deaths", "How often you died." },
    rep = { "Reputation", "What it gave with every faction together." },
    loot = { "Drops", "Rare and epic pieces you got." } }
W.CLEARED = "Cleared"
W.BOSSES_OF = "%s of %s bosses"
W.ONE_BOSS = "1 boss"
W.MANY_BOSSES = "%s bosses"
W.NO_BOSS = "No boss killed"
W.TIME_INSIDE = "Time inside"
W.BEST_RUN = "Your best time"

-- An attunement or a key: how far he is, and where it is from.
W.ATTUNED = "Attuned"
W.KEY_HAD = "You have it"
W.STEPS_OF = "%d of %d steps"
W.KEY_READY = "Ready to turn in"
W.KEY_FROM = { pusillin = "Pusillin carries it", barthilas = "Magistrate Barthilas drops it",
    doan = "In Arcanist Doan's strongbox", qiaga = "Sacred Mallet, from Qiaga the Keeper at the Altar of Zul",
    altar = "Made from it at the top of Jintha'Alor" }
W.KEY_ALL = "Everyone in the group needs it."
W.KEY_ONE = "One in the group is enough."

-- The challenges of this half.
local TOO_LOW = "A dungeon below the level of your group's highest player doesn't count"
local NOT_LOW, FOR_LEVEL = TOO_LOW .. ".", TOO_LOW .. ", nor one with less than half of its bosses killed."
local ALL_WEEK = "At least half of the bosses killed. A raid that takes several evenings counts as one."
W.FEATS.few = { "Dungeons, 3 or fewer", "Different level 60 dungeons, with three players or fewer.",
    "%s level 60 dungeons with 3 or fewer", "A level 60 dungeon with 3 or fewer", rule = FOR_LEVEL }
W.FEATS.solo = { "Dungeons alone", "Different level 60 dungeons you cleared alone.", "%s level 60 dungeons cleared alone",
    "A level 60 dungeon cleared alone", rule = FOR_LEVEL }
W.FEATS.unhurt = { "Deathless dungeons", "Cleared in a row with nobody dying.", "%s deathless dungeons in a row",
    "A dungeon with nobody dying", rule = "The same dungeon counts once a day. " .. FOR_LEVEL }
W.FEATS.wipeless = { "Raids without a wipe", "Raids cleared without a single wipe.", "%s raids cleared without a wipe",
    "A raid cleared without a wipe", rule = ALL_WEEK }
W.FEATS.half = { "Raids at half size", "Raids cleared with half the players or fewer.", "%s raids cleared at half size",
    "A raid cleared at half size", rule = ALL_WEEK }
W.FEATS.standing = { "Bosses, all alive", "Raid bosses killed with nobody dead at the end.",
    "%s raid bosses with everyone alive", "A raid boss with everyone alive" }
W.FEATS.cleared = { "Dungeons cleared", "The last boss killed.", "%s dungeons cleared", rule = NOT_LOW }
W.FEATS.kinds = { "Different dungeons", "Every wing counts by itself.", "%s different dungeons cleared" }
W.FEATS.top = { "Level 60 dungeons", "Blackrock Depths and Spire, Dire Maul, Scholomance and Stratholme.",
    "%s level 60 dungeons cleared", "A level 60 dungeon cleared" }
W.FEATS.flawless = { "Cleared without dying", "Dungeons cleared without a single death of yours.",
    "%s dungeons cleared without dying", "A dungeon cleared without dying", rule = NOT_LOW }
W.FEATS.full = { "Full clears", "Every boss of a dungeon killed in one run.", "%s dungeons with every boss killed",
    "A dungeon with every boss killed", rule = NOT_LOW }
W.FEATS.day = { "Dungeons in a day", "The most different ones you cleared in one day.", "%s different dungeons in one day",
    rule = NOT_LOW }
W.FEATS.bosses = { "Raid bosses killed", "Every kill counts.", "%s raid bosses killed" }
W.FEATS.heads = { "Raid bosses", "How many different ones you killed.", "%s different raid bosses killed" }
W.FEATS.raids = { "Raids cleared", "The last boss killed, in any raid.", "%s raids cleared", "A raid cleared" }
W.FEATS.guildruns = { "Guild runs", "Dungeons and raids cleared in a group with your guild.",
    "%s guild runs cleared", rule = NOT_LOW }
W.FEATS.people = { "Players cleared with", "How many different players cleared a dungeon or raid with you.",
    "Cleared with %s different players", rule = NOT_LOW }
W.FEATS.keys = { "Attunements and keys", "How many of them you have.", "%s attunements and keys", "An attunement or key" }
W.FEATS.epics = { "Epic gear", "In how many places you have worn an epic piece.", "Epic gear in %s places",
    "Epic gear in one place" }
W.FEATS.factions = { "Exalted", "With how many factions at once.", "Exalted with %s factions", "Exalted with a faction" }

-- The groups: what one plays, by the letters of Roles.lua: as what he goes, what a group is short of, and the plain word;
-- the line in the guild's chat; the line over the dungeons, with the roles at its end.
W.ROLES = { T = "tank", H = "healer", D = "damage" }
W.A_ROLE = { T = "a tank", H = "a healer", D = "damage" }
W.OR = "%s or %s"
W.TELL_AS = " as %s"
W.TELL_NEEDS = ". Looking for %s"
W.LATE_RUN = "You're queued for a battleground: the game takes you out of that queue once you join them."
-- The alert: one who goes as something, and a group that is short of somebody.
W.LOOKS_AS = "is up as %s for"
W.NEED_FOR = "need %s for"

-- After a run: the card, the line in the guild's chat (Wins.lua), and the news (News.lua) with its card (Alerts.lua): of a
-- raid cleared for the first time ever, and of an attunement, or a key, by the way it is needed.
W.CLEARED_TIMES = "Cleared %s times"
W.CLEARED_RUN = "Cleared %s"
W.CLEARED_IN = " in %s"
W.CLEARED_SIGN = "^Cleared "
W.GUILD_RUN = "Guild clear"
W.TELL_FIRST = "Cleared %s for the first time!"
W.TELL_KEY, W.TELL_HAS = "Attuned to %s!", "Got the key to %s!"
W.NEWS_FIRST = "cleared for the first time"
W.NEWS_KEY, W.NEWS_HAS = "is attuned to", "has the key to"
