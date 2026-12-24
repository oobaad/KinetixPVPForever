local _, ns = ...

-- What a click on a row of the Summary opens, over that page: a battleground (Ground.lua), World PVP (Outside.lua), the
-- quests (Quests.lua), a dungeon or a raid (Lair.lua), each a view of its own with what one comes for there. What they have
-- in common is here: where things stand on them, which one is in view, the plate that leads back to the Summary, and the one
-- that leads to all there was of it in the History.

local Field = {}
ns.Field = Field
local W, Game, Look, Totals, Dungeons = ns.W, ns.Game, ns.Look, ns.Totals, ns.Dungeons

-- The views by their kinds, each file its own: Make(page, caption): a room at the right and one on the stage; Draw(its,
-- right): its: its row of the Summary, or what Dungeons.lua has of it, right: how far to the right there is room in the
-- page's first line; Stage(); Off(): it is left, and forgets what was picked on it; Parts(): its pieces, for the tests.
Field.VIEWS = {}
-- Where things stand on all of them. On the stage: his feet and how tall he is; the middles of the name, of the line under
-- it and of the first line of figures, from there to the next, so many to a line. At the right: the middle of the first
-- heading, the top of the first row; from the foot of one part to the middle of the next heading, and from there to its
-- first row.
Field.STAND, Field.TALL = 368, 270
Field.NAME, Field.LINE, Field.CELLS, Field.DOWN, Field.EACH = 412, 447, 491, 42, 4
Field.TITLE, Field.TOP, Field.NEXT, Field.BEGINS = 122, 138, 28, 18
local KINDS = { "bg", "world", "quest", "run" }
local page, plate, past
local rooms = {}                                    -- { the view's room, and that of its caption } each, by the kind
local picked                                        -- what is in view, by its key; nil while closed

local function Kind(key) return key and (Game.IsField(key) and "bg" or Dungeons.Is(key) and "run") or key end
local function View() return Field.VIEWS[Kind(picked)] end

function Field.Picked() return picked end

-- Opened for a battleground, World PVP ("world"), the quests ("quest"), a dungeon or a raid; closed with nil.
function Field.Pick(key)
    if picked and picked ~= key then View().Off() end
    picked = key
end
-- The same from anywhere, the window open or not.
function Field.Open(key)
    ns.Tabs.Turned(Dungeons.Is(key) and "pve" or "pvp")
    ns.Page("summary")
    Field.Pick(key)
    ns.Redraw()
end

-- Whether a row of the Summary has one: a battleground the log knows, World PVP and the quests.
function Field.Has(its) return not its.behind or Field.VIEWS[its.key] ~= nil end

-- The Summary's row it is of.
local function Its()
    if Dungeons.Is(picked) then return Dungeons.Get(picked) end
    for _, some in ipairs({ Totals.Summary() }) do
        for _, its in ipairs(some) do
            if its.key == picked then return its end
        end
    end
end

function Field.Make(window)
    page = ns.Stage.Page(window)
    for _, kind in ipairs(KINDS) do
        rooms[kind] = { Look.Room(page, 0), Look.Room(page.caption, 0) }
        Field.VIEWS[kind].Make(rooms[kind][1], rooms[kind][2])
    end
    plate = ns.Stage.Back(page, function() Field.Pick(nil) end)
    past = Look.Chip(page, function()
        local log = Dungeons.Is(picked) and ns.Journal or ns.Days
        log.Only(picked)
        Look.Sound("IG_CHARACTER_INFO_TAB")
        ns.Page("history")
    end, function()
        local its = Dungeons.Name(picked) or Game.FieldName(picked) or ""
        return { W.PAGES.history, W.KIND_TIPS[Kind(picked)]:format(its), long = true }
    end)
end

function Field.Draw()
    local kind = Kind(picked)
    for key, room in pairs(rooms) do
        for _, one in ipairs(room) do one:SetShown(key == kind) end
    end
    -- Where the log has nothing of it, there is no way to that.
    local any = Totals.Has()[picked] == true or ns.Journal ~= nil and ns.Count.Of(picked) ~= nil
    if any then past.Put(W.PAGES.history, "RIGHT", Look.RIGHT, Look.FIRST - 1, { least = 62 }) else past:Hide() end
    View().Draw(Its(), Look.RIGHT - (any and past.wide + 8 or 0))
end

function Field.Stage() return View().Stage() end
-- It counts the minutes others have been up for something: so often it is drawn anew while it is in view.
local EACH, counting = 20, false
local function Count()
    counting = page:IsVisible()
    if not counting then return end
    ns.Again()
    ns.After(EACH, Count)
end
function Field.Show(on)
    if on and not page:IsShown() then ns.Share.Ask() end
    page.Turn(on)
    if on and not counting then
        counting = true
        ns.After(EACH, Count)
    end
end

-- Its pieces, for the tests, with those of the view.
function Field.Parts()
    local parts = View() and View().Parts() or {}
    parts.page, parts.plate, parts.past, parts.rooms = page, plate, past, rooms
    return parts
end
