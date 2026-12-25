local _, ns = ...

-- The dungeons and raids. Of each its number, by which it is known on every page, in the log and in the messages: the one
-- the game's own group finder has for it, or, where that has none, its map's; the map, of which several may be a part each;
-- the levels it is for, and how many go in; its bosses in the order one meets them, each by the number the game has for the
-- fight with it, and by its name in English; which of them is the last, with whom it is cleared; and which are met only at
-- times, being rare, summoned, or off the way: those are no part of all there are. Then the number of the game's own count
-- of how often its last boss was killed; the painting; and what Upgrades.lua calls it, where the pieces are from.
-- The names of places are the game's where it does not speak English, those of bosses as the game tells them of a fight.
-- Of two raids the game's tables have no fights yet: their numbers are learned by the names as they are fought.

local Dungeons = {}
ns.Dungeons = Dungeons
local Game, Art, W = ns.Game, ns.Art, ns.W

-- fights: its bosses, one after another: the number of the fight, a sign and the name; "!" is the last one, "+" one met only
-- at times; 0 where the number is not known. low, high: the levels it is for; many: how many go in; of: its parts have a map
-- together, which has a name of its own; count: the game's count of its last boss; from: what Upgrades.lua calls it;
-- later: not open yet; short: what players call it. look: its painting: the file; whether that is one of the old ones,
-- kept squeezed into a square; what is shown of it in a line, across and down, and behind him on the stage, across; the
-- light around it.
local FIRE, GREEN, BLUE, VIOLET, SICK = { 1, 0.42, 0.18 }, { 0.36, 0.86, 0.56 }, { 0.42, 0.62, 1 }, { 0.72, 0.48, 1 },
    { 0.74, 0.86, 0.34 }
local GOLD, STEEL = { 1, 0.75, 0.32 }, { 0.62, 0.74, 0.92 }
local LIST = {
    { 1984, map = 3065, low = 13, high = 20, name = "Hall of Thanes", short = "Thanes", count = 63573,
        from = "thanes", fights = "3493 Faldrim Anvilmar;3495 Magmatus;3494 Plunder;3496!Durgen Dirgehammer",
        look = { 7963781, false, 0.5, 0.45, 0.5, FIRE } },
    { 798, map = 389, low = 13, high = 18, name = "Ragefire Chasm", short = "Ragefire", count = 15027,
        from = "rfc", fights = "2732 Oggleflint;2733 Taragaman the Hungerer;2734 Jergosh the Invoker;2735!Bazzalan",
        look = { 131862, true, 0.55, 0.42, 0.5, FIRE } },
    { 796, map = 43, low = 15, high = 24, name = "Wailing Caverns", short = "Wailing Caverns", count = 15028,
        from = "wc", fights = "586 Lord Cobrahn;585 Lady Anacondra;587 Kresh;588 Lord Pythas;589 Skum;590 Lord Serpentis;"
            .. "591 Verdan the Everliving;592!Mutanus the Devourer",
        look = { 131882, true, 0.5, 0.40, 0.45, GREEN } },
    { 1982, map = 2999, low = 15, high = 22, name = "Ruins of Lordaeron", short = "Lordaeron", count = 63571, from = "lorda",
        fights = "3353 Witherfang;3355 The Baron;3411 Viktor the Vile;3357 The Abandoned;3412 Bjork;3354!Rath'mael;"
            .. "3408+Lordaeron Captain",
        look = { 7963782, false, 0.55, 0.5, 0.5, GREEN } },
    { 799, map = 36, low = 17, high = 26, name = "The Deadmines", short = "Deadmines", count = 63570, from = "vc",
        fights = "2741 Rhahk'Zor;3676+Miner Johnson;2742 Sneed;2743 Gilnid;2745 Mr. Smite;2744 Captain Greenskin;"
            .. "2747!Edwin VanCleef;2746 Cookie",
        look = { 131833, true, 0.5, 0.48, 0.5, GOLD } },
    { 800, map = 33, low = 20, high = 30, name = "Shadowfang Keep", short = "Shadowfang", count = 1092,
        from = "sfk", fights = "2748 Rethilgore;2749 Razorclaw the Butcher;2750 Baron Silverlaine;2751 Commander Springvale;"
            .. "2752 Odo the Blindwatcher;2753 Fenrus the Devourer;2754 Wolf Master Nandos;2755!Archmage Arugal",
        look = { 131869, true, 0.45, 0.45, 0.45, BLUE } },
    { 801, map = 48, low = 24, high = 32, name = "Blackfathom Deeps", short = "Blackfathom", count = 6137,
        from = "bfd", fights = "2916 Ghamoo-ra;2915 Lady Sarevess;2914 Gelihast;2913 Lorgus Jett;2912 Old Serra'kis;"
            .. "2911 Twilight Lord Kelris;2910!Aku'mai",
        look = { 131823, true, 0.45, 0.42, 0.45, BLUE } },
    { 802, map = 34, low = 24, high = 32, name = "Stormwind Stockades", short = "Stockades", count = 15029, from = "stocks",
        fights = "2756 Targorr the Dread;2757 Kam Deepfury;2758 Hamhock;2759 Dextren Ward;2760!Bazil Thredd",
        look = { 131870, true, 0.47, 0.46, 0.47, BLUE } },
    { 1981, map = 2998, low = 26, high = 33, name = "Excavation Site: Wetlands", short = "Excavation Site",
        from = "excav", fights = "3480 Saltspine;3481 Shadetooth;3482!Relic Guardian;3644+Highland Horror",
        look = { 7963777, false, 0.6, 0.45, 0.5, GOLD } },
    { 1983, map = 2959, low = 28, high = 35, name = "City of Dalaran", short = "Dalaran", count = 63572, from = "dala",
        fights = "3311 Atrexis the Grave Knight;3298 Arcane Anomaly;3302 Unstable Sentinel;3300 Mana Devourer;"
            .. "3299 Fel Ancient;3310 Lyn the Ignored;3303!Shade of the Archmage;3301+Mana Elemental;3312+Mana Wraith",
        look = { 7963775, false, 0.7, 0.42, 0.66, VIOLET } },
    { 803, map = 90, low = 29, high = 38, name = "Gnomeregan", short = "Gnomeregan", count = 6140,
        from = "gnomer", fights = "2768 Grubbis;2769 Viscous Fallout;2770 Electrocutioner 6000;2771 Crowd Pummeler 9-60;"
            .. "2772!Mekgineer Thermaplugg",
        look = { 131841, true, 0.48, 0.46, 0.48, STEEL } },
    { 804, map = 47, low = 29, high = 38, name = "Razorfen Kraul", short = "Kraul", count = 6139,
        from = "rfk", fights = "2773 Roogug;2774 Aggem Thorncurse;2775 Death Speaker Jargba;2776 Overlord Ramtusk;"
            .. "2777 Agathelos the Raging;2778!Charlga Razorflank",
        look = { 131865, true, 0.5, 0.5, 0.5, GREEN } },
    { 805, map = 189, low = 30, high = 38, name = "Scarlet Graveyard", short = "SM Graveyard", of = "Scarlet Monastery",
        from = "smg", fights = "444 Interrogator Vishas;2779!Bloodmage Thalnos",
        look = { 131852, true, 0.25, 0.52, 0.28, GREEN } },
    { 829, map = 189, low = 33, high = 41, name = "Scarlet Library", short = "SM Library", of = "Scarlet Monastery",
        from = "sml", fights = "446 Houndmaster Loksey;447!Arcanist Doan",
        look = { 131852, true, 0.66, 0.36, 0.6, GREEN } },
    { 827, map = 189, low = 36, high = 44, name = "Scarlet Armory", short = "SM Armory", of = "Scarlet Monastery",
        from = "sma", fights = "448!Herod",
        look = { 131852, true, 0.75, 0.5, 0.72, GREEN } },
    { 828, map = 189, low = 38, high = 46, name = "Scarlet Cathedral", short = "SM Cathedral", of = "Scarlet Monastery",
        count = 6786, from = "smc", fights = "449+High Inquisitor Fairbanks;450!High Inquisitor Whitemane",
        look = { 131852, true, 0.45, 0.38, 0.45, GREEN } },
    { 806, map = 129, low = 37, high = 46, name = "Razorfen Downs", short = "Downs", count = 6141, from = "rfd",
        fights = "2780 Tuten'kash;2782 Mordresh Fire Eye;2784 Glutton;2783+Ragglesnout;2781+Plaguemaw the Rotting;"
            .. "2785!Amnennar the Coldbringer",
        look = { 131864, true, 0.5, 0.40, 0.5, BLUE } },
    { 807, map = 70, low = 41, high = 51, name = "Uldaman", short = "Uldaman", count = 6142, from = "ulda",
        fights = "547 Revelosh;548+The Lost Dwarves;549 Ironaya;1887 Obsidian Sentinel;551 Ancient Stone Keeper;"
            .. "552 Galgann Firehammer;553 Grimlok;554!Archaedas",
        look = { 131876, true, 0.6, 0.5, 0.55, GOLD } },
    { 808, map = 209, low = 44, high = 54, name = "Zul'Farrak", short = "Zul'Farrak", count = 1094,
        from = "zf", fights = "595 Antu'sul;596 Theka the Martyr;597 Witch Doctor Zum'rah;598 Nekrum Gutchewer;"
            .. "599 Shadowpriest Sezz'ziz;593 Hydromancer Velratha;594+Gahz'rilla;600!Chief Ukorz Sandscalp",
        look = { 131885, true, 0.5, 0.48, 0.5, GOLD } },
    { 809, map = 349, low = 46, high = 55, name = "Maraudon", short = "Maraudon", count = 6143, from = "mara",
        fights = "422 Noxxion;423 Razorlash;424 Lord Vyletongue;425 Celebras the Cursed;426 Landslide;"
            .. "427 Tinkerer Gizlock;428 Rotgrip;429!Princess Theradras",
        look = { 131850, true, 0.4, 0.38, 0.4, VIOLET } },
    { 810, map = 109, low = 50, high = 60, name = "Sunken Temple", short = "Sunken Temple", count = 6144, from = "st",
        fights = "3582 Atal'alarion;3588 Dreamscythe;3587 Weaver;3589 Jammal'an the Prophet;3586 Morphaz;3585 Hazzas;"
            .. "3584!Shade of Eranikus;3583+Avatar of Hakkar",
        look = { 131872, true, 0.55, 0.42, 0.55, SICK } },
    { 811, map = 230, low = 52, high = 60, name = "Blackrock Depths", short = "BRD", count = 1095, from = "brd",
        fights = "227 High Interrogator Gerstahn;228 Lord Roccor;229 Houndmaster Grebmar;230 Ring of Law;"
            .. "231 Pyromancer Loregrain;232 Lord Incendius;233 Warder Stilgiss;234 Fineous Darkvire;235 Bael'Gar;"
            .. "236 General Angerforge;237 Golem Lord Argelmach;238 Hurley Blackbreath;239 Phalanx;"
            .. "240 Ribbly Screwspigot;241 Plugger Spazzring;242 Ambassador Flamelash;243 The Seven;244 Magmus;"
            .. "2790!Emperor Dagran Thaurissan;2789+Princess Moira Bronzebeard;2791+The Vault;3758+Theldren",
        look = { 131824, true, 0.48, 0.46, 0.48, FIRE } },
    { 813, map = 429, low = 54, high = 60, name = "Dire Maul East", short = "DM East", of = "Dire Maul", from = "dme",
        fights = "2792 Pusillin;343 Zevrim Thornhoof;344 Hydrospawn;345 Lethtendris;346!Alzzin the Wildshaper;"
            .. "3759+Isalien",
        look = { 131835, true, 0.28, 0.48, 0.3, VIOLET } },
    { 814, map = 429, low = 56, high = 60, name = "Dire Maul West", short = "DM West", of = "Dire Maul", from = "dmw",
        fights = "350 Tendris Warpwood;347 Illyanna Ravenoak;348 Magister Kalendris;2794+Tsu'zee;349 Immol'thar;"
            .. "2793+Lord Hel'nurath;361!Prince Tortheldrin",
        look = { 131835, true, 0.62, 0.42, 0.62, VIOLET } },
    { 815, map = 429, low = 56, high = 60, name = "Dire Maul North", short = "DM North", of = "Dire Maul", count = 6146,
        from = "dmn", tribute = true,
        fights = "362 Guard Mol'dar;363 Stomper Kreeg;364 Guard Fengus;365 Guard Slip'kik;366 Captain Kromcrush;"
            .. "367 Cho'Rush the Observer;368!King Gordok",
        look = { 131835, true, 0.5, 0.58, 0.48, VIOLET } },
    { 812, map = 229, low = 55, high = 60, name = "Lower Blackrock Spire", short = "LBRS", of = "Blackrock Spire",
        count = 6145, from = "lbrs",
        fights = "267 Highlord Omokk;268 Shadow Hunter Vosh'gajin;269 War Master Voone;270 Mother Smolderweb;"
            .. "271+Urok Doomhowl;272 Quartermaster Zigris;274 Halycon;273 Gizrul the Slavener;3761+Mor Grayhoof;"
            .. "275!Overlord Wyrmthalak",
        look = { 131825, true, 0.35, 0.46, 0.34, SICK } },
    { 837, map = 229, low = 59, high = 60, many = 10, name = "Upper Blackrock Spire", short = "UBRS",
        of = "Blackrock Spire", count = 1096, from = "ubrs",
        fights = "3062 Pyroguard Emberseer;3063 Warchief Rend Blackhand;3068 The Beast;3070+Lord Valthalak;"
            .. "3069!General Drakkisath",
        look = { 131825, true, 0.62, 0.48, 0.62, FIRE } },
    { 797, map = 289, low = 58, high = 60, name = "Scholomance", short = "Scholomance", count = 15030, from = "scholo",
        faction = 529,
        fights = "2805+Kirtonos the Herald;2804 Jandice Barov;2811 Rattlegore;2809 Marduk Blackpool;2813 Vectus;"
            .. "2810 Ras Frostwhisper;3055+Kormok;2803 Instructor Malicia;2802 Doctor Theolen Krastinov;"
            .. "2808 Lorekeeper Polkelt;2812 The Ravenian;2807 Lord Alexei Barov;2806 Lady Illucia Barov;"
            .. "2801!Darkmaster Gandling",
        look = { 131868, true, 0.55, 0.44, 0.55, SICK } },
    { 816, map = 329, low = 58, high = 60, name = "Stratholme Main Gate", short = "Strat Main", of = "Stratholme",
        from = "strat", faction = 529,
        fights = "472 The Unforgiven;473 Hearthsinger Forresten;2799+Skul;2798+Postmaster Malown;474 Timmy the Cruel;"
            .. "476 Malor the Zealous;2796+Crimson Hammersmith;475 Cannon Master Willey;477 Archivist Galford;"
            .. "2797+Ezra Grimm;478!Balnazzar;3760+Jarien and Sothos",
        look = { 131871, true, 0.36, 0.46, 0.38, FIRE } },
    { 1603, map = 329, low = 58, high = 60, name = "Stratholme Service Gate", short = "Strat Service", of = "Stratholme",
        count = 1097, from = "strat", faction = 529,
        fights = "479 Baroness Anastari;480 Nerub'enkan;481 Maleki the Pallid;2795+Black Guard Swordsmith;"
            .. "2800+Stonespine;482 Magistrate Barthilas;483 Ramstein the Gorger;484!Baron Rivendare",
        look = { 131871, true, 0.68, 0.46, 0.64, FIRE } },
    { 838, map = 249, low = 60, high = 60, many = 40, raid = true, name = "Onyxia's Lair", short = "Onyxia", count = 1098,
        from = "onyxia", fights = "1084!Onyxia",
        look = { 131863, true, 0.58, 0.40, 0.6, GREEN } },
    { 3052, map = 3052, low = 60, high = 60, many = 10, raid = true, name = "The Barrow Deeps", short = "Barrow Deeps",
        count = 63581, from = "barrow",
        fights = "0 Chillhowl;0 Khalith the Dreadspinner;0 Amethrax;0 Ravus and Darlissa;0 Elder Tangleclaw;"
            .. "0 Well of Sorrow;0 Del'lynar Songwood;0!Sonya Darkhallow;0 Umbrinoth",
        look = { 535281, true, 0.32, 0.48, 0.36, GREEN } },
    { 2981, map = 2981, low = 60, high = 60, many = 20, raid = true, name = "Hyjal Summit", short = "Hyjal",
        count = 63580, from = "hyjal",
        fights = "0 Bandalar;0 Ancient of Decay;0 Time-Lost Battalion;0 Sylvestris Dusksong;0 Old Gloomlurker;"
            .. "0 Gharalis the Abyssal;0 Kathris the Haunted;0 Anara Chillwind;0 Elder Minderel;0 Tracker Stillwind;"
            .. "0 Council of Thorns;0 Nythus the Dreambound;0!The Wild King",
        look = { 131847, true, 0.32, 0.46, 0.35, GREEN } },
    -- Those of the raids to come: they stand on no page before he has been in one.
    { 839, map = 409, low = 60, high = 60, many = 40, raid = true, later = true, name = "Molten Core", short = "Molten Core",
        fights = "663 Lucifron;664 Magmadar;665 Gehennas;666 Garr;667 Shazzrah;668 Baron Geddon;669 Sulfuron Harbinger;"
            .. "670 Golemagg the Incinerator;671 Majordomo Executus;672!Ragnaros;3018+The Molten Core",
        look = { 131851, true, 0.5, 0.46, 0.5, FIRE } },
    { 840, map = 469, low = 60, high = 60, many = 40, raid = true, later = true, name = "Blackwing Lair",
        short = "Blackwing Lair",
        fights = "610 Razorgore the Untamed;611 Vaelastrasz the Corrupt;612 Broodlord Lashlayer;613 Firemaw;614 Ebonroc;"
            .. "615 Flamegor;616 Chromaggus;617!Nefarian",
        look = { 131827, true, 0.5, 0.46, 0.5, FIRE } },
    { 836, map = 309, low = 60, high = 60, many = 20, raid = true, later = true, name = "Zul'Gurub", short = "Zul'Gurub",
        fights = "785 High Priestess Jeklik;784 High Priest Venoxis;786 High Priestess Mar'li;787 Bloodlord Mandokir;"
            .. "788+Edge of Madness;789 High Priest Thekal;790+Gahz'ranka;791 High Priestess Arlokk;"
            .. "792 Jin'do the Hexxer;793!Hakkar",
        look = { 131886, true, 0.5, 0.46, 0.5, GREEN } },
    { 842, map = 509, low = 60, high = 60, many = 20, raid = true, later = true, name = "Ruins of Ahn'Qiraj",
        short = "AQ20",
        fights = "718 Kurinnaxx;719 General Rajaxx;720 Moam;721 Buru the Gorger;722 Ayamiss the Hunter;"
            .. "723!Ossirian the Unscarred",
        look = { 131818, true, 0.5, 0.46, 0.5, GOLD } },
    { 843, map = 531, low = 60, high = 60, many = 40, raid = true, later = true, name = "Temple of Ahn'Qiraj",
        short = "AQ40",
        fights = "709 The Prophet Skeram;710 Silithid Royalty;711 Battleguard Sartura;712 Fankriss the Unyielding;"
            .. "713 Viscidus;714 Princess Huhuran;715 Twin Emperors;716 Ouro;717!C'Thun",
        look = { 131819, true, 0.5, 0.46, 0.5, GOLD } },
    { 841, map = 533, low = 60, high = 60, many = 40, raid = true, later = true, name = "Naxxramas", short = "Naxxramas",
        faction = 529,
        fights = "1107 Anub'Rekhan;1110 Grand Widow Faerlina;1116 Maexxna;1117 Noth the Plaguebringer;"
            .. "1112 Heigan the Unclean;1115 Loatheb;1113 Instructor Razuvious;1109 Gothik the Harvester;"
            .. "1121 The Four Horsemen;1118 Patchwerk;1111 Grobbulus;1108 Gluth;1120 Thaddius;1119 Sapphiron;"
            .. "1114!Kel'Thuzad",
        look = { 131854, true, 0.5, 0.46, 0.5, GREEN } },
}
local PARTY = 5
Dungeons.PARTY = PARTY
local SIGN = "run:"

-- All of them, by their keys, by their maps (its parts in a list), and the bosses by the numbers of their fights.
local all, maps, met = {}, {}, {}
-- What the text of its fights says, taken apart as somebody first asks for any of it, for nobody needs all of them:
-- its.bosses, a list: { id, name, last, extra, of (the place it is in), place (where in the list) } each; its.usual, how
-- many there always are; its.last, the one it is cleared with.
local function Bosses(its)
    its.bosses, its.usual = {}, 0
    for id, sign, name in its.fights:gmatch("(%d+)([ !+])([^;]+)") do
        local boss = { id = tonumber(id), name = name, last = sign == "!" or nil, extra = sign == "+" or nil, of = its,
            place = #its.bosses + 1 }
        its.bosses[boss.place] = boss
        if boss.id > 0 then met[boss.id] = boss end
        if boss.last then its.last = boss end
        if not boss.extra then its.usual = its.usual + 1 end
    end
end
local TOLD = { bosses = true, usual = true, last = true }
local Its = { __index = function(its, key)
    if not TOLD[key] or rawget(its, "bosses") then return nil end
    Bosses(its)
    return rawget(its, key)
end }
for place, its in ipairs(LIST) do
    its.number, its.place, its.key, its.many = its[1], place, SIGN .. its[1], its.many or PARTY
    all[its.key] = setmetatable(its, Its)
    Game.ROOMS[its.key] = { its.many, its.low }
    maps[its.map] = maps[its.map] or {}
    table.insert(maps[its.map], its)
end
-- The boss of a fight, by its number; nil where no place has one of that number.
local function Met(id)
    if met[id] == nil then
        met[id] = false
        local told = (";%d[ !+]"):format(id)
        for _, its in ipairs(LIST) do
            if (";" .. its.fights):find(told) then
                Bosses(its)
                break
            end
        end
    end
    return met[id] or nil
end
Dungeons.LIST = LIST

function Dungeons.Is(key) return type(key) == "string" and key:sub(1, #SIGN) == SIGN end
function Dungeons.Get(key) return all[key] end
function Dungeons.Key(number) return SIGN .. number end
-- Those with a map, in a list: one, or its parts; nil for a map that is none of them.
function Dungeons.Of(map) return maps[map] end

------------------------------------------------------------------ their names

-- What the game calls one, where it does not speak English: as its group finder has it, or the map.
local function Told(its, brief)
    local info = its.number ~= its.map and Game.Ask(C_LFGList and C_LFGList.GetActivityInfoTable, its.number)
    local name = type(info) == "table" and Game.Text(brief and info.shortName or info.fullName)
    return name or Game.Text((Game.Ask(GetRealZoneText, its.map)))
end
local names = {}
local function Name(its, brief)
    local kept = names[brief and "short" or "name"] or {}
    names[brief and "short" or "name"] = kept
    if not kept[its.key] then
        local english = brief and its.short or its.name
        local told = not Game.English() and Told(its, brief)
        if not told then return english end
        kept[its.key] = told
    end
    return kept[its.key]
end
-- The name of one by its key; short: what players call it, for where there is little room.
function Dungeons.Name(key, short) return all[key] and Name(all[key], short) or nil end
-- And the name its map has, which several may be a part of.
function Dungeons.MapName(map)
    local list = maps[map]
    if not list then return Game.Text((Game.Ask(GetRealZoneText, map))) end
    if not list[2] then return Name(list[1]) end
    return Game.English() and list[1].of or Game.Text((Game.Ask(GetRealZoneText, map))) or list[1].of
end

-- From which level on there are any.
function Dungeons.First()
    local first
    for _, its in ipairs(Dungeons.LIST) do first = math.min(first or its.low, its.low) end
    return first
end

-- Those of a place by what the game calls it, in a list as Of has them; nil for any other place.
local places
function Dungeons.Named(name)
    if not places then
        places = {}
        for map, list in pairs(maps) do
            for _, its in ipairs({ Dungeons.MapName(map) or "", Game.Text((Game.Ask(GetRealZoneText, map))) or "" }) do
                places[its] = list
            end
        end
    end
    return name ~= "" and places[name] or nil
end
-- What such a place is called in a row: short, where it is one alone; every other place by its name.
function Dungeons.Brief(name)
    local list = Dungeons.Named(name)
    return list and not list[2] and Dungeons.Name(list[1].key, true) or name
end

------------------------------------------------------------------ their bosses

-- One by the number of its fight, or, where the game's tables had none yet, by its name on a map: from then on it is known
-- by the number, on every character (db.fights: a name by the number). nil for one that is none of them.
local function Learned(id)
    local known = ns.db and ns.db.fights and ns.db.fights[id]
    if not known then return nil end
    for _, its in ipairs(maps[known.map] or ns.EMPTY) do
        for _, boss in ipairs(its.bosses) do
            if boss.id == 0 and boss.name == known.name then return boss end
        end
    end
end
-- The one of a name on a map, as this file has it or as the game told it of a fight; "Ravus" is one of "Ravus and Darlissa",
-- "Bandalar, Summit Guardian" is Bandalar. Only(boss): whether it may be that one, where not all may.
function Dungeons.Called(map, name, Only)
    for _, its in ipairs(maps[map] or ns.EMPTY) do
        for _, one in ipairs(its.bosses) do
            local same = one.name == name or name:find(one.name, 1, true) or one.name:find(name, 1, true)
            same = same or one.id > 0 and ns.char.names["boss:" .. one.id] == name
            if same and (not Only or Only(one)) then return one end
        end
    end
end
function Dungeons.Boss(id, name, map)
    local boss = Met(id) or Learned(id)
    if boss or not (name and map) then return boss end
    boss = Dungeons.Called(map, name, function(one) return one.id == 0 end)
    if boss then
        ns.db.fights = ns.db.fights or {}
        ns.db.fights[id] = { name = boss.name, map = map }
    end
    return boss
end

-- What the game calls a boss: as it told of a fight with it (char.names, "boss:" and the number), else in English.
function Dungeons.BossName(id)
    local boss = Dungeons.Boss(id)
    return ns.char.names["boss:" .. id] or boss and boss.name or W.UNKNOWN
end

-- Of some fights there are several to be had something from: whose they are, by the name of the fight.
local WITH = { ["Gorosh the Dervish"] = "Ring of Law", Grizzle = "Ring of Law", Eviscerator = "Ring of Law",
    ["Ok'thor the Breaker"] = "Ring of Law", ["Anub'shiah"] = "Ring of Law", ["Hedrum the Creeper"] = "Ring of Law",
    ["Doom'rel"] = "The Seven", ["Chest of The Seven"] = "The Seven", ["Jarien"] = "Jarien and Sothos",
    Baelog = "The Lost Dwarves", ['Eric "The Swift"'] = "The Lost Dwarves", Olaf = "The Lost Dwarves",
    ["Sneed's Shredder"] = "Sneed", Verek = "Warder Stilgiss", Pimgib = "Lethtendris", Gyth = "Warchief Rend Blackhand",
    ["Scarlet Commander Mograine"] = "High Inquisitor Whitemane", ["Mizzle the Crafty"] = "tribute" }
-- By whose name one stands who has something there: that of the fight he belongs to.
function Dungeons.With(who) return WITH[who] or who end
-- The places among its bosses of who has something there, by his name in English, of several joined by a stroke those of
-- all: { [place] = true }; nil where none is.
function Dungeons.Whose(its, who)
    local found
    for one in who:gmatch("[^/]+") do
        for place, boss in ipairs(its.bosses) do
            if boss.name == Dungeons.With(one) then
                found = found or {}
                found[place] = true
            end
        end
    end
    return found
end

-- Whether he is one of another part of the same map.
function Dungeons.Elsewhere(its, who)
    for _, other in ipairs(maps[its.map]) do
        if other ~= its and Dungeons.Whose(other, who) then return true end
    end
    return false
end

------------------------------------------------------------------ whom they are for

-- Whether one is for somebody of a level: its lowest level reached, and its highest not passed; the highest of all stays.
-- Whether he has passed it.
function Dungeons.Fits(its, level) return level >= its.low and level <= its.high end
function Dungeons.Outgrown(its, level) return level > its.high end
-- Its levels in words: what they are called, and from which one to which.
function Dungeons.Levels(its)
    if its.low == its.high then return W.LEVEL, tostring(its.low) end
    return W.LEVELS, W.FROM_TO:format(its.low, its.high)
end

-- Those there are now, in four lists: the raids, the smallest first; then the dungeons for his level and those he has
-- outgrown, the highest first, and those he is too low for yet, the nearest first. seen: the keys of those he has been in:
-- of the raids to come these alone are there.
function Dungeons.For(level, seen)
    local raids, now, past, ahead = {}, {}, {}, {}
    for _, its in ipairs(LIST) do
        if its.raid then
            if not its.later or seen and seen[its.key] then raids[#raids + 1] = its end
        elseif Dungeons.Fits(its, level) then
            now[#now + 1] = its
        elseif level > its.high then
            past[#past + 1] = its
        else
            ahead[#ahead + 1] = its
        end
    end
    local function Highest(a, b)
        if a.high ~= b.high then return a.high > b.high end
        if a.low ~= b.low then return a.low > b.low end
        return a.place < b.place
    end
    table.sort(now, Highest)
    table.sort(past, Highest)
    table.sort(raids, function(a, b)
        if a.many ~= b.many then return a.many < b.many end
        return a.place < b.place
    end)
    return raids, now, past, ahead
end

------------------------------------------------------------------ their paintings

-- How much of a painting's height a line shows of it, a row of the history, the card after a run, the stage; where such a
-- painting begins and ends in its file, the old ones' and the new ones'; and what is as wide as the stage to its height.
local LINE, ROW, WIDE = 0.26, 0.20, 0.36
local OLD, NEW = { shape = 4 / 3, top = 0.245, foot = 0.80 }, { shape = 2992 / 1684, top = 0.17, foot = 0.83 }
local STAGE = 489 / 600

local function Between(least, value, most) return math.max(least, math.min(most, value)) end
local function Face(its)
    local file, across, down, behind, glow = its.look[1], its.look[3], its.look[4], its.look[5], its.look[6]
    local kind = its.look[2] and OLD or NEW
    local function Part(high)
        local middle = Between(kind.top + high / 2, down, kind.foot - high / 2)
        return { across, middle - high / 2, middle + high / 2 }
    end
    local wide = (kind.foot - kind.top) * STAGE / kind.shape
    local left = Between(0.01, behind - wide / 2, 0.99 - wide)
    return { file = file, shape = kind.shape, line = Part(LINE), row = Part(ROW), wide = { 0.5, Part(WIDE)[2],
        Part(WIDE)[3] },
        stage = { left, left + wide, kind.top, kind.foot }, color = { 1, 1, 1 }, light = kind == OLD and 0.25 or 0.1,
        glow = glow }
end
-- One is made as it is first looked at.
function Art.Other(key) return all[key] and Face(all[key]) end
