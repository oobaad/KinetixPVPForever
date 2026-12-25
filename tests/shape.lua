-- Every piece to be seen of a frame, from the back to the front, a line each: where it stands, its picture or words, colors
-- and strength; every place the mouse finds something in, and what the tooltip says there. The suites compare it with a file
-- (window_shape.txt, pages_shape.txt) that is written anew once a change of the layout was looked at.
-- usage (from the project's folder): local shape = dofile("tests/shape.lua")(); shape.Add("a title", w, frame);
-- shape.Say("any other line"); shape.Compare(same, "tests/window_shape.txt", write)
local Places = dofile("tests/places.lua")

local function Word(v)
    if type(v) == "number" then return ("%.5g"):format(v) end
    if type(v) ~= "table" then return tostring(v) end
    local words = {}
    for i = 1, #v do words[i] = Word(v[i]) end
    return table.concat(words, " ")
end

return function()
    local lines, odd = {}, 0
    local shape = {}
    function shape.Say(line) lines[#lines + 1] = line end
    function shape.Add(title, w, frame)
        lines[#lines + 1] = "== " .. title
        local at = Places(w, frame)
        -- A text of several lines is one here; and the addon's own version is none, or every new one would be a change.
        local version = w.ns and w.ns.VERSION:gsub("%.", "%%.") or "%z"
        local function Put(name, r, what, fields)
            local place = Word(at.Rect(r))
            -- Nor does it count how wide its number is.
            if name == "words" and what:find(version) then place = place:gsub("^(%S+ %S+) %S+", "%1 any") end
            local words = { name, place, what }
            for _, field in ipairs(fields) do
                local value = field[2]
                if value ~= nil then words[#words + 1] = field[1] .. "=" .. Word(value) end
            end
            lines[#lines + 1] = table.concat(words, " "):gsub("\n", " / "):gsub(version, "(version)")
        end
        for _, p in ipairs(at.pieces) do
            local r, alpha = p.r, at.Alpha(p.r)
            local common = { { "alpha", alpha ~= 1 and alpha or nil }, { "in", at.Clip(r.parent) } }
            if p.figure then
                Put("figure", r, "", common)
            elseif r.kind == "FontString" then
                if r.text and r.text ~= "" then
                    local s = r.shadow
                    if s and s[1] + s[2] + s[3] > 0 then odd = odd + 1 end
                    Put("words", r, "[" .. r.text .. "]", { { "font", { r.letters, r.fontSize, r.flags } }, { "color", r.color },
                        { "shadow", s and { s[4], r.shadowAt[1], r.shadowAt[2] } }, { "side", r.justify }, { "wrap", r.wrap }, table.unpack(common) })
                end
            elseif r.file then
                local g = r.gradient
                Put("picture", r, tostring(r.file), { { "part", r.coords }, { "color", r.color }, { "blend", r.blend }, { "gray", r.gray or nil },
                    { "round", r.masks and r.masks[1].file }, { "wraps", r.masks and r.masks[1].wraps },
                    { "shade", g and { g.way, g.from.r, g.from.g, g.from.b, g.from.a, g.to.r, g.to.g, g.to.b, g.to.a } }, table.unpack(common) })
            end
        end
        -- What there is for the mouse, as one reads it: when the code made it says nothing.
        local frames, made = {}, {}
        for i, f in ipairs(w.frames) do
            if at.Inside(f) and f:IsVisible() then frames[#frames + 1], made[f] = f, i end
        end
        table.sort(frames, function(a, b)
            if at.Before(a, b) then return true elseif at.Before(b, a) then return false end
            return made[a] < made[b]
        end)
        for _, f in ipairs(frames) do
            if f.kind == "EditBox" then
                Put("field", f, "[" .. f:GetText() .. "]", { { "font", { f.letters, f.fontSize, f.flags } }, { "color", f.color },
                    { "insets", f.insets }, { "most", f.most }, { "grabs", f.grabs ~= false } })
            end
            if f.kind == "Button" or f.mouse or f.wheel then
                Put("mouse", f, f.kind, { { "wheel", f.wheel }, { "clicks", f.clicks }, { "enabled", f.kind == "Button" and f.enabled or nil } })
            end
        end
        local over = {}
        for _, f in ipairs(frames) do if f.Tell then over[#over + 1] = f end end
        for _, f in ipairs(over) do
            w.enterFrame(f)
            local tip = w.tooltip
            for i, line in ipairs(tip.shown and tip.lines or {}) do
                local tone = line.color
                Put(i == 1 and "tip" or "   ", f, "[" .. tostring(line.text) .. "]" .. (line.right and " [" .. tostring(line.right) .. "]" or ""),
                    { { "color", tone and tone[1] and tone or nil }, { "wrap", line.wrap or nil } })
            end
            w.leaveFrame(f)
        end
    end
    -- One part of a test (part.lua) has some of what is in the file: each frame of its own as it is there under its title.
    local function InPart(same, name)
        local function Frames(all)
            local frames, last = {}, nil
            for _, line in ipairs(all) do
                if line:sub(1, 3) == "== " then
                    last = { title = line }
                    frames[#frames + 1] = last
                end
                if last then last[#last + 1] = line end
            end
            return frames
        end
        local wanted, known = {}, {}
        for line in io.lines(name) do wanted[#wanted + 1] = line:gsub("\r$", "") end
        for _, frame in ipairs(Frames(wanted)) do known[table.concat(frame, "\n")] = true end
        same(odd, 0, "every shadow black")
        for _, frame in ipairs(Frames(lines)) do
            same(known[table.concat(frame, "\n")], true, "each where and as it was looked at, " .. frame.title)
        end
    end
    -- same(got, want, what) is told how it compares; write: the file is made of it before.
    function shape.Compare(same, name, write)
        if _G.PART then return InPart(same, name) end
        if write then
            local file = assert(io.open(name, "wb"))
            file:write(table.concat(lines, "\n"), "\n")
            file:close()
        end
        local wanted = {}
        for line in io.lines(name) do wanted[#wanted + 1] = line:gsub("\r$", "") end
        same(odd, 0, "every shadow black")
        same(#lines, #wanted, "as many pieces as were looked at")
        local other = 0
        for i, line in ipairs(lines) do
            if line ~= wanted[i] then
                other = other + 1
                if other <= 3 then print(("  drawn  [%s]\n  wanted [%s]"):format(line, tostring(wanted[i]))) end
            end
        end
        same(other, 0, "each where and as it was looked at")
    end
    return shape
end
