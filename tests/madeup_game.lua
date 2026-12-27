-- The made-up game KinetixPVPForever is tested in: frames, writing, buttons, the tooltip and the fight switch
-- (madeup_frames.lua), with a clock of its own, the minimap, and what the game tells of honor, the rank, kills, places, the
-- resets and quests.
-- usage: local World = dofile("tests/madeup_game.lua"); local w = World(addonDir, opt):load():enter()
-- Every call and event is made up from the client's own description (Blizzard_APIDocumentationGenerated): its name, the
-- order of what it is given and hands back. What the client does not say - which source numbers come, what comes before
-- what around a hand-in or a match's end - is the test's to choose, and the tests try either. What was seen in the real
-- game (2026-12-19) it can do as that did: a match's honor comes in one or two parts, its Rank Points with UPDATE_FACTION
-- alone, which names no amount; as a rank is gained the game tells the new one by an event, but for a moment still the
-- points into the one before.
-- opt: saved (the character's saved table from an earlier session), inFight, bare (the game tells nothing at all), game
-- (figures to start with), reset (a moment a game day begins), refuse (pictures the game would not show, by their file),
-- art ("small": the smaller pictures of its newer art; "new": the window's edge as it is now, not the one of the same name
-- it had before; "none": none of it), noScene (it makes no scene for a figure), shared (the saved table all characters have in
-- common).
-- What he fights with - class, abilities, items, macros - and the statistics are madeup_kit.lua's; the action bars, the keys
-- and the game's settings madeup_keys.lua's; how it loads the addon and its window madeup_addons.lua's.

local Base = dofile("tests/madeup_frames.lua")
local LETTERS = dofile("tests/letters.lua")
local PIXELS = tonumber(os.getenv("PIXELS") or "")
local ATLAS = dofile("tests/atlas.lua")
local Tally = dofile("tests/tally.lua")
local Kit, Keys = dofile("tests/madeup_kit.lua"), dofile("tests/madeup_keys.lua")
local Scene = dofile("tests/madeup_scene.lua")
local Share, Group = dofile("tests/madeup_share.lua"), dofile("tests/madeup_group.lua")
local Meet, Wild = dofile("tests/madeup_meet.lua"), dofile("tests/madeup_wild.lua")
local Runs, Addons = dofile("tests/madeup_runs.lua"), dofile("tests/madeup_addons.lua")
-- The addon's name and that of its messages. In the builds from before it was called so (to 0.12.1) both are what their
-- folder is called.
local NAME, PREFIX = "KinetixPVPForever", "KinetixPVP"
local SCREEN = { 1399, 787 }             -- the screen's size in the window's units: 2560 by 1440 dots, 1.83 of them each

-- The Rank Points each rank needs in all.
local RANKS = { 750, 1650, 2700, 3900, 5250, 6750, 8400, 10200, 12150, 14250, 16600, 19100, 21750, 24750 }
local TITLES = { "Scout", "Grunt", "Sergeant", "Senior Sergeant", "First Sergeant", "Stone Guard", "Blood Guard",
    "Legionnaire", "Centurion", "Champion", "Lieutenant General", "General", "Warlord", "High Warlord" }
-- What each unlocks, as the game's table of it has them (2026-12-19): its picture's number and its words.
local GIFTS = { { { 135026, "Faction Tabard" } }, { { 133453, "Insignia Trinket" } }, { { 461814, "Faction Cloak" } },
    { { 133303, "Faction Necklace" } }, { { 134715, "Combat Potions" } }, { { 514261, "Elite Faction Tabard" } },
    { { 132484, "Battle Standard" } }, { { 236972, "Elite Wrist Upgrade" }, { 132501, "Elite Waist Upgrade" } },
    { { 795709, "Elite Boot Upgrade" } }, { { 133832, "Elite Glove Upgrade" } },
    { { 132224, "Black War Mounts" }, { 132251, "Black War Mounts" } },
    { { 134628, "Elite Leg Upgrade" }, { 135055, "Elite Shoulder Upgrade" } },
    { { 132717, "Elite Chest Upgrade" }, { 133074, "Elite Helmet Upgrade" } }, { { 135979, "Weapon Arsenal" } } }
local KNIGHTS = { "Private", "Corporal", "Sergeant", "Master Sergeant", "Sergeant Major", "Knight", "Knight-Lieutenant",
    "Knight-Captain", "Knight-Champion", "Lieutenant Commander", "Commander", "Marshal", "Field Marshal", "Grand Marshal" }
local MAPS = {
    [947] = { mapID = 947, name = "Azeroth", mapType = 1, parentMapID = 0, flags = 0 },
    [1414] = { mapID = 1414, name = "Kalimdor", mapType = 2, parentMapID = 947, flags = 0 },
    [1415] = { mapID = 1415, name = "Eastern Kingdoms", mapType = 2, parentMapID = 947, flags = 0 },
    [1446] = { mapID = 1446, name = "Tanaris", mapType = 3, parentMapID = 1414, flags = 0 },
    [1452] = { mapID = 1452, name = "Winterspring", mapType = 3, parentMapID = 1414, flags = 0 },
    [1434] = { mapID = 1434, name = "Stranglethorn Vale", mapType = 3, parentMapID = 1415, flags = 0 },
    [1424] = { mapID = 1424, name = "Hillsbrad Foothills", mapType = 3, parentMapID = 1415, flags = 0 },
    [9001] = { mapID = 9001, name = "A Cellar", mapType = 5, parentMapID = 9002, flags = 0 },
    [9002] = { mapID = 9002, name = "A Cave", mapType = 4, parentMapID = 1446, flags = 0 },
}
local FIELDS = { [489] = "Warsong Gulch", [529] = "Arathi Basin", [30] = "Alterac Valley", [2997] = "Darkspear Islands",
    [2106] = "Somewhere New", [2996] = "Warsong Gulch" }
-- The game's fonts (Blizzard_Fonts_Shared): file, size, outline.
local FONTS = { GameFontNormal = { "Fonts\\FRIZQT__.TTF", 12, "" }, QuestTitleFont = { "Fonts\\MORPHEUS.ttf", 18, "" },
    NumberFontNormal = { "Fonts\\ARIALN.TTF", 14, "OUTLINE" } }
local LAYERS = { BACKGROUND = true, BORDER = true, ARTWORK = true, OVERLAY = true, HIGHLIGHT = true }

-- One of the builds from before it was called so: what it keeps, makes and tells is found under the names of today all
-- the same.
local function Earlier(w, before)
    local env, Fire = w.env, w.fire
    local function Its(key) return type(key) == "string" and key:find("^" .. NAME) and (key:gsub("^" .. NAME, before)) or nil end
    setmetatable(env, { __index = function(its, key)
        key = Its(key)
        return key and rawget(its, key)
    end, __newindex = function(its, key, value) rawset(its, Its(key) or key, value) end })
    local function Now(prefix) return prefix == before and PREFIX or prefix end
    local chat, net = env.C_ChatInfo, env.C_BattleNet
    if chat then
        local Register, Send = chat.RegisterAddonMessagePrefix, chat.SendAddonMessage
        function chat.RegisterAddonMessagePrefix(prefix) return Register(Now(prefix)) end
        function chat.SendAddonMessage(prefix, ...) return Send(Now(prefix), ...) end
    end
    if net then
        local Send = net.SendGameData
        function net.SendGameData(id, prefix, ...) return Send(id, Now(prefix), ...) end
    end
    function w.fire(event, prefix, ...)
        local message = event == "CHAT_MSG_ADDON" or event == "BN_CHAT_MSG_ADDON"
        return Fire(event, message and prefix == PREFIX and before or prefix, ...)
    end
end

return function(addonDir, opt)
    opt = opt or {}
    local w = Base(addonDir, opt)
    local env = w.env
    -- Friday, December 18, 2026, 2:00 UTC: the game day began Thursday 15:00 UTC, the week Tuesday the 15th 15:00 UTC.
    w.now, w.server = 5000, 1797559200
    w.strange = {}          -- the pieces of the newer art asked for that atlas.lua lacks, by their names
    local RESET = opt.reset or 1797346800
    -- late: how many seconds the points into the rank before are still told once a rank is gained; retold: whether the game
    -- tells of them once more when they are right; season: the number of the season; items: how many of each the character
    -- has, by their number.
    -- bank: those in the bank; reputation: { standing, level, from, to } by the faction's number; played and won: the game's
    -- statistics of battlegrounds; race and sex, as the game numbers it; figure: { low (where its box begins, 0 without),
    -- tall, loads (how often it is asked before
    -- the model is there), box ("points": its corners told as two points; "none": as nothing), wide (the camera's view is
    -- across the scene, not up it), mute (no word of where a point is seen) }.
    local g = { honor = 1200, most = 25000, total = 5350, limit = 4, kills = 812, today = 3, yesterday = 17, max = 5,
        side = 0, map = 1446, sub = "", finished = {}, quests = {}, here = {}, asks = {}, late = 0.3, season = 1, items = {},
        bank = {}, reputation = {}, race = "Orc", sex = 2, tongue = "enUS", figure = { tall = 2.2, loads = 3 } }
    for key, value in pairs(opt.game or {}) do g[key] = value end
    w.game = g

    ------------------------------------------------------------------ more of the widgets

    local meta = getmetatable(env.UIParent)
    local plain, more = meta.__index, {}
    function more.Raise(self) self.raised = (self.raised or 0) + 1 end
    -- Shown or hidden with what it stands in, a frame is told of it too, as the game tells it.
    local listening = {}
    function more.SetScript(self, name, fn)
        if (name == "OnShow" or name == "OnHide") and not listening[self] then
            listening[#listening + 1], listening[self] = self, true
        end
        plain(self, "SetScript")(self, name, fn)
    end
    local function Inner(frame, seen)
        local list = {}
        for _, its in ipairs(listening) do
            local up = its.parent
            while up and up ~= frame do up = up.parent end
            if up and its:IsVisible() == seen then list[#list + 1] = its end
        end
        return list
    end
    for name, seen in pairs({ Show = false, Hide = true }) do
        more[name] = function(self)
            -- In something hidden it is shown or hidden without a word: nothing of it is seen to change.
            if self.shown == seen and self.parent and not self.parent:IsVisible() then
                self.shown = not seen
                return
            end
            local inner = self.shown == seen and Inner(self, seen) or {}
            plain(self, name)(self)
            for _, its in ipairs(inner) do
                if its:IsVisible() ~= seen and its.scripts["On" .. name] then its.scripts["On" .. name](its) end
            end
        end
    end
    function more.RegisterForDrag(self, ...) self.drags = { ... } end
    function more.GetEffectiveScale() return w.scale or 1 end
    function more.GetScale(self) return self.scale or 1 end
    function more.SetScale(self, scale)
        if type(scale) ~= "number" or scale <= 0 then error("no such size: " .. tostring(scale)) end
        self.scale = scale
    end
    function more.GetSize(self) return self.width or 0, self.height or 0 end
    env.UIParent:SetSize(SCREEN[1], SCREEN[2])
    env.UIParent.centerX, env.UIParent.centerY = SCREEN[1] / 2, SCREEN[2] / 2
    -- The middle of a frame that has one, or that stands by its own middle from the screen's, or by the middle of its top from
    -- that of the screen's; kept on the screen, with its margins, where it is to be. All in the frame's own units, which grow
    -- with it (SetScale).
    function more.GetCenter(self)
        local p, size = self.points[1], self.scale or 1
        local hangs = p and p[1] == "TOP" and p[2] == env.UIParent and p[3] == "TOP"
        if self.centerX or not (hangs or p and p[1] == "CENTER") then return self.centerX, self.centerY end
        local across, down = SCREEN[1] / size, SCREEN[2] / size
        local x, y = across / 2 + (p[4] or 0), (hangs and down - self.height / 2 or down / 2) + (p[5] or 0)
        if self.clamped then
            local insets = self.insets or { 0, 0, 0, 0 }
            x = math.max(self.width / 2 - insets[1], math.min(across - self.width / 2 - insets[2], x))
            y = math.max(self.height / 2 - insets[4], math.min(down - self.height / 2 - insets[3], y))
        end
        return x, y
    end
    function more.SetClampRectInsets(self, ...) self.insets = { ... } end
    function more.SetMovable(self, on) self.movable = on end
    function more.SetUserPlaced(self, on)
        if not self.movable then error("a frame that cannot be moved has no place of the user's") end
        self.userPlaced = on
    end
    function more.StartMoving(self)
        if not self.movable then error("a frame that cannot be moved") end
        self.moving = true
    end
    -- Left where it was dragged to (w.drag), the game anchors it anew and remembers the place by its name.
    function more.StopMovingOrSizing(self)
        if not self.moving then return end
        self.moving, self.userPlaced = nil, true
        local x, y = self:GetCenter()
        local size = self.scale or 1
        self.points = { { "CENTER", env.UIParent, "CENTER", x + ((w.dragged[1] or 0) - SCREEN[1] / 2) / size,
            y + ((w.dragged[2] or 0) - SCREEN[2] / 2) / size } }
    end
    -- The pointer takes hold of a frame and lets go of it so far to the right and so far up.
    function w.drag(frame, right, up)
        w.dragged = { right, up }
        frame.scripts.OnDragStart(frame, "LeftButton")
        frame.scripts.OnDragStop(frame)
    end
    -- The pointer goes onto a frame, and so onto all that has it in it; nil: away from all.
    local pointed
    function w.point(frame)
        local before = pointed
        for _, its in ipairs(w.frames) do its.mouseOver = nil end
        pointed = frame
        local its = frame
        while its do its.mouseOver, its = true, its.parent end
        if before and before ~= frame and before:IsVisible() then w.leaveFrame(before) end
        if frame and before ~= frame then w.enterFrame(frame) end
    end
    -- A click: the game tells everyone of the button that goes down, then the frame of the click. A test that clicks on
    -- nothing at all has not found what it was after; beside all frames is false.
    local Click = w.click
    function w.click(piece, mouse)
        if piece == nil then error("a click on a piece there is none of", 2) end
        w.fire("GLOBAL_MOUSE_DOWN", mouse or "LeftButton")
        -- A button hears of the ones it is registered for alone, and that is the left one where it says nothing.
        local hears = piece and piece.clicks or { "LeftButtonUp" }
        if mouse == "RightButton" and not table.concat(hears, " "):find("RightButton", 1, true) then return false end
        return Click(piece, mouse)
    end
    -- A button of the mouse goes down on a frame, the mouse moves so far, seen on the way, and the button comes up again;
    -- stays: it does not. The frame it went down on is told of both, wherever the mouse is by then.
    function w.hold(frame, right, up, button, stays)
        if not (frame.mouse and frame:IsVisible()) then error("nothing the mouse could take hold of") end
        local function Tell(event)
            if frame.scripts[event] then frame.scripts[event](frame, button or "LeftButton") end
        end
        Tell("OnMouseDown")
        for _ = 1, 4 do
            w.mouse = { w.mouse[1] + right / 4, w.mouse[2] + up / 4 }
            w.watch(0.05)
        end
        if not stays then Tell("OnMouseUp") end
    end
    -- With its place within its layer.
    function more.CreateTexture(self, name, layer, template, sub)
        if layer and not LAYERS[layer] then error("no such layer: " .. tostring(layer)) end
        if sub and (sub < -8 or sub > 7) then error("a layer has the places -8 to 7") end
        local made = plain(self, "CreateTexture")(self, name, layer or "ARTWORK")
        made.template, made.sub = template, sub or 0
        return made
    end
    -- A mask: a picture that is only laid over others.
    function more.CreateMaskTexture(self)
        local made = plain(self, "CreateTexture")(self, nil, "ARTWORK")
        made.mask, made.sub = true, 0
        return made
    end
    -- What the game answers: whether it has the picture.
    w.pictures = {}
    function more.SetTexture(self, file, horizontal, vertical)
        if self.kind ~= "Texture" then error("no picture: " .. tostring(self.kind)) end
        if file == nil then error("a picture without a file") end
        w.pictures[file] = true
        local there = not (opt.refuse and opt.refuse[file])
        self.file, self.wraps = there and file or nil, horizontal and { horizontal, vertical } or nil
        return there
    end
    function more.SetDesaturation(self, gray)
        if self.kind ~= "Texture" or type(gray) ~= "number" or gray < 0 or gray > 1 then error("grayed by a share") end
        self.gray = gray > 0 and gray or nil
    end
    function more.AddMaskTexture(self, mask)
        if not mask.mask then error("no mask") end
        self.masks = self.masks or {}
        table.insert(self.masks, mask)
    end
    function more.SetGradient(self, way, from, to)
        if way ~= "HORIZONTAL" and way ~= "VERTICAL" then error("no such way: " .. tostring(way)) end
        if not (from.r and to.r) then error("a gradient has two colors") end
        self.gradient = { way = way, from = from, to = to }
    end
    env.CreateColor = function(red, green, blue, a) return { r = red, g = green, b = blue, a = a or 1 } end
    function more.SetBackdropBorderColor(self, ...)
        if self.template ~= "BackdropTemplate" then error("no backdrop") end
        self.borderColor = { ... }
    end
    -- Writing has a font's file, a size and an outline of its own.
    function more.CreateFontString(self, name, layer, font)
        if layer and not LAYERS[layer] then error("no such layer: " .. tostring(layer)) end
        local made = plain(self, "CreateFontString")(self, name, layer, font)
        if FONTS[font] then made.letters, made.fontSize, made.flags = table.unpack(FONTS[font]) end
        return made
    end
    function more.GetFont(self) return self.letters, self.fontSize, self.flags end
    function more.SetFont(self, file, size, flags)
        if not LETTERS[file] then error("no such font: " .. tostring(file)) end
        if type(size) ~= "number" or size <= 0 then error("no such size: " .. tostring(size)) end
        if flags ~= "" and flags ~= "OUTLINE" and flags ~= "THICKOUTLINE" then error("no such outline: " .. tostring(flags)) end
        self.letters, self.fontSize, self.flags = file, size, flags
        return true
    end
    function more.SetShadowOffset(self, x, y) self.shadowAt = { x, y } end
    function more.SetShadowColor(self, ...) self.shadow = { ... } end
    -- PIXELS: so many pixels of the screen to one of the window's. The game writes with whole pixels alone: the size is the
    -- next whole number of them, and each letter takes the pixels it has begun. Without it all are measured evenly.
    local function Long(text, letters, size)
        local sum, font, before = 0, LETTERS[letters], ""
        local high = PIXELS and math.floor(size * PIXELS + 0.5) / 1000
        -- Letter by letter: one that is no plain one has more than one byte.
        -- The signs for a color take no room. A picture as high as the letters are ("|Tfile:0:0:2:0|t") is as wide as that, and
        -- what it is moved to the right comes on top; one of another size is not made up yet.
        text = tostring(text or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
        local aside = 0
        text = text:gsub("|T([^|]*)|t", function(sign)
            local right = sign:match("^[^:]+:0:0:(%d+):0$")
            if not right then error("a picture in a line with another size: " .. sign) end
            aside = aside + tonumber(right)
            return "\1"
        end)
        for letter in text:gmatch("[\0-\x7F\xC2-\xF4][\x80-\xBF]*") do
            local wide = letter == "\1" and 1000 or #letter == 1 and font[letter:byte() - 31]
                or letter == "\u{2013}" and font.dash or 560
            local near = font.pairs and font.pairs[before .. letter] or 0
            sum = sum + (high and math.ceil(wide * high) + math.floor(near * high + 0.5) or wide + near)
            before = letter
        end
        return (high and sum / PIXELS or sum * size / 1000) + aside
    end
    w.long = Long
    -- A picture in a line is asked for like any other.
    function more.SetText(self, text)
        for file in tostring(text):gmatch("|T([^:|]+)") do w.pictures[file] = true end
        return plain(self, "SetText")(self, text)
    end
    -- As wide as the letters of its font are; six a letter where it is in none of the three.
    function more.GetUnboundedStringWidth(self)
        if not self.letters then return plain(self, "GetUnboundedStringWidth")(self) end
        return Long(self.text, self.letters, self.fontSize)
    end
    function more.GetStringWidth(self)
        local wide = self:GetUnboundedStringWidth()
        return self.width and self.width > 0 and math.min(wide, self.width) or wide
    end
    -- Its lines, as the game breaks them between words.
    function w.linesOf(text)
        if text.wrap == false or not (text.width and text.width > 0) then return { tostring(text.text or "") } end
        local lines, line = {}, ""
        for word in tostring(text.text):gmatch("%S+") do
            local longer = line == "" and word or line .. " " .. word
            if line ~= "" and Long(longer, text.letters, text.fontSize) > text.width then
                lines[#lines + 1], line = line, word
            else
                line = longer
            end
        end
        lines[#lines + 1] = line
        return lines
    end
    function more.GetStringHeight(self)
        if not self.letters then return plain(self, "GetStringHeight")(self) end
        return #w.linesOf(self) * self.fontSize
    end

    -- The scenes with live figures in them, and the mounts (madeup_scene.lua).
    local scene, actors = Scene(w, env, g)

    meta.__index = function(self, key)
        return rawget(self, "kind") == "ModelScene" and scene[key] or more[key] or plain(self, key)
    end
    local Create = env.CreateFrame
    env.CreateFrame = function(kind, ...)
        if kind == "ModelScene" and opt.noScene then error("no such kind of frame: " .. kind) end
        return Create(kind, ...)
    end

    env.Minimap = env.CreateFrame("Frame", "Minimap", env.UIParent)
    env.Minimap:SetSize(140, 140)
    env.Minimap.centerX, env.Minimap.centerY = 1500, 900
    env.SOUNDKIT.IG_CHARACTER_INFO_OPEN, env.SOUNDKIT.IG_CHARACTER_INFO_CLOSE = 839, 840
    w.mouse = { 0, 0 }
    env.GetCursorPosition = function() return w.mouse[1], w.mouse[2] end

    ------------------------------------------------------------------ the clock

    w.timers = {}
    env.C_Timer = { After = function(seconds, fn)
        if type(seconds) ~= "number" or type(fn) ~= "function" then error("a timer wants seconds and a function") end
        w.timers[#w.timers + 1] = { at = w.now + seconds, fn = fn }
    end }
    env.GetTime = function() return w.now end
    env.GetServerTime = function() return math.floor(w.server) end
    env.time = function() return math.floor(w.server) end
    -- The player's clock: Central time, six hours behind. behind(at): another place's, or one with a summer time.
    w.behind = opt.behind or function() return 21600 end
    env.date = function(format, at)
        at = math.floor(at or w.server)
        if format:sub(1, 1) == "!" then return os.date(format, at) end
        return os.date("!" .. format, at - w.behind(at))
    end
    local function To(at)
        w.server, w.now = w.server + (at - w.now), at
    end
    -- So many seconds go by: what falls due in them is done, each at its time.
    function w.pass(seconds)
        local till = w.now + seconds
        while true do
            local first
            for i, timer in ipairs(w.timers) do
                if timer.at <= till + 0.000001 and (not first or timer.at < w.timers[first].at) then first = i end
            end
            if not first then break end
            local timer = table.remove(w.timers, first)
            To(math.max(w.now, timer.at))
            timer.fn()
            if w.after then w.after(w, "a timer") end
        end
        To(till)
    end
    -- So many seconds as the player sees them go by, twenty pictures of each: whatever is seen and does something at every
    -- one of them does it.
    function w.watch(seconds)
        for _ = 1, math.floor(seconds * 20 + 0.5) do
            w.pass(0.05)
            for i = 1, #w.frames do
                local frame = w.frames[i]
                if frame.scripts.OnUpdate and frame:IsVisible() then frame.scripts.OnUpdate(frame, 0.05) end
            end
        end
    end
    env.C_DateAndTime = {
        GetSecondsUntilDailyReset = function() return 86400 - (math.floor(w.server) - RESET) % 86400 + (w.drift or 0) end,
        GetSecondsUntilWeeklyReset = function() return 604800 - (math.floor(w.server) - RESET) % 604800 + (w.drift or 0) end,
        -- The realm's clock, where the game is told how many hours it is from London's (realm): none told by default.
        GetCurrentCalendarTime = function()
            if not g.realm then return nil end
            local at = os.date("!*t", math.floor(w.server) + g.realm * 3600)
            return { year = at.year, month = at.month, monthDay = at.day, weekday = at.wday, hour = at.hour, minute = at.min }
        end,
    }
    -- To the next reset of the day, or of the week, and a minute on.
    function w.nextDay() w.pass(env.C_DateAndTime.GetSecondsUntilDailyReset() + 60) end
    function w.nextWeek() w.pass(env.C_DateAndTime.GetSecondsUntilWeeklyReset() + 60) end

    ------------------------------------------------------------------ what the game tells

    local secrets = {}
    function w.secret(value)
        secrets[value] = true
        return value
    end
    env.issecretvalue = function(value) return value ~= nil and secrets[value] == true end
    env.BreakUpLargeNumbers = function(n)
        local text = tostring(math.floor(n))
        local done
        repeat text, done = text:gsub("^(-?%d+)(%d%d%d)", "%1,%2") until done == 0
        return text
    end
    env.Enum = { PvPRanks = { Rank_1 = 5 }, ModelLightType = { Directional = 0, Point = 1 },
        ModelBlendOperation = { None = 0, Anim = 1 } }
    for level, word in ipairs({ "Hated", "Hostile", "Unfriendly", "Neutral", "Friendly", "Honored", "Revered", "Exalted" }) do
        env["FACTION_STANDING_LABEL" .. level] = word
    end
    for rank = 1, 14 do
        env["PVP_RANK_" .. (rank + 4) .. "_0"] = TITLES[rank]
        env["PVP_RANK_" .. (rank + 4) .. "_1"] = KNIGHTS[rank]
    end
    env.GetText = function(key) return env[key] end
    env.UnitSex = function(unit) return unit == "player" and g.sex or nil end
    -- Everyone has a surname in this game: it is told beside the name (Blizzard_FrameXMLUtil, Camelot\\NameUtil.lua).
    g.surname = g.surname or "Madeup"
    env.UnitName = function(unit)
        if unit == "player" then return g.name or "Odoba", g.surname end
    end
    local RACES = { Human = 1, Orc = 2, Dwarf = 3, NightElf = 4, Scourge = 5, Tauren = 6, Gnome = 7, Troll = 8 }
    env.UnitRace = function(unit) if unit == "player" then return g.race, g.race, g.raceID or RACES[g.race] or 2 end end
    env.GetLocale = function() return g.tongue end
    env.GetPhysicalScreenSize = function() return 2560, 1440 end
    env.GetBuildInfo = function() return "1.60.1", "71542", "Dec 12 2026", 16001 end
    env.IsMacClient = function() return opt.mac == true end
    -- A call whose errors are told to who asked for them. Here they come through, so that a test fails of them; not while
    -- w.caught is there, a list: then the game's own handler gets them, and they stand in it.
    env.xpcall = function(fn, handler, ...)
        if w.caught then return xpcall(fn, handler, ...) end
        return true, fn(...)
    end
    env.geterrorhandler = function() return function(message) table.insert(w.caught, message) end end
    env.debugstack = function() return "[KinetixPVPForever/Made.lua]:12: in function 'up'" end
    -- A statistic as the game's own page shows it: words, "--" for none.
    env.GetStatistic = function(id)
        if type(id) ~= "number" then error("a statistic is asked for by its number") end
        return ({ [839] = g.played, [840] = g.won })[id] or "--"
    end
    env.C_Reputation = { GetFactionDataByID = function(id)
        local its = g.reputation[id]
        if not its then return nil end
        return { factionID = id, name = "Faction " .. id, description = "", reaction = its[2], currentStanding = its[1],
            currentReactionThreshold = its[3], nextReactionThreshold = its[4] }
    end }
    env.C_Texture = { GetAtlasInfo = function(name)
        if type(name) ~= "string" then error("a piece of art is asked for by its name") end
        local art = opt.art ~= "none" and ATLAS[name]
        if not ATLAS[name] then w.strange[name] = true end
        if not art then return end
        local its = opt.art ~= "new" and art.older or opt.art == "small" and art.small or art.large
        local file, left, top, right, bottom, wide, high = table.unpack(its)
        local dots = its == art.small and 1 or 2
        return { width = (right - left) / dots, height = (bottom - top) / dots, leftTexCoord = left / wide,
            rightTexCoord = right / wide, topTexCoord = top / high, bottomTexCoord = bottom / high, tilesHorizontally = false,
            tilesVertically = false, file = file }
    end }
    env.UnitFactionGroup = function(unit) if unit == "player" then return g.faction or "Horde", g.faction or "Horde" end end

    env.C_CurrencyInfo = { GetCurrencyInfo = function(id)
        if type(id) ~= "number" then error("a currency is asked for by its number") end
        if id == 1792 and g.honor then
            return { name = "Honor", currencyID = id, quantity = g.honor, maxQuantity = g.most, iconFileID = 1455894,
                totalEarned = 9000, quantityEarnedThisWeek = 300 }
        end
        return nil
    end }
    local function Rank()
        local rank = 0
        for i, needs in ipairs(RANKS) do if g.total >= needs then rank = i end end
        return rank, g.total - (RANKS[rank] or 0), RANKS[rank + 1] and RANKS[rank + 1] - (RANKS[rank] or 0) or 0
    end
    env.C_MajorFactions = {
        GetMajorFactionProgressionInfo = function(faction)
            if faction ~= 2800 or not g.total then return nil end
            local rank, points, need = Rank()
            return { renownLevel = rank, previousWeekProgressiveMaxLevel = g.limit - 1, currentWeekProgressiveMaxLevel = g.limit,
                maxLevel = 14, renownReputationEarned = g.stale or points, renownLevelThreshold = rank == 14 and g.topNeed or need,
                weekNumber = 7 }
        end,
        GetTotalReputationForRenownLevel = function(faction, level)
            if faction ~= 2800 then error("no such faction: " .. tostring(faction)) end
            return RANKS[level] or 0
        end,
        GetRenownRewardsForLevel = function(faction, level)
            if faction ~= 2800 or type(level) ~= "number" then error("no such rank: " .. tostring(level)) end
            local list = {}
            for i, gift in ipairs(g.gifts and g.gifts[level] or GIFTS[level] or {}) do
                list[i] = { renownRewardID = 1800 + level, uiOrder = 0, isAccountUnlock = false, icon = gift[1],
                    name = "Rank " .. level .. " Rewards", description = gift[2], toastDescription = gift[2] }
            end
            return list
        end,
    }
    env.GetCurrentArenaSeason = function() return g.season end
    -- The seconds until the season ends: g.seasonLeft, 0 where the game knows of no end.
    env.C_SeasonInfo = { GetTimeUntilCurrentPVPSeasonEnd = function() return g.seasonLeft or 0 end }
    -- Kills and dishonorable kills, for today and yesterday; kills and the highest rank, of all time.
    env.GetPVPSessionStats = function() return g.today, 0 end
    env.GetPVPYesterdayStats = function() return g.yesterday, 0 end
    env.GetPVPLifetimeStats = function() return g.kills, g.max end
    env.GetBattlefieldArenaFaction = function() return g.side end
    -- The scoreboard's line of the player: { blows, deaths, kills, honor, damage, healing, stats = { { id, name, figure, order },
    -- ... }, others = { { side, damage, healing, name, guid, class, race (its number), sex, rank, blows }, ... } }, those the
    -- other players' lines, who somebody is where a test says so; until the match is over its figures are kept from addons.
    -- g.listed: the side whose lines alone it lists, as a click on one of the game's own tabs there makes it.
    env.UnitGUID = function(unit) return unit == "player" and (g.guid or "Player-1-0000") or nil end
    env.RequestBattlefieldScoreData = function() w.asked = (w.asked or 0) + 1 end
    -- What a click on one of its tabs calls: 0 the Horde's lines, 1 the Alliance's; both with none, as the game's own first
    -- tab; bothBy: the number for both, where it is told so. The list is another at once, and the game tells of it, a
    -- moment later where g.slowList.
    env.SetBattlefieldScoreFaction = function(side)
        if g.noTurn then error("no such call") end
        w.turned = (w.turned or 0) + 1
        if side == nil and g.bothBy or side ~= nil and side ~= 0 and side ~= 1 and side ~= g.bothBy then return end
        g.listed = (side == 0 or side == 1) and side or nil
        if g.slowList then
            env.C_Timer.After(0, function() w.fire("UPDATE_BATTLEFIELD_SCORE") end)
        else
            w.fire("UPDATE_BATTLEFIELD_SCORE")
        end
    end
    env.C_PvP = { IsMatchComplete = function() return g.over == true end,
        GetActiveMatchWinner = function() return g.winner or 0 end,
        GetActiveMatchDuration = function() return g.lasted or 0 end,
        -- 0 outside of one, 1 and 2 until the gates open, 3 as it runs, 5 when it is over.
        GetActiveMatchState = function() return g.state or 0 end,
        GetScoreInfoByPlayerGuid = function(guid)
            if guid ~= env.UnitGUID("player") then error("whose line?") end
            local score = g.field and g.score
            if not score then return nil end
            local function Figure(figure) return g.over and figure or w.secret(987654321) end
            local stats = {}
            for i, stat in ipairs(score.stats or {}) do
                stats[i] = { pvpStatID = stat[1], name = stat[2], pvpStatValue = Figure(stat[3]), orderIndex = stat[4], tooltip = "",
                    iconName = "" }
            end
            return { name = (g.name or "Odoba") .. " " .. g.surname, guid = guid, killingBlows = Figure(score.blows),
                honorableKills = Figure(score.kills),
                deaths = Figure(score.deaths), honorGained = Figure(score.honor), faction = g.side, stats = stats,
                damageDone = Figure(score.damage or 0), healingDone = Figure(score.healing or 0) }
        end }
    -- Every line it lists, the player's among them.
    local function Lines()
        local list, score = {}, g.field and g.score
        for i, its in ipairs(score and score.others or {}) do
            if not g.listed or g.listed == its[1] then
                local race = its.race and env.C_CreatureInfo.GetRaceInfo(its.race)
                list[#list + 1] = { name = its.name or "Player " .. i, guid = its.guid or "Player-2-" .. i, faction = its[1],
                    damageDone = its[2], healingDone = its[3], killingBlows = its.blows or 1, honorableKills = 1, deaths = 1,
                    honorGained = 1, stats = {}, classToken = its.class, className = its.class and its.class:lower(),
                    raceName = race and race.raceName, gender = its.sex, honorLevel = its.rank or 0, roleAssigned = 0 }
            end
        end
        if score and (not g.listed or g.listed == g.side) then
            table.insert(list, math.ceil(#list / 2) + 1, env.C_PvP.GetScoreInfoByPlayerGuid(env.UnitGUID("player")))
        end
        return list
    end
    env.GetNumBattlefieldScores = function() return #Lines() end
    env.C_PvP.GetScoreInfo = function(number)
        local line = Lines()[number]
        if not line then return nil end
        for _, name in ipairs({ "damageDone", "healingDone", "killingBlows", "honorableKills", "deaths", "honorGained" }) do
            if not g.over then line[name] = w.secret(987654321) end
        end
        return line
    end

    -- How many of an item the character has.
    env.C_Item = { GetItemCount = function(item, bank)
        if type(item) ~= "number" then error("an item is asked for by its number") end
        return (g.items[item] or 0) + (bank and g.bank[item] or 0)
    end }
    Kit(w, env, g, actors)
    Keys(w, env, g, more)
    Share(w, env, g)
    Group(w, env, g)
    Meet(w, env, g)
    -- The lines the game draws at the top of the screen, as a battleground's score: g.widgets, { number, kind, what it shows }
    -- each; kind 3 is a bar for each side, 0 an icon with words.
    env.C_UIWidgetManager = {
        GetTopCenterWidgetSetID = function() return 1 end,
        GetAllWidgetsBySetID = function(set)
            local list = {}
            for i, its in ipairs(set == 1 and g.widgets or {}) do list[i] = { widgetID = its[1], widgetType = its[2] } end
            return list
        end,
        GetDoubleStatusBarWidgetVisualizationInfo = function(number)
            for _, its in ipairs(g.widgets or {}) do if its[1] == number and its[2] == 3 then return its[3] end end
        end,
        GetIconAndTextWidgetVisualizationInfo = function(number)
            for _, its in ipairs(g.widgets or {}) do if its[1] == number and its[2] == 0 then return its[3] end end
        end,
    }

    env.GetInstanceInfo = function()
        if g.field then return FIELDS[g.field], "pvp", 0, "", 40, 0, false, g.field, 40, nil end
        if g.inside then return g.inside.name, g.inside.kind, 0, "", 5, 0, false, g.inside.id, 5, nil end
        return "Kalimdor", "none", 0, "", 0, 0, false, 1, 0, nil
    end
    env.GetSubZoneText = function() return g.sub end
    env.GetRealZoneText = function() return g.zone or (MAPS[g.map] and MAPS[g.map].name) or "" end
    env.C_Map = {
        GetBestMapForUnit = function(unit) if unit == "player" then return g.map end end,
        GetMapInfo = function(map) return MAPS[map] end,
        GetAreaInfo = function(area)
            return ({ [1741] = g.arena or "Gurubashi Arena", [2177] = g.ring or "Battle Ring", [33] = MAPS[1434].name })[area]
        end,
    }

    -- A quest: { name, honor, points, hundredths, none (the game has no data of it and gets none) }; g.here: those whose
    -- data the game has at hand.
    env.HaveQuestData = function(id) return g.here[id] == true end
    env.C_QuestLog = {
        GetAllCompletedQuestIDs = function()
            local list = {}
            for id in pairs(g.finished) do list[#list + 1] = id end
            table.sort(list)
            return list
        end,
        IsQuestFlaggedCompleted = function(id) return g.finished[id] == true end,
        RequestLoadQuestByID = function(id) g.asks[#g.asks + 1] = id end,
        GetTitleForQuestID = function(id) return g.here[id] and g.quests[id] and g.quests[id].name or nil end,
        GetQuestRewardCurrencies = function(id)
            local quest, list = g.here[id] and g.quests[id], {}
            local function Give(currency, amount)
                if amount and amount > 0 then
                    list[#list + 1] = { texture = 1, name = "x", currencyID = currency, quality = 1, baseRewardAmount = amount,
                        bonusRewardAmount = 0, totalRewardAmount = amount }
                end
            end
            if quest then
                Give(515, quest.tickets)
                Give(1792, quest.honor)
                Give(3468, quest.points and quest.points * (quest.hundredths and 100 or 1))
            end
            return list
        end,
    }
    Wild(w, env, g)
    Runs(w, env, g)
    -- The game answers what it was asked: the data is there from now on, or there is none.
    function w.answer()
        local asked = g.asks
        g.asks = {}
        for _, id in ipairs(asked) do
            local quest = g.quests[id]
            if quest and not quest.none then g.here[id] = true end
            w.fire("QUEST_DATA_LOAD_RESULT", id, quest ~= nil and not quest.none)
        end
        return #asked
    end

    ------------------------------------------------------------------ what happens in it

    -- Honor comes (the game stops at the most that can be held) or goes. told: what the event says of the change, where it
    -- is not the change itself.
    -- silent: no event at all; bare: the event without a word of what changed.
    function w.honor(amount, source, told, how)
        local before = g.honor
        g.honor = math.max(0, math.min(g.most, g.honor + amount))
        if told == nil then told = g.honor - before end
        if how == "silent" then return end
        if how == "bare" then return w.fire("CURRENCY_DISPLAY_UPDATE") end
        w.fire("CURRENCY_DISPLAY_UPDATE", 1792, g.honor, told or nil, source, nil)
    end
    -- Rank Points come. how: "faction", the event the real game sends for it, or "currency", one it might; both by default;
    -- "silent": none. A rank gained with them it tells at once, its points a moment later.
    function w.points(amount, source, how)
        local rank, into = Rank()
        g.total = g.total + amount
        local now = Rank()
        local function Tell()
            if how == "silent" then return end
            if how ~= "faction" then w.fire("CURRENCY_DISPLAY_UPDATE", 3468, 0, amount, source, nil) end
            if how ~= "currency" then w.fire("UPDATE_FACTION") end
        end
        if now ~= rank then
            g.stale = into
            local its = {}
            g.staleOf = its
            env.C_Timer.After(g.late, function()
                if g.staleOf ~= its then return end
                g.stale, g.staleOf = nil, nil
                if g.retold then Tell() end
            end)
            w.fire("CURRENCY_DISPLAY_UPDATE", 3473, now, now - rank, 55, 18)
            if how ~= "silent" then w.fire("MAJOR_FACTION_RENOWN_LEVEL_CHANGED", 2800, now, rank) end
            if g.over then w.fire("POST_MATCH_CURRENCY_REWARD_UPDATE", { currencyType = 3473, quantityChanged = now - rank }) end
        end
        Tell()
    end
    -- A match's end as the real game has it: over, its honor in two parts, its Rank Points with a word of no amount.
    function w.theEnd(winner, honor, points, seconds)
        w.matchOver(winner, seconds or 660)
        local part = math.floor(honor / 3)
        if part > 0 then w.honor(part, 49) end
        if honor > 0 then w.honor(honor - part, 49) end
        if points > 0 then w.points(points, nil, "faction") end
    end
    -- So many of an item come into the bags.
    function w.marks(item, many)
        g.items[item] = (g.items[item] or 0) + many
        w.fire("BAG_UPDATE_DELAYED")
    end
    -- An honorable kill, as the game counts it; its honor is the test's to give.
    function w.kill(many)
        g.kills, g.today = g.kills + (many or 1), g.today + (many or 1)
        w.fire("PLAYER_PVP_KILLS_CHANGED", "player")
    end
    -- A quest finished and handed in.
    function w.handIn(id)
        g.finished[id] = true
        w.fire("QUEST_TURNED_IN", id, 0, 0)
    end
    -- On foot into another zone, or another part of it: no loading screen.
    function w.walk(map, sub)
        local other = map ~= g.map
        g.map, g.sub = map, sub or ""
        if other then w.fire("ZONE_CHANGED_NEW_AREA") end
    end
    -- Through a loading screen: into a battleground by its number, an instance { name, kind, id }, or out to a zone. The
    -- game tells of the world while the screen is still up; g.loading: the seconds until it is gone, none by default.
    function w.travel(where, login, reload)
        local was = w.locked()
        w.fire("LOADING_SCREEN_ENABLED")
        g.field, g.inside = nil, nil
        if not reload then g.over, g.winner, g.score, g.lasted = false, nil, nil, nil end
        if FIELDS[where] then g.field, g.map, g.sub = where, nil, "" end
        if MAPS[where] then g.map, g.sub = where, "" end
        if type(where) == "table" then g.inside, g.map, g.sub = where, nil, "" end
        w.relocked(was)
        w.fire("PLAYER_ENTERING_WORLD", login == true, reload == true)
        if g.loading then
            env.C_Timer.After(g.loading, function() w.fire("LOADING_SCREEN_DISABLED") end)
        else
            w.fire("LOADING_SCREEN_DISABLED")
        end
    end
    function w.matchOver(winner, seconds)
        local was = w.locked()
        g.over, g.winner = true, winner
        w.relocked(was)
        w.fire("PVP_MATCH_COMPLETE", winner, seconds or 900)
    end
    -- The scoreboard's last figures come.
    function w.scored(score)
        g.score = score
        w.fire("UPDATE_BATTLEFIELD_SCORE")
    end

    ------------------------------------------------------------------ the addon

    if opt.bare then
        opt.noScene = true
        for _, name in ipairs({ "C_DateAndTime", "GetServerTime", "issecretvalue", "BreakUpLargeNumbers", "Enum", "GetText",
            "UnitSex", "UnitFactionGroup", "C_CurrencyInfo", "C_MajorFactions", "GetPVPSessionStats",
            "GetPVPYesterdayStats", "GetPVPLifetimeStats", "GetBattlefieldArenaFaction", "GetInstanceInfo", "GetSubZoneText",
            "GetRealZoneText", "C_Map", "C_PvP", "UnitGUID", "UnitTokenFromGUID", "RequestBattlefieldScoreData", "GetNumBattlefieldScores",
            "GetCurrentArenaSeason", "C_Item", "C_UIWidgetManager", "HaveQuestData", "C_QuestLog", "PlaySound", "SOUNDKIT",
            "C_Reputation", "C_Texture", "GetStatistic", "UnitName", "UnitRace", "GetLocale", "GetPhysicalScreenSize",
            "GetBuildInfo", "IsMacClient", "debugstack",
            "UnitClass", "C_Spell", "C_SpellBook", "GetInventoryItemID", "C_Container", "GetNumMacros", "GetMacroInfo",
            "CreateMacro", "EditMacro", "PickupMacro", "UIErrorsFrame", "ERR_NOT_IN_COMBAT", "HideUIPanel", "IsModifiedClick",
            "ChatFrameUtil", "GetMerchantNumItems", "GetMerchantItemID", "GetMerchantItemCostInfo", "GetMerchantItemCostItem",
            "GetNumBattlegroundTypes", "GetActionInfo", "C_ActionBar", "GetBindingKey", "GetBindingText", "C_EquipmentSet",
            "ClearCursor", "GetCursorInfo", "PlaceAction", "PickupAction", "GetMacroSpell", "C_CVar", "DeleteMacro", "MacroFrame",
            "GetInventoryItemLink", "GetMoney", "C_PaperDollInfo", "C_PlayerInfo", "C_MountJournal", "C_CreatureInfo",
            "C_MerchantFrame", "C_SpecializationInfo", "GetMinimapShape", "UnitLevel", "InCombatLockdown",
            "GetBattlefieldStatus", "GetMaxBattlefieldID", "GetBattlefieldTimeWaited", "GetBattlefieldEstimatedWaitTime",
            "C_PartyInfo", "C_SocialQueue", "C_ChatInfo", "SendChatMessage", "C_BattleNet", "BNGetNumFriends",
            "BNRequestInviteFriend", "BNET_CLIENT_WOW", "WOW_PROJECT_ID", "C_FriendList", "C_GuildInfo", "IsInGuild", "C_Club",
            "GetNumGuildMembers", "GetGuildRosterInfo", "IsInGroup", "IsInRaid", "GetNumGroupMembers", "UnitIsGroupLeader",
            "UnitIsGroupAssistant", "LE_PARTY_CATEGORY_HOME", "UNKNOWNOBJECT", "UnitGroupRolesAssigned", "CanInspect",
            "NotifyInspect", "GetInspectHonorData", "InspectFrame", "AcceptGroup", "DeclineGroup", "StaticPopup_FindVisible",
            "hooksecurefunc", "ClearInspectPlayer",
            "C_GossipInfo", "UnitIsDeadOrGhost", "UnitIsVisible", "MenuUtil", "UnitIsPlayer", "UnitCanAttack",
            "C_MapExplorationInfo", "C_SuperTrack", "C_LFGList", "UiMapPoint", "GetNumSavedInstances", "GetSavedInstanceInfo",
            "GetSavedInstanceEncounterInfo", "RequestRaidInfo", "UnitXP", "UnitXPMax", "UnitGetAvailableRoles",
            "LOOT_ITEM_SELF", "LOOT_ITEM_SELF_MULTIPLE", "INSTANCE_RESET_SUCCESS", "GetAverageItemLevel", "UnitResistance",
            "RAID_CLASS_COLORS", "LOCALIZED_CLASS_NAMES_MALE", "LOCALIZED_CLASS_NAMES_FEMALE", "CanDualWield" }) do
            env[name] = nil
        end
    end

    local window = Addons.Calls(w, addonDir, NAME)
    if opt.bare then env.C_AddOns = { LoadAddOn = env.C_AddOns.LoadAddOn } end
    -- addonDir "none": he plays without the addon.
    function w.load()
        local ns = {}
        if addonDir == "none" then
            ns.char = { people = {} }
            w.ns = ns
            return w
        end
        w.own, w.ns = ns, Addons.Seen(w, ns, addonDir, window)
        local called, toc = NAME, io.open(addonDir .. "/" .. NAME .. ".toc")
        if toc then
            toc:close()
        else
            called = addonDir:match("[^/]+$")
            Earlier(w, called)
        end
        Addons.Run(addonDir, called, ns, env)
        w.fire("ADDON_LOADED", "SomeoneElses")
        -- The game puts the saved table in place once the addon's files have run, just before it says so.
        if opt.saved then env.KinetixPVPForeverChar = opt.saved end
        if opt.shared then env.KinetixPVPForeverDB = opt.shared end
        w.fire("ADDON_LOADED", called)
        return w
    end
    -- Into the world: at a login, or after the interface was loaded anew (reload).
    function w.enter(_, reload)
        w.fire("PLAYER_ENTERING_WORLD", not reload, reload == true)
        return w
    end
    -- In the world, the figures settled.
    function w.ready(_, reload)
        w.enter(w, reload)
        w.pass(20)
        return w
    end
    -- The game left: the saved table as the next session finds it (a copy, as the game writes it to a file and reads it
    -- back: only plain figures, words, yes or no, and tables of them).
    local function Copy(value)
        if type(value) ~= "table" then
            if type(value) == "function" then error("a function in the saved table") end
            return value
        end
        local copy = {}
        for key, inner in pairs(value) do copy[key] = Copy(inner) end
        return copy
    end
    -- quit: the game is left for good, not loaded anew: it tells of no kills any more by then (seen on 2026-12-18), and it
    -- may tell of nothing in the bags.
    function w.logout(quit)
        local kills, items, bank = g.kills, g.items, g.bank
        if quit then g.kills, g.items, g.bank = 0, {}, {} end
        w.fire("PLAYER_LOGOUT")
        g.kills, g.items, g.bank = kills, items, bank
        return w.saved()
    end
    -- Both saved tables as they stand now.
    function w.saved() return Copy(env.KinetixPVPForeverChar), Copy(env.KinetixPVPForeverDB) end
    -- The next session with what this one saved, the game's own figures as they stand; gap: the seconds between the two;
    -- other: another build's folder, as after an update.
    function w.again(change, gap, other)
        local game = {}
        for key, value in pairs(g) do game[key] = value end
        game.asks, game.stale, game.staleOf = {}, nil, nil
        if (gap or 100) > 60 then game.clubsHad = nil end
        for key, value in pairs(change or {}) do game[key] = value end
        local saved, shared = w.logout((gap or 100) > 60)
        local next = dofile("tests/madeup_game.lua")(other or addonDir,
            { saved = saved, shared = shared, game = game, behind = w.behind })
        next.now, next.server, next.after = w.now + (gap or 100), w.server + (gap or 100), w.after
        return next.load()
    end

    ------------------------------------------------------------------ for the tests

    -- What the log holds, by the tests' own tally (tally.lua): the rows of today, this week or all, the newest first, and the
    -- tally itself. pick: a source's key.
    function w.list(tab, pick)
        local found = Tally(w, tab, pick)
        return found.rows, found
    end
    -- What those rows come to by their kind and name: "bg:Warsong Gulch" -> { key, group (the kind), name and the figures };
    -- the tally, with before: the Rank Points of the games from before the log, nil for none.
    local FIELDS_OF = { "honor", "points", "kills", "killHonor", "games", "won", "times", "rep", "deaths" }
    function w.rows(tab)
        local list, found = w.list(tab)
        local rows = {}
        for _, row in ipairs(list) do
            if row.kind == "earlier" then
                found.before = row.points
            else
                local key = row.kind .. ":" .. row.name
                rows[key] = rows[key] or { key = key, group = row.kind, name = row.name, entry = row.entry, on = row.on }
                for _, field in ipairs(FIELDS_OF) do rows[key][field] = (rows[key][field] or 0) + row[field] end
            end
        end
        return rows, found
    end
    -- The history as its page has it (PageTotals.History), a line for each row, the newest first: "Friday, December 18: Warsong
    -- Gulch 565/100, 18 kills, won"; with its days alone: w.days().
    function w.history()
        local lines = {}
        for _, day in ipairs(w.ns.PageTotals.History()) do
            for _, row in ipairs(day.rows) do
                local e = row.entry
                local how = row.kind ~= "bg" and "" or row.on and ", on" or ", " .. (e.result or e.games and "over" or "lost sight of")
                local some = row.won + row.lost > 0 and not e and (" %d:%d"):format(row.won, row.lost) or ""
                lines[#lines + 1] = ("%s: %s%s %d/%d, %d kills%s%s"):format(day.name, row.name,
                    (row.times or 0) > 1 and " x" .. row.times or "", row.honor, row.points, row.kills, some, how)
            end
        end
        return lines
    end
    function w.days()
        local words = {}
        for i, day in ipairs(w.ns.PageTotals.History()) do
            words[i] = ("%s %dW %dL %d/%d (%d)"):format(day.name, day.won, day.lost, day.honor, day.points, #day.rows)
        end
        return table.concat(words, "; ")
    end
    -- The Summary as its page has it (PageTotals.Summary), without what had nothing yet: "Warsong Gulch 1W 4L 635/200, World PVP
    -- 118/0, Quests (7) 2100/4500", with the quests the weeks of the Field of Honor.
    function w.summary()
        local fields, others = w.ns.PageTotals.Summary()
        local words = {}
        for _, its in ipairs(fields) do
            local figures = ("%s %dW %dL %d/%d"):format(its.name, its.won, its.lost, its.honor, its.points)
            if its.games + its.honor + its.points + its.kills > 0 then words[#words + 1] = figures end
        end
        for _, its in ipairs(others) do
            local weeks = (its.weeks or 0) > 0 and " (" .. its.weeks .. ")" or ""
            if its.honor + its.points > 0 or weeks ~= "" then
                words[#words + 1] = ("%s%s %d/%d"):format(its.name, weeks, its.honor, its.points)
            end
        end
        return table.concat(words, ", ")
    end
    -- The sources in a line, each with its games: "bg:Warsong Gulch 90/125 (1, 1 won), quest 75/0".
    function w.sources(tab)
        local words = {}
        for i, its in ipairs(Tally(w, tab).sources) do
            words[i] = ("%s %d/%d"):format(its.key, its.honor, its.points)
                .. (its.games > 0 and (" (%d, %d won)"):format(its.games, its.won) or "")
        end
        return table.concat(words, ", ")
    end
    -- One of them, by its key.
    function w.source(tab, key)
        for _, its in ipairs(Tally(w, tab).sources) do if its.key == key then return its end end
    end
    -- A tab's rows by their kind and name in one line: "key honor/points, ...", the sources in their order, in each the most
    -- honor first; none of a battleground only just entered.
    function w.line(tab)
        local rows, found = w.rows(tab)
        local order, list, words = {}, {}, {}
        for i, its in ipairs(found.sources) do order[its.key] = i end
        for key, row in pairs(rows) do
            if row.honor + row.points + row.kills + row.games + row.times > 0 then list[#list + 1] = row end
            row.place = order[row.group == "bg" and key or row.group] or 99
        end
        table.sort(list, function(a, b)
            if a.place ~= b.place then return a.place < b.place end
            if a.honor ~= b.honor then return a.honor > b.honor end
            if a.points ~= b.points then return a.points > b.points end
            return a.name < b.name
        end)
        for i, row in ipairs(list) do words[i] = ("%s %d/%d"):format(row.key, row.honor, row.points) end
        return table.concat(words, ", ")
    end
    return w
end
