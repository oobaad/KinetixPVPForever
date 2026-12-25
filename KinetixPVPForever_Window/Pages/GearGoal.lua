local _, ns = ...
if not ns.NAME then return end

-- The piece of gear he is after: one, picked on the page Gear (SlotView.lua). It stands on that page's stage under what
-- he has to spend: its picture, its name, and what he still lacks for it, or where it is to be had; a click leads to it.
-- Once it is his it is no goal any more.

local GearGoal = {}
ns.GearGoal = GearGoal
local W, Game, Character, PvpGear, Upgrades, ReputationGear, Look, Controls = ns.W, ns.Game, ns.Character, ns.PvpGear,
    ns.Upgrades, ns.ReputationGear, ns.Look, ns.Controls

local FACE, TOP, NAME, REST = 34, 549, 557, 576     -- the picture's size and top; the middles of its two lines
local FROM = Look.SIDE + 46                         -- where those begin
local room, thing, word, name, rest, where
local piece                                         -- the goal as it stands, where there is one

------------------------------------------------------------------ which one

-- The one picked, for the level he has by now: a quartermaster's piece has others of its name for higher ones.
local function Its() return ns.char and ns.char.goal and ReputationGear.Version(ns.char.goal) end

function GearGoal.Is(id) return id ~= nil and Its() == id end

-- A piece by its number; nil: none any more.
function GearGoal.Set(id)
    ns.char.goal = id
    Look.Sound(id and "IG_MAINMENU_OPTION_CHECKBOX_ON" or "IG_MAINMENU_OPTION_CHECKBOX_OFF")
    ns.Redraw()
end

-- Bought, it is none; it may have been before the window was there.
local function Bought()
    local id = Its()
    if id and Character.Has(id) then ns.char.goal = nil end
end
Bought()
ns.On({ "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED" }, Bought)

------------------------------------------------------------------ what he sees of it

function GearGoal.Make(caption)
    room = CreateFrame("Button", nil, caption)
    Look.Place(room, Look.SIDE - 4, TOP - 5, Look.END - Look.SIDE + 8, FACE + 10)
    thing = Controls.Thing(room)
    word, name = Look.Write(room, Look.SMALL, Look.COLD), Look.Write(room, Look.PLAIN, Look.CREAM)
    rest, where = ns.ItemValues.Price(room, Look.PLAIN), Look.Write(room, Look.PLAIN, Look.CREAM)
    function room.Light(over) if piece then Look.Tone(name, over and Look.WHITE or ns.ItemPicture.Tone(piece.id)) end end
    Look.Tip(room, function() return piece and PvpGear.Tell(piece, nil, nil, true) end)
    room:RegisterForClicks("LeftButtonUp")
    ns.Script(room, "OnClick", function() ns.GearPage.Open(ns.GearPage.Where(piece.id), piece.id) end)
end

-- What he lacks: so much more of each thing, but which rank, which standing and with whom, which level.
local ONE = { rank = true, standing = true, level = true }
local function With(part)
    if part.what ~= "standing" then return nil end
    return W.STANDS:format(ns.Totals.Short(Game.FieldName(part.key) or "", part.key), Game.StandingName(part.need) or "")
end
local function Lacks()
    local list = {}
    for _, part in ipairs(PvpGear.Whole(piece)) do
        if not part.enough then
            local need = ONE[part.what] and part.need or part.need - part.have
            table.insert(list,
                { what = part.what, key = part.key, id = part.id, need = need, say = With(part), enough = true })
        end
    end
    return list
end

function GearGoal.Draw()
    local id = Its()
    piece = id and Upgrades.Find(id) or nil
    if piece and Character.Has(piece.id) then piece = nil end
    room:SetShown(piece ~= nil)
    if not piece then return end
    local left, first, second = FROM - Look.SIDE + 4, NAME - TOP + 5, REST - TOP + 5
    thing.Put(Character.ItemIcon(id), 4, 5, FACE, ns.ItemPicture.Tone(id))
    local long = Look.Say(word, W.GOAL, "LEFT", left, first + 1) + 8
    Look.Say(name, Character.Short(id), "LEFT", left + long, first, Look.END - FROM - long, Look.SMALL)
    room.Light(room:IsMouseOver())
    local place, who = Upgrades.Place(piece)
    local lacks = piece.from and ns.EMPTY or Lacks()
    where:SetShown(piece.from ~= nil or not lacks[1])
    if piece.from then
        Look.Tone(where, Look.CREAM)
        Look.Say(where, who and W.STANDS:format(place, who) or place, "LEFT", left, second, Look.END - FROM, Look.SMALL)
    elseif not lacks[1] then
        Look.Tone(where, Look.GOLD)
        Look.Say(where, W.CAN_NOW, "LEFT", left, second)
    end
    if lacks[1] then rest.Put(lacks, "LEFT", left, second) else rest.Hide() end
end

-- Its pieces, for the tests.
function GearGoal.Parts()
    return { room = room, thing = thing, word = word, name = name, rest = rest, where = where, piece = piece }
end
