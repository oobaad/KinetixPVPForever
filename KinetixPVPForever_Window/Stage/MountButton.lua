local _, ns = ...
if not ns.NAME then return end

-- The button at the character's feet, with the picture of the mount he picked. A click opens the mounts (MountsPage.lua).

local MountButton = {}
ns.MountButton = MountButton
local W, Mounts, Look = ns.W, ns.Mounts, ns.Look

local FACE, EDGE = 34, 2                            -- its picture, and the edge around it
local IRON = { 0.427, 0.325, 0.204 }
local OVER = 12                                     -- so far above the window: it stands over him (Window.lua)
local button

function MountButton.Make(window)
    button = CreateFrame("Button", nil, Look.Room(window, OVER))
    local whole = FACE + 2 * EDGE
    button:SetSize(whole, whole)
    button.edge = Look.Flat(button, "BACKGROUND", 0, IRON)
    Look.Place(button.edge, 0, 0, whole, whole)
    Look.Place(Look.Flat(button, "BACKGROUND", 1, Look.BLACK), 1, 1, whole - 2, whole - 2)
    button.icon = Look.Picture(button, nil, "ARTWORK", 0)
    Look.Place(button.icon, EDGE, EDGE, FACE, FACE)
    Look.Tip(button, function() return { W.PAGES.mount, W.PAGE_TIPS.mount } end)
    function button.Light(over)
        Look.Tint(button.edge, over and Look.GOLD or IRON)
        Look.Tint(button.icon, over and Look.WHITE or { 0.88, 0.88, 0.88 })
    end
    button:RegisterForClicks("LeftButtonUp")
    ns.Script(button, "OnClick", function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        ns.Pages.Made(ns.MountsPage)
        ns.MountsPage.Pick(true)
        ns.Redraw()
    end)
end

-- So far to the right and down, where the page in view has it; nil: none. Nor is there one where the game has no mount to
-- show, or no figure to see.
function MountButton.Put(at)
    local its = at and Mounts.Picked()
    button:SetShown(its ~= nil and its ~= false and ns.Figure.Scene() ~= nil)
    if not button:IsShown() then return end
    Look.Place(button, at[1] - EDGE, at[2] - EDGE)
    Look.Icon(button.icon, its.icon)
    button.Light(button:IsMouseOver())
end

-- For the tests.
function MountButton.Parts() return { button = button } end
