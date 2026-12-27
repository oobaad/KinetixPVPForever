-- What luacheck looks for. The addon runs in the game's Lua 5.1; the tests run under plain Lua 5.4.
std = "lua51"
max_line_length = 125
include_files = { "KinetixPVPForever/**/*.lua", "KinetixPVPForever_Window/**/*.lua", "tests/*.lua" }

-- What the addon may use of the game, and what it puts there itself.
local GAME = {
    read_globals = { "CreateFrame", "UIParent", "debugstack", "geterrorhandler", "GetBuildInfo", "IsMacClient", "Minimap", "GetMinimapShape", "InCombatLockdown", "C_Timer", "PlaySound",
        "SOUNDKIT", "GameTooltip", "GetCursorPosition", "BreakUpLargeNumbers", "issecretvalue", "GetTime", "GetServerTime",
        "time", "date", "_G", "CreateColor", "DEFAULT_CHAT_FRAME",
        -- What the game tells of honor, the rank, kills, places, the resets and quests (Game.lua).
        "C_CurrencyInfo", "C_MajorFactions", "C_Map", "C_DateAndTime", "C_QuestLog", "Enum", "GetText", "UnitSex",
        "UnitFactionGroup", "GetPVPLifetimeStats", "GetCurrentArenaSeason", "ERR_CHAT_PLAYER_NOT_FOUND_S", "CanDualWield",
        "GetBattlefieldArenaFaction", "C_PvP", "UnitGUID", "UnitTokenFromGUID", "RequestBattlefieldScoreData", "GetNumBattlefieldScores",
        "SetBattlefieldScoreFaction", "C_SeasonInfo",
        "C_Item", "C_PlayerInfo", "C_UIWidgetManager", "GetInstanceInfo", "GetSubZoneText", "GetRealZoneText", "HaveQuestData",
        "GetNumSavedInstances", "GetSavedInstanceInfo", "GetSavedInstanceEncounterInfo", "RequestRaidInfo", "UnitXP", "UnitXPMax",
        "GetAverageItemLevel", "UnitResistance",
        "C_Reputation", "GetStatistic", "UnitName", "UnitRace", "GetLocale", "C_Texture", "GetPhysicalScreenSize",
        "GetNumBattlegroundTypes",
        -- The macros, what he wears and carries, what the vendor takes (Character.lua, MacrosPage.lua), and the chat box (HistoryList.lua).
        "UnitClass", "C_Spell", "C_SpecializationInfo", "C_SpellBook", "C_Container", "GetInventoryItemID", "GetNumMacros", "GetMacroInfo",
        "CreateMacro", "EditMacro", "PickupMacro", "GetMacroSpell", "MacroFrame", "HideUIPanel", "UIErrorsFrame", "ERR_NOT_IN_COMBAT",
        "GetMerchantNumItems", "GetMerchantItemID", "GetMerchantItemCostInfo", "GetMerchantItemCostItem",
        "IsModifiedClick", "ChatFrameUtil",
        -- The action bars and their keys (ActionBars.lua), the settings (GameSettings.lua).
        "GetActionInfo", "C_ActionBar", "GetBindingKey", "GetBindingText", "C_EquipmentSet", "ClearCursor", "GetCursorInfo",
        "PlaceAction", "PickupAction", "C_CVar",
        -- The journal of the mounts (Mounts.lua); a macro taken away again (Character.lua).
        "C_MountJournal", "DeleteMacro", "GetMoney", "C_PaperDollInfo", "GetInventoryItemLink", "GetPlayerInfoByGUID", "C_MerchantFrame",
        -- Guild, communities and friends (Share.lua, GuildPage.lua).
        "C_ChatInfo", "C_BattleNet", "C_Club", "BNGetNumFriends", "C_FriendList", "IsInGuild", "GetNumGuildMembers",
        "GetGuildRosterShowOffline", "GetGuildRosterInfo", "C_GuildInfo", "GetNormalizedRealmName", "GetRealmName", "BNET_CLIENT_WOW", "WOW_PROJECT_ID",
        "C_CreatureInfo", "LOCALIZED_CLASS_NAMES_MALE", "LOCALIZED_CLASS_NAMES_FEMALE", "RAID_CLASS_COLORS",
        -- The queues, his group and inviting (Game.lua, Queue.lua).
        "GetMaxBattlefieldID", "GetBattlefieldStatus", "GetBattlefieldEstimatedWaitTime", "GetBattlefieldTimeWaited",
        "LE_PARTY_CATEGORY_HOME", "LE_PARTY_CATEGORY_INSTANCE", "UNKNOWNOBJECT", "IsInGroup", "IsInRaid", "GetNumGroupMembers", "UnitIsGroupLeader",
        "UnitIsGroupAssistant", "UnitLevel", "SendChatMessage", "C_SocialQueue", "C_PartyInfo", "BNRequestInviteFriend",
        -- A look at those of his group (KnownPlayers.lua).
        "InspectFrame", "PlayerSpellsFrame", "UnitIsPlayer", "UnitCanAttack", "C_MapExplorationInfo", "C_SuperTrack",
        "CanInspect", "NotifyInspect", "GetInspectHonorData", "UnitGroupRolesAssigned", "UnitIsVisible",
        "hooksecurefunc", "ClearInspectPlayer",
        "UnitIsDeadOrGhost", "C_LFGList", "C_LFGListRoles", "UiMapPoint",
        -- Grouping up: an invitation, a battlemaster's talk window (GroupUp.lua).
        "AcceptGroup", "StaticPopup_FindVisible", "StaticPopup_Show", "GetNextPendingInviteConfirmation", "GetInviteConfirmationInfo", "C_GossipInfo",
        "GetInstanceLockTimeRemaining", "CanShowResetInstances", "RESET_INSTANCES", "GetBattlefieldPortExpiration",
        -- The addon's name in the game's own Options (Commands.lua).
        "Settings", "SettingsPanel",
        -- A druid's forms, and the game's word for the ranks of an ability (Character.lua).
        "GetNumShapeshiftForms", "GetShapeshiftFormInfo", "RANK",
        -- The small menu of a right click (PlayerMenu.lua); the folder of the window (Loader.lua).
        "MenuUtil", "C_AddOns" },
    globals = { "SlashCmdList", "SLASH_KINETIXPVPFOREVER1", "SLASH_KINETIXPVPFOREVER2", "SLASH_KINETIXPVPFOREVER3",
        "KinetixPVPForever", "KinetixPVPForeverChar", "KinetixPVPForeverDB", "BINDING_NAME_KINETIXPVPFOREVER_TOGGLE",
        "KinetixPVPForever_Toggle", "BINDING_NAME_KINETIXPVPFOREVER_HELP", "KinetixPVPForever_Help" },
}
files["KinetixPVPForever/**/*.lua"] = GAME
files["KinetixPVPForever_Window/**/*.lua"] = GAME
files["tests/*.lua"] = { std = "lua54", max_line_length = 150 }
-- It puts its own watch over the language's string.format.
files["tests/strict.lua"] = { std = "lua54", max_line_length = 150, globals = { "string" } }
-- It weighs each file as it is read.
files["tests/light_test.lua"] = { std = "lua54", max_line_length = 150, globals = { "loadfile" } }
-- What the game tells of each piece of gear, a line each.
files["tests/path_things.lua"] = { std = "lua54", max_line_length = false }
files["tests/drop_things.lua"] = { std = "lua54", max_line_length = false }
