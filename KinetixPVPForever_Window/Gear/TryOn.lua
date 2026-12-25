local _, ns = ...
if not ns.NAME then return end

-- Pieces tried on the character, over what he wears: on the page Gear, and at a battleground's rewards. They go by the
-- game's numbers for his places. The hands, and what he shoots with, do not go together with all else; a ring, a necklace
-- and a trinket are not seen on him (the page Gear shows them in the squares around him, GearSlots.lua).

local TryOn = {}
ns.TryOn = TryOn
local Character = ns.Character
local BODY, RIGHT, LEFT, RANGED = { 1, 3, 5, 6, 7, 8, 9, 10, 15 }, 16, 17, 18
local UNSEEN = { neck = true, ring = true, trinket = true }

-- Whether a piece can be seen on him.
function TryOn.Seen(id)
    local kind = Character.Place(id)
    return kind ~= nil and not UNSEEN[kind]
end

-- What is tried on by one page: Put(slot, id), id nil: nothing there; Try(slot, id): it, or off again; On(slot): the piece
-- there, nil for none; Any(): whether there is one at all; Clear(). Wear(): the pieces for the stage, the weapons with the
-- hand they are for, and which of his places are empty with them: he puts away what he could not hold beside them.
function TryOn.New()
    local on, fitting = {}, {}
    function fitting.Put(slot, id)
        on[slot] = id
        if id and slot == RANGED then on[RIGHT], on[LEFT] = nil, nil end
        if id and (slot == RIGHT or slot == LEFT) then
            on[RANGED] = nil
            -- What takes both hands leaves none for another.
            if on[RIGHT] and Character.IsBoth(on[RIGHT]) then on[slot == RIGHT and LEFT or RIGHT] = nil end
        end
    end
    function fitting.Try(slot, id) fitting.Put(slot, on[slot] ~= id and id or nil) end
    function fitting.On(slot) return slot and on[slot] or nil end
    function fitting.Any() return next(on) ~= nil end
    function fitting.Clear() on = {} end
    function fitting.Wear()
        local pieces, empty = {}, {}
        for _, slot in ipairs(BODY) do
            if on[slot] then pieces[#pieces + 1] = { id = on[slot] } end
        end
        if on[RIGHT] then pieces[#pieces + 1] = { id = on[RIGHT], hand = "MAINHANDSLOT" } end
        if on[LEFT] then pieces[#pieces + 1] = { id = on[LEFT], hand = "SECONDARYHANDSLOT" } end
        if on[RANGED] then pieces[#pieces + 1] = { id = on[RANGED] } end
        if on[RANGED] or on[LEFT] and not on[RIGHT] and Character.BothHands() then empty[1] = RIGHT end
        if on[RANGED] or on[RIGHT] and not on[LEFT] and Character.IsBoth(on[RIGHT]) then empty[#empty + 1] = LEFT end
        return pieces, empty
    end
    return fitting
end
