local _, ns = ...

-- The addon's own options, on the page Settings beside the game's (Settings.lua): the ones to tick, by the groups they stand
-- in, and how large the window is. They are the same for all characters (ns.db); each is on until it is turned off, but the
-- minimal view, which is off (ns.Minimal), and "wins", on where "post" was not off before there was such a box (Wins.lua).
-- One for each of his WoW communities, where he is in any: "club:" and its number (Share.lua).

local Own = {}
ns.Own = Own
local Look = ns.Look

-- "bg:489" and the like: the alerts for that battleground; "world": those for World PVP; "dungeon", "raid": those for any of
-- these. The alerts of each half of the window stand on its own page.
Own.GROUPS = {
    { key = "window", "minimal", "button", "card", "news" },
    { key = "sharing", "share", "post", "wins", "emote" },
    { key = "calls", half = "pvp", "bg:489", "bg:529", "bg:30", "bg:2997", "world", "sound" },
    { key = "calls", tip = "runs", half = "pve", "dungeon", "raid", "sound" },
}
local QUIET = { world = true, dungeon = true, raid = true }

-- The groups as they stand on the page, those of the half in view, or all there are: the communities' under the sharing's.
function Own.Groups(all)
    local list, clubs, half = {}, { key = "clubs" }, ns.Tabs.Side()
    for _, its in ipairs(ns.Share.Communities()) do clubs[#clubs + 1] = "club:" .. its.key end
    for _, group in ipairs(Own.GROUPS) do
        if all or not group.half or group.half == half then list[#list + 1] = group end
        if group.key == "sharing" and clubs[1] then list[#list + 1] = clubs end
    end
    return list
end

function Own.On(key)
    if key == "sound" then return not ns.db.silent end
    if key == "minimal" then return ns.Minimal() end
    if key == "wins" then return ns.Wins.Wants() end
    if key:find("^club:") then return not (ns.db.clubs and ns.db.clubs[key:sub(6)] == false) end
    if ns.db.quiet[key] ~= nil then return false end
    return ns.db[key] ~= false
end

function Own.Switch(key, on)
    if key == "share" then return ns.Share.Switch(on) end
    if key == "minimal" then
        ns.db.minimal = on or nil
        return
    end
    if key:find("^club:") then return ns.Share.Club(key:sub(6), on) end
    -- A click on one box never changes another.
    if key == "post" and ns.db.wins == nil then ns.db.wins = ns.Wins.Wants() end
    if key == "wins" then
        ns.db.wins = on
    elseif key == "sound" then
        ns.db.silent = not on or nil
        if on then Look.Sound(ns.Call.SOUND) end
    elseif key:find("^bg:") or QUIET[key] then
        ns.db.quiet[key] = not on or nil
        ns.Call.Off()
    else
        if on then ns.db[key] = nil else ns.db[key] = false end
        if key == "button" then ns.ShowButton() elseif key == "card" then ns.Card.Off() elseif key == "news" then
            ns.Call.Hush()
        end
    end
end

------------------------------------------------------------------ how large the window is

-- As a share of its first size. What the screen has no room for is not among them.
local SIZES, LEAST = { 0.9, 1, 1.15 }, 0.5
local OUT = 7                                       -- so far its edge stands out of it
local function Most()
    local wide, high = UIParent:GetSize()
    return math.min(wide / (Look.WIDE + 2 * OUT), high / (Look.HIGH + 2 * OUT))
end
function Own.Sizes()
    local list, most = {}, Most()
    for _, size in ipairs(SIZES) do if size <= most then list[#list + 1] = size end end
    return list
end

-- The one picked, or the nearest to that there is; on a screen too small for any of them, as large as there is room for.
function Own.Size()
    local wanted, found = ns.db and ns.db.scale or 1, nil
    for _, size in ipairs(Own.Sizes()) do
        if not found or math.abs(size - wanted) < math.abs(found - wanted) then found = size end
    end
    return found or math.max(LEAST, math.floor(Most() * 20) / 20)
end
function Own.Resize(size)
    ns.db.scale = size ~= 1 and size or nil
    ns.Resize()
end
