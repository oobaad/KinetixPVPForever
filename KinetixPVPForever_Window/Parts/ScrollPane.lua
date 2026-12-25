local _, ns = ...
if not ns.NAME then return end

-- A part of a page that scrolls, and its bar: a thin line at its right with a lighter piece on it, as long as what is in
-- view is of the whole. The mouse can drag that; the wheel moves it from anywhere on the part itself. Where there is more
-- of it, above or below, it goes into the dark there.

local ScrollPane = {}
ns.ScrollPane = ScrollPane
local Look = ns.Look
local LINE, HAND, LEAST = 3, 12, 24     -- how wide the line is, how wide what the mouse can take of it; its shortest piece
local BESIDE, SEEN = 2, 0.55            -- how far beside the part the line is; how strong the piece on it is, but under the
                                        -- pointer
local LIGHT = Look.GOLD
local BELOW, ABOVE, OVER = 30, 12, 7    -- how much of it goes into the dark at its foot and its top; so far over it that is
local panes = {}                        -- every one there is

-- Its left and how wide it is; wheel: how far one turn of it goes. Draw(offset): to put there what is in view. Given back:
-- content, what it all stands in; Wide(left, wide): its left and how wide it is, told anew; Put(y, high): where it stands
-- and how high it is, to be told before anything else, and
-- again when that changes; Set(height, offset): how high it all is, and how far it is scrolled.
function ScrollPane.New(parent, x, wide, wheel, Draw)
    local at = x + wide + BESIDE
    local scroll = CreateFrame("ScrollFrame", nil, parent)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetWidth(wide)
    scroll:SetScrollChild(content)
    local line, knob = Look.Flat(parent, "ARTWORK", 0, Look.WHITE, 0.06), CreateFrame("Button", nil, parent)
    knob.art = Look.Flat(knob, "ARTWORK", 1, LIGHT, SEEN)
    local pane = { scroll = scroll, content = content, line = line, knob = knob, offset = 0 }
    local dark = Look.Room(parent, OVER)
    local foot = Look.Shade(dark, "ARTWORK", 0, "VERTICAL", Look.NIGHT, 1, Look.NIGHT, 0)
    local head = Look.Shade(dark, "ARTWORK", 0, "VERTICAL", Look.NIGHT, 0, Look.NIGHT, 1)
    local high, top, long, size, most

    function pane.Wide(left, across)
        x, wide, at = left, across, left + across + BESIDE
        content:SetWidth(across)
    end

    function pane.Put(its, tall)
        high, top, long = tall, its + LINE, tall - LINE
        Look.Place(scroll, x, its, wide, high)
        Look.Place(line, at, top, LINE, long)
        Look.Place(foot, x, its + high - BELOW, wide, BELOW)
        Look.Place(head, x, its, wide, ABOVE)
    end

    function pane.Set(height, offset)
        pane.height = height > high + 1 and height or high
        most = pane.height - high
        pane.offset = math.max(0, math.min(offset or pane.offset, most))
        content:SetHeight(pane.height)
        scroll:SetVerticalScroll(pane.offset)
        line:SetShown(most > 0)
        knob:SetShown(most > 0)
        foot:SetShown(pane.offset < most - 1)
        head:SetShown(pane.offset > 1)
        if most > 0 then
            size = math.max(LEAST, long * high / pane.height)
            Look.Place(knob, at - (HAND - LINE) / 2, top + (long - size) * pane.offset / most, HAND, size)
            Look.Place(knob.art, (HAND - LINE) / 2, 0, LINE, size)
        end
        Draw(pane.offset)
    end
    -- Moved by him: what is under the pointer is another by then.
    local function To(offset)
        pane.Set(pane.height, offset)
        Look.Retell()
    end
    function pane.Move(by) To(pane.offset + by) end

    scroll:EnableMouseWheel(true)
    ns.Script(scroll, "OnMouseWheel", function(_, turn) pane.Move(-turn * wheel) end)

    -- Dragged, the piece follows the pointer along its way.
    local from, before
    local function Pointer()
        local _, its = GetCursorPosition()
        return its / knob:GetEffectiveScale()
    end
    local function Follow()
        if long > size then To(before + (from - Pointer()) / (long - size) * most) end
    end
    local function Let()
        ns.Script(knob, "OnUpdate", nil)
        Look.Tint(knob.art, LIGHT, knob:IsMouseOver() and 1 or SEEN)
    end
    ns.Script(knob, "OnMouseDown", function()
        from, before = Pointer(), pane.offset
        ns.Script(knob, "OnUpdate", Follow)
    end)
    ns.Script(knob, "OnMouseUp", Let)
    ns.Script(knob, "OnHide", Let)
    ns.Script(knob, "OnEnter", function() Look.Tint(knob.art, LIGHT, 1) end)
    ns.Script(knob, "OnLeave", function()
        if not knob:GetScript("OnUpdate") then Let() end
    end)
    panes[#panes + 1] = pane
    return pane
end

-- Each of them at its top again when it is drawn next: as the window opens.
function ScrollPane.Tops()
    for _, pane in ipairs(panes) do pane.offset = 0 end
end
