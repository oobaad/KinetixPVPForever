local _, ns = ...

-- What the pages Macros and Settings are made of: the words over their groups, and a box to tick with its words.

local Columns = {}
ns.Columns = Columns
local Look, Art = ns.Look, ns.Art

-- The words over the groups: Put(i, group, x, y) writes group.word, y the middle of the line; Tip(group): the lines of its
-- tooltip. Hide(from): those from there on.
function Columns.Heads(parent, Tip)
    local heads = {}
    function heads.Put(i, group, x, y)
        local head = heads[i]
        if not head then
            head = Look.Write(parent, Look.SMALL, Look.COLD)
            head.over = Look.Over(parent, function() return Tip(head.group) end)
            heads[i] = head
        end
        head.group = group
        head.over.Put(x, y - 9, Look.Say(head, group.word, "LEFT", x, y), 18)
    end
    function heads.Hide(from)
        for i = from, #heads do
            heads[i]:Hide()
            heads[i].over:Hide()
        end
    end
    return heads
end

-- A box to tick, with its words, in a row of its own: Put(words, on, x, y, high, wide, lit): x where the box begins, y the
-- row's top, wide how wide the row's ground is, which begins a little before the box, lit whether it is the one picked.
-- Ends(words, on, x, y, high): so wide as its words, which end at x.
local BEFORE, WORDS, OVER = 6, 23, 6
local BOX, CHECK = 18, 17
function Columns.Tick(parent, Tip, Click)
    local row = CreateFrame("Button", nil, parent)
    Look.Ground(row)
    row.box, row.check = Look.Picture(row, nil, "ARTWORK"), Look.Picture(row, Art.CHECK, "ARTWORK", 1)
    row.name = Look.Write(row, Look.PLAIN, Look.CREAM)
    Look.Tip(row, function() return Tip(row) end)
    function row.Lit(lit) row.Ground(row.wide, row.high, lit, false, 0.2) end
    function row.Put(words, on, x, y, high, wide, lit)
        local middle = high / 2
        row.on, row.wide, row.high = on, wide, high
        Look.Place(row, x - BEFORE, y, wide, high)
        Look.Cut(row.box, Art.BOX)
        row.box:SetAlpha(on and 1 or 0.6)
        Look.Around(row.box, BEFORE + BOX / 2 - 1, middle, BOX / 2)
        row.check:SetShown(on)
        Look.Around(row.check, BEFORE + CHECK / 2 + 0.5, middle - 0.5, CHECK / 2)
        Look.Tone(row.name, on and Look.CREAM or Look.GRAY)
        Look.Say(row.name, words, "LEFT", BEFORE + WORDS, middle, wide - BEFORE - WORDS, Look.SMALL)
        row.Lit(lit)
        row:Show()
    end
    function row.Ends(words, on, x, y, high)
        local long = Look.Say(row.name, words, "LEFT", 0, 0)
        row.Put(words, on, x - long - WORDS, y, high, BEFORE + WORDS + long + OVER)
    end
    row:RegisterForClicks("LeftButtonUp")
    ns.Script(row, "OnClick", function() Click(row) end)
    return row
end
