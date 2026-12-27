-- One part of a test, so that a long one can run as several side by side. A test is a row of scenes, each a "do", a loop or
-- an "if PVP then" (those about one half of the addon) that begins at the beginning of a line and goes on to its "end" there;
-- they know nothing of one another. A part plays every
-- so many of the scenes; of a loop, each part plays every so many passes, and so it does of a loop within a scene whose line
-- ends with "-- in parts" (that scene then begins in each part). What stands between the scenes runs in each part too.
-- usage (from the project's folder): lua tests/part.lua 2/3 tests/gear_test.lua KinetixPVPForever [more]
local part, of = arg[1]:match("^(%d+)/(%d+)$")
part, of = tonumber(part) % of, tonumber(of)
local file = arg[2]

local lines = {}
for line in io.lines(file) do lines[#lines + 1] = (line:gsub("\r", "")) end
-- The line a scene that begins here ends in, and whether it has loops to be played in parts.
local function Scene(from)
    local shared = false
    for i = from, #lines do
        if lines[i]:find("%-%- in parts$") then shared = true end
        if lines[i] == "end" then return i, shared end
    end
end
-- The loop from here on is played in parts: its passes are counted as they come.
local loops = 0
local function Share(from)
    local first = from
    while not lines[first]:find("^%s*for ") do first = first - 1 end
    local pad = lines[first]:match("^%s*")
    for i = from + 1, #lines do
        if lines[i] == pad .. "end" then
            loops = loops + 1
            lines[from] = ("%s PASS%d = (PASS%d or 0) + 1 if PASS%d %% %d ~= %d then goto next%d end"):format(
                lines[from]:gsub("%s*%-%-.*$", ""), loops, loops, loops, of, part, loops)
            lines[i] = ("%s::next%d:: end"):format(pad, loops)
            return
        end
    end
end
local at, scene = 1, 0
while at <= #lines do
    local last, shared
    if lines[at] == "do" or lines[at]:find("^if [not ]*PVP then$") then
        last, shared = Scene(at)
        if shared then
            for i = at, last do if lines[i]:find("%-%- in parts$") then Share(i) end end
        else
            scene = scene + 1
            -- Left out it leaves its lines empty: what is told of the others names the lines they stand in.
            if scene % of ~= part then for i = at, last do lines[i] = "" end end
        end
    elseif lines[at]:find("^for .* do$") then
        last = Scene(at)
        Share(at)
    end
    at = (last or at) + 1
end

_G.PART = true                                      -- for a test that counts something over all of them
_G.arg = table.move(arg, 3, #arg, 1, { [0] = file })
assert(load(table.concat(lines, "\n"), "@" .. file))(table.unpack(arg))
