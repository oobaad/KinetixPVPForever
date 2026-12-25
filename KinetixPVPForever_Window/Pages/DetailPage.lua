local _, ns = ...
if not ns.NAME then return end

-- What a click on a row of the Summary opens, over that page: a battleground (BattlegroundPage.lua), World PVP
-- (WorldPvpPage.lua), the quests (QuestsPage.lua), a dungeon or a raid (DungeonPage.lua), each a view of its own with
-- what one comes for there. What they have in common is here: where things stand on them, which one is in view, the plate
-- that leads back to the Summary, and the one that leads to all there was of it in the History.

local DetailPage = {}
ns.DetailPage = DetailPage
local W, Game, Look, PageTotals, Dungeons = ns.W, ns.Game, ns.Look, ns.PageTotals, ns.Dungeons

-- The views by their kinds, each file its own, and made as the first of its kind is opened: Make(page, caption): a room at
-- the right and one on the stage; Draw(its, right): its: its row of the Summary, or what Dungeons.lua has of it, right: how
-- far to the right there is room in the page's first line; Stage(); Off(): it is left, and forgets what was picked on it;
-- Parts(): its pieces, for the tests.
DetailPage.VIEWS = {}
-- Where things stand on all of them. On the stage: his feet and how tall he is; the middles of the name, of the line under
-- it and of the first line of figures, from there to the next, so many to a line. At the right: the middle of the first
-- heading, the top of the first row; from the foot of one part to the middle of the next heading, and from there to its
-- first row.
DetailPage.STAND, DetailPage.TALL = 368, 270
DetailPage.NAME, DetailPage.LINE, DetailPage.CELLS, DetailPage.DOWN, DetailPage.EACH = 412, 447, 491, 42, 4
DetailPage.TITLE, DetailPage.TOP, DetailPage.NEXT, DetailPage.BEGINS = 122, 138, 28, 18
local page, plate, past
local rooms = {}                                    -- { the view's room, and that of its caption } each, by the kind
local picked                                        -- what is in view, by its key; nil while closed

local function Kind(key) return key and (Game.IsField(key) and "bg" or Dungeons.Is(key) and "run") or key end
local function View() return DetailPage.VIEWS[Kind(picked)] end

function DetailPage.Picked() return picked end

-- Opened for a battleground, World PVP ("world"), the quests ("quest"), a dungeon or a raid; closed with nil.
function DetailPage.Pick(key)
    if picked and picked ~= key and rooms[Kind(picked)] then View().Off() end
    picked = key
end
function DetailPage.Off() DetailPage.Pick(nil) end
DetailPage.Reset = DetailPage.Off

-- Whether a row of the Summary has one: a battleground the log knows, World PVP and the quests.
function DetailPage.Has(its) return not its.behind or DetailPage.VIEWS[its.key] ~= nil end

-- The Summary's row it is of.
local function Its()
    if Dungeons.Is(picked) then return Dungeons.Get(picked) end
    for _, some in ipairs({ PageTotals.Summary() }) do
        for _, its in ipairs(some) do
            if its.key == picked then return its end
        end
    end
end

function DetailPage.Make(window)
    page = ns.Stage.Page(window)
    plate = ns.Stage.Back(page, DetailPage.Off)
    past = Look.Chip(page, function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        ns.Page("history", nil, (Dungeons.Is(picked) and ns.HistoryPve or ns.HistoryPvp).Only, picked)
    end, function()
        local its = Dungeons.Name(picked) or Game.FieldName(picked) or ""
        return { W.PAGES.history, W.KIND_TIPS[Kind(picked)]:format(its), long = true }
    end)
end

function DetailPage.Draw()
    local kind = Kind(picked)
    if not rooms[kind] then
        rooms[kind] = { Look.Room(page, 0), Look.Room(page.caption, 0) }
        View().Make(rooms[kind][1], rooms[kind][2])
    end
    for key, room in pairs(rooms) do
        for _, one in ipairs(room) do one:SetShown(key == kind) end
    end
    -- Where the log has nothing of it, there is no way to that.
    local any = PageTotals.Has()[picked] == true or ns.HistoryPve ~= nil and ns.RunTotals.Of(picked) ~= nil
    if any then past.Put(W.PAGES.history, "RIGHT", Look.RIGHT, Look.FIRST - 1, { least = 62 }) else past:Hide() end
    View().Draw(Its(), Look.RIGHT - (any and past.wide + 8 or 0))
end

function DetailPage.Stage() return View().Stage() end
-- It counts the minutes others have been up for something: so often it is drawn anew while it is in view.
local EACH, counting = 20, false
local function Count()
    counting = page:IsVisible()
    if not counting then return end
    ns.Again()
    ns.After(EACH, Count)
end
function DetailPage.Show(on)
    if on and not page:IsShown() then ns.Share.Ask() end
    page.Turn(on)
    if on and not counting then
        counting = true
        ns.After(EACH, Count)
    end
end

ns.Pages.Add(DetailPage, { key = "field", over = 1 })

-- Its pieces, for the tests, with those of the view.
function DetailPage.Parts()
    local parts = View() and View().Parts() or {}
    parts.page, parts.plate, parts.past, parts.rooms = page, plate, past, rooms
    return parts
end
