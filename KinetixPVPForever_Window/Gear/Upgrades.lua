local _, ns = ...
if not ns.NAME then return end

-- The way up for each place he wears something in: what is better for PVP than what is there now, the least of it first, and
-- where it comes from. Beside what honor buys, the quartermasters and the arena (PvpGear.lua) that is what dungeons,
-- raids and trades have for him, the Watchers of Winterspring and a vendor in Booty Bay: of those a choice for every
-- class and role, by the items' numbers, and with whom each is to be had, as players had found by 2026-12-22. What a
-- piece gives is the game's to tell; what a point of that is worth in PVP stands here, and by that they are held against
-- each other. In the half for dungeons and raids it is all they have for him, not a choice, and other things count: that
-- is in UpgradesPve.lua.

local Upgrades = {}
ns.Upgrades = Upgrades
local W, Game, Character, HonorGear, PvpGear = ns.W, ns.Game, ns.Character, ns.HonorGear, ns.PvpGear
local Dungeons = ns.Dungeons

-- Where they come from: the place (W.FROM), who has them there, and their numbers. quest: that is a quest's name, the
-- Horde's and the Alliance's where they have different ones, and these are the game's numbers for it; side: one side's
-- alone; token: he has a token for them, to be traded. Of the Watchers it is the standing they ask for, by the game's
-- number, of the vendor in Booty Bay how many Reals.
local FROM = {
    { "brd", "Ambassador Flamelash", "11832" },
    { "brd", "Anub'shiah", "11731" },
    { "brd", "Emperor Dagran Thaurissan", "11815 11924 11928 11931 11933 22204" },
    { "brd", "Eviscerator", "11686" },
    { "brd", "Golem Lord Argelmach", "11819" },
    { "brd", "Gorosh the Dervish", "11726 22271" },
    { "brd", "Grizzle", "277117" },
    { "brd", "Hedrum the Creeper", "11634" },
    { "brd", "Houndmaster Grebmar", "11623" },
    { "brd", "Hurley Blackbreath", "11735" },
    { "brd", "Lord Roccor", "11631" },
    { "brd", "Ok'thor the Breaker", "11662" },
    { "brd", "Phalanx", "276879" },
    { "brd", "Plugger Spazzring", "12793" },
    { "brd", "Princess Moira Bronzebeard", "12553" },
    { "brd", "Warder Stilgiss", "11784" },
    { "brd", "Chest of The Seven", "11921" },
    { "brd", "Theldren", "22305" },
    { "brd", "trash", "22254 22256" },
    { "lbrs", "Gizrul the Slavener", "16718" },
    { "lbrs", "Halycon", "13210 13211" },
    { "lbrs", "Highlord Omokk", "13166 13170" },
    { "lbrs", "Mor Grayhoof", "22325" },
    { "lbrs", "Mother Smolderweb", "13244" },
    { "lbrs", "Overlord Wyrmthalak", "13161 13162" },
    { "lbrs", "Urok Doomhowl", "13259 22232" },
    { "lbrs", "War Master Voone", "13179" },
    { "lbrs", "Warlord's Command/Maxwell's Mission", "13959 13963", quest = "4903 5081" },
    { "lbrs", "trash", "16703" },
    { "ubrs", "General Drakkisath", "13098 13141 13142 16721 22269" },
    { "ubrs", "Jed Runewatcher", "12930" },
    { "ubrs", "Lord Valthalak", "22302 22335 22336 22337 22339 22340" },
    { "ubrs", "Pyroguard Emberseer", "12927 12929" },
    { "ubrs", "Solakar Flamewreath", "12589 12606" },
    { "ubrs", "The Beast", "12963 12965 12966 16729" },
    { "ubrs", "Warchief Rend Blackhand", "12587 12590 12940" },
    { "dme", "Alzzin the Wildshaper", "18309 18327" },
    { "dme", "Isalien", "22315" },
    { "dme", "Pusillin", "18316 18320" },
    { "dme", "Lethtendris's Web", "18491", quest = "7488 7489" },
    { "dmw", "Illyanna Ravenoak", "18347" },
    { "dmw", "Immol'thar", "18389 18391" },
    { "dmw", "Prince Tortheldrin", "18375 18378 18380 18395" },
    { "dmw", "Tendris Warpwood", "18393" },
    { "dmw", "The Treasure of the Shen'dralar", "18421", quest = "7462 7877" },
    { "dmn", "Captain Kromcrush", "18505 18507" },
    { "dmn", "King Gordok", "18522 18523 18524 18525 18527" },
    { "dmn", "Mizzle the Crafty", "18532 18534 18537" },
    { "dmn", "tribute", "18538" },
    { "dm", "trash", "18494 18497 18528 18530" },
    { "scholo", "Darkmaster Gandling", "13937 13938 13944 16698 16707" },
    { "scholo", "Jandice Barov", "14545 18689" },
    { "scholo", "Kirtonos the Herald", "13957 13960 13969" },
    { "scholo", "Kormok", "22333" },
    { "scholo", "Ras Frostwhisper", "13314 14503 14522" },
    { "scholo", "Rattlegore", "16711" },
    { "scholo", "Vectus", "276072" },
    { "scholo", "trash", "14615 14616 14629 14631 14632 14633 14636 14638 14640 14641 18682 18701 18702" },
    { "strat", "Balnazzar", "13359 13360 22334" },
    { "strat", "Baron Rivendare", "13340 13505 16732 22410 22412" },
    { "strat", "Cannon Master Willey", "13380 16708 18721 22404" },
    { "strat", "Hearthsinger Forresten", "13378" },
    { "strat", "Magistrate Barthilas", "18725 18727" },
    { "strat", "Maleki the Pallid", "18737" },
    { "strat", "Nerub'enkan", "18738 18740" },
    { "strat", "Ramstein the Gorger", "13515 18723" },
    { "strat", "Stonespine", "13397" },
    { "strat", "Timmy the Cruel", "13400" },
    { "strat", "Aurius' Reckoning", "17044 17045", quest = "5125" },
    { "strat", "trash", "16681 18736 18742 276397 276404" },
    { "st", "Shade of Eranikus", "10835" },
    { "st", "Da Voodoo", "20556", quest = "8413", side = 1 },
    { "st", "trash", "10838 12465" },
    { "mara", "Princess Theradras", "17713" },
    { "blackmaw", "Blackmaw Behemoth", "280065 280067" },
    { "blackmaw", "Bonesnout the Unbroken", "280061" },
    { "blackmaw", "Elder Shaman Bloodmane", "280069" },
    { "blackmaw", "Impaan the Imprisoner", "280056 280057" },
    { "blackmaw", "Unbound Spirit", "280072" },
    { "blackmaw", "Withermaw", "280064" },
    { "blackmaw", "trash", "280078 280083 280084 280085" },
    { "shaper", "Cinder", "280029" },
    { "shaper", "Nanaya", "280024 280025" },
    { "shaper", "Thunderhoof", "280018 280019 280020" },
    { "shaper", "Titanosaur", "280010" },
    { "shaper", "Tor'Rel", "280013" },
    { "shaper", "Crystalline Elements", "279904", quest = "95928", side = 1 },
    { "shaper", "The Dark Crystal/Mapping the Way Forward", "279910 279912", quest = "95925 95926" },
    { "alcaz", "The Questioner", "276741" },
    { "alcaz", "Thrall Needs to Know", "279831", quest = "95483", side = 1 },
    { "alcaz", "trash", "287018 287020" },
    { "made", "Blacksmithing", "273908 273909 273910 273911 273912 273914 273915 273917 273944 273945 273946 273947 "
        .. "279259 279260 279261 279262 279264 279265" },
    { "made", "Enchanting", "279246 279248 279249 279250" },
    { "made", "Leatherworking", "18510 18511 252606 273884 273885 273886 273887 273892 273894 273895 273896 273897 "
        .. "273898 273899 273900 273901 273902 273903 273928 273929 273930 273931 273932 273933 273934 273935 273936 "
        .. "273937 273938 273939 275619 276538 276539 276540 276541 279252 279253 279254 279255 279256 279257" },
    { "made", "Tailoring", "14146 19683 273904 273905 273906 273907 273920 273921 273922 273923 273924 273925 273926 "
        .. "273927 273940 273941 273942 273943 279269" },
    { "watchers", 6, "275972 275973 275974" },
    { "watchers", 7, "275976 275977 275979" },
    { "watchers", 8, "275981 275982 275983" },
    { "booty", 50, "272428 272429 272430 272431 272433 272435 272436" },
    { "booty", 75, "272406 272407 272408 272411 272413 272414" },
    { "booty", 100, "272393 272394 272395 272396 272397 272398 272399 272401 272402 272403 272404 272405 272410" },
    { "booty", 125, "272437 272438 272439" },
    { "barrow", "Amethrax", "278658 278662 278663 278918 278919 279494" },
    { "barrow", "Chillhowl", "18204 278555 278615 278666" },
    { "barrow", "Del'lynar Songwood", "278671 278940 278941 278971" },
    { "barrow", "Elder Tangleclaw", "278668 278669 278958 278962 279497" },
    { "barrow", "Khalith the Dreadspinner", "278659 278660 278934 278935 278939 278942 279496" },
    { "barrow", "Ravus and Darlissa", "278556 278964 278965 278966 278967 279498" },
    { "barrow", "Sonya Darkhallow", "278981" },
    { "barrow", "Umbrinoth", "278608 278678 278913 278917 278922 278924 278946 278986 278988" },
    { "barrow", "Well of Sorrow", "278667 278930 278931" },
    { "barrow", "Ravus and Darlissa", "280451 280875 280888 280893 280899 280913 280920 "
        .. "280925 280931 280949 280952 280958 280965 280991 281003", token = "Corrupted Gloves" },
    { "barrow", "Sonya Darkhallow", "280453 280872 280886 280895 280901 280922 280927 "
        .. "280933 280947 280954 280960 280971 280989 281001", token = "Corrupted Leggings" },
    { "barrow", "trash", "278991 279511 279512" },
    { "barrow", nil, "278915 278948 278972" },
    { "hyjal", "Anara Chillwind", "278300 278303 278304 278305 278306 278307 278308 278311" },
    { "hyjal", "Ancient of Decay", "279485 279486" },
    { "hyjal", "Bandalar", "278204 278206 278215 278509" },
    { "hyjal", "Council of Thorns", "278407 278409 278443 278457 278522" },
    { "hyjal", "Elder Minderel", "278223 278313 278319 278320 278321 278322" },
    { "hyjal", "Gharalis the Abyssal", "278431 278438 279491 279492" },
    { "hyjal", "Kathris the Haunted", "278229 278453 278474 278505" },
    { "hyjal", "Nythus the Dreambound", "278395 278405 278441 278448 278475" },
    { "hyjal", "Old Gloomlurker", "278226 278416 278426 278510" },
    { "hyjal", "Sylvestris Dusksong", "278220 278274 278280 278294 278295 278296 278297 278298 278499 278537 278546" },
    { "hyjal", "The Wild King", "278427 278477 278486 278488 279482 280205 280208 280209" },
    { "hyjal", "Time-Lost Battalion", "278260 278498 278539" },
    { "hyjal", "Tracker Stillwind", "278224 278389 278412 278451 278502" },
    { "hyjal", "Kathris the Haunted", "280454 280876 280882 280897 280903 280917 280923 "
        .. "280929 280935 280944 280956 280962 280976 280987 280999", token = "Corrupted Pauldrons" },
    { "hyjal", "The Wild King", "280450 280879 280883 280896 280902 280912 280919 "
        .. "280928 280934 280950 280955 280961 280974 280994 281000", token = "Corrupted Chestguard" },
    { "hyjal", "Tracker Stillwind", "280452 280878 280889 280894 280900 280914 280921 "
        .. "280926 280932 280945 280953 280959 280967 280990 281002", token = "Corrupted Boots" },
    { "hyjal", "trash", "279514 279516" },
    { "onyxia", "Onyxia", "17064 17067 17078 18205 278548 278549 278550 278551 278553" },
    { "onyxia", "Onyxia", "280455 280877 280887 280898 280904 280918 280924 280930 280936 "
        .. "280951 280957 280963 280977 280992 280998", token = "Corrupted Helm" },
}
-- Those for a class, or for its roles; in the order of the places they go in.
local BEST = {
    WARRIOR = {
        "280019 12587 13359 279253 278972 280904 278488 11933 17044 18205 278475 279498 277117 13166 16729 273946 280903 "
            .. "278297 278915 18689 22337 13397 279269 272414 278550 278412 18204 18530 13944 278935 11726 280902 279486 "
            .. "279256 280061 280010 13400 278549 278322 278948 14615 279264 13162 273945 280899 278537 13959 13142 "
            .. "279497 278303 278553 16732 18380 280024 279265 273944 280901 278486 11731 14616 13259 278919 273947 "
            .. "280900 279512 18522 17713 13098 275972 275976 275981 278311 13505 280018 18538 279260 278678 278427 "
            .. "22404 12590 280029 279259 278555 278220 18737 18347 10835 11631 279831 278260 13380 280083 280020 278666 "
            .. "280065 18537 13515 272437 11815 278939 272403 272408",
    },
    PALADIN = {
        Holy = "18727 16698 278940 280936 278451 13960 18723 13141 278453 278913 14633 16718 18494 279255 273914 278942 "
            .. "280935 11623 276072 18389 272413 17078 278917 18510 280205 18532 13314 280013 278608 280934 278296 "
            .. "280069 13179 13969 279494 278321 275619 18309 18527 13244 273917 278438 280931 18391 18721 279252 278548 "
            .. "278986 18702 278295 280025 18378 14522 279254 273912 278474 280933 14631 18507 273915 280932 279496 "
            .. "18395 278981 275974 272407 22334 275979 275983 278498 276397 22333 10838 276404 22315 278551 276879 "
            .. "278658 279262 11928 18523 17067 278405 11819 272439 13515 11832 17064 272405 272436 279248",
        Retribution = "280019 280930 12587 13359 279253 278972 278488 11933 17044 18205 278475 279498 277117 13166 16729 "
            .. "273910 280929 278297 278915 18689 22337 13397 279269 272414 278550 278412 18204 13944 18530 278935 11726 "
            .. "280928 279486 279256 280061 280010 13400 278549 278322 278948 14615 279264 273909 13162 280925 278537 "
            .. "13959 13142 279497 278303 278553 16732 18380 280024 273908 279265 280927 278486 11731 14616 13259 278919 "
            .. "273911 280926 18522 17713 279512 13098 275972 275976 275981 278311 13505 280018 18538 279260 278669 "
            .. "278427 18737 12940 280029 279259 278224 278555 10835 11631 279831 280065 18537 13515 272437 11815 278939 "
            .. "272404 272408 272435",
    },
    HUNTER = {
        "18421 280019 13359 280898 278972 279253 278488 22340 11933 17044 18205 278298 279498 18320 18742 12927 278660 "
            .. "273902 280897 22269 13340 18511 278550 272414 278215 278962 280084 18530 11726 278935 280896 278509 "
            .. "279256 16681 13211 18375 278499 278948 14615 22410 13963 273901 279257 280893 280209 22232 280067 18393 "
            .. "278308 278965 252606 12963 18736 18524 273900 278553 280895 278294 11731 14616 280078 273903 278919 "
            .. "280894 279512 18701 17713 13098 275972 275976 275981 278426 279260 11931 18725 279910 278477 278669 "
            .. "18347 280085 280029 279259 278220 278260 280083 18738 280020 278666 280065 18537 13515 272437 11815 "
            .. "278939 272397 272408",
    },
    ROGUE = {
        "11735 16707 12587 278972 280877 279253 278488 22340 11933 17044 18205 278298 279498 276741 16708 12927 278660 "
            .. "273930 280876 22269 13340 18511 278550 272414 278215 278962 287020 13944 16721 278935 280879 12966 22204 "
            .. "18375 278502 278948 14640 273929 280875 280209 11686 22325 14636 278308 278965 14638 12963 18736 273928 "
            .. "278294 280872 12553 16711 280078 278930 273931 280878 279512 18701 17713 13098 275972 275976 275981 "
            .. "278426 280085 22404 12590 279261 278555 278220 278260 18738 280083 280020 278666 280065 18537 13515 "
            .. "272437 11815 278939 272395 272408",
    },
    PRIEST = {
        Shadow = "16698 280072 22302 278280 278615 280924 12929 278546 14633 22412 22305 273922 280923 278441 278946 "
            .. "11623 12465 272411 17078 278539 11924 280057 278964 13314 280919 16703 18497 14629 280208 22256 14146 "
            .. "287018 273921 280920 278971 12589 18740 11662 272393 278659 12965 19683 13170 280025 273920 280922 "
            .. "278934 278389 14631 273923 280921 272406 275973 17045 22339 278395 275977 275982 278981 18534 13937 "
            .. "22335 278229 278671 22315 10838 13360 278551 278223 18316 279912 17067 13938 278226 12930 272438 13515 "
            .. "11832 278304",
        Healing = "18727 16698 22302 278940 278280 280918 13960 18723 13141 278453 278913 22412 14633 22305 273926 "
            .. "280917 278922 11623 276072 18389 272413 17078 278917 18510 280205 11924 18532 13314 278662 280912 16703 "
            .. "18497 14629 279511 278505 14146 11634 273925 280913 278407 12589 18327 18740 272393 279491 278548 278986 "
            .. "19683 14632 12965 280025 273924 280922 278448 14631 18507 273927 280914 278556 278306 18395 278981 "
            .. "275974 272407 22334 275979 275983 278498 18534 13161 13937 278229 278671 10838 18491 13360 278551 278223 "
            .. "11928 18523 17067 278405 13938 279246 22254 278667 278305 11819 272439 13515 11832 17064 272394",
    },
    SHAMAN = {
        Enhancement = "280019 280957 12587 13359 279253 278972 278488 11933 17044 18205 278475 279498 18320 12927 277117 "
            .. "273934 280956 278660 18689 22337 13397 279269 272414 278550 278412 18204 18530 13944 278935 280955 11726 "
            .. "278509 22204 18375 12966 279256 278499 278948 279257 13963 14615 273933 280952 278918 280209 11686 18393 "
            .. "14636 278416 279497 252606 14638 18524 12963 278553 273932 280954 278958 278319 13210 11731 14616 273935 "
            .. "278919 280953 278409 279512 18522 17713 13098 275972 275976 275981 278311 280056 280018 18538 279260 "
            .. "278669 278427 22404 12590 280029 279261 278555 278220 18737 18347 10835 11631 279831 280065 18537 13515 "
            .. "272437 11815 278939 272410 272408",
        Elemental = "18727 16698 280072 278615 280963 278457 12929 278546 22412 18494 279904 276540 278946 280962 278431 "
            .. "11623 12465 272411 17078 278539 11924 280057 13314 278931 280961 14629 13179 280208 279494 22256 287018 "
            .. "280064 276539 280958 278510 278988 12606 11662 18721 278659 278320 19683 14545 280025 18378 276538 "
            .. "280960 279516 14631 278966 276541 280959 278274 272406 275973 17045 22339 278395 275977 275982 278981 "
            .. "13937 276397 22335 278229 278671 22315 10838 13360 278551 278668 278223 22336 278658 18316 279912 17067 "
            .. "12930 272438 13515 11832 278304 272399 272433",
        Restoration = "18727 16698 278940 280951 278206 13960 18723 13141 278453 278913 14633 16718 18494 273938 279255 "
            .. "280944 278942 11623 276072 18389 272413 17078 278917 18510 280205 18532 13314 280013 278608 280950 "
            .. "280069 13179 13969 279494 278321 275619 18309 18527 13244 273937 280949 278438 12606 18391 18721 279252 "
            .. "278548 278986 278295 280025 18378 14522 279254 273936 278443 280947 278967 14631 18507 273939 278556 "
            .. "280945 279492 18395 278981 275974 272407 22334 275979 275983 278498 18534 13161 13937 278229 278671 "
            .. "10838 18491 13360 278668 278551 278223 276879 278658 279262 11928 18523 17067 278405 11819 272439 13515 "
            .. "11832 17064 272402 272431 279249",
    },
    MAGE = {
        "16698 280072 22302 278280 278615 280455 12929 278546 14633 22412 22305 273906 280454 278441 278946 11623 12465 "
            .. "272411 17078 278539 11924 280057 278964 13314 280450 16703 18497 14629 280208 22256 14146 287018 273905 "
            .. "280451 12589 18740 11662 272393 278659 12965 19683 13170 280025 273904 280453 278934 278389 14631 273907 "
            .. "280452 272406 275973 17045 22339 278395 275977 275982 278981 18534 13937 22335 278229 278671 18491 11784 "
            .. "13360 278223 18316 279912 17067 13938 278226 12930 272438 13515 11832 278304",
    },
    WARLOCK = {
        "16698 280072 22302 280887 278280 278615 12929 278546 14633 22412 22305 273942 280882 278946 11623 12465 272411 "
            .. "17078 278539 11924 280057 278964 13314 280883 16703 18497 14629 280208 22256 14146 287018 273941 280888 "
            .. "12589 18740 11662 272393 278659 12965 19683 13170 280025 273940 280886 278934 278389 14631 273943 280889 "
            .. "272406 275973 17045 22339 278395 275977 275982 278981 18534 13937 22335 278229 278671 18491 11784 13360 "
            .. "278223 18316 279912 17067 13938 278226 12930 272438 13515 11832 278304",
    },
    DRUID = {
        Feral = "11735 280992 12587 279253 278972 278488 11933 17044 18205 278475 279498 14503 276741 12927 273898 "
            .. "280987 278660 18689 22337 13397 279269 272414 278550 278412 18204 13378 12793 13944 278935 280994 278509 "
            .. "22204 18375 12966 278300 278948 13957 273897 280991 278924 280209 18505 11686 14636 278308 278965 18736 "
            .. "14638 273896 12963 280989 278958 278319 278930 14641 280078 13210 273899 280990 278409 279512 18522 "
            .. "17713 13098 275972 275976 275981 278311 20556 278991 11921 280018 278427 280085 22404 278555 279261 "
            .. "278220 280065 18537 13515 272437 11815 278939 272396 272408 272428",
        Balance = "18727 16698 280072 278615 280998 278457 12929 278546 14633 18528 22412 273886 280999 278946 279482 "
            .. "11623 12465 272411 17078 278539 11924 280057 278964 13314 281000 278307 16703 18497 14629 280208 22256 "
            .. "287018 280064 273885 281003 279485 278941 18740 12606 11662 278659 278204 19683 22271 14545 280025 "
            .. "273884 281001 278663 278389 14631 273887 278966 281002 278274 272406 275973 17045 22339 278395 275977 "
            .. "275982 278981 13937 276397 22335 278229 278671 22315 10838 13360 278551 278668 278223 18316 279912 17067 "
            .. "12930 272438 13515 11832 278304 272401 272430",
        Restoration = "18727 16698 278940 278313 280977 13960 18723 13141 278453 278913 14633 18528 16718 273894 278922 "
            .. "280976 11623 276072 18389 272413 17078 278917 18510 280205 11924 18532 13314 280974 278608 18497 14629 "
            .. "18525 279511 278505 11634 280064 18309 273885 280965 278407 18740 12606 18391 279252 278548 278986 "
            .. "279514 22271 280025 18682 273892 279254 278448 280971 14631 18507 273895 280967 278556 278522 18395 "
            .. "278981 275974 272407 22334 275979 275983 278498 18534 13161 13937 278229 278671 10838 18491 13360 278668 "
            .. "278551 278223 11928 18523 17067 278405 11819 272439 13515 11832 17064 272398 272429 279250",
    },
}

------------------------------------------------------------------ what a piece is worth

-- What a point of what a piece gives is worth to him, one of attack power or spell power being 1, by the middle of the
-- game's word for it (ITEM_MOD_..._SHORT): to who fights with strength, with agility, with both weapons and spells, who
-- casts, and who heals. Health counts more in PVP than elsewhere.
local ARMOR = "RESISTANCE0_NAME"
local STRONG = { STRENGTH = 2, AGILITY = 1.2, STAMINA = 1.6, ATTACK_POWER = 1, CRIT_RATING = 2, HIT_RATING = 2,
    HASTE_RATING = 1.5, EXPERTISE_RATING = 1.5, DODGE_RATING = 0.8, EXTRA_ARMOR = 0.05, [ARMOR] = 0.05 }
local QUICK = { STRENGTH = 1, AGILITY = 2.2, STAMINA = 1.6, ATTACK_POWER = 1, RANGED_ATTACK_POWER = 1, CRIT_RATING = 2,
    HIT_RATING = 2, HASTE_RATING = 1.5, EXPERTISE_RATING = 1, DODGE_RATING = 0.8, EXTRA_ARMOR = 0.05, [ARMOR] = 0.05 }
local CASTS = { INTELLECT = 0.7, SPIRIT = 0.2, STAMINA = 1.3, SPELL_POWER = 1, SPELL_DAMAGE_DONE = 1,
    SPELL_HEALING_DONE = 0.05, CRIT_RATING = 0.75, HIT_RATING = 1, HASTE_RATING = 0.8, SPELL_PENETRATION = 0.8,
    MANA_REGENERATION = 1.5, EXTRA_ARMOR = 0.05, [ARMOR] = 0.05 }
local HEALS = { INTELLECT = 0.8, SPIRIT = 0.5, STAMINA = 1.3, SPELL_POWER = 0.9, SPELL_DAMAGE_DONE = 0.1,
    SPELL_HEALING_DONE = 0.55, CRIT_RATING = 0.5, HASTE_RATING = 0.6, MANA_REGENERATION = 2.2, EXTRA_ARMOR = 0.05,
    [ARMOR] = 0.05 }
local HOLY = { SPELL_POWER = 0.4, SPELL_DAMAGE_DONE = 0.4, INTELLECT = 0.2 }
for word, many in pairs(STRONG) do HOLY[word] = many end
-- And a point of a weapon's damage a second, by the hand it is for; a druid's form has none of it, a hunter shoots. To who
-- casts it tells how much spell power is in it: that grows with the weapon's level, and stands among its figures nowhere.
local DAMAGE, BLADES, SHOTS = "DAMAGE_PER_SECOND", { twohand = 14, onehand = 10, offhand = 5 }, { ranged = 14 }
local STAVES = { twohand = 1, onehand = 1 }
-- The trinkets by what they do, for their figures do not tell it: to who fights with weapons, who casts, who heals.
local INSIGNIA = 1000                   -- the one that frees him is never to be given up for another
local FIGHTER, CASTER, HEALER = {
    [11815] = 36, [272437] = 50, [278939] = 52, [280065] = 55, [18537] = 57, [13515] = 62, [19289] = 45, [19287] = 40,
    [22321] = 30, [11810] = 20, [286556] = 40, [13965] = 45,
}, {
    [12930] = 18, [276744] = 22, [11832] = 25, [278304] = 40, [272438] = 45, [13515] = 60, [19290] = 50, [19288] = 35,
}, {
    [11819] = 25, [17064] = 25, [11832] = 30, [272439] = 35, [13515] = 60, [19288] = 40,
}
local ANYONE = { [20072] = 40, [20071] = 40, [18706] = 18, [19024] = 90, [274444] = INSIGNIA, [274445] = INSIGNIA }
for _, number in ipairs({ 18834, 18845, 18846, 18849, 18850, 18851, 18852, 18853, 18854, 18856, 18857, 18858, 18859, 18862,
    18863, 18864 }) do ANYONE[number] = INSIGNIA end
local UNKNOWN = 25                      -- one he wears that is not among them counts for that at the least
-- What such a one does, or a relic, in words; nil where its figures tell it, or it is not known here.
function Upgrades.Does(id) return W.DOES[id] or ANYONE[id] == INSIGNIA and W.FREES or nil end
-- Nor does one tell what a libram, an idol or a totem does: the better one of two.
local RELICS = { [272436] = 1, [279248] = 2, [272431] = 1, [279249] = 2, [272429] = 1, [279250] = 2, [272435] = 1,
    [272433] = 1, [272428] = 1, [272430] = 1 }
-- One of the six pieces of a PVP set that count for it is worth so much more: its share of what the set gives beside.
local SHARE = 10
local LEAST = 1.04                      -- so much better, as a share, one has to be to be a step up

-- Who sells the Watchers' rings, and what the vendor in Booty Bay is called; who takes the raids' tokens.
local WATCHER, VENDOR, TRADER = "Nelanna Keeneye", "Pix Xizzix", "Loren Ravenlock"

-- What counts for one of a class, or of one of its roles: points, what a point of each figure is worth; hands, of a weapon's
-- damage; trinkets, and always, the worth of those by hand; relics; fights: with weapons.
local function Family(points, hands, trinkets)
    return { points = points, hands = hands, trinkets = trinkets, always = ANYONE, relics = RELICS,
        fights = trinkets == FIGHTER }
end
local FAMILY = {
    WARRIOR = Family(STRONG, BLADES, FIGHTER), Enhancement = Family(STRONG, BLADES, FIGHTER),
    Feral = Family(STRONG, {}, FIGHTER), Retribution = Family(HOLY, BLADES, FIGHTER), ROGUE = Family(QUICK, BLADES, FIGHTER),
    HUNTER = Family(QUICK, SHOTS, FIGHTER), MAGE = Family(CASTS, STAVES, CASTER), WARLOCK = Family(CASTS, STAVES, CASTER),
    Shadow = Family(CASTS, STAVES, CASTER), Elemental = Family(CASTS, STAVES, CASTER),
    Balance = Family(CASTS, STAVES, CASTER), Healing = Family(HEALS, STAVES, HEALER), Holy = Family(HEALS, STAVES, HEALER),
    Restoration = Family(HEALS, STAVES, HEALER),
}
local family                            -- his, as the page was drawn last; in the other half that of UpgradesPve.lua
-- Whether a trinket is one of those that free him.
function Upgrades.Frees(id) return ANYONE[id] == INSIGNIA end

-- What the game has told of a piece: what it gives. It is asked for the rest, and that comes later; what has not come after
-- so long does not come any more.
local gives, asked, gone, PATIENCE = {}, {}, {}, 3
local function Told(id)
    if not gives[id] and Character.IsTold(id) then gives[id] = Character.Gives(id) or {} end
    if not gives[id] and not asked[id] then asked[id] = GetTime() end
    return gives[id]
end
local function Awaited(id) return not Told(id) and not gone[id] and GetTime() - asked[id] < PATIENCE end
ns.On({ "ITEM_DATA_LOAD_RESULT" }, function(_, id, there)
    if there == false then gone[id] = true end
end)

-- What it is worth in a place of a kind; worn: the place he wears it in. What the game has told of one he does not wear
-- stays as it is, so that is reckoned once for each family.
local function Reckon(id, kind, worn)
    local known = kind == "trinket" and (family.always[id] or family.trinkets[id]) or kind == "relic" and family.relics[id]
    if known then return known end
    if kind == "relic" then return worn and 99 or 0 end
    local its, sum = worn and Character.Gives(id, worn) or Told(id) or ns.EMPTY, 0
    for word, many in pairs(its) do
        word, many = type(word) == "string" and (word:match("^ITEM_MOD_(.+)_SHORT$") or word), ns.Number(many) or 0
        sum = sum + many * (word == DAMAGE and family.hands[kind] or word and family.points[word] or 0)
    end
    if kind == "trinket" then return worn and math.max(UNKNOWN, sum) or family.pve and sum or 0 end
    return sum + (not family.pve and HonorGear.Kind(id) and HonorGear.COUNTS[kind] and SHARE or 0)
end
local worths = {}                       -- [a family][a kind of place][a piece's number]
local function Worth(id, kind, worn)
    if worn or not Told(id) then return Reckon(id, kind, worn) end
    local its = worths[family] or {}
    worths[family] = its
    its[kind] = its[kind] or {}
    its[kind][id] = its[kind][id] or Reckon(id, kind)
    return its[kind][id]
end

-- Whether it is made for one like him: who casts or heals has no use for a fighter's strength and attack power, whatever
-- his health would gain by it, nor for a weapon without anything of his own; nor has who fights for a piece with intellect
-- or spell power alone, unless defense stands beside it for who keeps the boss on him.
local BLOWS = { STRENGTH = true, AGILITY = true, ATTACK_POWER = true, RANGED_ATTACK_POWER = true }
local POWER = { SPELL_POWER = true, SPELL_DAMAGE_DONE = true, SPELL_HEALING_DONE = true }
local SPELLS = { INTELLECT = true, SPIRIT = true, MANA_REGENERATION = true, SPELL_PENETRATION = true }
local GUARD = { DEFENSE_SKILL_RATING = true, DODGE_RATING = true, PARRY_RATING = true, BLOCK_RATING = true,
    BLOCK_VALUE = true }
local has = {}                          -- [a piece's number] = which of the four it has anything of, once the game has told
local NOTHING = {}
local function Meant(id, kind)
    local its = has[id]
    if not its and Told(id) then
        its = {}
        for word in pairs(Told(id)) do
            word = type(word) == "string" and word:match("^ITEM_MOD_(.+)_SHORT$") or word
            its.blows, its.power = its.blows or BLOWS[word], its.power or POWER[word]
            its.spells, its.guard = its.spells or SPELLS[word], its.guard or GUARD[word]
        end
        if not next(its) then its = NOTHING end
        has[id] = its
    end
    its = its or NOTHING
    local blows, power, spells = its.blows, its.power, its.spells
    if family.fights then return blows or family.guards and its.guard or not (power or spells) end
    return power or spells and not blows or not blows and kind ~= "onehand" and kind ~= "twohand"
end

-- Whether a figure says anything to one of his class: who has no mana is not told of intellect, spirit and spells, nor who
-- only casts of strength and attack power. The piece's own tooltip has them all.
local MANALESS, CASTERS = { WARRIOR = true, ROGUE = true }, { MAGE = true, WARLOCK = true, PRIEST = true }
function Upgrades.Counts(key)
    local word, who = key:match("^ITEM_MOD_(.+)_SHORT$"), Character.Class()
    if MANALESS[who] then return not (POWER[word] or SPELLS[word]) end
    return not (CASTERS[who] and BLOWS[word])
end

------------------------------------------------------------------ where it goes

-- Of some only one can be worn: the Watchers' rings, the trinkets from Booty Bay, and what the trades make for this level.
local ONCE = { { 275968, 275984 }, { 272437, 272440 }, { 273884, 273951 }, { 276538, 276541 } }
local SAME = { 1, 2, 3, 3 }
local function Once(id)
    for i, range in ipairs(ONCE) do
        if id >= range[1] and id <= range[2] then return SAME[i] end
    end
end

-- His places, in the order the page has them: the game's number for it, the window's word, and the second one of two.
local PLACES = { { 1, "head" }, { 2, "neck" }, { 3, "shoulders" }, { 15, "cloak" }, { 5, "chest" }, { 9, "wrist" },
    { 10, "hands" }, { 6, "waist" }, { 7, "legs" }, { 8, "feet" }, { 11, "ring", 12 }, { 13, "trinket", 14 },
    { 16, "main" }, { 17, "off" }, { 18, "ranged" } }
local MAIN, OFF, RANGED, DAGGER = 16, 17, 18, 15
local HOLDS = { twohand = "INVTYPE_2HWEAPON", onehand = "INVTYPE_WEAPON INVTYPE_WEAPONMAINHAND",
    offhand = "INVTYPE_WEAPON INVTYPE_WEAPONOFFHAND", shield = "INVTYPE_SHIELD", held = "INVTYPE_HOLDABLE" }
local RELIC, SHIELD = { PALADIN = true, SHAMAN = true, DRUID = true }, { PALADIN = true, SHAMAN = true }

local function Holds(kind, id)
    local into = Character.Into(id)
    return into ~= nil and (HOLDS[kind] .. " "):find(into .. " ", 1, true) ~= nil
end

-- What kind of thing goes into a place as he is armed now: of weapons one like that which is there, "twohand", "shield"; nil
-- for the left hand while the right one's takes both.
local function Kind(slot, class)
    local worn = Character.Worn(slot)
    -- Who keeps the boss on him does it with a shield, whatever he has in his hands now; a druid as a bear.
    local shield = family.guards and class ~= "DRUID"
    if slot == MAIN then
        if shield then return "onehand" end
        if worn then return Character.IsBoth(worn) and "twohand" or "onehand" end
        -- With nothing in either hand: a large weapon for who fights with it, else a small one and something beside it.
        return (Character.Worn(OFF) or class == "ROGUE" or not family.fights) and "onehand" or "twohand"
    elseif slot == OFF then
        if shield then return "shield" end
        if Character.BothHands() then return nil end
        for _, kind in ipairs({ "shield", "held", "offhand" }) do
            -- In dungeons and raids a shield is no help to who does damage by weapons.
            if worn and Holds(kind, worn) and not (kind == "shield" and family.pve and family.fights) then return kind end
        end
        return family.fights and Character.HasBoth(class) and "offhand" or SHIELD[class] and "shield"
            or not family.fights and "held" or nil
    elseif slot == RANGED then
        return RELIC[class] and "relic" or "ranged"
    end
    for _, place in ipairs(PLACES) do
        if place[1] == slot or place[3] == slot then return place[2] end
    end
end
local function Fits(id, kind) return HOLDS[kind] and Holds(kind, id) or not HOLDS[kind] and Character.Place(id) == kind end

-- What goes into a place, and what that which he wears there is worth for that kind of thing: nothing where it is of
-- another kind; and the places a piece goes into, { the game's number, its kind, whether what he wears there frees him }
-- each, by the game's word for what it is. All of it is found anew with every look at all of them, and so is his level.
local kinds, bases, into, his = {}, {}, {}, 0
local function KindIn(slot, class)
    if kinds[slot] == nil then kinds[slot] = Kind(slot, class) or false end
    return kinds[slot] or nil
end
local function Base(slot, kind)
    local key = slot .. kind
    if not bases[key] then
        local worn = Character.Worn(slot)
        bases[key] = worn and (not HOLDS[kind] or Holds(kind, worn)) and Worth(worn, kind, slot) or 0
    end
    return bases[key]
end
local function Slots(id, class)
    local word = Character.Into(id)
    if not word then return ns.EMPTY end
    if not into[word] then
        local list = {}
        for _, place in ipairs(PLACES) do
            for i = 1, place[3] and 2 or 1 do
                local slot = i == 1 and place[1] or place[3]
                local kind = KindIn(slot, class)
                if kind and Fits(id, kind) then
                    list[#list + 1] = { slot, kind, family.always[Character.Worn(slot) or 0] == INSIGNIA }
                end
            end
        end
        into[word] = list
    end
    return into[word]
end

------------------------------------------------------------------ all of them

-- The lines above, and those of DungeonDrops.lua, in one list; and what a word for a whole place has beside it for each
-- part.
local lines
function Upgrades.Lines()
    if not lines then
        lines = {}
        for _, list in ipairs({ FROM, ns.DungeonDrops.LIST }) do
            for _, its in ipairs(list) do lines[#lines + 1] = its end
        end
    end
    return lines
end
Upgrades.WHOLE = { dme = "dm", dmw = "dm", dmn = "dm", smg = "sm", sml = "sm", sma = "sm", smc = "sm", lbrs = "brs",
    ubrs = "brs" }
-- Whether a line is for a dungeon or raid (Dungeons.lua), by its word or that for all of its parts; what a boss of another
-- part has is not.
function Upgrades.Within(its, from)
    if not its.from or from[1] ~= its.from and from[1] ~= Upgrades.WHOLE[its.from] then return false end
    local who = not from.quest and from[2]
    return not who or Dungeons.Whose(its, who) ~= nil or not Dungeons.Elsewhere(its, who)
end

local holders                                       -- [an item's number] = its line
local function From(id)
    if not holders then
        holders = {}
        for _, its in ipairs(Upgrades.Lines()) do
            for number in its[3]:gmatch("%d+") do holders[tonumber(number)] = its end
        end
    end
    return holders[id]
end

-- Whether it was for a quest that he has done: that gives nothing any more, and stays so.
local over = {}
local function Gone(from)
    if not (from and from.quest) then return false end
    if over[from] then return true end
    for number in from.quest:gmatch("%d+") do
        if Game.Finished(tonumber(number)) then
            over[from] = true
            return true
        end
    end
    return false
end

-- The numbers of those for a class and a role.
local function Chosen(class, role)
    local list, best = {}, BEST[class]
    for number in (best and (best[role] or best[1]) or ""):gmatch("%d+") do
        local id = tonumber(number)
        local side = From(id).side
        if not side or side == (Game.Alliance() and 2 or 1) then list[#list + 1] = id end
    end
    return list
end

-- All there are for him, as the page is drawn: those of PVP as PvpGear.lua has them, the others with where they are from; in
-- the half for dungeons and raids those of UpgradesPve.lua. Without what a quest gave that he has done, unless he has it.
local pool, class
local sorted                                        -- the same by the game's word for what each is, as somebody asks
local function Sorted()
    if not sorted then
        sorted = {}
        for _, its in ipairs(pool) do
            local word = Character.Into(its.id)
            if word then
                sorted[word] = sorted[word] or {}
                table.insert(sorted[word], its)
            end
        end
    end
    return sorted
end
local function Gather()
    local set, others
    if ns.Pve() then
        class, family = Character.Class(), ns.UpgradesPve.Family()
        pool, others = {}, family and ns.UpgradesPve.All(family)
    else
        set, _, class = HonorGear.Mine()
        local role = set and set.role
        family = FAMILY[role or class]
        pool, others = family and PvpGear.All(class, set) or {}, {}
        for i, id in ipairs(family and Chosen(class, role) or ns.EMPTY) do others[i] = { id = id, from = From(id) } end
    end
    for _, its in ipairs(others or ns.EMPTY) do
        if not Gone(its.from) or Character.Has(its.id) then pool[#pool + 1] = { id = its.id, from = its.from } end
    end
    kinds, bases, into, sorted, his = {}, {}, {}, nil, Character.Level()
end

-- The game is asked for all of them ahead of time, for the page to have them as it opens: so many at once, and the others
-- after them.
local PORTION, PAUSE = 60, 0.3
local round = 0
local function Asking(list, from, mine)
    if mine ~= round then return end
    for i = from, math.min(#list, from + PORTION - 1) do Told(list[i].id) end
    if from + PORTION <= #list then ns.After(PAUSE, function() Asking(list, from + PORTION, mine) end) end
end
function Upgrades.Ask()
    if not ns.char then return end
    Gather()
    round = round + 1
    Asking(pool, 1, round)
end

function Upgrades.Find(id)
    for _, its in ipairs(pool or ns.EMPTY) do
        if its.id == id then return its end
    end
    -- One on the list of another role than the one in view.
    return PvpGear.Find(id) or From(id) and { id = id, from = From(id) } or nil
end

-- What a dungeon or raid has for him: { who (who has it there, as in FROM), quest, side, done (its quest is), pieces: { id,
-- from, mine, better (than what he wears in its place) } each } each; of what the game has yet to tell of nothing yet.
function Upgrades.Has(place)
    Gather()
    local list, late = {}, false
    for _, its in ipairs(family and ns.UpgradesPve.Of(place, family) or ns.EMPTY) do
        local from = its.from
        local line, done = { who = from[2] or "other", quest = from.quest, side = from.side, pieces = {} }, Gone(from)
        for _, piece in ipairs(its.pieces) do
            local id = piece.id
            late = late or Awaited(id)
            piece.mine = Character.Has(id)
            local kind = Character.Place(id)
            -- Whether it is for him at all: a trinket or a relic that does him no good is not, nor what a quest gave that he
            -- has done.
            local use = (kind == "trinket" or kind == "relic") and Worth(id, kind) > 0
                or kind ~= "trinket" and kind ~= "relic" and Meant(id, kind == "main" and "onehand" or kind)
            if Told(id) and (use and not done or piece.mine) then
                piece.better = not piece.mine and Upgrades.Beats(id)
                table.insert(line.pieces, piece)
            end
        end
        if line.pieces[1] then list[#list + 1] = line end
    end
    if late then ns.After(PATIENCE, ns.Again) end
    return list
end

-- How many of what each dungeon and raid has for him are better than what he wears: { [its key] = how many }; nil while the
-- game has yet to tell of some of them.
function Upgrades.Upgrades()
    Gather()
    local found, many, late = {}, {}, false
    for _, its in ipairs(pool) do
        local from = its.from
        late = late or from ~= nil and Awaited(its.id)
        if from and Upgrades.Beats(its.id) and not Character.Has(its.id) then
            found[from] = found[from] or {}
            table.insert(found[from], its.id)
        end
    end
    if late then
        ns.After(PATIENCE, ns.Again)
        return nil
    end
    for _, its in ipairs(Dungeons.LIST) do
        local seen = {}                     -- two bosses may have the same piece
        for from, ids in pairs(found) do
            for _, id in ipairs(Upgrades.Within(its, from) and ids or ns.EMPTY) do
                if not seen[id] then seen[id], many[its.key] = true, (many[its.key] or 0) + 1 end
            end
        end
    end
    return many
end

------------------------------------------------------------------ the way up

-- The weapons of the last rank cost the same, so the best for him stands for all of them: of those that give as much one he
-- has, else the most like the one in his hand. A lesser one stays where he has it. list: the best of them last.
local SAME_WORTH = 0.98
local function Alike(list, worn)
    local most, first, sort = 0, nil, worn and Character.Sort(worn)
    local function Like(its) return (its.mine and 2 or 0) + (Character.Sort(its.id) == sort and 1 or 0) end
    for _, its in ipairs(list) do
        if its.key == "rank" then most = its.worth end
    end
    for _, its in ipairs(list) do
        local best = its.key == "rank" and its.worth >= most * SAME_WORTH
        if best and (not first or Like(its) > Like(first)) then first = its end
    end
    for i = #list, 1, -1 do
        if list[i].key == "rank" and list[i] ~= first and not list[i].mine then table.remove(list, i) end
    end
    return list
end

-- What is better for a place than what he wears there, the least of it first; what that is worth; and whether the game has
-- yet to tell of some of it. other: the second place for the same, whose piece is no choice for this one; nor is for the
-- left hand the weapon in the right one; nor one more insignia beside one.
local function Better(slot, kind, other)
    local worn, late = Character.Worn(slot), false
    local base, list, beside = Base(slot, kind), {}, {}
    local fellow = other or slot == OFF and MAIN
    fellow = fellow and Character.Worn(fellow)
    local free = family.always[fellow or 0] == INSIGNIA
    -- A rogue with a dagger in the right hand has it for what only a dagger can do, and one without for a slower weapon.
    local dagger
    if class == "ROGUE" and slot == MAIN and worn then dagger = Character.Sort(worn) == DAGGER end
    for _, place in ipairs(PLACES) do
        for _, at in ipairs({ place[1], place[3] }) do
            local group = at ~= slot and Character.Worn(at) and Once(Character.Worn(at))
            if group then beside[group] = true end
        end
    end
    local function Look(its)
        local id = its.id
        local has_ = id == worn or id == fellow or free and ANYONE[id] == INSIGNIA
        local meant = dagger == nil or (Character.Sort(id) == DAGGER) == dagger
        if not has_ and meant and not beside[Once(id) or 0] then
            local needs = math.max(its.level or 0, Character.Meant(id))
            late = late or Awaited(id)
            local use = kind == "trinket" or kind == "relic" or Meant(id, kind)
            if Told(id) and not (his > 0 and needs > his) and use then
                its.worth = Worth(id, kind)
                if its.worth > base * LEAST then list[#list + 1] = its end
            end
        end
    end
    -- One of a sort goes in there or not, and so do all of it.
    for _, some in pairs(Sorted()) do
        if Fits(some[1].id, kind) then
            for _, its in ipairs(some) do Look(its) end
        end
    end
    table.sort(list, function(a, b)
        if a.worth ~= b.worth then return a.worth < b.worth end
        return a.id < b.id
    end)
    for _, its in ipairs(list) do
        if its.mine == nil then its.mine = Character.Has(its.id) end
    end
    return Alike(list, worn), base, late
end

-- Whether a piece is better than what he wears in its place, of two the lesser one; as he is armed now.
function Upgrades.Beats(id)
    if not (Told(id) and family) or his > 0 and Character.Meant(id) > his then return false end
    for _, its in ipairs(Slots(id, class)) do
        local slot, kind, free = its[1], its[2], its[3]
        if not free and (kind == "trinket" or kind == "relic" or Meant(id, kind))
            and Worth(id, kind) > Base(slot, kind) * LEAST then return true end
    end
    return false
end

-- How near a piece is. 1: he can buy it now. 2: he can set out for it, to a dungeon, a quest, a trade or a vendor, or for
-- honor, marks, the next rank or the next standing. 3: all else, which is raids, later ranks and standings.
local RAIDS, HONORED = { barrow = true, hyjal = true, onyxia = true }, 6
function Upgrades.Near(its)
    if its.from then
        return (RAIDS[its.from[1]] or its.from[1] == "watchers" and its.from[2] > HONORED) and 3 or 2
    end
    if PvpGear.Ready(its) then return 1 end
    for _, part in ipairs(PvpGear.Whole(its)) do
        if (part.what == "rank" or part.what == "standing") and part.need > part.have + 1 then return 3 end
    end
    return its.of and 3 or 2
end

-- The next step up: of what is nearest the best, of what is far the least; and better than what he has in his bags for it.
-- Out(id): whether it is no choice.
local function Next(list, Out)
    local best, near
    for _, its in ipairs(list) do
        if its.mine then
            best, near = nil, nil
        elseif not Out(its.id) then
            local how = Upgrades.Near(its)
            if not near or how < near or how == near and how < 3 then best, near = its, how end
        end
    end
    return best
end

-- The next step up for each of his places that has one: { slot, kind, its } each, of two rings and trinkets for the lesser
-- one; nil while the game has yet to tell of some of them.
function Upgrades.List()
    Gather()
    local rows, late, crafted, main, both = {}, false, nil, nil, false
    -- What is told for the right hand is none for the left one too, and nothing is where that takes both; and of what the
    -- trades make for this level only one can be worn, so that it is told where it gives the most.
    local function Taken(id) return id == main end
    local function Made(id) return id == main or Once(id) == 3 end
    for _, place in ipairs(PLACES) do
        local slot, other = place[1], place[3]
        if other then
            local one, two = Character.Worn(slot), Character.Worn(other)
            local lesser = one and (not two or Worth(two, place[2], other) < Worth(one, place[2], slot))
            if lesser then slot, other = other, slot end
        end
        local kind = family and KindIn(slot, class)
        both = both or kind == "twohand"
        if kind and not (both and slot == OFF) then
            local list, base, waits = Better(slot, kind, other)
            late = late or waits
            local its = Next(list, Taken)
            if slot == MAIN then main = its and its.id end
            local row = its and { slot = slot, kind = kind, its = its, list = list, more = its.worth - base }
            if row then
                rows[#rows + 1] = row
                if Once(its.id) == 3 and (not crafted or row.more > crafted.more) then crafted = row end
            end
        end
    end
    if late then
        ns.After(PATIENCE, ns.Again)
        return nil
    end
    for i = #rows, 1, -1 do
        local row = rows[i]
        if Once(row.its.id) == 3 and row ~= crafted then
            row.its = Next(row.list, Made)
            if not row.its then table.remove(rows, i) end
        end
    end
    return rows
end

local SOLD = { made = true, booty = true, watchers = true }     -- what is no place where something is dropped
-- The whole way up for one of them, and what kind of thing goes there. In the half for dungeons and raids of what is dropped
-- in one place the best alone, beside what he has and his goal: the place's own page has all of it.
function Upgrades.Way(slot)
    Gather()
    local kind, other = family and KindIn(slot, class), nil
    for _, place in ipairs(PLACES) do
        if place[1] == slot then other = place[3] elseif place[3] == slot then other = place[1] end
    end
    local list = kind and Better(slot, kind, other) or {}
    local best = {}
    for i = #list, 1, -1 do
        local its = list[i]
        local place = ns.Pve() and not its.from.quest and its.from[1]
        if place and not SOLD[place] then
            if best[place] and not its.mine and not ns.GearGoal.Is(its.id) then table.remove(list, i) end
            best[place] = true
        end
    end
    return list, kind
end

------------------------------------------------------------------ where it comes from, in words

-- Of a quest the Horde and the Alliance have by different names, his side's.
local function Side(words)
    local one, two = words:match("^(.-)/(.+)$")
    return one and (Game.Alliance() and two or one) or words
end

-- Who has something in a dungeon or raid, in words: a quest, all that walks there, one by his name, or several; whole: all
-- of their names.
function Upgrades.Whose(who, quest, whole)
    if quest then return W.QUEST_OF:format(Side(who)) end
    if who:find("/", 1, true) then return whole and who:gsub("/", ", ") or W.DROPS.several end
    return W.DROPS[who] or who
end

-- What a dungeon is called, by the word for it here: as Dungeons.lua has it, or where that has it in parts alone, its own.
local names
local function Called(place)
    if not names then
        names = {}
        for _, its in ipairs(ns.Dungeons.LIST) do
            if its.from then names[its.from] = names[its.from] == nil and its.key or false end
        end
    end
    return W.FROM[place] or names[place] and ns.Dungeons.Name(names[place]) or place
end

-- The place, and who has it there; nil for what honor buys, which has a price in its stead. whole: all who have it.
function Upgrades.Place(its, whole)
    local from, key = its.from, its.key
    if not from then
        if key == "arena" then return W.ARENA, its.seller end
        local now = its.standing and Game.StandingName(its.standing)
        if its.quest then return Game.FieldName(key), W.QUEST_OF:format(its.quest) end
        return now and W.STANDS:format(ns.Totals.Short(Game.FieldName(key) or "", key), now) or nil, its.seller
    end
    local place, who = Called(from[1]), from[2]
    if from[1] == "made" then return who, place end
    if from[1] == "watchers" then return W.STANDS:format(place, Game.StandingName(who) or ""), WATCHER end
    if from[1] == "booty" then return place, W.STANDS:format(VENDOR, W.REALS:format(who)) end
    return place, who and Upgrades.Whose(who, from.quest, whole) or nil
end

-- The same under the game's own tooltip of it; and for a token what it is, and who trades it.
function Upgrades.Tell(its)
    local place, who = Upgrades.Place(its, true)
    local told = { { place, who or " " } }
    if its.from.token then
        told[2] = { W.TOKEN, its.from.token }
        told[3] = { W.TRADED, TRADER }
    end
    return told
end
