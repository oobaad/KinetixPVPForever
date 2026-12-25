local ADDON, ns = ...

-- The other ways in: the typed command /kpp, or /kpvp and /opl as it was before, and a key of the player's choice, set in
-- the game's own Keybindings under the addon's name (Bindings.xml), as is one that calls for help (WorldFights.lua); none is
-- set to begin with. "/kpp card" turns the card after a game off or on; "/kpp settings" opens that page, and so does the
-- button in the game's own Options, where it stands among the addons.
-- The first time it runs on an account, the chat says how it is opened, and what it tells the guild and friends.

BINDING_NAME_KINETIXPVPFOREVER_TOGGLE = ns.W.KEY
BINDING_NAME_KINETIXPVPFOREVER_HELP = ns.W.HELP_KEY
KinetixPVPForever_Toggle = ns.Safe(function() ns.Toggle() end)
KinetixPVPForever_Help = ns.Safe(function() ns.WorldFights.Call() end)

SLASH_KINETIXPVPFOREVER1, SLASH_KINETIXPVPFOREVER2, SLASH_KINETIXPVPFOREVER3 = "/kpp", "/kpvp", "/opl"
SlashCmdList["KINETIXPVPFOREVER"] = ns.Safe(function(words)
    local word = words:lower():match("^%s*(%a+)%s*$")
    if word == "card" then return ns.ResultCard.Switch() end
    if word ~= "settings" and word ~= "options" then return ns.Toggle() end
    ns.Page("settings")
end)

-- What stands in the game's Options: the name, one line, and the button. In a fight no addon may close that window.
local LEFT, HEAD, STEP = 16, 16, 28
local function Listed()
    if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
    local panel = CreateFrame("Frame")
    panel:Hide()
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", LEFT, -HEAD)
    title:SetText(ns.NAME .. " " .. ns.VERSION)
    local words = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    words:SetPoint("TOPLEFT", LEFT, -HEAD - STEP)
    words:SetText(ns.W.OPTIONS_WORDS)
    local button = ns.Look.Chip(panel, function()
        if ns.InFight() then return ns.Character.Refuse(ERR_NOT_IN_COMBAT or ns.W.IN_FIGHT) end
        if SettingsPanel then HideUIPanel(SettingsPanel) end
        ns.Page("settings")
    end)
    -- Only once it is seen its size on the screen is known, and with it how thin its edge can be.
    ns.Script(panel, "OnShow", function()
        button.Put(ns.W.OPEN_SETTINGS, "LEFT", LEFT, HEAD + 2 * STEP + ns.Look.PLATE / 2, { lit = true })
    end)
    local category = Settings.RegisterCanvasLayoutCategory(panel, ns.NAME)
    Settings.RegisterAddOnCategory(category)
    return button
end
ns.On({ "ADDON_LOADED" }, function(_, name)
    if name == ADDON then ns.Listed = Listed() end
end)

ns.On({ "PLAYER_ENTERING_WORLD" }, function()
    if not ns.new then return end
    ns.new = nil
    DEFAULT_CHAT_FRAME:AddMessage(ns.NAME .. ": " .. ns.W.WELCOME)
    DEFAULT_CHAT_FRAME:AddMessage(ns.W.WELCOME_SHARES)
end)
