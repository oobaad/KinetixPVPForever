local _, ns = ...
if not ns.NAME then return end

-- What is written in: a field for a name, one to search in, and a text to be copied.

local Fields = {}
ns.Fields = Fields
local Look, Style = ns.Look, ns.Style

local HIGH = 28
local GROUND, EDGE = 0.45, Style.Color("5a4630")    -- how dark its ground is; its edge, while it has not the keyboard

-- A field to write in, so many letters at most, for as long as it has the keyboard: until Escape, or a click elsewhere.
-- Its first letter stands so far in (inset). Lost(): the keyboard goes elsewhere; Enter(): that key. Its hint, what is
-- written in it while it is empty, is for the page to place.
local writing, lost                                 -- the one that has the keyboard, and when one lost it last
function Fields.New(parent, letters, inset, Lost, Enter)
    local field = CreateFrame("EditBox", nil, parent)
    field:SetAutoFocus(false)
    field:SetMaxLetters(letters)
    field.hint = Look.Write(field, Style.SMALL, Style.LOW)
    field.hint:Hide()
    field.inset = inset
    field:SetFont(field.hint.file, Style.SMALL, "")
    field:SetTextInsets(inset, 9, 0, 0)
    field.back, field.rim = Look.Flat(field, "BACKGROUND", 0, Look.BLACK, GROUND), Look.Rim(field, "BORDER", EDGE)
    -- Its left end, its middle, and how wide it is.
    function field.Put(x, y, wide, high)
        field.wide, field.high = wide, high or HIGH
        Look.Place(field, x, y - field.high / 2, wide, field.high)
        Look.Place(field.back, 0, 0, wide, field.high)
        field.Light()
    end
    -- field.tone: another color for its edge and its words than its own, as where what is written can not be had.
    function field.Light()
        local tone = field.tone or Style.CREAM
        field:SetTextColor(tone[1], tone[2], tone[3])
        if field.wide then
            field.rim.Put(field.wide, field.high, 1, field.tone or field:HasFocus() and Style.BRONZE or EDGE)
        end
    end
    -- A click elsewhere is listened for only as long as it has the keyboard.
    ns.Script(field, "OnEvent", function() if not field:IsMouseOver() then field:ClearFocus() end end)
    ns.Script(field, "OnEditFocusGained", function()
        writing = field
        field:RegisterEvent("GLOBAL_MOUSE_DOWN")
        field.Light()
    end)
    ns.Script(field, "OnEditFocusLost", function()
        writing, lost = nil, GetTime()
        field:UnregisterEvent("GLOBAL_MOUSE_DOWN")
        field.Light()
        if Lost then Lost() end
    end)
    ns.Script(field, "OnEscapePressed", function() field:ClearFocus() end)
    ns.Script(field, "OnEnterPressed", Enter or function() field:ClearFocus() end)
    return field
end

-- A field to search in, as wide on every page that has one. Stand(right, y): its right end and its middle. Sought(): what is
-- looked for, nil for nothing. Tip() gives its tooltip; Changed(): something else is in it now. The cross at its end, there
-- while something is in it, empties it.
local WIDE, INSET = 150, 12
function Fields.Search(parent, letters, Tip, Changed)
    local field = Fields.New(parent, letters, INSET)
    local cross = CreateFrame("Button", nil, field)
    field.cross, cross.art = cross, Look.Picture(cross, ns.Art.CROSS, "ARTWORK")
    function field.Sought()
        local words = field:GetText()
        return words:find("%S") and words or nil
    end
    local function Light() Look.Tint(cross.art, cross:IsMouseOver() and Look.WHITE or Style.DIM) end
    function field.Stand(right, y)
        field.Put(right - WIDE, y, WIDE)
        Look.Say(field.hint, ns.W.SEARCH_HERE, "LEFT", INSET, HIGH / 2, WIDE - 2 * INSET)
        field.hint:SetShown(field:GetText() == "")
        cross:SetShown(field:GetText() ~= "")
        Look.Place(cross, WIDE - HIGH, 0, HIGH, HIGH)
        Look.Around(cross.art, HIGH / 2, HIGH / 2, 4)
        Light()
    end
    Look.Tip(field, function() return not field:HasFocus() and Tip() or nil end)
    ns.Script(field, "OnTextChanged", Changed)
    ns.Script(cross, "OnEnter", Light)
    ns.Script(cross, "OnLeave", Light)
    ns.Script(cross, "OnClick", function() field:SetText("") end)
    return field
end

-- Whether something is being written, or was until this very moment: then the key pressed is not the window's.
function Fields.Writing() return writing ~= nil or lost == GetTime() end

-- A text to be copied, in a part of the parent that scrolls: all of it is marked as it comes into view and at each click, so
-- that the keys for copying take it; what is typed changes nothing. Put(words, x, y, wide, high). Done(): Escape.
function Fields.Copied(parent, size, Done)
    local pane = CreateFrame("ScrollFrame", nil, parent)
    local field = Fields.New(pane, 0, 6)
    pane.field, pane.words = field, ""
    field:SetMultiLine(true)
    field:SetFont(field.hint.file, size, "")
    field:SetTextInsets(8, 8, 6, 6)
    field.back:Hide()
    for _, line in ipairs(field.rim) do line:Hide() end
    field:SetTextColor(Style.CREAM[1], Style.CREAM[2], Style.CREAM[3])
    field.Light = function() end
    pane.back, pane.rim = Look.Flat(pane, "BACKGROUND", 0, Look.BLACK, GROUND), Look.Rim(pane, "BORDER", EDGE)
    pane:SetScrollChild(field)
    local function Mark() field:HighlightText() end
    ns.Script(field, "OnTextChanged", function(_, user)
        if not user then return end
        field:SetText(pane.words)
        Mark()
    end)
    ns.Script(field, "OnMouseUp", Mark)
    ns.Script(field, "OnEscapePressed", function()
        field:ClearFocus()
        Done()
    end)
    pane:EnableMouseWheel(true)
    ns.Script(pane, "OnMouseWheel", function(_, turn)
        local to = pane:GetVerticalScroll() - turn * 3 * size
        pane:SetVerticalScroll(math.max(0, math.min(to, pane:GetVerticalScrollRange())))
    end)
    function pane.Put(words, x, y, wide, high)
        pane.words = words
        Look.Place(pane, x, y, wide, high)
        Look.Place(pane.back, 0, 0, wide, high)
        pane.rim.Put(wide, high, 1)
        field:SetWidth(wide)
        field:SetText(words)
        pane:SetVerticalScroll(0)
        pane:Show()
        field:SetFocus()
        Mark()
    end
    return pane
end
