local _, ns = ...
if not ns.NAME then return end

-- The words of the page Settings: its three parts, the addon's own switches (Switches.lua), the game's settings
-- (GameSettings.lua) and the profiles (Profiles.lua). find: other words one is found by, besides its name, what is said of
-- it and its group's.

local W = ns.W

W.SETTINGS = { addon = "Addon", game = "Game", profiles = "Profiles" }
W.SETTINGS_TIPS = { addon = "What KinetixPVPForever does, the same for all your characters.",
    game = "The game's own settings that help in PVP, dungeons and raids. Your profile keeps them.",
    profiles = "Game settings and action bars to switch between." }
W.GROUP_OFF, W.GROUP_ON = "Click: turn all of it off", "Click: turn it on again"
W.MANY_ON = "%d of %d on"

-- What is found, or not.
W.SEARCH_ALL = "Search all settings"
W.SEARCH_ALL_TIP = "By name, or by what they do: sound, card, invite."
W.FOUND_THERE = "%d more under %s"
W.NO_SETTING = "Nothing found. Try: sound, card, minimap"
W.GO_THERE = "Click: go there"
W.IN_GAME = "Game: %s"

-- All of them as they came.
W.DEFAULTS = "Defaults"
W.DEFAULTS_TIP = "Puts everything here back to how it came. It asks first."
W.DEFAULTS_ASK, W.DEFAULTS_ASK_ONE = "Put %d settings back?", "Put 1 setting back?"
W.DEFAULTS_NOTE = "As when you first had the addon."
W.PUT_BACK = "Put back"
W.MORE_OF_THEM = "and %d more"

-- The groups of the addon's own: each one's name, and what it is about.
W.SWITCH_GROUPS = {
    window = { "Window", "How this window looks, where things stand on your screen, and the button on your minimap." },
    pages = { "Pages", "What stands in the menu at the top. A page you turn off is only out of sight: nothing in it gets "
        .. "lost. Summary and Settings always stay." },
    zone = { "Zoning in and out", "What comes up as you enter and as you leave." },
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
W.SWITCH_PARTS = { enter = "As you zone in", leave = "As you leave", up = "When someone is up for",
    yours = "When it's about your group", with = "With", seen = "What they see" }

-- A switch: its name, what it does, and tip, what more there is to say of it; half: the tab it is about, where that is one
-- alone. A battleground and a community have their own names; of the lines for the guild's chat stands the very one that is
-- posted (SettingsPage.lua).
W.SWITCHES = {
    size = { "Window size", "How large this window is on your screen.", find = "scale big small" },
    middle = { "Window position", "Drag it anywhere. This brings it back to the middle.", find = "move place reset middle" },
    place = { "Card position", "Where results and alerts come up.", find = "popup alert move anchor" },
    minimal = { "Minimal view", find = "simple light fast models",
        tip = "No characters, no mounts, no paintings and no screen for a new rank: only what there is to read." },
    react = { "Opening emote", "Your character cheers or mourns your last game.", find = "animation" },
    badge = { "Numbers in the menu", "How many groups there are right now, at Groups and on the other tab.",
        find = "count" },
    numbers = { "Numbers on the Summary", "How many are up for each battleground, dungeon or raid right now.",
        find = "count badge groups" },
    button = { "Minimap button", "Without it, type /kpp to open the window.", find = "icon" },
    count = { "Number on the button", "How many groups there are right now.", find = "minimap" },

    ["page:pvp"] = { "PVP", "The whole tab: battlegrounds, World PVP, ranks.", find = "tab menu hide" },
    ["page:pve"] = { "PVE", "The whole tab: dungeons, raids, attunements.", find = "tab menu hide" },
    ["page:history"] = { "History", "Every game, run, quest and kill, day by day.", find = "tab menu hide log" },
    ["page:ranks"] = { "Ranks", "What each rank takes and unlocks.", half = "pvp", find = "tab menu hide" },
    ["page:attune"] = { "Attunements", "The keys and attunements, step by step.", half = "pve", find = "tab menu hide" },
    ["page:career"] = { "Career", "Your totals, by the game's own count.", find = "tab menu hide statistics" },
    ["page:challenges"] = { "Challenges", "What there is to reach, and who is ahead.", find = "tab menu hide achievements" },
    ["page:people"] = { "Guild", "Everyone you know: rank, kills and gear.", find = "tab menu hide friends communities" },
    ["page:groups"] = { "Groups", "Who's up for something right now.", find = "tab menu hide lfg" },
    ["page:gear"] = { "Gear", "The next upgrade for every slot.", find = "tab menu hide items" },
    ["page:macros"] = { "Macros", "Macros for your class.", find = "tab menu hide" },

    ["in:run"] = { "New or existing instance", "Under the zone's name, with the bosses dead.", half = "pve",
        find = "zone reset lockout same copy", tip = "In a group someone else leads you see nothing the first time: they "
            .. "may have been in there before you joined. It goes by the runs that are written down (Tracking)." },
    ["in:bg"] = { "New or running battleground", "Under the zone's name: how long it's been on.", half = "pvp",
        find = "zone late progress started" },
    ["in:time"] = { "Time left to enter", "When it's ready, under the game's own window.", half = "pvp",
        find = "queue pop timer countdown",
        tip = "The game's window for a battleground that is ready doesn't tell how long you have." },

    ["card:bg"] = { "Battleground result", "A card with the score, honor and Rank Points.", half = "pvp",
        find = "popup summary end" },
    ["card:run"] = { "Dungeon and raid result", "A card with the time, bosses, gold and drops.", half = "pve",
        find = "popup summary end" },
    reset = { "Reset button", "On that card, alone or as the leader.", half = "pve", find = "instances again",
        tip = "The same as \"Reset all instances\" on your own portrait. The game asks you before anything is reset." },
    rise = { "New rank", "A screen of its own, with what it unlocks.", half = "pvp", find = "popup" },
    ["emote:bg"] = { "Battleground emote", "You cheer if you won, and cry if you lost.", half = "pvp", find = "dance roar" },

    world = { "World PVP", half = "pvp", tip = "When someone is up for fights out in the world.",
        find = "card alert popup" },
    week = { "Week's quest", half = "pvp", tip = "When someone is up for the same week of the Field of Honor as you.",
        find = "card alert popup" },
    dungeon = { "Dungeons", half = "pve",
        tip = "When someone says so here or lists it in the game's group finder: one for your level, "
        .. "or one you're up for too. A group has to need one of your roles.", find = "card alert popup lfg finder" },
    raid = { "Raids", half = "pve",
        tip = "When someone says so here or lists it in the game's group finder. A group has to need one of "
        .. "your roles.", find = "card alert popup lfg finder" },
    match = { "Who's up already", "As you queue, or list yourself.", find = "card alert popup lfg finder" },
    pair = { "Group up?", "Someone is alone at the same thing, like you.", find = "card alert popup solo",
        tip = "Turned off, you get the ordinary alert instead." },
    made = { "You're a group now", "Who is in, and what comes next.", find = "card alert popup joined" },
    more = { "One more?", "Someone of your group is in for another game.", find = "card alert popup again" },
    room = { "Room as you log in", "A group that still has a place for you.", find = "card alert popup login" },
    asks = { "Asks to join", "Someone wants into your group.", find = "card alert popup invite" },

    fight = { "Someone is fighting", "Who, and in which zone.", half = "pvp", find = "card alert popup" },
    help = { "Calls for help", "Who needs you, and in which zone.", half = "pvp", find = "card alert popup sos" },
    offer = { "Need help?", "Asks you once you were killed twice in a zone.", half = "pvp",
        find = "card alert popup sos deaths" },
    comes = { "Help is coming", "Who is on the way to you.", half = "pvp", find = "card alert popup sos" },

    ["news:rank"] = { "New ranks", "Every new rank.", half = "pvp", find = "card alert popup" },
    ["news:exalted"] = { "Exalted", "With the faction of a battleground.", half = "pvp",
        find = "card alert popup reputation" },
    ["news:run"] = { "Win streaks", "5, 10, 15, 25 or 50 wins in a row.", half = "pvp", find = "card alert popup" },
    ["news:legend"] = { "Legendary challenges", "Only the hardest steps, the orange ones.",
        find = "card alert popup achievement" },
    ["news:key"] = { "Attunements and keys", "Who can get into one more dungeon or raid.", half = "pve",
        find = "card alert popup" },
    ["news:raid"] = { "First raid clears", "A raid cleared for the first time.", half = "pve",
        find = "card alert popup boss" },

    ["own:step"] = { "Challenges", "Every step you reach.", find = "card alert popup achievement" },
    ["own:mile"] = { "Milestones", "The last step of each.", find = "card alert popup achievement" },
    ["own:week"] = { "Field of Honor", "Who else is at the same week as you.", half = "pvp",
        find = "card alert popup quest" },
    ["own:out"] = { "New version", "When a later one of this addon is out.", find = "card alert popup update",
        tip = "A card, a line in your chat as you log in, and the word at the end of the menu." },

    ["sound:alert"] = { "Alerts", "With each card that comes up.", find = "mute noise" },
    ["sound:ask"] = { "Questions", "When someone waits for your answer.", find = "mute noise ready check" },
    ["sound:rank"] = { "New rank", "With the screen for it.", half = "pvp", find = "mute noise" },
    ["sound:click"] = { "Clicks", "In this window.", find = "mute noise" },

    ["post:rank"] = { "New ranks", half = "pvp", find = "post announce brag" },
    ["post:exalted"] = { "Exalted", half = "pvp", find = "post announce brag reputation" },
    ["post:run"] = { "Win streaks", half = "pvp", find = "post announce brag" },
    ["post:legend"] = { "Legendary challenges", find = "post announce brag achievement" },
    ["post:key"] = { "Attunements and keys", half = "pve", find = "post announce brag" },
    ["post:raid"] = { "First raid clears", half = "pve", find = "post announce brag boss" },
    ["post:wins"] = { "Guild wins", half = "pvp", find = "post announce brag",
        tip = "A battleground won with at least 3 of your guild." },
    ["post:clears"] = { "Guild clears", half = "pve", find = "post announce brag",
        tip = "A dungeon or raid cleared with at least 3 of your guild. Not a dungeon below the level of your group's "
            .. "highest player." },

    ["share:guild"] = { "Guild", find = "privacy", tip = "Those of your guild who run this addon." },
    ["share:friends"] = { "Friends", find = "privacy", tip = "Those of your friends who run this addon." },
    club = { find = "privacy community",
        tip = "Its members who run this addon see what you share, and you see theirs. Untick it "
        .. "to leave it out: their addons forget you." },
    ["tell:rank"] = { "Rank", "Your rank, Rank Points and kills.", half = "pvp", find = "privacy" },
    ["tell:gear"] = { "Gear", "What you wear, and your item level.", find = "privacy items inspect" },
    ["tell:queue"] = { "What you're up for", "Queues, your group and the roles you play.", find = "privacy lfg finder",
        tip = "What you list in the game's own group finder, too." },
    ["tell:fight"] = { "World PVP", "Where you fight.", half = "pvp", find = "privacy zone location",
        tip = "A call for help still goes out when you click it." },
    ["tell:feats"] = { "Challenges", "Your steps and win streaks.", find = "privacy" },
    ["tell:runs"] = { "Dungeons and raids", "Raid bosses, attunements and keys.", half = "pve", find = "privacy" },

    ["auto:accept"] = { "Join their group", "Accepts the invite of someone you said yes to.", find = "invite" },
    ["auto:invite"] = { "Invite who helps you", "Everyone who is on the way after your call.", half = "pvp", find = "sos",
        tip = "Turned off, the card that says who is coming has a button for it." },
    ["auto:pin"] = { "Pin on your map", "Where the one who needs help is.", half = "pvp", find = "waypoint sos" },
    ["auto:look"] = { "Look at your group's gear", "So you see them in it, on the page Groups.", find = "inspect" },
    ["auto:macros"] = { "Keep macros up to date", "As you learn a new rank or change your weapon.", find = "update" },

    ["log:world"] = { "World PVP places", "Where you killed and died, for the maps.", half = "pvp", find = "record zone",
        tip = "Turned off, your honor and kills still count, but not where they came from." },
    ["log:duels"] = { "Duels", "Against which class, and who won.", half = "pvp", find = "record" },
    ["log:runs"] = { "Dungeons and raids", "Every run: time, bosses, gold and drops.", half = "pve", find = "record",
        tip = "Turned off, there is no card and no line in guild chat after a run, either." },
    ["log:players"] = { "Players", "Who you grouped with, and how it went.", find = "record",
        tip = "Turned off, there are no past groups, no guild wins and no guild win streak, either." },

    version = { find = "update new" },
    report = { "Report a problem", "A text to send, no names in it.", find = "bug error help sharing",
        tip = "The addon's own errors, your settings, and who around you runs it: the version, and when they were heard." },
    commands = { "In the chat", "/kpp opens it, /kpp settings this page.", find = "slash command key" },
}
-- A battleground among those that call: its whole name, and this.
W.UP_FOR_FIELD = "When someone queues for it, looks for a group here, or lists it in the game's group finder."
W.SIDE_ONLY = "%s members only."

-- What the plates of some do.
W.CENTER, W.MOVE_IT, W.REPORT_IT = "Center", "Move it", "Report"
W.CENTER_TIP = "Click: back to the middle of your screen"
W.MOVE_TIP = "Click: put it where you want it"
W.NO_NEWER = "No newer one seen so far."

------------------------------------------------------------------ the game's

-- The groups of the game's settings, each one's name and what it is about; and of each setting its name and what it does. A
-- profile keeps them.
W.OPTION_GROUPS = {
    nameplates = { "Nameplates", "The bars over your enemies' heads." },
    target = { "Targeting", "How you target, and what you see of it." },
    group = { "Raid frames", "The frames of your party and raid." },
    you = { "Alerts", "What the game shows you in a fight." },
    view = { "Controls", "Your keys, your action bars, loot, and spells on the ground." },
    camera = { "Camera", "How far away it is, and whether it moves by itself." },
}
W.OPTIONS = {
    plates = { "Always show", "Nameplates over every enemy in sight, not only in combat." },
    colors = { "Class colors", "An enemy player's nameplate has the color of their class." },
    pets = { "Pets and totems", "Enemy pets, guardians and totems have nameplates too." },
    threat = { "Threat colors", "An enemy's health bar changes color when you lose them as a tank, or pull them as anyone "
        .. "else." },
    casts = { "Cast bars", "What an enemy is casting shows on their nameplate." },
    aimed = { "Flash when targeted", "The cast bar flashes while you are the target of the spell." },
    second = { "Target of target", "Shows who your target is targeting." },
    keep = { "Sticky targeting", "Clicking the ground doesn't clear your target." },
    tab = { "Tab to players first",
        "In PVP, Tab goes to enemy players before pets and creatures. The game's own options don't have this one." },
    names = { "Enemy names", "The names of enemy players over their heads." },
    over = { "Mouseover cast", "A spell cast with its key goes to whoever's frame is under your pointer, without targeting "
        .. "them." },
    heals = { "Incoming heals", "Heals on their way show on everyone's health bar." },
    aggro = { "Aggro highlight", "Whoever an enemy is after has a red outline." },
    dispel = { "Dispellable only", "Of the debuffs on your group, only those that can be dispelled show." },
    classes = { "Class colors", "Everyone's health bar has the color of their class." },
    power = { "Power bars", "Mana, rage and energy show under everyone's health." },
    tanks = { "Main tank and assist", "Your raid's main tank and main assist have frames of their own." },
    control = { "Loss of control", "A large icon in the middle of the screen while you are stunned, feared or silenced." },
    flash = { "Low health flash", "The edges of the screen flash red when your health is low." },
    swing = { "Swing timer", "A bar shows when your next weapon swing comes." },
    meter = { "Damage meter", "The game's own meter of what everyone in your group does in a fight." },
    press = { "Cast on key down", "Abilities go off when you press the key, not when you release it." },
    lock = { "Lock action bars", "Abilities can't be dragged off your bars by accident in a fight." },
    numbers = { "Cooldown numbers", "The time left is written on each ability." },
    circles = { "Projected textures", "Shows the ground that spells like Blizzard and Consecration cover." },
    loot = { "Auto loot", "A click on a body takes everything that's yours at once." },
    camera = { "Max distance", "You can zoom out as far as the game allows." },
    still = { "Never adjust", "The camera stays where you set it and never turns on its own." },
}
W.OWN_SETTING = "The game keeps this one for each character alone."
W.IN_PROFILE = "Your profile %s keeps these."
W.ALL_ON = "Turn all on"
W.ALL_ON_TIP = "All of the game's settings here that are still off, in every group."
W.ALL_ON_UNDO = "Puts them back as they were."
W.UNCHANGED = "The game didn't allow that change."

------------------------------------------------------------------ the profiles

W.PROFILE_TIP = "Each keeps the game's settings on this page, the same for all your characters, and this character's "
    .. "action bars, for each specialization. Your keys and macros stay as they are."
W.PROFILE_USED = "In use. What you change goes into it."
W.PROFILE_OTHER = "Settings, and your action bars as you left them."
W.PROFILE_FRESH = "Settings. Your action bars stay as they are."
W.PROFILE_FIND = "profile bars"
W.IN_USE, W.USE_IT = "In use", "Use it"
W.RENAME, W.DELETE, W.SAVE, W.CREATE = "Rename", "Delete", "Save", "Create"
W.NEW_PROFILE = "New profile"
W.PROFILE_NEW = "Begins as a copy of what you have now."
W.DELETE_ASK = "Delete the profile %s?"
W.DELETE_NOTE = "Its game settings and action bars are forgotten for all your characters."
