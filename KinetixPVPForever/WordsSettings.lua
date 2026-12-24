local _, ns = ...

-- The words of the page Settings: its three parts, the addon's own switches (Switches.lua), the game's settings
-- (Options.lua) and the profiles (Profiles.lua). One line under a switch has at most 48 letters. find: other words it is
-- found by, besides its name, its line and its group's.

local W = ns.W

W.SETTINGS = { addon = "Addon", game = "Game", profiles = "Profiles" }
W.SETTINGS_TIPS = { addon = "What KinetixPVPForever does, the same for all your characters.",
    game = "The game's own settings that help in PVP, dungeons and raids. Your profile keeps them.",
    profiles = "Game settings and action bars to switch between." }
W.GROUP_OFF, W.GROUP_ON = "Click: turn all of it off", "Click: turn it on again"

-- What is found, or not.
W.SEARCH_ALL = "Search all settings"
W.SEARCH_ALL_TIP = "By name, or by what they do: sound, card, invite."
W.SEARCHED = "Search"
W.SEARCHED_TIP = "Through Addon, Game and Profiles. The word at the right end tells where a setting is: click it to go "
    .. "there."
W.NO_SETTING = "Nothing found. Try: sound, card, minimap"
W.GO_THERE = "Click: go there"
W.IN_GAME = "Game: %s"

-- All of them as they came.
W.DEFAULTS = "Defaults"
W.DEFAULTS_TIP = "Puts everything here back to how it came. It asks first."
W.DEFAULTS_ASK, W.DEFAULTS_ASK_ONE = "Put %d settings back?", "Put 1 setting back?"
W.DEFAULTS_NOTE = "As they were when you first had the addon."
W.PUT_BACK = "Put back"
W.MORE_OF_THEM = "and %d more"

-- The groups of the addon's own: each one's name, and what it is about.
W.SWITCH_GROUPS = {
    window = { "Window", "How this window looks, where things stand on your screen, and the button on your minimap." },
    pages = { "Pages", "What stands in the menu at the top. A page you turn off is only out of sight: nothing in it gets "
        .. "lost. "
        .. "Summary and Settings always stay." },
    after = { "After a game", "What comes up as you leave a battleground, dungeon or raid." },
    calls = { "Finding a group", "A card at the top of your screen when someone of your guild, communities or friends is up "
        .. "for something. Never in combat or in a battleground." },
    fights = { "World PVP", "A card for fights out in the world. Never in combat or in a battleground." },
    news = { "News", "A card when someone of your guild, communities or friends reaches something. One click says Grats." },
    own = { "Your progress", "A card when you reach something yourself, and when a new version is out." },
    sound = { "Sounds", "The game's own sounds, as loud as you have your sound effects." },
    chat = { "Guild chat",
        "One line in your name, for all of the guild. When several of you do something together, only one "
        .. "of you posts it." },
    share = { "Sharing", "What others who run this addon see of you: always your name, class, race and level, and what is "
        .. "ticked here. None of it ever goes into chat." },
    auto = { "Automatic", "What it does for you without another click." },
    log = { "Tracking", "What it writes down from now on. Honor, ranks and battlegrounds always are." },
    about = { "About", "Which version you have, and what to do when something is wrong." },
}
-- The small words over some of their switches.
W.SWITCH_PARTS = { up = "When someone is up for", yours = "When it's about your group", with = "With",
    seen = "What they see" }

-- A switch: its name, the line under it, and tip, what more there is to say of it. A battleground and a community have
-- their own names; of the lines for the guild's chat stands the very one that is posted (Settings.lua).
W.SWITCHES = {
    size = { "Window size", find = "scale big small" },
    middle = { "Window position", "Drag it anywhere. This brings it back", find = "move place reset middle" },
    place = { "Card position", "Where results and alerts come up", find = "popup alert move anchor" },
    minimal = { "Minimal view", "Plain lists: no characters, no paintings", find = "simple light fast models",
        tip = "No characters, no mounts, no paintings and no screen for a new rank: only what there is to read." },
    react = { "Opening emote", "Your character cheers or mourns your last game", find = "animation" },
    badge = { "Numbers in the menu", "How many groups there are, next to Groups", find = "count" },
    numbers = { "Numbers on the Summary", "How many are up for each place, on its picture", find = "count badge groups" },
    button = { "Minimap button", "Without it, type /kpp to open the window", find = "icon" },
    count = { "Number on the button", "How many groups there are right now", find = "minimap" },

    ["page:pvp"] = { "PVP", "The whole half: battlegrounds, World PVP, ranks", find = "tab menu hide" },
    ["page:pve"] = { "PVE", "The whole half: dungeons, raids, attunements", find = "tab menu hide" },
    ["page:history"] = { "History", "Every game, run, quest and kill, day by day", find = "tab menu hide log" },
    ["page:ranks"] = { "Ranks", "What each rank takes and unlocks", find = "tab menu hide" },
    ["page:attune"] = { "Attunements", "The keys and attunements, step by step", find = "tab menu hide" },
    ["page:career"] = { "Career", "Your totals, by the game's own count", find = "tab menu hide statistics" },
    ["page:challenges"] = { "Challenges", "What there is to reach, and who is ahead", find = "tab menu hide achievements" },
    ["page:people"] = { "Guild", "Everyone you know: rank, kills and gear", find = "tab menu hide friends communities" },
    ["page:groups"] = { "Groups", "Who's up for something right now", find = "tab menu hide lfg" },
    ["page:gear"] = { "Gear", "The next upgrade for every slot", find = "tab menu hide items" },
    ["page:macros"] = { "Macros", "Macros for your class", find = "tab menu hide" },

    ["card:bg"] = { "Battleground result", "A card with the score, honor and Rank Points", find = "popup summary end" },
    ["card:run"] = { "Dungeon and raid result", "A card with the time, bosses, gold and drops", find = "popup summary end" },
    rise = { "New rank", "A screen of its own, with what it unlocks", find = "popup" },
    ["emote:bg"] = { "Battleground emote", "You cheer if you won, and cry if you lost", find = "dance roar" },
    ["emote:run"] = { "Dungeon and raid emote", "You cheer as the last boss dies", find = "dance roar" },

    world = { "World PVP", tip = "When someone is up for fights out in the world.", find = "card alert popup" },
    dungeon = { "Dungeons", tip = "One of your level. Or a group that still needs one of your roles.",
        find = "card alert popup" },
    raid = { "Raids", tip = "Or a group that still needs one of your roles.", find = "card alert popup" },
    pair = { "Group up?", "Someone is playing alone, like you", find = "card alert popup solo",
        tip = "Turned off, you get the ordinary alert instead." },
    made = { "You're a group now", "Who is in, and what comes next", find = "card alert popup joined" },
    more = { "One more?", "Someone of your group is in for another game", find = "card alert popup again" },
    room = { "Room as you log in", "A group that still has a place for you", find = "card alert popup login" },
    asks = { "Asks to join", "Someone wants into your group", find = "card alert popup invite" },

    fight = { "Someone is fighting", "Who, and in which zone", find = "card alert popup" },
    help = { "Calls for help", "Who needs you, and in which zone", find = "card alert popup sos" },
    offer = { "Need help?", "Asks you once you were killed twice in a zone", find = "card alert popup sos deaths" },
    comes = { "Help is coming", "Who is on the way to you", find = "card alert popup sos" },

    ["news:rank"] = { "New ranks", "Every new rank", find = "card alert popup" },
    ["news:exalted"] = { "Exalted", "With the faction of a battleground", find = "card alert popup reputation" },
    ["news:run"] = { "Win streaks", "5, 10, 15, 25 or 50 wins in a row", find = "card alert popup" },
    ["news:legend"] = { "Legendary challenges", "Only the hardest steps, the orange ones",
        find = "card alert popup achievement" },
    ["news:key"] = { "Attunements and keys", "Who can get into one more dungeon or raid", find = "card alert popup" },
    ["news:raid"] = { "First raid clears", "A raid cleared for the first time", find = "card alert popup boss" },

    ["own:step"] = { "Challenges", "Every step you reach", find = "card alert popup achievement" },
    ["own:mile"] = { "Milestones", "The last step of each", find = "card alert popup achievement" },
    ["own:week"] = { "Field of Honor", "Who else is at the same week as you", find = "card alert popup quest" },
    ["own:out"] = { "New version", "When a later one of this addon is out", find = "card alert popup update",
        tip = "A card, a line in your chat as you log in, and the word at the end of the menu." },

    ["sound:alert"] = { "Alerts", "With each card that comes up", find = "mute noise" },
    ["sound:ask"] = { "Questions", "When someone waits for your answer", find = "mute noise ready check" },
    ["sound:rank"] = { "New rank", "With the screen for it", find = "mute noise" },
    ["sound:click"] = { "Clicks", "In this window", find = "mute noise" },

    ["post:rank"] = { "New ranks", find = "post announce brag" },
    ["post:exalted"] = { "Exalted", find = "post announce brag reputation" },
    ["post:run"] = { "Win streaks", find = "post announce brag" },
    ["post:legend"] = { "Legendary challenges", find = "post announce brag achievement" },
    ["post:key"] = { "Attunements and keys", find = "post announce brag" },
    ["post:raid"] = { "First raid clears", find = "post announce brag boss" },
    ["post:wins"] = { "Guild wins", find = "post announce brag", tip = "A battleground won with at least 3 of your guild." },
    ["post:clears"] = { "Guild clears", find = "post announce brag",
        tip = "A dungeon or raid cleared with at least 3 of your guild." },

    ["share:guild"] = { "Guild", find = "privacy", tip = "Those of your guild who run this addon." },
    ["share:friends"] = { "Friends", find = "privacy", tip = "Those of your friends who run this addon." },
    club = { find = "privacy community",
        tip = "Its members who run this addon see what you share, and you see theirs. Untick it "
        .. "to leave it out: their addons forget you." },
    ["tell:rank"] = { "Rank", "Your rank, Rank Points and kills", find = "privacy" },
    ["tell:gear"] = { "Gear", "What you wear, and your item level", find = "privacy items inspect" },
    ["tell:queue"] = { "What you're up for", "Queues, your group and the roles you play", find = "privacy lfg" },
    ["tell:fight"] = { "World PVP", "Where you fight", find = "privacy zone location",
        tip = "A call for help still goes out when you click it." },
    ["tell:feats"] = { "Challenges", "Your steps and win streaks", find = "privacy" },
    ["tell:runs"] = { "Dungeons and raids", "Raid bosses, attunements and keys", find = "privacy" },

    ["auto:accept"] = { "Join their group", "Accepts the invite of someone you said yes to", find = "invite" },
    ["auto:invite"] = { "Invite who helps you", "Everyone who is on the way after your call", find = "sos",
        tip = "Turned off, the card that says who is coming has a button for it." },
    ["auto:pin"] = { "Pin on your map", "Where the one who needs help is", find = "waypoint sos" },
    ["auto:look"] = { "Look at your group's gear", "So you see them in it, on the page Groups", find = "inspect" },
    ["auto:macros"] = { "Keep macros up to date", "As you learn a new rank or change your weapon", find = "update" },

    ["log:world"] = { "World PVP places", "Where you killed and died, for the maps", find = "record zone",
        tip = "Turned off, your honor and kills still count, but not where they came from." },
    ["log:duels"] = { "Duels", "Against which class, and who won", find = "record" },
    ["log:runs"] = { "Dungeons and raids", "Every run: time, bosses, gold and drops", find = "record",
        tip = "Turned off, there is no card, no emote and no line in guild chat after a run, either." },
    ["log:players"] = { "Players", "Who you grouped with, and how it went", find = "record",
        tip = "Turned off, there are no past groups, no guild wins and no guild win streak, either." },

    version = { find = "update new" },
    report = { "Report a problem", "A text to send, no names in it", find = "bug error help" },
    commands = { "In the chat", "/kpp opens it, /kpp settings this page", find = "slash command key" },
}
-- A battleground among those that call: its whole name, and this.
W.UP_FOR_FIELD = "When someone queues for it, or looks for a group."
W.SIDE_ONLY = "%s members only."

-- What the plates of some do.
W.CENTER, W.MOVE_IT, W.DONE_MOVING, W.RESET, W.COPY_IT = "Center", "Move it", "Done", "Reset", "Copy it"
W.CENTER_TIP = "Click: back to the middle of your screen"
W.MOVE_TIP = "Click: put it where you want it"
W.SPOT, W.SPOT_HOW = "Cards come up here", "Drag this to where you want them."
W.NO_NEWER = "No newer one seen so far"

-- In the game's own Options.
W.OPTIONS_WORDS = "Everything can be set in the addon's own window. You can also type /kpp settings."
W.OPEN_SETTINGS = "Open settings"

------------------------------------------------------------------ the game's

-- The groups of the game's settings, each one's name and what it is about; and of each setting its name, what it does, and
-- the same in one line. A profile keeps them.
W.OPTION_GROUPS = {
    nameplates = { "Nameplates", "The bars over your enemies' heads." },
    target = { "Targeting", "How you target, and what you see of it." },
    group = { "Raid frames", "The frames of your party and raid." },
    you = { "Alerts", "What the game shows you in a fight." },
    view = { "Controls", "Your keys, your action bars, loot, and spells on the ground." },
    camera = { "Camera", "How far away it is, and whether it moves by itself." },
}
W.OPTIONS = {
    plates = { "Always show", "Nameplates over every enemy in sight, not only in combat.",
        "Over every enemy in sight, not only in combat" },
    colors = { "Class colors", "An enemy player's nameplate has the color of their class.",
        "Enemy players in the color of their class" },
    pets = { "Pets and totems", "Enemy pets, guardians and totems have nameplates too.",
        "Over pets, guardians and totems too" },
    threat = { "Threat colors", "An enemy's health bar changes color when you lose them as a tank, or pull them as anyone "
        .. "else.", "Changes color as you lose or pull an enemy" },
    casts = { "Cast bars", "What an enemy is casting shows on their nameplate.", "What an enemy is casting" },
    aimed = { "Flash when targeted", "The cast bar flashes while you are the target of the spell.",
        "The cast bar flashes when you're the target" },
    second = { "Target of target", "Shows who your target is targeting.", "Who your target is targeting" },
    keep = { "Sticky targeting", "Clicking the ground doesn't clear your target.",
        "A click on the ground keeps your target" },
    tab = { "Tab to players first",
        "In PVP, Tab goes to enemy players before pets and creatures. The game's own options don't have this one.",
        "Enemy players before pets and creatures" },
    names = { "Enemy names", "The names of enemy players over their heads.", "Over the heads of enemy players" },
    over = { "Mouseover cast", "A spell cast with its key goes to whoever's frame is under your pointer, without targeting "
        .. "them.", "Spells go to whoever is under your pointer" },
    heals = { "Incoming heals", "Heals on their way show on everyone's health bar.",
        "Those on their way, on everyone's health bar" },
    aggro = { "Aggro highlight", "Whoever an enemy is after has a red outline.",
        "A red outline on whoever an enemy is after" },
    dispel = { "Dispellable only", "Of the debuffs on your group, only those that can be dispelled show.",
        "Only the debuffs that can be dispelled" },
    classes = { "Class colors", "Everyone's health bar has the color of their class.",
        "Health bars in the color of the class" },
    power = { "Power bars", "Mana, rage and energy show under everyone's health.",
        "Mana, rage and energy under the health" },
    tanks = { "Main tank and assist", "Your raid's main tank and main assist have frames of their own.",
        "In frames of their own" },
    control = { "Loss of control", "A large icon in the middle of the screen while you are stunned, feared or silenced.",
        "A large icon while you're stunned or silenced" },
    flash = { "Low health flash", "The edges of the screen flash red when your health is low.",
        "The screen's edges flash red" },
    swing = { "Swing timer", "A bar shows when your next weapon swing comes.", "A bar for your next weapon swing" },
    meter = { "Damage meter", "The game's own meter of what everyone in your group does in a fight.",
        "What everyone in your group does in a fight" },
    press = { "Cast on key down", "Abilities go off when you press the key, not when you release it.",
        "As you press the key, not as you let it go" },
    lock = { "Lock action bars", "Abilities can't be dragged off your bars by accident in a fight.",
        "Nothing gets dragged off them by accident" },
    numbers = { "Cooldown numbers", "The time left is written on each ability.", "The time left, on each ability" },
    circles = { "Projected textures", "Shows the ground that spells like Blizzard and Consecration cover.",
        "Shows the ground a spell like Blizzard covers" },
    loot = { "Auto loot", "A click on a body takes everything that's yours at once.",
        "One click on a body takes all that's yours" },
    camera = { "Max distance", "You can zoom out as far as the game allows.", "Zoom out as far as the game allows" },
    still = { "Never adjust", "The camera stays where you set it and never turns on its own.",
        "The camera never turns by itself" },
}
W.OWN_SETTING = "The game keeps this one for each character alone."
W.IN_PROFILE = "Your profile %s keeps these."
W.ALL_ON = "Turn all on"
W.ALL_ON_TIP = "All of the game's settings that are still off, in every group."
W.ALL_ON_UNDO = "Puts them back as they were."
W.UNCHANGED = "The game didn't allow that change."

------------------------------------------------------------------ the profiles

W.PROFILE_TIP = "A profile keeps the game's settings on this page, the same for all your characters, and each character's "
    .. "action bars, for each specialization. Key bindings and the macros themselves aren't part of it."
W.PROFILE_USED = "In use. What you change goes into it"
W.PROFILE_OTHER = "Settings, and your action bars as you left them"
W.PROFILE_FRESH = "Settings. Your action bars stay as they are"
W.PROFILE_FIND = "profile bars"
W.IN_USE, W.USE_IT = "In use", "Use it"
W.RENAME, W.DELETE, W.SAVE, W.CREATE = "Rename", "Delete", "Save", "Create"
W.NEW_PROFILE = "+ New profile"
W.PROFILE_NEW = "Begins as a copy of what you have now"
W.DELETE_ASK = "Delete the profile %s?"
W.DELETE_NOTE = "Its game settings and action bars are forgotten for all your characters."
W.TAKEN = "There is a profile with that name."
