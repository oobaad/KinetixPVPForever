local _, ns = ...

-- The words of all that goes on while the window is closed: the cards, the lines for the chat, the names of things. Those
-- the window alone has are in its own folder (WordsPages.lua and beside it), and may be used by its files only. A %s or %d
-- is filled in where they are used.

ns.W = {
    HONOR = "Honor",
    POINTS = "Rank Points",

    -- A day and a time.
    AT_CLOCK = "%s, %s",

    -- The rank, and kills.
    RANK = "Rank %d",
    LEFT_TO = "%s to %s",
    TOP = "Highest rank",
    KILLS = "%s kills",
    ONE_KILL = "1 kill",

    -- What a game or a quest gives, a reputation, and what a click on a card does.
    EACH_HONOR = "%s honor",
    EACH_POINTS = "%s Rank Points",
    REPUTATION = "Reputation",
    OF = "%s of %s",
    CALLED = "Call to Arms",
    SHOW_IT = "Click: show it",

    -- The most there was in one game.
    BEST = { kills = "Best kills", blows = "Best killing blows", damage = "Best damage", healing = "Best healing",
        honor = "Best honor" },

    -- What gives honor or Rank Points besides battlegrounds; what the game has not told the name of. WEEK_ASKS: what each
    -- week of the Field of Honor asks for.
    QUESTS = "Quests",
    WORLD = "World PVP",
    WEEK_TOO = { "is on it too", "are on it too" },
    WEEK_NAME = "Week %d",
    WEEK_LONG = "Field of Honor: Week %d",
    WEEK_ASKS = { "Win 10 duels", "Complete 3 Warsong Gulch battles", "Kill 25 players in Warsong Gulch",
        "Complete 3 Arathi Basin battles", "Kill 25 players in Arathi Basin", "Complete 3 Darkspear Islands battles",
        "Kill 25 players in Darkspear Islands", "Kill 25 players in the Battle Ring", "Kill 200 players in Alterac Valley",
        "Win in each battleground" },
    OTHER = "Other",
    LOOT = "Loot",
    ITEMS = "Items used",
    TRADE = "Trade",
    VENDOR = "Vendors",
    UNKNOWN = "Unknown",
    A_QUEST = "Quest %d",
    ARENA = "Gurubashi Arena",
    RING = "Battle Ring",

    -- A game: where, its score, how long it took, his place on the scoreboard; and what was before the log.
    WHERE = "Where",
    SCORE = "%s–%s",
    ONGOING = "In progress",
    BEFORE = "Before %s",
    GAMES = "Games",
    MINUTES = "%d min",
    HOURS = "%d h %d min",
    ONE_MINUTE = "1 minute",
    IN_MINUTES = "%d minutes",
    PLACED = "%s of %s",
    NTH = { [0] = "th", "st", "nd", "rd" },
    -- Why a game gave none.
    NO_POINTS = "%s gives no Rank Points",
    LIMIT = "Weekly maximum reached: no Rank Points",
    FULL = "You were at the honor cap",

    -- A game told in the chat: "Warsong Gulch: won 3–2, 60 kills, 7 killing blows, 4 deaths, 621 honor".
    SAID = { won = "won", lost = "lost", draw = "draw", left = "left early", over = "finished" },
    BLOWS = "%s killing blows",
    ONE_BLOW = "1 killing blow",
    DEATHS = "%s deaths",
    ONE_DEATH = "1 death",

    -- How many games won are still to go to a rank.
    ONE_WIN = "1 win",
    MANY_WINS = "%s wins",
    -- Where only the week's Call to Arms battleground takes as few: "2 Warsong wins".
    ONE_WIN_IN = "1 %s win",
    WINS_IN = "%s %s wins",

    -- The card after a game, and what the chat says as it is turned on or off (/kpp card).
    TITLES = { won = "Victory", lost = "Defeat", draw = "Draw" },
    OVER = "Finished",
    NO_ROOM = "At cap",
    CARD_ON = "The result card is on.",
    CARD_OFF = "The result card is off. /kpp card turns it on again.",

    -- What a battleground's scoreboard and the game's own statistics count.
    CAREER = { record = "Record", played = "Played", won = "Won", kills = "Kills", blows = "Killing blows",
        deaths = "Deaths", damage = "Damage", healing = "Healing", honor = "Honor",
        flags = "Flags captured", returned = "Flags returned", bases = "Bases assaulted",
        held = "Bases defended", towers = "Towers captured", guarded = "Towers defended" },
    GAINED = "+%s",
    DUELS = "Duels",

    -- The macros, and why one is not made.
    SEARCH_HERE = "Search",
    FULL_MACROS = "Your macro list is full.",
    NO_MACRO = "The game didn't create this macro.",
    IN_FIGHT = "You can't do that in combat.",

    -- The news (News.lua): his own in the guild's chat; another one's on the card (Alerts.lua).
    TELL_RANK = "Reached %s!",
    TELL_BEST = "Reached %s with %s!",
    NEWS = "reached",
    NEWS_BEST = "reached %s with",
    -- The button on such a card; what it says in the guild's chat, and in a whisper.
    GRATS = "Grats",
    GRATS_ALL = "Grats %s!",
    GRATS_YOU = "Grats!",
    EVERYONE = "all",
    GRATS_TIPS = { "Click: whisper \"Grats!\" to them", "Click: whisper \"Grats!\" to each of them" },
    -- A battleground won, in the guild's chat (Wins.lua): by a group of the guild, with its score and how many that group
    -- has won now; so many in a row by himself. By what such a line is known, and the latter from the former. What the first
    -- is called where it is offered.
    WON_FIELD = "Won %s",
    WON_BY = " %s-%s",
    WON_ROW = ", %d in a row",
    WON_ROW_LEGEND = ", a Legendary %d in a row",
    WON_RUN = "Won %d battlegrounds in a row!",
    WON_SIGN = "^Won ",
    WON_NUMBER = "^Won %d",
    GUILD_WIN = "Guild win",
    RANKED = "%s (Rank %d)",
    VERSION_OUT = "Version %s is out",
    YOU_HAVE = "You have %s",
    GET_IT = "Get it",
    GET_IT_TIP = "Click: where to get it",
    -- What the chat says where the window can't be opened, and the red line in a fight.
    WINDOW_LATER = "The window opens after this fight.",
    WINDOW_NEWER = "The addon was updated while you play. Type /reload to finish.",
    WINDOW_OTHER = "The addon is version %s, but its window is %s. Install the addon again, then restart the game.",
    WINDOW_MISSING = "Its folder %s is missing. Install the addon again, then restart the game.",
    -- What the chat says of the profiles, and of the action bars.
    PROFILE_GONE = "The profile %s was deleted on another character. You're in %s now.",
    BARS_STAY = "Your action bars stay as they were.",
    PROFILE_MOVED = "You're in the profile %s: the action bars on your screen are its own.",
    NOT_PLACED = "Profile %s: %s couldn't be put on your action bars.",
    ONE_BUTTON = "1 button",
    BUTTONS = "%d buttons",
    AND_MORE = "%s and %d more",
    BARS_HIDDEN = "The game doesn't let addons change your action bars right now.",
    GOLD = "Gold",
    QUEST = "Quest",

    -- Someone has a later version: which, and the player's own.
    NEWER = "version %s is out, you have %s. Type /kpp to get it.",
    FROM_GUILD = "Guild",
    FROM_FRIEND = "Friend",
    -- Where another player is known from; and where he is.
    IN_FIELD = "In %s",
    -- What a group is listed for in the game's group finder; and how long ago something was.
    LISTED_FOR = "Listed for",
    MINUTES_AGO = "%d min ago",
    HOUR_AGO = "1 hour ago",
    HOURS_AGO = "%d hours ago",
    YESTERDAY = "Yesterday",
    DAYS_AGO = "%d days ago",
    PART = "%s / %s",
    RANK_TITLE = "%d %s",
    -- The challenges, by their keys (Challenges.lua): of each its name, what it counts, a step of it reached, and the first
    -- step where that is said in another way; and what else there is to know of it (rule).
    LEGENDARY = "Legendary",
    FEATS = {
        run = { "Win streak", "Battlegrounds won in a row.", "%s wins in a row" },
        ours = { "Guild win streak", "Battlegrounds won in a row in a group with your guild.",
            "%s wins in a row with the guild" },
        won = { "Battlegrounds won", "All of them together.", "%s battlegrounds won" },
        flags = { "Flags captured", "In Warsong Gulch and Darkspear Islands.", "%s flags captured" },
        bases = { "Bases and towers taken", "Bases in Arathi Basin and Darkspear Islands, towers in Alterac Valley.",
            "%s bases and towers taken" },
        held = { "Defended", "Flags returned, bases and towers defended.", "%s flags and bases defended" },
        blows = { "Killing blows", "Every one you ever landed.", "%s killing blows" },
        kills = { "Honorable kills", "Every one you ever had.", "%s honorable kills" },
        best = { "Killing blows in a game", "The most you had in a single battleground.", "%s killing blows in one game" },
        alive = { "Wins without dying", "Battlegrounds won without a single death.", "%s wins without dying",
            "A win without dying" },
        world = { "World kills", "Honorable kills outside of battlegrounds.", "%s world kills" },
        zones = { "Zones with a kill", "In how many different zones you had one.", "Kills in %s zones" },
        arena = { "Gurubashi Arena kills", "Honorable kills in the arena in Stranglethorn Vale.",
            "%s kills in the Gurubashi Arena" },
        chests = { "Gurubashi chests", "The chest in the Gurubashi Arena, won for yourself.", "%s Gurubashi chests",
            "A Gurubashi chest" },
        helped = { "Calls answered", "How often you went to someone who called for help.", "%s calls for help answered",
            "A call for help answered" },
        duels = { "Duels won", "Every one you ever won.", "%s duels won",
            rule = "A duel against a lower level doesn't count." },
        streak = { "Duel streak", "Won in a row, against your level or higher.", "%s duels won in a row",
            rule = "The same player counts once a day. A duel won against a lower level doesn't count, nor does it end the "
                .. "streak." },
        classes = { "Classes beaten", "In how many different classes you beat someone in a duel.",
            "%s classes beaten in duels", rule = "A duel against a lower level doesn't count." },
        mates = { "Players won with", "How many different players queued and won with you.",
            "Wins with %s different players" },
        guild = { "Guild wins", "Battlegrounds won in a group with your guild.", "%s guild wins" },
        weeks = { "Field of Honor", "Its weekly quests done.", "%s weeks of the Field of Honor",
            "A week of the Field of Honor" },
        rank = { "Rank", "The highest you reached.", "Rank %s" },
        exalted = { "Exalted", "With how many battleground factions.", "Exalted with %s battleground factions",
            "Exalted with a battleground faction" },
        clean = { "Blows without dying", "Killing blows in one battleground without dying once.",
            "%s killing blows without dying", rule = "The most of any battleground you played to its end." },
        most = { "Top of the scoreboard", "Won with the most damage or healing of everyone.",
            "%s wins on top of the scoreboard", "A win on top of the scoreboard" },
        three = { "All three flags", "Warsong games in which you captured all three.", "All three flags in %s games",
            "All three flags in one game" },
        spree = { "World kill streak", "Killing blows without a player killing you.", "%s world kills in a row",
            rule = "Only out in the world, where the killing blow was yours. The same player counts once a day, and one "
                .. "of a lower level doesn't count." },
        whole = { "Full group wins", "Battlegrounds won in a full group of your own.", "%s wins in a full group",
            "A win in a full group", rule = "As many as may queue together: 10 for Warsong Gulch, 15 for Arathi Basin and "
                .. "Darkspear Islands, 5 for Alterac Valley." },
    },
    FEAT_FIELD = "Games won in %s.",
    FEAT_FIELD_WON = "%s wins in %s",
    -- The card for a step of his own, and for the last one of a Milestone; for a Legendary one, his own or another's; that
    -- in the guild's chat, with whom he did it, and by what such a line is known.
    STEP_DONE = "Challenge",
    MILE_DONE = "Milestone",
    STEP_OF = "Step %d of %d",
    NEWS_LEGEND = "Legendary challenge",
    LEGEND_SAY = "Legendary challenge done%s: %s!",
    LEGEND_SIGN = "^Legendary ",

    RUN_OF = "%d wins in a row",
    TODAY = "Today",
    TODAY_AT = "Today, %s",
    YESTERDAY_AT = "Yesterday, %s",

    -- What he looks for, told in the guild's chat (OpenSpots.lua): the plate for it; what for, alone; with whom of the
    -- guild, or how many they are; for how many more there is room, and whom to whisper that.
    TELL = "Tell the guild",
    TELL_TIP = "Click: say this in guild chat",
    TELL_GUILD = { queue = "Queued for %s", look = "Up for %s" },
    TELL_ALONE = ". Anyone else? Whisper me \"inv\".",
    TELL_WITH = " with %s",
    TELL_US = ", %d of us",
    TELL_ROOM = ". Room for %d more",
    TELL_ME = ", whisper me \"inv\"",
    TELL_OTHER = ", whisper %s \"inv\"",
    -- Where the guild's chat is linked with Discord's.
    TELL_FIELD_TIP = "Click: put this in your chat box, Enter sends it",
    AND = "%s and %s",
    -- The levels something takes.
    LEVELS = "Levels",
    LEVEL = "Level",
    FROM_TO = "%d–%d",
    -- The plates that get him together with others: what each does, what it says once it was pressed, and its tooltip.
    MORE_OF = "%d more",
    WAYS_IN = { invite = "Invite", suggest = "Suggest", ask = "Ask to join", pair = "Group up" },
    PRESSED = { invite = "Invited", suggest = "Suggested", ask = "Asked", pair = "Asked" },
    WAY_TIPS = { invite = "Click: invite them to your group", suggest = "Click: suggest them to your group's leader",
        ask = "Click: ask to join them",
        pair = "Click: ask them to group up. If they say yes too, you're in one group." },
    -- What that comes to where he, or his leader, is queued already.
    LATE_OWN = { invite = "You're queued already: to be sure of the same game, you have to leave your queue and queue again "
        .. "once they're in.", suggest = "You're queued already: to be sure of the same game, your leader has to leave the "
        .. "queue and queue again once they're in.",
        pair = "You queue again together then: the game takes no group while one of you is queued alone." },
    -- The same for all of them at once.
    INVITE_ALL = "Invite all",
    INVITE_ALL_OF = "Invite all (%d)",
    THEM_TIPS = { invite = "Click: invite all of them", suggest = "Click: suggest all of them to your group's leader" },
    PARTY_TIP = "A party holds 5. Once it's full, click again: the game asks to make it a raid.",
    -- The alert: its line between the name and the battleground.
    QUEUED_FOR = "queued for",
    LOOKS_FOR = { "is up for", "are up for" },
    WANTS_IN = "asks to join your group",
    -- Two who play alone, or several (GroupUpCards.lua): one of them, and more; those who have said yes already, and how
    -- many of them. Together: who is in his group now, and what comes next.
    ALONE_TOO = { "is playing alone too", "are playing alone too" },
    WANTS_PAIR = { "wants to group up", "want to group up" },
    SOME_WANT = "%s, %d said yes",
    PAIR_TIPS = { "Click: ask them. If they say yes too, you're in one group.",
        "Click: ask all of them. Whoever says yes too is in your group." },
    PAIR_INSIDE = "In a battleground nobody can be asked: they see it once they're out.",
    -- What for, where he is in no queue: he stands where one queues, or has just come out of a battleground.
    AT_POST = "At a battlemaster",
    FOR_NEXT = "For the next battleground",
    IN_NOW = { "is in your group now", "are in your group now" },
    NEXT = { leave = "Leave your queue, then queue together", here = "Queue now as a group",
        go = "Queue as a group at a battlemaster", wait = "%s queues the group", out = "In %s",
        pin = "Pinned on your map" },
    -- One more with the same group: who is in for it, how many of them; on the card after a game, before anyone has said so,
    -- some of them, how many with himself, and all. Who else he knows was in that game.
    ONE_MORE = "One more",
    ONE_MORE_TIP = "Click: tell your group you're in for one more",
    IN_FOR = { "is in for one more", "are in for one more" },
    SO_FAR = "%d of %d so far",
    ALL_IN = "That's everyone",
    ONE_MORE_ASK = "Another one with your group?",
    IN_FOR_MORE = { "%s is in for one more", "%s are in for one more" },
    SO_FAR_MORE = "%d of %d are in for one more",
    ALL_IN_MORE = "Everyone's in for one more",
    WAS_THERE = { "%s was in it too", "%s were in it too" },
    WANT_UP = { "%s wants to group up", "%s want to group up" },
    NEAR_TIPS = { pair = "Click: ask them to group up with you", invite = "Click: invite them to your group",
        suggest = "Click: suggest them to your group's leader" },

    -- Fights out in the world, and help in them (WorldFights.lua, WorldFightCards.lua): the card's last line is the zone.
    FIGHTS_IN = "Fighting in %s",
    FIGHTS = { "is fighting in", "are fighting in" },
    FIGHTING_FOR = "Fighting for",
    -- What calls for help, and the line it writes in the guild's chat; one who calls, on a row and on the card.
    HELP = "Call for help",
    HELP_DONE = "Called",
    HELP_KEY = "Call for help",
    HELP_TIP = "Click: your guild, communities and friends who run KinetixPVPForever get an alert with where you are.",
    HELP_CHAT = { "And in guild chat:", "And in your chat box, Enter sends it:" },
    HELP_AGAIN = "You can call again a minute after the last time.",
    HELP_NOT = "Only out in the world, where someone can hear you: your guild, or anyone you share with.",
    HELP_SAY = "Need help in %s (%d, %d)! Whisper me \"inv\".",
    AT_SPOT = "%s (%d, %d)",
    CALLS_HELP = "calls for help in",
    -- What he can say to that; and who is on his way to him. He himself, killed twice.
    ON_WAY = "On my way",
    ON_WAY_SAID = "On your way",
    ON_WAY_TIP = "Click: a pin on your map shows where they are, and they're told you're coming. If you're in no group, "
        .. "they invite you and you join by yourself.",
    ON_WAY_QUEUED = "You're queued: you keep your place, and decide about their invitation yourself.",
    COMES = { "is on the way to you in", "are on the way to you in" },
    NEED_HELP = "Need help?",
    KILLED_TWICE = "You were killed twice in",

    -- As he zones in (Arrivals.lua): the copy of a dungeon or raid, how many of its bosses are dead, and when he left it;
    -- the game in a battleground.
    ZONED = { new = "New instance", old = "Existing instance", dead = "%d of %d bosses dead", some = "%d bosses dead",
        one = "1 boss dead", both = "%s, you left %s ago", left = "You left %s ago", game = "New game",
        on = "Game in progress", long = "Running for %s" },
    -- Under the game's window for a battleground that is ready (ReadyTime.lua).
    TO_ENTER = { "1 second left to enter", "%d seconds left to enter" },

    -- The minimap button, and the key's name among the game's own.
    DRAG = "Drag to move",
    KEY = "Open or close",
    WELCOME = "Type /kpp or click its minimap button to open it.",
    WELCOME_SHARES = "Your guild, communities and friends who have it too see your progress, gear and what you're up for. "
        .. "You can turn that off in its Settings, under Sharing.",

    -- The place for the cards, while he moves it (CardSpot.lua).
    SPOT = "Cards come up here",
    SPOT_HOW = "Drag this to where you want them.",
    DONE_MOVING = "Done",
    RESET = "Reset",
    -- In the game's own Options (Commands.lua), and what a profile can not be called (Profiles.lua).
    OPTIONS_WORDS = "Everything can be set in the addon's own window. You can also type /kpp settings.",
    OPEN_SETTINGS = "Open settings",
    TAKEN = "There is a profile with that name.",
}
