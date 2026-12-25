local _, ns = ...
if not ns.NAME then return end

-- What a right click on a player's row brings, on the pages Guild and Groups: the game's own small menu with his name, to
-- whisper to him, and to get together with him where he can be there, in the way the button on the page Groups would
-- (Queue.Way).

local PlayerMenu = {}
ns.PlayerMenu = PlayerMenu
local W, Game, Queue = ns.W, ns.Game, ns.Queue

-- Whether there is one, as it stands with him now (Queue.Reach): none for the player himself, and for one who is not in the
-- game.
function PlayerMenu.Can(name, reach) return ns.ContactButtons.CanReach(name, reach) end

-- owner: the row he was clicked in.
function PlayerMenu.Open(owner, name)
    local reach = Queue.Reach()
    if not PlayerMenu.Can(name, reach) then return end
    local how, group = reach.Stands(name)
    local way = (how == "there" or how == "stranger") and Queue.Way(group, reach.mine) or nil
    local said = Queue.Pressed(name)
    Game.Ask(MenuUtil and MenuUtil.CreateContextMenu, owner, function(_, menu)
        menu:CreateTitle(name)
        menu:CreateButton(W.WHISPER, function() ns.ContactButtons.Write(name) end)
        if not (way or said) then return end
        menu:CreateButton(said and W.PRESSED[said] or W.WAYS_IN[way], function()
            Queue.Act(group)
            ns.Redraw()
        end):SetEnabled(not said)
    end)
end
