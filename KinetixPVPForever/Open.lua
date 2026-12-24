local _, ns = ...

-- The other ways in: the typed command /kpp, or /kpvp and /opl as it was before, and a key of the player's choice, set in
-- the game's own Keybindings under the addon's name (Bindings.xml), as is one that calls for help (Fights.lua); none is
-- set to begin with. "/kpp card" turns the card after a game off or on.
-- The first time it runs on an account, the chat says how it is opened, and what it tells the
-- guild and friends.

BINDING_NAME_KINETIXPVPFOREVER_TOGGLE = ns.W.KEY
BINDING_NAME_KINETIXPVPFOREVER_HELP = ns.W.HELP_KEY
KinetixPVPForever_Toggle = ns.Safe(function() ns.Toggle() end)
KinetixPVPForever_Help = ns.Safe(function() ns.Fights.Call() end)

SLASH_KINETIXPVPFOREVER1, SLASH_KINETIXPVPFOREVER2, SLASH_KINETIXPVPFOREVER3 = "/kpp", "/kpvp", "/opl"
SlashCmdList["KINETIXPVPFOREVER"] = ns.Safe(function(words)
    if words:lower():match("^%s*card%s*$") then ns.Card.Switch() else ns.Toggle() end
end)

ns.On({ "PLAYER_ENTERING_WORLD" }, function()
    if not ns.new then return end
    ns.new = nil
    DEFAULT_CHAT_FRAME:AddMessage(ns.NAME .. ": " .. ns.W.WELCOME)
    DEFAULT_CHAT_FRAME:AddMessage(ns.W.WELCOME_SHARES)
end)
