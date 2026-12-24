local _, ns = ...

-- The piece of gear he is after: one, picked on the page Gear (Slot.lua). It stands on that page's stage under what he has
-- to spend: its picture, its name, and what he still lacks for it, or where it is to be had; a click leads to it. Once it is
-- his it is no goal any more.

local Goal = {}
ns.Goal = Goal
local W, Game, Kit, Goods, Paths, Rewards, Look = ns.W, ns.Game, ns.Kit, ns.Goods, ns.Paths, ns.Rewards, ns.Look

local FACE, TOP, NAME, REST = 34, 549, 557, 576     -- the picture's size and top; the middles of its two lines
local FROM = Look.SIDE + 46                         -- where those begin
local room, thing, word, name, rest, where
local piece                                         -- the goal as it stands, where there is one

------------------------------------------------------------------ which one

-- The one picked, for the level he has by now: a quartermaster's piece has others of its name for higher ones.
local function Its() return ns.char and ns.char.goal and Rewards.Version(ns.char.goal) end

function Goal.Is(id) return id ~= nil and Its() == id end

-- A piece by its number; nil: none any more.
function Goal.Set(id)
    ns.char.goal = id
    Look.Sound(id and "IG_MAINMENU_OPTION_CHECKBOX_ON" or "IG_MAINMENU_OPTION_CHECKBOX_OFF")
    ns.Redraw()
end

-- Bought, it is none.
ns.On({ "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED" }, function()
    local id = Its()
    if id and Kit.Has(id) then ns.char.goal = nil end
end)

------------------------------------------------------------------ what he sees of it

function Goal.Make(caption)
    room = CreateFrame("Button", nil, caption)
    Look.Place(room, Look.SIDE - 4, TOP - 5, Look.END - Look.SIDE + 8, FACE + 10)
    thing = Look.Thing(room)
    word, name = Look.Write(room, Look.SMALL, Look.COLD), Look.Write(room, Look.PLAIN, Look.CREAM)
    rest, where = ns.Price(room, Look.PLAIN), Look.Write(room, Look.PLAIN, Look.CREAM)
    function room.Light(over) if piece then Look.Tone(name, over and Look.WHITE or ns.Tone(piece.id)) end end
    Look.Tip(room, function() return piece and Goods.Tell(piece, nil, nil, true) end)
    room:RegisterForClicks("LeftButtonUp")
    ns.Script(room, "OnClick", function() ns.Gear.Open(ns.Gear.Where(piece.id), piece.id) end)
end

-- What he lacks: so much more of each thing, but which rank, which standing and with whom, which level.
local ONE = { rank = true, standing = true, level = true }
local function With(part)
    if part.what ~= "standing" then return nil end
    return W.STANDS:format(ns.Totals.Short(Game.FieldName(part.key) or "", part.key), Game.StandingName(part.need) or "")
end
local function Lacks()
    local list = {}
    for _, part in ipairs(Goods.Whole(piece)) do
        if not part.enough then
            local need = ONE[part.what] and part.need or part.need - part.have
            table.insert(list,
                { what = part.what, key = part.key, id = part.id, need = need, say = With(part), enough = true })
        end
    end
    return list
end

function Goal.Draw()
    local id = Its()
    piece = id and Paths.Find(id) or nil
    if piece and Kit.Has(piece.id) then piece = nil end
    room:SetShown(piece ~= nil)
    if not piece then return end
    local left, first, second = FROM - Look.SIDE + 4, NAME - TOP + 5, REST - TOP + 5
    thing.Put(Kit.ItemIcon(id), 4, 5, FACE, ns.Tone(id))
    local long = Look.Say(word, W.GOAL, "LEFT", left, first + 1) + 8
    Look.Say(name, Kit.Short(id), "LEFT", left + long, first, Look.END - FROM - long, Look.SMALL)
    room.Light(room:IsMouseOver())
    local place, who = Paths.Place(piece)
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
function Goal.Parts()
    return { room = room, thing = thing, word = word, name = name, rest = rest, where = where, piece = piece }
end
