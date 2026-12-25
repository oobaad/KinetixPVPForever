local _, ns = ...

-- How somebody's figures get to all others who run the addon, and theirs to him, where a file has some of its own that go
-- out besides the card (Share.lua): the challenges (Challenges.lua), and dungeons and raids (SharePve.lua). They go out
-- to all once he has logged in, and as something of them has changed: at once for what is news, else once in a while at
-- most; and to each who says hello, where they are others than he was told last. So only who has heard nothing of
-- somebody has to ask.

local SharedFigures = {}
ns.SharedFigures = SharedFigures
local Share = ns.Share

local PACE = 300                        -- they go out once in so long at most, as long as there is no news in them
local FIRST = 10                        -- and for the first time so long after logging in, behind his hello
local PATIENCE = 20                     -- of whom nothing has come so long after his card he asks
local AGAIN = 60                        -- who asks is answered once in so long at most
local all = {}

-- its: from, the first version that hears them; Words(asks), the message, which asks for theirs, and is empty where he does
-- not share that: so who has some of it from before has it no longer; Has(its), whether there is something of that kind of
-- one, by what is kept of him. Given back: Tell(now), as something may have changed; and Answer(name, how, to), as one has
-- asked.
function SharedFigures.New(its)
    -- What he told all last and when, and each by himself: { text, at }; whom he has asked in this session.
    local sent, told, asked, waiting = nil, {}, {}, false
    local telling = {}

    function telling.Tell(now)
        if not Share.On() then return end
        local text = its.Words(false)
        if sent and sent.text == text then return end
        local left = now and 0 or sent and sent.at + PACE - GetTime() or FIRST
        if left > 0 then
            if waiting then return end
            waiting = true
            return ns.After(left, function()
                waiting = false
                if not sent then sent = { text = "", at = -PACE } end
                telling.Tell()
            end)
        end
        sent = { text = text, at = GetTime() }
        Share.ToAll(text)
    end

    local function Answer(name, how, to, asks)
        local text, now, last = its.Words(false), GetTime(), told[name]
        if last and (asks and now - last.at < AGAIN or not asks and last.text == text) then return end
        told[name] = { text = text, at = now }
        Share.Send(how, to, text)
    end
    function telling.Answer(name, how, to) if Share.With(name) then Answer(name, how, to, true) end end

    function telling.Meet(name, how, to, version, hello)
        if not (version and Share.With(name)) or Share.Above(its.from, version) then return end
        if hello then return Answer(name, how, to) end
        if asked[name] or its.Has(ns.char.people[name] or ns.EMPTY) then return end
        asked[name] = true
        ns.After(PATIENCE, function()
            local one = ns.char.people[name]
            if one and not its.Has(one) and Share.With(name) and Share.There()[name] then
                Share.Send(how, to, its.Words(true))
            end
        end)
    end
    -- What he shares was turned on or off; more: with some he had not told before, for whom the same words are news.
    function telling.Anew(more)
        told = {}
        if more then sent = nil end
        telling.Tell(true)
    end
    -- What it knows, for the tests.
    function telling.Parts() return { sent = sent, told = told, asked = asked } end
    all[#all + 1] = telling
    return telling
end

-- One's card has come (Share.lua). hello: he has come into the game, or is one of a community heard of for the first time,
-- whom the word to all has not reached.
function SharedFigures.Heard(name, how, to, version, hello)
    for _, telling in ipairs(all) do telling.Meet(name, how, to, version, hello) end
end

-- What he shares, or with whom, was turned on or off (Share.lua).
function SharedFigures.Anew(more)
    for _, telling in ipairs(all) do telling.Anew(more) end
end

-- A figure out of a message: a whole number, no more than that; else nil.
function SharedFigures.Bound(text, most)
    local n = tonumber(text)
    return n and n >= 0 and n <= most and n % 1 == 0 and n or nil
end
