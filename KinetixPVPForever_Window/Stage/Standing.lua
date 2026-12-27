local _, ns = ...
if not ns.NAME then return end

-- How far he has come, at the foot of the picture on both Summary pages (Stage.lua): the sign of his rank with its number,
-- its name, a bar for the way to the next one and what that still takes; the same for his level, as long as he has not the
-- highest. In the minimal view it stands at the top, where the page's name is else.

local Standing = {}
ns.Standing = Standing
local Style = ns.Style

local SIGN, DISC = { 44, 512, 62 }, { 100, 566, 24 }    -- the sign: its left, its top and how large it is; the middle of the
                                                    -- number's disc, and how large that is
local FROM, TILL = 122, 442                         -- where all that is written begins, and where it ends
local NAME, RIGHT, REST = 523, 526.7, 579.7         -- the middle of the name, of what stands at its right end, and of the
                                                    -- line under the bar
local BAR = { 543, 21 }                             -- the bar's top, and how high it is
local WHOLE = { 36, 504, 412, 86 }                  -- all of it, to click
local FACTS, BESIDE = 559.4, 140                    -- a line of figures under a name alone, and from one of them to the next
local UP = 401                                      -- so much further up it all is in the minimal view

function Standing.Rise() return ns.Minimal() and UP or 0 end

-- its: { sign: the game's name for it, number; name; right: words at the end of its line; share, colors, figures: the bar,
-- and what stands on it; rest: the line under that; Click, Tip }, whatever there is of it.
function Standing.Draw(pen, its)
    local up, from = Standing.Rise(), its.sign and FROM or Style.LEFT
    if its.sign then
        pen:Piece(its.sign, SIGN[1], SIGN[2] - up, SIGN[3], SIGN[3])
        if (its.number or 0) > 0 then pen:Badge(its.number, DISC[1], DISC[2] - up, DISC[3]) end
    end
    local long = its.right and pen:Text(its.right, "RIGHT", TILL, RIGHT - up, Style.LINE) + 12 or 0
    pen:Text(its.name, "LEFT", from, NAME - up, Style.TITLE, its.tone or Style.GOLD,
        { wide = TILL - from - long, least = 18 })
    if its.share then
        pen:Bar(from, BAR[1] - up, TILL - from, BAR[2], its.share, its.colors or Style.RANK, its.figures)
    end
    if its.rest then
        pen:Text(its.rest, "LEFT", from, REST - up, Style.LINE, Style.DIM, { wide = TILL - from + 4, least = 12 })
    end
    if its.Click or its.Tip then pen:Spot(WHOLE[1], WHOLE[2] - up, WHOLE[3], WHOLE[4], its) end
end

-- A name with what a click on it does and what is told of it ({ Tip, Click }), and under it figures side by side,
-- { figure, word, Tip, Click } each, or a line of words.
function Standing.Named(pen, name, on, facts)
    local up = Standing.Rise()
    local wide = pen:Text(name, "LEFT", Style.LEFT, NAME - up, Style.TITLE, Style.GOLD)
    if on then pen:Spot(Style.LEFT - 6, NAME - 17 - up, wide + 12, 34, on) end
    if type(facts) == "string" then
        return pen:Text(facts, "LEFT", Style.LEFT, FACTS - up, Style.NAME, nil,
            { wide = Style.LAST - Style.LEFT, small = Style.NAME })
    end
    local x = Style.LEFT
    for _, its in ipairs(facts or ns.EMPTY) do
        x = math.max(x, ns.Stage.Fact(pen, its, x, FACTS - up) + 26)
        x = math.max(x, Style.LEFT + BESIDE)
    end
end
