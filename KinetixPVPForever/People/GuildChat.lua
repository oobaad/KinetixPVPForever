local _, ns = ...

-- A line in the guild's chat, for those too who do not run this addon. Where a guild has linked its chat with Discord's, the
-- game lets no addon write in it, not even after a click: there what he has clicked for is put into the chat's own field,
-- and his Enter sends it. That is found out with the first line of a session, and remembered for that long: a guild may
-- link its chat, and take that back. In a dungeon, in a raid and as long as a match goes on it lets no addon write anywhere:
-- the same is done there, but nothing of it remembered. And a whisper he has clicked for.

local GuildChat = {}
ns.GuildChat = GuildChat
local Ask, Held = ns.Game.Ask, ns.Game.Held

local WHAT, LATELY = "guild chat", 1.2  -- what the game refuses then (ns.Attempt); so many seconds after it has said so
local WHISPER = "whisper"
local function Send() return C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage end

local function Field(line)
    local open = ChatFrameUtil and ChatFrameUtil.OpenChat
    if type(open) == "function" then pcall(open, "/g " .. line) end
end

-- Whether the addon may write there right now, as far as is known.
function GuildChat.Can() return Ask(IsInGuild) == true and not ns.Shut(WHAT) and not Held() end

-- The line is written there. Where the game refuses that, at once or a moment later: Refused(); without one he has just
-- clicked for it, and it stands in the chat's field.
function GuildChat.Guild(line, Refused)
    if Ask(IsInGuild) ~= true then return end
    Refused = Refused or function() Field(line) end
    if Held() or not ns.Attempt(WHAT, true, Send(), line, "GUILD") then return Refused() end
    ns.After(LATELY, function() if ns.Shut(WHAT) then Refused() end end)
end

-- To one player; where the game refuses that, it stands in the chat's field.
function GuildChat.Whisper(name, line)
    if not Held() and ns.Attempt(WHISPER, true, Send(), line, "WHISPER", nil, name) then return end
    local open = ChatFrameUtil and ChatFrameUtil.SendTellWithMessage
    if type(open) == "function" then pcall(open, name, line) end
end
