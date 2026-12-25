local _, ns = ...
if not ns.NAME then return end

-- What is put on a live figure in one of the game's scenes, piece by piece as in its dressing room: what is tried on the
-- player, and all that another one wears, whose clothes his own model is given (Figure.lua, Party.lua). A piece the game has
-- yet to ask for is put on once it has come. One it refuses is noted in the log and left: the figure stands without it.

local Dress = {}
ns.Dress = Dress
local PENDING, ASKS = 3, 3              -- the game's word for a piece it has yet to ask for; so often it is asked for at
                                        -- most: there may be none by that number
-- What can be seen on one, by the game's numbers for the places; what he holds, with the hand; what he shoots with only
-- where he holds nothing.
local BODY, MAIN, OFF, RANGED = { 1, 3, 5, 6, 7, 8, 9, 10, 15 }, 16, 17, 18
local dresses = {}

-- What another one wears, by the places, as it is put on whoever stands there for him: { id, hand } each.
function Dress.Worn(items)
    local pieces = {}
    items = items or ns.EMPTY
    for _, slot in ipairs(BODY) do
        if items[slot] then pieces[#pieces + 1] = { id = items[slot] } end
    end
    if items[MAIN] then pieces[#pieces + 1] = { id = items[MAIN], hand = "MAINHANDSLOT" } end
    if items[OFF] then pieces[#pieces + 1] = { id = items[OFF], hand = "SECONDARYHANDSLOT" } end
    if items[RANGED] and not (items[MAIN] or items[OFF]) then pieces[#pieces + 1] = { id = items[RANGED] } end
    return pieces
end

-- For one actor of a scene. Put(list): those pieces on what he has on now, as a model just made for him; Off(): nothing
-- more is put on him.
function Dress.New(actor)
    local dress, pending, wear = {}, {}, ns.EMPTY
    local function Put()
        for _, its in ipairs(wear) do
            local link = C_Item and C_Item.GetItemInfo and select(2, C_Item.GetItemInfo(its.id))
            local ok, told = pcall(actor.TryOn, actor, type(link) == "string" and link or "item:" .. its.id, its.hand)
            local often = ok and told == PENDING and (pending[its.id] or 0) + 1
            pending[its.id] = often and often <= ASKS and often or nil
            if pending[its.id] and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(its.id) end
            if not ok or told ~= 0 then ns.char.tried = ("%d: %s"):format(its.id, tostring(told)) end
        end
    end
    function dress.Put(list)
        pending, wear = {}, list or ns.EMPTY
        Put()
    end
    function dress.Off() pending, wear = {}, ns.EMPTY end
    function dress.Come(id, there)
        if not pending[id] then return end
        if there == false then pending[id] = nil else Put() end
    end
    dresses[#dresses + 1] = dress
    return dress
end

ns.On({ "GET_ITEM_INFO_RECEIVED", "ITEM_DATA_LOAD_RESULT" }, function(_, id, there)
    for _, dress in ipairs(dresses) do dress.Come(id, there) end
end)
