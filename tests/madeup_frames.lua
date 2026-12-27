-- What the made-up game (madeup_game.lua) is built on: frames, textures, writing, buttons, check boxes, boxes to write in,
-- scroll frames, the tooltip and the fight switch.
-- usage: local Base = dofile("tests/madeup_frames.lua"); local w = Base(addonDir, opt)
-- It is strict: a call it does not know is an error, and a call the game forbids in a fight is noted in w.blocked and does
-- nothing. A call added here is made up from the client's own description of it (Blizzard_APIDocumentationGenerated) or the
-- game's code that uses it, what it hands back included.
-- opt: inFight.

local FONTS = { GameFontHighlight = true, GameFontNormal = true, QuestTitleFont = true, QuestFont = true,
    GameFontNormalSmall = true, GameFontHighlightSmall = true, GameFontDisableSmall = true, QuestFontNormalSmall = true,
    NumberFontNormal = true, GameFontNormalLarge = true }
local SMALL = { GameFontNormalSmall = true, GameFontHighlightSmall = true, GameFontDisableSmall = true,
    QuestFontNormalSmall = true }
local LINE = { QuestTitleFont = 18, QuestFont = 14, GameFontNormal = 13, GameFontHighlight = 13, GameFontNormalLarge = 16 }
local TEMPLATES = { BackdropTemplate = true, UIPanelCloseButton = true, SecureActionButtonTemplate = true,
    UIPanelButtonTemplate = true }
local KINDS = { Frame = true, Button = true, CheckButton = true, EditBox = true, ScrollFrame = true, ModelScene = true }
-- What the game forbids an addon to do to one of its secure buttons in a fight.
local GUARDED = { Show = true, Hide = true, SetShown = true, SetAttribute = true, SetPoint = true, ClearAllPoints = true,
    SetAllPoints = true, SetFrameLevel = true, SetFrameStrata = true, SetSize = true, SetWidth = true, SetHeight = true,
    EnableMouse = true, SetParent = true, RegisterForClicks = true, Enable = true, Disable = true, SetEnabled = true }

-- What a piece of writing shows, its color codes and pictures left out.
local function Bare(text)
    text = tostring(text or "")
    return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "#"))
end

return function(_, opt)
    opt = opt or {}
    local w = { inFight = opt.inFight or false, said = {}, timers = {}, sounds = {}, blocked = {}, frames = {}, texts = {},
        textures = {} }
    local env = {}
    w.env = env

    local any = {}
    function any.Show(self)
        if not self.shown then
            self.shown = true
            if self.scripts and self.scripts.OnShow then self.scripts.OnShow(self) end
        end
    end
    function any.Hide(self)
        if self.shown then
            self.shown = false
            if self.scripts and self.scripts.OnHide then self.scripts.OnHide(self) end
        end
    end
    function any.SetShown(self, on) if on then self:Show() else self:Hide() end end
    function any.IsShown(self) return self.shown end
    -- Shown, and everything it stands in shown too.
    function any.IsVisible(self)
        local f = self
        while f do
            if not f.shown then return false end
            f = f.parent
        end
        return true
    end
    function any.SetSize(self, width, height) self.width, self.height = width, height end
    function any.SetWidth(self, width) self.width = width end
    function any.SetHeight(self, height) self.height = height end
    function any.GetWidth(self) return self.width or 0 end
    function any.GetHeight(self) return self.height or 0 end
    function any.SetPoint(self, ...) self.points[#self.points + 1] = { ... } end
    function any.ClearAllPoints(self) self.points = {} end
    function any.SetAllPoints(self, other) self.points = { { "ALL", other } } end
    function any.GetParent(self) return self.parent end
    function any.SetParent(self, parent) self.parent = parent end
    function any.GetName(self) return self.name end
    function any.SetAlpha(self, alpha) self.alpha = alpha end
    function any.SetScale(self, scale) self.scale = scale end
    function any.IsMouseOver(self) return self.mouseOver == true end

    local kinds = { Frame = {}, Button = {}, CheckButton = {}, EditBox = {}, ScrollFrame = {}, ModelScene = {}, Texture = {},
        FontString = {} }
    local region

    local function frameMethods(m)
        function m.SetFrameStrata(self, strata) self.strata = strata end
        function m.SetToplevel(self, on) self.toplevel = on end
        function m.EnableMouse(self, on) self.mouse = on end
        function m.EnableMouseWheel(self, on) self.wheel = on end
        function m.SetClampedToScreen(self, on) self.clamped = on end
        function m.SetHitRectInsets(self, left, right, top, bottom) self.hit = { left, right, top, bottom } end
        function m.CreateTexture(self, _, layer) return region("Texture", nil, self, layer) end
        function m.CreateFontString(self, _, layer, font)
            if not FONTS[font] then error("no such font: " .. tostring(font)) end
            local text = region("FontString", nil, self, layer)
            text.font = font
            return text
        end
        function m.SetScript(self, name, fn) self.scripts[name] = fn end
        function m.GetScript(self, name) return self.scripts[name] end
        -- A script added after the one already there, which stays.
        function m.HookScript(self, name, fn)
            local before = self.scripts[name]
            self.scripts[name] = before and function(...)
                before(...)
                fn(...)
            end or fn
        end
        function m.RegisterEvent(self, event) self.events[event] = true end
        function m.RegisterUnitEvent(self, event, unit) self.events[event] = unit end
        function m.UnregisterEvent(self, event) self.events[event] = nil end
        function m.EnableKeyboard(self, on) self.keyboard = on end
        function m.IsKeyboardEnabled(self) return self.keyboard end
        function m.SetPropagateKeyboardInput(self, on)
            if w.inFight then
                w.blocked[#w.blocked + 1] = "SetPropagateKeyboardInput"
                return
            end
            self.passing = on
        end
        function m.GetPropagateKeyboardInput(self) return self.passing end
        function m.SetFrameLevel(self, level) self.level = level end
        function m.GetFrameLevel(self) return self.level end
        function m.RegisterForClicks(self, ...) self.clicks = { ... } end
        function m.SetAttribute(self, name, value) self.attributes[name] = value end
        function m.GetAttribute(self, name) return self.attributes[name] end
        function m.GetEffectiveScale() return 1 end
    end
    for name in pairs(KINDS) do frameMethods(kinds[name]) end

    local B = kinds.Button
    function B.SetText(self, text) self.label = text end
    function B.GetText(self) return self.label end
    function B.Enable(self) self.enabled = true end
    function B.Disable(self) self.enabled = false end
    function B.SetEnabled(self, on) self.enabled = on == true end
    function B.IsEnabled(self) return self.enabled end
    function B.LockHighlight(self) self.locked = true end
    function B.UnlockHighlight(self) self.locked = false end
    for _, state in ipairs({ "Normal", "Pushed", "Disabled", "Highlight" }) do
        B["Set" .. state .. "Texture"] = function(self, file, blend)
            local t = region("Texture", nil, self, "ARTWORK")
            t.file, t.blend = file, blend
            self[state .. "Texture"] = t
        end
        B["Get" .. state .. "Texture"] = function(self) return self[state .. "Texture"] end
    end

    -- A check box: a button with a tick, as the client describes it (SimpleCheckboxAPI): the tick a plain yes or no,
    -- no until set; a picture for the tick, and one for the tick of a box that is disabled.
    local C = kinds.CheckButton
    for name, fn in pairs(B) do C[name] = fn end
    function C.SetChecked(self, checked)
        if checked ~= nil and type(checked) ~= "boolean" then error("a tick is yes or no: " .. tostring(checked)) end
        self.checked = checked == true
    end
    function C.GetChecked(self) return self.checked == true end
    for _, state in ipairs({ "Checked", "DisabledChecked" }) do
        C["Set" .. state .. "Texture"] = function(self, file)
            local t = region("Texture", nil, self, "ARTWORK")
            t.file = file
            self[state .. "Texture"] = t
        end
        C["Get" .. state .. "Texture"] = function(self) return self[state .. "Texture"] end
    end

    local E = kinds.EditBox
    function E.SetAutoFocus(self, on) self.autoFocus = on end
    function E.SetFontObject(self, font)
        if not FONTS[font] then error("no such font: " .. tostring(font)) end
        self.font = font
    end
    function E.SetTextInsets(self, ...) self.insets = { ... } end
    function E.SetText(self, text)
        self.text = text
        if self.scripts.OnTextChanged then self.scripts.OnTextChanged(self, false) end
    end
    function E.GetText(self) return self.text or "" end
    function E.SetFocus(self)
        self.focus = true
        if self.scripts.OnEditFocusGained then self.scripts.OnEditFocusGained(self) end
    end
    function E.ClearFocus(self)
        if not self.focus then return end
        self.focus = false
        if self.scripts.OnEditFocusLost then self.scripts.OnEditFocusLost(self) end
    end
    function E.HasFocus(self) return self.focus == true end

    local S = kinds.ScrollFrame
    function S.SetScrollChild(self, child) self.child = child end
    function S.SetVerticalScroll(self, value) self.vscroll = value end
    function S.GetVerticalScroll(self) return self.vscroll or 0 end

    local T = kinds.Texture
    function T.SetTexture(self, file) self.file = file end
    function T.SetTexCoord(self, ...) self.coords = { ... } end
    function T.SetVertexColor(self, r, g, b, a) self.color = { r, g, b, a } end
    function T.SetBlendMode(self, mode) self.blend = mode end
    function T.SetColorTexture(self, r, g, b, a) self.flat = { r, g, b, a } end
    function T.SetDesaturated(self, on) self.gray = on end

    local F = kinds.FontString
    function F.SetText(self, text) self.text = text end
    function F.GetText(self) return self.text end
    function F.SetJustifyH(self, side) self.justify = side end
    function F.SetJustifyV(self, side) self.justifyV = side end
    function F.SetTextColor(self, r, g, b) self.color = { r, g, b } end
    function F.SetSpacing(self, gap) self.spacing = gap end
    function F.SetWordWrap(self, on) self.wrap = on end
    function F.SetFontObject(self, font)
        if not FONTS[font] then error("no such font: " .. tostring(font)) end
        self.font = font
    end
    -- Writing here is 6 wide a letter, 5 in the small fonts, 8 in the title font.
    function F.GetUnboundedStringWidth(self)
        local per = SMALL[self.font] and 5 or self.font == "QuestTitleFont" and 8 or 6
        return #Bare(self.text) * per
    end
    function F.GetStringWidth(self)
        local wide = self:GetUnboundedStringWidth()
        return self.width and self.width > 0 and math.min(wide, self.width) or wide
    end
    function F.GetStringHeight(self)
        local line = LINE[self.font] or 12
        if not self.text or self.text == "" then return 0 end
        if not (self.width and self.width > 0) then return line end
        return math.max(1, math.ceil(self:GetUnboundedStringWidth() / self.width)) * line
    end

    local meta = { __index = function(self, key)
        local method = kinds[self.kind][key] or any[key]
        if method and self.template == "SecureActionButtonTemplate" and GUARDED[key] and w.inFight then
            return function() w.blocked[#w.blocked + 1] = key .. " on a secure button" end
        end
        if method then return method end
        if key == "SetBackdrop" and self.template == "BackdropTemplate" then
            return function(me, backdrop) me.backdrop = backdrop end
        end
        return nil
    end }

    function region(kind, name, parent, layer)
        local r = setmetatable({ kind = kind, name = name, parent = parent, layer = layer, shown = true, scripts = {},
            events = {}, points = {}, attributes = {}, keyboard = false, passing = false, enabled = true,
            level = parent and (parent.level or 0) + 1 or 0 }, meta)
        if KINDS[kind] then w.frames[#w.frames + 1] = r end
        if kind == "FontString" then w.texts[#w.texts + 1] = r end
        if kind == "Texture" then w.textures[#w.textures + 1] = r end
        return r
    end

    function env.CreateFrame(kind, name, parent, template)
        if not KINDS[kind] then error("no such kind of frame: " .. tostring(kind)) end
        if template ~= nil and not TEMPLATES[template] then error("no such template: " .. tostring(template)) end
        if template == "SecureActionButtonTemplate" and w.inFight then
            w.blocked[#w.blocked + 1] = "a secure button made in a fight"
        end
        local f = region(kind, name, parent)
        f.template = template
        if name then
            if env[name] ~= nil then error("made twice: " .. name) end
            env[name] = f
        end
        return f
    end

    env._G = env
    env.UIParent = region("Frame", "UIParent")
    env.DEFAULT_CHAT_FRAME = { AddMessage = function(_, text) w.said[#w.said + 1] = text end }
    env.InCombatLockdown = function() return w.inFight end
    env.C_Timer = { After = function(seconds, fn) w.timers[#w.timers + 1] = { seconds, fn } end }
    env.SlashCmdList = {}
    env.PlaySound = function(id) w.sounds[#w.sounds + 1] = id end
    env.SOUNDKIT = { IG_QUEST_LOG_OPEN = 844, IG_QUEST_LOG_CLOSE = 845, IG_MAINMENU_OPTION_CHECKBOX_ON = 856,
        IG_MAINMENU_OPTION_CHECKBOX_OFF = 857, U_CHAT_SCROLL_BUTTON = 1115, IG_CHARACTER_INFO_TAB = 841 }
    -- The game's tooltip.
    local tip = { lines = {}, shown = false }
    function tip.SetOwner(self, owner, anchor) self.owner, self.anchor, self.lines, self.item = owner, anchor, {}, nil end
    function tip.AddLine(self, text, r, g, b, wrap) self.lines[#self.lines + 1] = { text = text, color = { r, g, b }, wrap = wrap } end
    -- A line in two halves, the right one at the tooltip's right (each with its color), as the game's own.
    function tip.AddDoubleLine(self, left, right, r, g, b, r2, g2, b2)
        self.lines[#self.lines + 1] = { text = left, right = right, color = { r, g, b }, rightColor = { r2, g2, b2 } }
    end
    -- An item by its number.
    function tip.SetItemByID(self, itemID) self.item = { itemID = itemID } end
    function tip.SetCurrencyByID(self, currencyID) self.item = { currencyID = currencyID } end
    function tip.Show(self) self.shown = true end
    -- Put away, it is no one's any more.
    function tip.Hide(self) self.shown, self.owner = false, nil end
    function tip.IsShown(self) return self.shown end
    function tip.GetOwner(self) return self.owner end
    function tip.IsOwned(self, frame) return self.owner == frame end
    env.GameTooltip = tip
    w.tooltip = tip
    for _, name in ipairs({ "pairs", "ipairs", "type", "pcall", "rawget", "tostring", "tonumber", "select", "error", "next",
        "setmetatable", "string", "table", "math" }) do
        env[name] = _G[name]
    end

    -- The game's side of things.
    function w.fire(event, ...)
        for _, f in ipairs(w.frames) do
            local on = f.events[event]
            if on and (on == true or on == (...)) and f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
        end
        if w.after then w.after(w, event) end
    end
    -- A click on a button, as the game gives it: nothing where it is hidden or disabled. True where it was clicked.
    function w.click(button, mouse)
        if not (button and button:IsVisible() and button.enabled ~= false) then return false end
        -- The game ticks or unticks a check box itself before the box's own script hears of the click (its own
        -- windows read the new tick there: the addon list's "load out of date addons" box).
        if button.kind == "CheckButton" then button.checked = not button.checked end
        local fn = button.scripts.OnClick
        if fn then fn(button, mouse or "LeftButton", false) end
        return fn ~= nil
    end
    -- The pointer moves onto a frame, or off it.
    function w.enterFrame(f) if f.scripts.OnEnter then f.scripts.OnEnter(f) end end
    function w.leaveFrame(f) if f.scripts.OnLeave then f.scripts.OnLeave(f) end end
    -- Letters typed into a search box: what it holds then.
    function w.typeIn(box, text)
        box.text = text
        if box.scripts.OnTextChanged then box.scripts.OnTextChanged(box, true) end
    end
    -- A fight begins: the game tells addons first, then holds them back.
    function w.fight()
        w.fire("PLAYER_REGEN_DISABLED")
        w.inFight = true
    end
    function w.peace()
        w.inFight = false
        w.fire("PLAYER_REGEN_ENABLED")
    end
    return w
end
