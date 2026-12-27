-- KinetixPVPForever's page Gear: the places around him, with an arrow at those there is something better for; what is better
-- for the one picked, where each piece is from or what it takes, and what it gives more and less than what he wears; all that
-- honor buys and what each quartermaster has, his set and what the rest of it takes, what is tried on him, his goal, the
-- vendors' prices. For every class and role, by what stands on the page.
-- usage (from the project's folder): lua tests/gear_test.lua KinetixPVPForever [stop|write]; write: the lists of pieces are
-- right as they are now (tests/gear_lists.txt)
local addonDir = arg[1] or "KinetixPVPForever"
local Scenes, Places = dofile("tests/scenes.lua"), dofile("tests/places.lua")
local Read = dofile("tests/read_cards.lua")
local Seen = Read.Seen
local THINGS = dofile("tests/things.lua")
for id, its in pairs(dofile("tests/path_things.lua")) do THINGS.items[id] = THINGS.items[id] or its end

local count, failed = 0, 0
local function check(ok, what)
    count = count + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. what)
        if arg[2] == "stop" then os.exit(1) end
    end
end
local function same(got, want, what)
    check(got == want, ("%s: got [%s], wanted [%s]"):format(what, tostring(got), tostring(want)))
end

local CLASSES = { "WARRIOR", "ROGUE", "MAGE", "WARLOCK", "HUNTER", "PRIEST", "DRUID", "PALADIN", "SHAMAN" }
local SLOTS, Squares = Seen.SLOTS, Seen.Squares
local FIELDS = { "bg:489", "bg:529", "bg:30", "bg:2997" }
local function Char(w) return w.env.KinetixPVPForeverChar end
local function Lines(...) return table.concat({ ... }, "\n") end
local function Name(id) return THINGS.items[id][1] end
-- One of the logs of scenes.lua, its window open on the page; game: the made-up game's figures; char: what is kept of him.
local function Open(game, char, opt)
    opt = opt or {}
    opt.game = game
    local w = Scenes.week(addonDir, opt)
    for key, value in pairs(char or {}) do Char(w)[key] = value end
    w.ns.Toggle()
    w.ns.Go("gear")
    return w
end
local function Here(w) return w.ns.Menu.At().here end
local function Told(w) w.fire("BAG_UPDATE_DELAYED") w.pass(0.1) end
-- Nothing out of its place; what was cut short, if anything, in a line.
local function Stands(w, what)
    local at = Places(w)
    for _, wrong in ipairs(at.wrong) do check(false, what .. ": " .. wrong) end
    count = count + 1
    return table.concat(at.cut, ", ")
end
-- What the figure was given to wear over his own.
local function Wears(w)
    local scene = w.ns.Figure.Scene()
    return scene and table.concat(scene.actor.wears or {}, ", ") or "no figure"
end
-- The number of the item a tooltip is about.
local function Pointed(w) return w.tooltip.shown and w.tooltip.item and w.tooltip.item.itemID or nil end
local function IsArt(w, r, name)
    local info = w.env.C_Texture.GetAtlasInfo(name)
    local c = r.coords
    return info and r.file == info.file and c and c[1] == info.leftTexCoord and c[3] == info.topTexCoord or false
end

------------------------------------------------------------------ the places around him

-- What is drawn in one: its picture's number, and whether the arrow for something better is there.
local function Drawn(w, at, square)
    local rect, file, arrow = at.Rect(square), nil, false
    for _, p in ipairs(at.pieces) do
        local r = p.kind == 1 and at.Rect(p.r)
        local x, y = r and (r[1] + r[3]) / 2, r and (r[2] + r[4]) / 2
        if r and x > rect[1] and x < rect[3] + 4 and y > rect[2] and y < rect[4] + 4 then
            if IsArt(w, p.r, w.ns.Art.BETTER) then arrow = true
            elseif r[3] - r[1] > 30 and r[3] - r[1] < rect[3] - rect[1] then file = p.r.file end
        end
    end
    return file, arrow
end
-- All of them: "head 272480^, neck -, [shoulders 272637*]": what he wears there, "*" of what is tried on, "^" with the arrow,
-- the one picked in brackets. A tooltip that is about the very one he wears tells of its durability.
local function Doll(w)
    local by, at = Squares(w)
    local list = {}
    for _, slot in ipairs(SLOTS) do
        if by[slot] then
            local tip = at.Point(by[slot])
            local id = Pointed(w)
            local _, arrow = Drawn(w, at, by[slot])
            local words = w.ns.GearSlots.Kind(slot) .. " " .. (id or "-") .. (id and not tip:find("Durability", 1, true) and "*" or "")
                .. (arrow and "^" or "")
            if arrow ~= (tip:find("Next upgrade = ", 1, true) ~= nil) then words = words .. " half told" end
            list[#list + 1] = tip:find("Click: every upgrade", 1, true) and words or "[" .. words .. "]"
        end
    end
    w.point(nil)
    return table.concat(list, ", ")
end
local function Pick(w, slot) w.click(assert(Squares(w)[slot], "no such place around him: " .. slot)) end
local function Tip(w, slot) return (Seen(w).Point(Squares(w)[slot])) end

------------------------------------------------------------------ the pieces listed

local LOSS, WIN = "ff806a", "7ddf72"                -- what he lacks, what is less; what is more
-- What a small picture in a line stands for.
local function Means(w, r)
    for _, key in ipairs(FIELDS) do
        if r.file == w.ns.Art.Face(key).marks then
            return "marks of " .. w.ns.Totals.Short(w.ns.Game.FieldName(key), key)
        end
    end
    return IsArt(w, r, w.ns.Art.Side().crest) and "honor" or "item " .. tostring(r.file)
end
-- What stands in a line, from the left: "marks of Alterac 15?, honor 9,000, Rank 13?", "Stratholme, Balnazzar"; "?" behind
-- what he has not enough of. some: its pieces, { p, its place } each.
local function InWords(w, some)
    table.sort(some, function(a, b) return a[2][1] < b[2][1] end)
    local list = {}
    for _, its in ipairs(some) do
        local p, rect, before = its[1], its[2], list[#list]
        if p.kind == 1 then
            list[#list + 1] = { words = Means(w, p.r), icon = true, right = rect[3], red = (p.r.gray or 0) ~= 0 }
        else
            local words, red = Seen.Plain(p.r.text), Read.Tone(p.r) == LOSS
            if before and rect[1] - before.right < 9 then
                before.words, before.right, before.red, before.icon = before.words .. " " .. words, rect[3], red, nil
            else
                list[#list + 1] = { words = words, right = rect[3], red = red }
            end
        end
    end
    for i, its in ipairs(list) do list[i] = its.words .. (its.red and "?" or "") end
    return table.concat(list, ", ")
end
-- What it gives, "+18 Strength, -14 Crit": more in green, less in red; told: as the tooltip has it, all of it; else as it
-- stands in the row.
local function InColors(raw)
    local list = {}
    for tone, words in raw:gmatch("|cff(%x%x%x%x%x%x)(.-)|r") do
        words = words:gsub("^\u{2013}", "-")
        local less = words:find("^%-") ~= nil
        list[#list + 1] = words .. ((less and LOSS or WIN) == tone and "" or " in the wrong color")
    end
    return table.concat(list, ", ")
end
local function Sorted(words)
    local list = {}
    for word in (words .. ", "):gmatch("(.-), ") do list[#list + 1] = word end
    table.sort(list)
    return table.concat(list, ", ")
end

-- A row of the list, if it is about a piece: { id, tip, name, from (or what it takes), gives (all of it), shows (what of that
-- stands in the row), his, on (tried on him), goal, button, frame, icon }.
local function Piece(w, at, row)
    local tip = at.Point(row.piece)
    local id = Pointed(w)
    local gives = ""
    if id then
        for i, line in ipairs(w.tooltip.lines) do
            if line.text == "Compared with what you wear" then gives = InColors(w.tooltip.lines[i + 1].text) end
        end
    end
    w.point(nil)
    if not id then return nil end
    local its = { id = id, tip = tip, gives = gives, frame = row.piece, on = row.frame.its.lit == true, from = "", shows = "" }
    local texts, name, line = {}, nil, {}
    for _, p in ipairs(at.pieces) do
        local up = p.r.parent
        while up and up ~= row.frame do up = up.parent end
        if up and p.seen then
            local rect = at.Rect(p.r)
            local y, wide = (rect[2] + rect[4]) / 2, rect[3] - rect[1]
            if p.kind == 2 and (p.r.text or "") ~= "" then
                texts[#texts + 1] = { p, rect, y = y }
                if not name or y < name.y - 3 or math.abs(y - name.y) <= 3 and rect[1] < name[2][1] then name = texts[#texts] end
            elseif wide > 13 and wide < 19 and p.r.file ~= "Interface\\Buttons\\WHITE8X8" then
                texts[#texts + 1] = { p, rect, y = y }
            elseif p.kind == 1 and wide > 30 and wide < 60 and p.r.file ~= "Interface\\Buttons\\WHITE8X8" then
                its.icon, its.middle = p.r.file, y
            end
        end
    end
    its.name = Seen.Plain(name[1].r.text)
    if Read.Tone(name[1].r) ~= Read.Tone({ color = w.ns.Style.Item(id) }) then its.name = its.name .. " in the wrong color" end
    for _, one in ipairs(texts) do
        local under = one.y - name.y
        local words = one[1].kind == 2 and Seen.Plain(one[1].r.text) or ""
        if one ~= name and under <= 8 then
            if words == "Goal" then its.goal = true else its.name = its.name .. " beside " .. words end
        elseif under > 8 and under < 38 then
            line[#line + 1] = one
        elseif under >= 38 and under < 65 then
            its.shows = InColors(one[1].r.text)
        elseif under >= 65 then
            its.button = words
        end
    end
    its.from = InWords(w, line)
    -- How far over the middle of its picture its name and what stands under it are.
    its.higher = its.middle - (name.y + (line[1] and line[1].y or name.y)) / 2
    its.his = its.from == "Equipped" or its.from == "Owned"
    return its
end
-- All that are listed, from the top; and the words over them. Each in its place, and nothing cut.
local function Pieces(w)
    local list, heads, last = {}, {}, nil
    Seen.Each(w, function(row, at)
        local its = Piece(w, at, row)
        list[#list + 1] = its
        if not its then heads[#heads + 1] = row.words end
        if at ~= last then
            for _, wrong in ipairs(at.wrong) do check(false, "the list: " .. wrong) end
            same(table.concat(at.cut, ", "), "", "the list: nothing cut")
        end
        last = at
    end)
    return list, heads
end
-- One as a line: "272480+* | marks of Alterac 15?, honor 9,000? | +509 Armor | Goal | [Set as goal]", "+" of what is his, "*" of
-- what is on him.
local function Line(its)
    return its and its.id .. (its.his and "+" or "") .. (its.on and "*" or "") .. " | " .. its.from
        .. (its.gives ~= "" and " | " .. its.gives or "") .. (its.goal and " | Goal" or "")
        .. (its.button and " | [" .. its.button .. "]" or "")
end
-- The list, a line for each piece; under the words that stand over it all.
local function View(w)
    local list, heads = Pieces(w)
    local lines = { table.concat(heads, "; ") }
    for _, its in ipairs(list) do lines[#lines + 1] = "  " .. Line(its) end
    return table.concat(lines, "\n")
end
-- All of a place's, where the list begins with the first ones alone.
local function Whole(w)
    local more = ("\n" .. Seen(w).Right() .. "\n"):match("\n(%d+ more) \u{203a}\n")
    if more then Seen.To(w, more).Click(more .. " \u{203a}") end
end
-- The list scrolled to a piece: it, and what is seen then; nil for one that is not listed.
local function To(w, id)
    local found, seen
    local pane = w.ns.Column.Parts().pane
    pane.Move(-1e6)
    repeat
        local before, at = pane.offset, Seen(w)
        for _, row in ipairs(at.Rows()) do
            local rect, clip = at.Rect(row.frame), at.Clip(row.frame)
            if not found and (not clip or rect[2] >= clip[2] - 0.5 and rect[4] <= clip[4] + 0.5) then
                at.Point(row.piece)
                if Pointed(w) == id then found, seen = Piece(w, at, row), at end
            end
        end
        w.point(nil)
        if not found then pane.Move(200) end
    until found or pane.offset == before
    return found, seen
end
local function One(w, id) return Line(To(w, id)) end
local function Click(w, id) w.click(assert(To(w, id), "not listed: " .. id).frame) end
local function Button(w, id)
    local its, at = To(w, id)
    at.Click(its.button)
end

-- The next step for a place, by what the page shows: the first piece there that is not his; "Head: 279253 | Leatherworking".
local function Step(w, slot)
    Pick(w, slot)
    local list, heads = Pieces(w)
    for _, its in ipairs(list) do if not its.his then return heads[1] .. ": " .. its.id .. " | " .. its.from, its end end
    return heads[1] .. ": -"
end
-- That of every place with an arrow.
local function Steps(w)
    local lines, by, at = {}, Squares(w)
    local with = {}
    for _, slot in ipairs(SLOTS) do if by[slot] then with[slot] = select(2, Drawn(w, at, by[slot])) end end
    for _, slot in ipairs(SLOTS) do if with[slot] then lines[#lines + 1] = (Step(w, slot)) end end
    return table.concat(lines, "\n")
end

------------------------------------------------------------------ what is under him, and what there is from each vendor

-- The figures at the left, by their middle: the coin's or the word's, and how many there are.
local function Under(w)
    local at = Seen(w)
    local lines = {}
    for line in at.Left():gmatch("[^\n]+") do lines[#lines + 1] = line end
    return table.concat(lines, " / ")
end
-- What he is after: "272507 | honor 3,473, marks of Alterac 15, Rank 13", or where it is from; "" for none. Its tooltip.
local function GoalWord(at)
    for n = 1, at.Has("Goal") and 9 or 0 do
        local ok, its = pcall(at.Find, "Goal", n)
        if ok and its.left < 552 then return its, n end
    end
end
local function Goal(w)
    local at = Seen(w)
    local word, number = GoalWord(at)
    if not word then return "" end
    local some = {}
    for _, p in ipairs(at.pieces) do
        local rect = at.Rect(p.r)
        local wide = rect[3] - rect[1]
        if p.seen and rect[1] > word.right and rect[1] < 552 and math.abs((rect[2] + rect[4]) / 2 - word.y) < 4
            and (p.kind == 2 and (p.r.text or "") ~= "" or p.kind == 1 and wide > 13 and wide < 19
                and p.r.file ~= "Interface\\Buttons\\WHITE8X8") then
            some[#some + 1] = { p, rect }
        end
    end
    table.sort(some, function(a, b) return a[2][1] < b[2][1] end)
    local name = table.remove(some, 1)
    local tip = at.Tip("Goal", number)
    local id = Pointed(w)
    local words = tostring(id) .. " | " .. InWords(w, some)
    if Read.Tone(name[1].r) ~= Read.Tone({ color = w.ns.Style.Item(id) }) then words = words .. " in the wrong color" end
    w.point(nil)
    return words, tip
end
local function ToGoal(w)
    local at = Seen(w)
    at.Click("Goal", select(2, GoalWord(at)))
end

-- All that honor buys, by a click on the honor under him: "272480 272637+ 272508!", "+" of what is his, "!" of what he has all
-- for; what stands over each group.
local function Bought(w)
    local at = Seen(w)
    w.click(at.On(w.ns.Thousands((w.ns.Game.Honor()))))
    local list, heads = Pieces(w)
    local ids = {}
    for i, its in ipairs(list) do ids[i] = its.id .. (its.his and "+" or not its.from:find("?", 1, true) and "!" or "") end
    return table.concat(ids, " "), table.concat(heads, ", "), list
end
-- What a quartermaster has, on the battleground's own page: "+" of what is his, "-" of what they do not think well enough of
-- him for. Then back to Gear.
local function Sold(w, key)
    w.ns.Go("field", { place = key })
    local pane, ids, list, seen = w.ns.Column.Parts().pane, {}, {}, {}
    pane.Move(-1e6)
    repeat
        local before, at = pane.offset, Seen(w)
        for _, wrong in ipairs(at.wrong) do check(false, "what " .. key .. " has: " .. wrong) end
        for _, piece in ipairs(at.Pieces()) do
            local tip = at.Point(piece)
            local id = Pointed(w)
            if id and not seen[id] then
                local rect, gray, tick, icon = at.Rect(piece), false, false, nil
                for _, p in ipairs(at.pieces) do
                    local r = p.kind == 1 and p.seen and at.Rect(p.r)
                    local x, y = r and (r[1] + r[3]) / 2, r and (r[2] + r[4]) / 2
                    if r and x > rect[1] and x < rect[3] and y > rect[2] and y < rect[4] then
                        if IsArt(w, p.r, w.ns.Art.CHECK) then tick = true
                        elseif p.r.file ~= "Interface\\Buttons\\WHITE8X8" and r[3] - r[1] < rect[3] - rect[1] then
                            gray, icon = (p.r.gray or 0) ~= 0, p.r.file
                        end
                    end
                end
                seen[id] = true
                ids[#ids + 1] = id .. (tick and "+" or gray and "-" or "")
                list[#list + 1] = { id = id, tip = tip, icon = icon }
            end
        end
        w.point(nil)
        pane.Move(100)
    until pane.offset == before
    w.ns.Go("gear")
    return table.concat(ids, " "), list
end

-- What so many pieces of his set give, in its tooltip: "(2) +40 Attack Power*; ...", "*" behind what he has of that, which is
-- in the game's green, the rest in its gray; and what the rest of it takes.
local function SetWord(w)
    local at = Seen(w)
    for _, words in ipairs({ "epic set", "rare set", "Rare set" }) do
        if at.Has(words) then
            for n = 0, 8 do
                local whole = n == 0 and words or n .. " of 8 " .. words
                local ok, its = pcall(at.Find, whole)
                if ok and its.left < 552 then return whole, at end
            end
        end
    end
end
local function Bonus(w)
    local words, at = SetWord(w)
    at.Tip(words)
    local lines = {}
    for _, line in ipairs(w.tooltip.shown and w.tooltip.lines or {}) do
        local tone = table.concat(line.color or {}, " ")
        if tone == "0.1 1 0.1" then lines[#lines + 1] = line.text .. "*" elseif tone == "0.5 0.5 0.5" then lines[#lines + 1] = line.text end
    end
    w.point(nil)
    return table.concat(lines, "; ")
end
local function SetTip(w)
    local words, at = SetWord(w)
    local tip = at.Tip(words)
    w.point(nil)
    return tip
end
local function Rest(w) return SetTip(w):match(" /   / (.+) / Click: [^/]+$") end
local function TapSet(w)
    local words, at = SetWord(w)
    at.Click(words)
end
-- The roles at the top, the lit one in brackets.
local function Roles(w)
    local list = w.ns.Column.Parts().list
    local words = {}
    for i, its in ipairs(list and list.choices or {}) do
        local lit = Read.Tone(Seen(w).Find(its[2]).r) == "ffd27d"
        words[i] = lit and "[" .. its[2] .. "]" or its[2]
        if lit ~= (list.picked == its[1]) then words[i] = words[i] .. " half lit" end
    end
    return table.concat(words, ", ")
end

------------------------------------------------------------------ the lists themselves

-- What there is for every class of either side and the way up of each of its roles, as it was read and found right
-- (tests/gear_lists.txt): a change of a list shows here first. "write" writes that file anew.
do
    local lines = {}
    local function Say(who, list, Id)
        local words = {}
        for i, its in ipairs(list) do words[i] = Id and Id(its) or its end
        lines[#lines + 1] = who .. ": " .. table.concat(words, " ")
    end
    for _, class in ipairs(CLASSES) do
        for _, side in ipairs({ "Horde", "Alliance" }) do
            local w = Open({ class = class, faction = side })
            local who = class .. ", " .. side .. ", "
            for _, set in ipairs(w.ns.HonorGear.Sets(class)) do
                local role = who .. (set.role or "its one set")
                Char(w).set = set.role
                w.ns.Redraw()
                Say(role, set, function(its) return its.blue .. ">" .. its.epic end)
                Say(role .. ", next", w.ns.Upgrades.List(), function(row) return row.its.id end)
            end
            for _, its in ipairs(w.ns.HonorGear.Arms(class)) do Say(who .. its.kind, its.ids) end
            for _, key in ipairs(FIELDS) do Say(who .. key, w.ns.ReputationGear.Of(key, class), function(its) return its.id end) end
        end
    end
    local path = "tests/gear_lists.txt"
    if arg[2] == "write" then
        local file = assert(io.open(path, "wb"))
        file:write(table.concat(lines, "\n"), "\n")
        file:close()
        os.exit(0)
    end
    local n = 0
    for line in assert(io.lines(path)) do
        n = n + 1
        same(lines[n], line, ("the lists, line %d as it was read"):format(n))
    end
    same(#lines, n, "as many lines as were read")
end

------------------------------------------------------------------ the page as it opens

-- A warrior who has some of it: what he wears, what is in his bags or in the bank, an epic one whose blue one is gone, and a
-- seal bought for another.
local SOME = { worn = { [3] = 272637, [5] = 272479, [6] = 272512 }, bags = { 272478, 275242 }, bank = { [272481] = 1 },
    items = { [20558] = 9, [20559] = 15 } }
local GAVE = "(2) +40 Attack Power%s; (4) Intercept cooldown -5 sec%s; (6) +20 Stamina%s"
local MORE = "(2) +20 Stamina%s; (3) Intercept cooldown -5 sec%s; (6) +40 Attack Power%s"
do
    local w = Open(SOME)
    -- The first place there is something better for is the one shown; an arrow at each there is.
    same(Doll(w), "[head -^], neck -^, shoulders 272637^, cloak -^, chest 272479^, wrist -^, main -^, off -, ranged -^, hands -^, waist 272512^, "
        .. "legs -^, feet -^, ring -^, ring -, trinket -^, trinket -", "the places around him")
    same(Stands(w, "the Gear"), "", "nothing cut")
    same(View(w), Lines("Head; 6 more \u{203a}",
        "  279253 | Leatherworking | +31 Stamina, +21 Agility, +21 Crit, +160 Armor",
        "  13359 | Stratholme, Balnazzar | +40 Attack Power, +301 Armor, +25 Stamina, +14 Crit",
        "  12587 | Upper Blackrock Spire, Warchief Rend Blackhand | +21 Crit, +17 Stamina, +15 Strength, +143 Armor, +5 Hit"),
        "the first pieces for his head")
    -- The cloak and the trinket he can buy now, the epic legs are made of what he has; for all else he can set out, but for
    -- the shoulders and the waist, where there is nothing better near.
    same(Steps(w), Lines("Head: 279253 | Leatherworking", "Neck: 17044 | Stratholme, Quest: Aurius' Reckoning",
        "Shoulders: 272108 | Darkspear, Exalted, Creeg Bothunk", "Cloak: 272589 | marks of Arathi 10, honor 4,500",
        "Chest: 11726 | Blackrock Depths, Gorosh the Dervish", "Wrist: 13400 | Stratholme, Timmy the Cruel", "Two-hand: 279260 | Blacksmithing",
        "Ranged: 280020 | Shaper's Terrace, Thunderhoof", "Hands: 13162 | Lower Blackrock Spire, Overlord Wyrmthalak",
        "Waist: 278303 | Hyjal Summit, Anara Chillwind", "Legs: 272508 | You can buy it now", "Feet: 273947 | Blacksmithing",
        "Ring: 275972 | The Watchers, Honored, Nelanna Keeneye", "Trinket: 274444 | honor 5,250"), "the next step for each place")
    same(Under(w), "1 of 8 epic set / 8,177 | 9 | 15", "what he has of it, and to spend: no figure for no marks")
    Pick(w, 1)
    same(To(w, 279253).tip, "Outlaw's Collar /   / Leatherworking = Crafted /   / Compared with what you wear / +31 Stamina  +21 Agility  +21 Crit  "
        .. "+160 Armor / Click: try it on", "what a piece's tooltip tells")
    Pick(w, 15)
    same(To(w, 272589).tip,
        "Premier Sergeant's Cape /   / Honor = 8,177 of 4,500 / Arathi Basin marks = 15 of 10 / Rank = 6 of 3 / Brave Stonehide = "
        .. "Hall of Legends /   / Compared with what you wear / +43 Armor / Click: try it on", "one that honor buys")
    same(Bonus(w), MORE:format("", "", ""), "what so many pieces give")
    same(Rest(w), "For the missing pieces, the rare ones with them / Honor = 8,177 of 33,500 / Alterac Valley marks = 0 of 15 / Rank = 6 of 13 / "
        .. "Warsong Gulch marks = 9 of 10 / Darkspear Islands marks = 0 of 10", "what the rest of it takes, the rare ones with it")
    same(Seen(w).Tip("8,177") .. "; " .. Seen(w).Tip("9") .. "; " .. Seen(w).Tip("15"), "Honor = 8,177 of 25,000 / Click: all gear honor buys; "
        .. "Warsong Gulch marks = 9 / Click: its page; Arathi Basin marks = 15 / Click: its page",
            "what he has to spend, and what a click there shows")
    -- All that honor buys, in groups, with what each takes and how much of it is his.
    local ids, heads = Bought(w)
    same(ids, "272480 272637+ 272479+ 272579 272478+ 273324+ 272481+ 272477 272507 272509 272506 272511 272513 272512+ 272508! 272510 "
        .. "272578! 272589! 274444! 272592 272452 272684 272600 272596 272597 272598 272593 272601 272604 272602 272594 272595 272599 272591",
        "all that honor buys")
    same(heads, "Rare set | 5 of 8, Epic set | 1 of 8, Accessories, Rank 14 weapons", "in its groups")
    same(One(w, 272480), "272480 | marks of Alterac 15?, honor 9,000? | +509 Armor", "what the helmet takes")
    same(One(w, 272478), "272478+ | Owned | +392 Armor", "the one in his bags against nothing worn")
    check(Read.Tone(Seen(w).Find("8,177").r) == "ffd27d", "his honor in gold as long as that is the list")
    same(Doll(w):find("[", 1, true), nil, "and no place picked")
    Pick(w, 1)
    same(View(w):match("^[^\n]+") .. " " .. Read.Tone(Seen(w).Find("8,177").r), "Head; 6 more \u{203a} f6ecd9", "back at a place")
    -- And what each quartermaster has, on the battleground's page; a click on his marks leads there, a click there on a piece
    -- to its place here.
    for key, ids_ in pairs({ ["bg:489"] = "19510- 19534- 19550- 19542- 19558- 19578- 22651-", ["bg:529"] = "20072- 20204- 20208- 20212- 20068-",
        ["bg:30"] = "19087- 19083- 19095- 19103- 19099- 19325- 19323- 19321- 19324- 17909- 19106 20648 19107",
        ["bg:2997"] = "272064- 272079- 272091- 272095- 272108-" }) do same(Sold(w, key), ids_, "all there is from " .. key) end
    w.ns.Go("gear")
    Seen(w).Click("9")
    same(Read.Where(w) .. " " .. tostring(Here(w).place), "pvp field bg:489", "a click on his marks")
    local at = Seen(w)
    for _, piece in ipairs(at.Pieces()) do
        at.Point(piece)
        if Pointed(w) == 19550 then w.click(piece) break end
    end
    same(Read.Where(w) .. " " .. (View(w):match("^[^\n]+\n[^\n]+")):gsub("\n", " "), "pvp gear Two-hand; 8 more \u{203a}   19550* | "
        .. "Warsong, Revered, Kelm Hargunth | +41.5 DPS | [Set as goal]", "a click on a piece there")
    same(Wears(w), "19550 MAINHANDSLOT", "it is on him")

    -- What he can spend shows at once: nothing of what it takes is red.
    w.ns.Go("gear")
    local function Honors(id, want, what)
        if not Here(w).honor then Bought(w) end
        local its = To(w, id)
        same(its.id .. (its.his and "+" or "") .. " | " .. its.from, want, what)
    end
    local function Next_(slot, want, what) same((Step(w, slot)), want, what) end
    w.honor(1500)
    w.game.items[20558], w.game.items[20560] = 10, 15
    Told(w)
    w.pass(1)
    Honors(272480, "272480 | marks of Alterac 15, honor 9,000", "enough for the helmet")
    Honors(272579, "272579 | marks of Warsong 10, honor 4,500", "and for the bracers")
    Honors(272507, "272507 | Rank 13?, marks of Alterac 15, honor 11,650?", "not the rank for the epic one")
    Next_(1, "Head: 272480 | marks of Alterac 15, honor 9,000", "what he can buy now is the step")
    Next_(9, "Wrist: 272579 | marks of Warsong 10, honor 4,500", "there too")
    w.points(6400)
    w.pass(5)
    same(w.ns.Game.Rank().rank, 10, "a higher rank")
    Honors(272513, "272513 | honor 2,250", "as high as one takes, and its blue one is there")
    Honors(272511, "272511 | marks of Warsong 10, honor 5,700", "higher than one takes, with its blue one's price in it")
    Honors(272509, "272509 | Rank 12?, honor 2,250", "not high enough")
    Next_(10, "Hands: 272513 | honor 2,250", "the epic hands are the step now")
    -- One bought: his, and less to get.
    w.game.bags[3] = 272480
    Told(w)
    Honors(272480, "272480+ | Owned", "bought")
    same(Rest(w):match("Alterac[^/]+"), nil, "none of its marks any more")
    check(not Step(w, 1):find("272480", 1, true), "no step any more")
    w.game.worn[15], w.game.bags[4] = 272589, 274444
    w.fire("PLAYER_EQUIPMENT_CHANGED", 15)
    w.pass(0.1)
    same(Bought(w):match("272578.-274444%+?"), "272578! 272589+ 274444+", "one cloak of two, and the trinket")
    check(not Doll(w):find("trinket -^", 1, true), "none for a trinket: the one that frees him is his")
    -- The seal used: the epic one there, the seal gone; and back, should he get the piece again.
    for _, its in ipairs({ { 272508, "272508+" }, { 275242, "272508!" }, { 14530, "272508 " } }) do
        w.game.bags[2] = its[1]
        Told(w)
        local list = Bought(w) .. " "
        check(list:find(its[2], 1, true) ~= nil, "with " .. Name(its[1]) .. ": " .. list)
        check(list:find(" 273324+ 272481+ ", 1, true) ~= nil, "its blue one is done in any case")
    end
    -- Exactly as much honor as a piece takes is enough, one less is not.
    w.pass(5)
    w.ns.NewRankPage.Close()                        -- the screen for the new rank has come over the page meanwhile
    same(Read.Where(w), "pvp gear", "back on the page")
    w.honor(9000 - w.ns.Game.Honor())
    w.pass(1)
    w.game.bags[3] = 14530
    w.honor(-1)
    w.pass(1)
    Honors(272480, "272480 | marks of Alterac 15, honor 9,000?", "one too few")
    w.honor(1)
    w.pass(1)
    Honors(272480, "272480 | marks of Alterac 15, honor 9,000", "just enough")

    -- What he wears is his, whether or not the game counts it; what is no place of his clothes is not looked at.
    w = Open({ worn = { [1] = 272480, [19] = 272637, [20] = 272479, [0] = 272579 } })
    for told = 0, 1 do
        w.env.C_Item.GetItemCount = function() if told == 1 then return 0 end end
        w.ns.Redraw()
        same(Under(w), "2 of 8 rare set / 8,177", "two of the four")
    end
    same(Under(Open({})), "Rare set / 8,177", "none of it: its name alone")
    w = Open({ honor = 25000 })
    same(Under(w) .. "; " .. Seen(w).Tip("25,000"),
        "Rare set / 25,000; Honor = 25,000 of 25,000 / You can't earn more until you spend some. / Click: all gear "
        .. "honor buys", "no more honor to be had")
    -- All of it his: nothing to get.
    local bags = {}
    for _, its in ipairs(w.ns.HonorGear.Sets("WARRIOR")[1]) do bags[#bags + 1] = its.epic end
    w = Open({ bags = bags })
    same(Under(w) .. "; " .. SetTip(w),
        "8 of 8 epic set / 8,177; Epic set = 8 of 8 / (2) +20 Stamina / (3) Intercept cooldown -5 sec / (6) +40 Attack "
        .. "Power / Click: try it on", "all of it, and nothing it takes")
    same(Bought(w):match("^(.-) 272578"), "272480+ 272637+ 272479+ 272579+ 272478+ 273324+ 272481+ 272477+ "
        .. "272507+ 272509+ 272506+ 272511+ 272513+ 272512+ 272508+ 272510+", "each rare one is done with its epic one")
    -- One piece short, with the honor and the rank for it: the marks of its rare one.
    table.remove(bags, 1)
    w = Open({ bags = bags, honor = 12000, total = 24750 })
    for _, many in ipairs({ 0, 14, 15 }) do
        w.game.items[20560] = many
        Told(w)
        same(Rest(w), "For the missing pieces, the rare ones with them / Honor = 12,000 of 11,650 / Alterac Valley marks = " .. many .. " of 15"
            .. " / Rank = 14 of 13", many .. " marks of it")
        same(Stands(w, "with one missing"), "", "nothing cut with " .. many)
    end
    same(Bought(w):match("^272480! .- 272507! ") ~= nil, true, "the rare one can be bought, and the epic one after it")
    same((Step(w, 1)), "Head: 272480 | marks of Alterac 15, honor 9,000", "that is the step")
end

-- What so many pieces of a set give: of those he wears, not of those in his bags; six of the eight count, the bracers and the
-- belt do not, nor do the two sets together.
do
    local BLUE, EPIC = { [1] = 272480, [3] = 272637, [5] = 272479, [9] = 272579, [10] = 272478, [6] = 273324, [7] = 272481, [8] = 272477 },
        { [1] = 272507, [3] = 272509, [5] = 272506, [9] = 272511, [10] = 272513, [6] = 272512, [7] = 272508, [8] = 272510 }
    -- What he wears of either set, how many of that count of the rare one and of the epic one, and how much of what they give is
    -- his. The one under him is the epic one as soon as he has some of it.
    for _, its in ipairs({ { "1", 1, 0, 0, 0 }, { "1 3", 2, 0, 1, 0 }, { "9 6 1", 1, 0, 0, 0 }, { "1 3 5", 3, 0, 1, 0 }, { "1 3 5 10", 4, 0, 2, 0 },
        { "3 5 7 8 9", 4, 0, 2, 0 }, { "1 3 5 7 8", 5, 0, 2, 0 }, { "1 3 5 10 7 8", 6, 0, 3, 0 }, { "1 3 | 5 10 8", 2, 3, 1, 2 },
        { "| 1 3", 0, 2, 0, 1 }, { "| 1 3 5 10 7", 0, 5, 0, 2 }, { "| 1 3 5 10 7 8", 0, 6, 0, 3 }, { "1 | 3 6 9", 1, 1, 0, 0 } }) do
        local worn, of, epic = {}, BLUE, its[1]:find("|", 1, true) ~= nil
        for word in its[1]:gmatch("%S+") do
            if word == "|" then of = EPIC else worn[tonumber(word)] = of[tonumber(word)] end
        end
        local w = Open({ worn = worn, bags = epic and { 272480, 272637, 272479, 272507, 272509 } or { 272480, 272637, 272479 } })
        local set = w.ns.HonorGear.Mine()
        same(w.ns.HonorGear.Worn(set, "blue") .. " " .. w.ns.HonorGear.Worn(set, "epic"), its[2] .. " " .. its[3], "that count: " .. its[1])
        local function Bright(many) return many > 0 and "*" or "", many > 1 and "*" or "", many > 2 and "*" or "" end
        same(Bonus(w), (epic and MORE or GAVE):format(Bright(its[epic and 5 or 4])), "what he wears gives him: " .. its[1])
    end
    -- In the game's own words where it has them, else in short; and what a click does.
    local w = Open({ says = { [14049] = "Increases attack power by 40.", [22738] = "Reduces the cooldown of your Intercept ability by 5 sec." } })
    same(SetTip(w):match("^(.-) /   /") .. " / " .. SetTip(w):match("[^/]+$"), "Rare set = 0 of 8 / (2) Increases attack power by 40. / "
        .. "(4) Reduces the cooldown of your Intercept ability by 5 sec. / (6) +20 Stamina /  Click: try it on", "in the game's words")
end

-- Of a class that does not learn it by itself, one the game says can hold a weapon in either hand has those for the left one
-- too: the claw for that hand alone, and there an axe.
for _, both in ipairs({ false, true }) do
    local w = Open({ class = "SHAMAN", both = both })
    local claw, axe = false, false
    for _, its in ipairs(w.ns.HonorGear.Arms("SHAMAN")) do
        for _, id in ipairs(its.ids) do claw = claw or id == 272598 end
    end
    w.game.worn = { [16] = 272592, [17] = 272845 }
    for _, its in ipairs((w.ns.Upgrades.Way(17))) do axe = axe or w.ns.Character.Into(its.id) == "INVTYPE_WEAPON" end
    w.game.worn = {}
    for _, its in ipairs((w.ns.Upgrades.Way(17))) do axe = axe or w.ns.Character.Into(its.id) == "INVTYPE_WEAPON" end
    same(tostring(claw) .. " " .. tostring(axe), tostring(both) .. " " .. tostring(both), "a shaman with a weapon in either hand: " .. tostring(both))
    same(tostring(w.ns.Character.HasBoth("WARRIOR")) .. " " .. tostring(w.ns.Character.HasBoth("DRUID")), "true false",
        "another class: as it learns it")
end

-- And one that learns it has none of them for the left hand before he can, at level 20. (Of PVP there is none before 60.)
for _, half in ipairs({ "pvp", "pve" }) do
    for _, class in ipairs({ "WARRIOR", "HUNTER" }) do
        for _, level in ipairs({ 15, 19, 20, 60 }) do
            local w = Open({ class = class, level = level, worn = { [16] = 14151 } }, { side = half })
            local many = 0
            for _, its in ipairs((w.ns.Upgrades.Way(17))) do
                many = many + (w.ns.Character.Into(its.id):find("WEAPON") and 1 or 0)
            end
            same(many > 0, level == 60 or level == 20 and half == "pve",
                ("%s of level %d, %s: weapons for the left hand: %d"):format(class, level, half, many))
        end
    end
end
-- Of an Alterac quest he has done, which gives one of its pieces and that once, nothing is offered any more but what he has.
for _, its in ipairs({ { "Horde", 7167, 8272, 17909 }, { "Alliance", 7172, 8271, 17904 } }) do
    local function Offers(finished, bags)
        local w = Open({ class = "WARRIOR", faction = its[1], total = 3000, finished = finished, bags = bags,
            worn = { [16] = 19107 } })
        local list = {}
        for _, piece in ipairs(w.ns.PvpGear.All("WARRIOR", (w.ns.HonorGear.Mine()))) do
            if piece.quest then list[#list + 1] = piece.id end
        end
        return table.concat(list, " ")
    end
    same(Offers({}, {}), its[4] .. " 19106 20648 19107", "none done, " .. its[1])
    same(Offers({ [its[2]] = true }, {}), "19106 20648 19107", "the first done, without its piece")
    same(Offers({ [its[2]] = true, [its[3]] = true }, { its[4] }), its[4] .. " 19107", "both done: what he has")
end

-- What each class can wear by the game's own rules: the heaviest cloth, leather, mail and plate, and before level 40; which
-- weapons, by the game's numbers for their kinds; and whether a shield. A libram, an idol and a totem are for one class each.
local ARMOR = { WARRIOR = { 4, 3 }, PALADIN = { 4, 3 }, HUNTER = { 3, 2 }, SHAMAN = { 3, 2 }, ROGUE = { 2, 2 }, DRUID = { 2, 2 }, MAGE = { 1, 1 },
    WARLOCK = { 1, 1 }, PRIEST = { 1, 1 } }
local WEAPONS = { WARRIOR = "0 1 2 3 4 5 6 7 8 10 13 15 16 18", ROGUE = "2 3 4 7 13 15 16 18", HUNTER = "0 1 2 3 6 7 8 10 13 15 16 18",
    MAGE = "7 10 15 19", WARLOCK = "7 10 15 19", PRIEST = "4 10 15 19", DRUID = "4 5 10 13 15", PALADIN = "0 1 4 5 6 7 8",
    SHAMAN = "0 1 4 5 10 13 15" }
local SHIELDS, RELIC = { WARRIOR = true, PALADIN = true, SHAMAN = true }, { [7] = "PALADIN", [8] = "DRUID", [9] = "SHAMAN" }
local function CanUse(class, level, id)
    local its = THINGS.items[id]
    local place, kind, sort = its[3], its[4], its[5]
    if (its[6] or 0) > level then return false end
    if kind == 2 then return (" " .. WEAPONS[class] .. " "):find(" " .. sort .. " ", 1, true) ~= nil end
    if place == "INVTYPE_SHIELD" then return SHIELDS[class] == true end
    if RELIC[sort] then return RELIC[sort] == class end
    return place == "INVTYPE_CLOAK" or sort <= ARMOR[class][level < 40 and 2 or 1]
end
-- The word in the list for a place, and by the game's own word for where a piece is worn the places it can go in.
local GOES = { INVTYPE_HEAD = "1", INVTYPE_NECK = "2", INVTYPE_SHOULDER = "3", INVTYPE_CLOAK = "15", INVTYPE_CHEST = "5", INVTYPE_ROBE = "5",
    INVTYPE_WRIST = "9", INVTYPE_HAND = "10", INVTYPE_WAIST = "6", INVTYPE_LEGS = "7", INVTYPE_FEET = "8", INVTYPE_FINGER = "11 12",
    INVTYPE_TRINKET = "13 14", INVTYPE_2HWEAPON = "16", INVTYPE_WEAPONMAINHAND = "16", INVTYPE_WEAPONOFFHAND = "17", INVTYPE_SHIELD = "17",
    INVTYPE_HOLDABLE = "17", INVTYPE_RANGED = "18", INVTYPE_RANGEDRIGHT = "18", INVTYPE_THROWN = "18", INVTYPE_WEAPON = "16 17",
    INVTYPE_RELIC = "18" }
local function Fits(id, slot) return (" " .. GOES[THINGS.items[id][3]] .. " "):find(" " .. slot .. " ", 1, true) ~= nil end

-- How near a piece is, by what stands in its row: 1, he can buy it now; 2, he can set out for it, as for an epic one whose rare one
-- he has yet to get; 3, a raid's, a later rank's or standing's than the next one, and what twelve of the arena's are traded for.
local STANDINGS = { Neutral = 4, Friendly = 5, Honored = 6, Revered = 7, Exalted = 8 }
local WHERE = { Warsong = "bg:489", Arathi = "bg:529", Alterac = "bg:30", Darkspear = "bg:2997" }
local function Near(w, its)
    local from = its.from
    if from:find("^Barrow Deeps") or from:find("^Hyjal Summit") or from:find("^Onyxia's Lair") or its.id == 19024 then return 3 end
    local place, word = from:match("^([^,]+), (%a+)")
    if WHERE[place] and STANDINGS[word] or place == "The Watchers" then
        if place == "The Watchers" then return STANDINGS[word] > 6 and 3 or 2 end
        local now, gold = w.ns.Game.Reputation(WHERE[place]), w.ns.PvpGear.Takes(w.ns.Upgrades.Find(its.id))
        local level = now and now.level or 0
        if STANDINGS[word] > level + 1 then return 3 end
        for _, part in ipairs(gold) do if not part.enough then return 2 end end
        return 1
    end
    if from:find("Quest: ", 1, true) then return 2 end
    local rank = tonumber(from:match("Rank (%d+)%?"))
    if rank and rank > w.ns.Game.Rank().rank + 1 then return 3 end
    local rare = w.ns.Upgrades.Find(its.id).blue
    if rare and not w.ns.Character.Has(rare) then return 2 end
    local priced = from:find("honor", 1, true) or from:find("marks of", 1, true) or from == "You can buy it now"
    return priced and not from:find("?", 1, true) and 1 or 2
end
-- What the trades make for the last levels: one of them alone can be worn.
local function Made(id) return id >= 273884 and id <= 273951 or id >= 276538 and id <= 276541 end

-- Every place of a page as it should be, whoever he is: with the arrow where there is something better; what is listed there
-- pieces of the game's that he can use, for that place, each once, by its picture and its name, with where it is from or what it
-- takes; first what is his, then the next step up, which is the best of what is nearest, or of what is far the least; then
-- the others, the nearest first, of those the best, of what is far the least. How many steps there are.
local function Slots(w, what, class, level)
    local steps, made, by, at = {}, 0, Squares(w)
    same(Stands(w, what), "", what .. ": nothing cut")
    local with = {}
    for _, slot in ipairs(SLOTS) do if by[slot] then with[slot] = select(2, Drawn(w, at, by[slot])) end end
    -- What is the step for a place, and not for another one too.
    for _, row in ipairs(w.ns.Upgrades.List()) do
        steps[row.slot] = row.its.id
        made = made + (Made(row.its.id) and 1 or 0)
    end
    check(made <= 1, what .. ": one of the trades' for this level, " .. made)
    local told = {}
    for _, slot in ipairs(SLOTS) do
        local where = what .. ", place " .. slot
        same(with[slot] == true, steps[slot] ~= nil, where .. ": an arrow where there is a step")
        if by[slot] then
            Pick(w, slot)
            Whole(w)
            local list, seen, worth, first = Pieces(w), {}, {}, nil
            for _, its in ipairs((w.ns.Upgrades.Way(slot))) do worth[its.id] = its.worth end
            local least, best, before = nil, nil, nil
            for _, its in ipairs(list) do
                local id = its.id
                check(THINGS.items[id] ~= nil and CanUse(class, level, id) and Fits(id, slot), where .. ": one he can use there, " .. id)
                check(not seen[id] and id ~= w.game.worn[slot], where .. ": once, and not what he wears there: " .. id)
                check(its.icon == THINGS.items[id][2] and (its.name == Name(id):gsub("^Premier ", "") or its.name == w.ns.Character.Bare(id)),
                    where .. ": its picture and its name, " .. its.name)
                check(its.from ~= "", where .. ": where it is from, or what it takes, " .. id)
                same(its.his, w.ns.Character.Has(id), where .. ": whether it is his, " .. id)
                seen[id] = true
                if not its.his then
                    local near = Near(w, its)
                    first = first or id
                    -- One that is the step of another place, or one more of the trades', is no step here.
                    local other = Made(id) and made > 0 and steps[slot] ~= id or told[id] and steps[slot] ~= id
                    if not other and (not least or near < least or near == least and (near < 3 and worth[id] > worth[best]
                        or near == 3 and worth[id] < worth[best])) then least, best = near, id end
                    if before and id ~= steps[slot] then
                        check(near > before[1] or near == before[1] and (near < 3 and worth[id] <= before[2] or near == 3 and worth[id] >= before[2]),
                            ("%s: %d, how near %d, behind %d"):format(where, id, near, before[1]))
                    end
                    if id ~= steps[slot] then before = { near, worth[id] } end
                else
                    check(not first, where .. ": what is his before all else, " .. id)
                end
            end
            if steps[slot] then
                same(first, steps[slot], where .. ": the step up is the first one")
                same(best, steps[slot], where .. ": it is the best of the nearest")
                told[steps[slot]] = true
            end
        end
    end
    local many = 0
    for _ in pairs(steps) do many = many + 1 end
    return many
end

-- Every class, for both sides, in each of its roles: eight pieces of either set, none twice, what they give in words, nothing
-- wrong in how any of it stands; all there is from each vendor, once, with who sells it; and each place's pieces, with
-- nothing on, with the rare set, with the epic one, with all he could spend, and on the way up.
do
    local ROLES = { PRIEST = "Shadow, Healing", PALADIN = "Holy, Retribution", SHAMAN = "Enhancement, Elemental, Restoration",
        DRUID = "Feral, Balance, Restoration" }
    local SEALS = { "Head", "Shoulder", "Chest", "Wrist", "Hand", "Belt", "Leg", "Foot" }
    local WORN = { head = 1, shoulders = 3, chest = 5, wrist = 9, hands = 10, waist = 6, legs = 7, feet = 8 }
    for _, class in ipairs(CLASSES) do                                                                              -- in parts
        for _, side in ipairs({ "Horde", "Alliance" }) do
            local w = Open({ class = class, faction = side })
            local names, words = {}, Roles(w):gsub("[%[%]]", "")
            for name in words:gmatch("[^, ]+") do names[#names + 1] = name end
            same(words, ROLES[class] or "", class .. "'s roles")
            for i = 1, math.max(1, #names) do
                local what = class .. ", " .. side .. ", " .. (names[i] or "its one set")
                if names[i] then
                    same(Seen(w).Tip(names[i]), "Set and upgrades for " .. names[i], what .. ": what it is")
                    Seen(w).Click(names[i])
                    same(Roles(w), (words:gsub(names[i], "[%0]")), what .. ": lit")
                    same(Char(w).set, names[i], what .. ": kept")
                end
                local many = 0
                for line in (Bonus(w) .. "; "):gmatch("(.-); ") do
                    many = many + 1
                    check(line:find("^%(%d%) %S") ~= nil, what .. ": a word for what they give: " .. line)
                end
                check(many > 0, what .. ": what they give")
                -- All there is from each vendor.
                local seen, sets = {}, { blue = 0, epic = 0 }
                local set, blue, epic = w.ns.HonorGear.Sets(class)[i], {}, {}
                for n, its in ipairs(set) do
                    same(Name(its.seal), "Premier Emboldened " .. SEALS[n] .. " Seal", what .. ": the seal for " .. its.slot)
                    blue[WORN[its.slot]], epic[WORN[its.slot]] = its.blue, its.epic
                    sets[its.blue], sets[its.epic] = "blue", "epic"
                end
                local function Sells(id, tip, icon, key)
                    local its = THINGS.items[id]
                    check(its ~= nil and not seen[id], what .. ": a piece of the game's, once: " .. id)
                    check(CanUse(class, 60, id), what .. ": one he can use, " .. Name(id))
                    same(icon, its[2], what .. ": with its picture, " .. id)
                    check(tip:find(Name(id), 1, true) == 1 and tip:find(" = %a[^/]*%a:? ?[^/]*"), what .. ": who has it: " .. tip)
                    check(id ~= 0 and w.ns.GearSlots.Where(id) and Fits(id, w.ns.GearSlots.Where(id)), what .. ": in its place, " .. Name(id))
                    seen[id] = true
                    if sets[id] then sets[sets[id]] = sets[sets[id]] + 1 end
                    return key
                end
                local _, _, bought = Bought(w)
                for _, its in ipairs(bought) do
                    check(its.from ~= "", what .. ": and what honor it takes, " .. its.id)
                    Sells(its.id, its.tip, its.icon, "honor")
                end
                same(sets.blue .. " " .. sets.epic, "8 8", what .. ": eight of each")
                for _, key in ipairs(FIELDS) do
                    local _, sold = Sold(w, key)
                    check(sold[1] ~= nil, what .. ": something from " .. key)
                    for _, its in ipairs(sold) do Sells(its.id, its.tip, its.icon, key) end
                end
                -- With nothing on there is one for every place but the left hand of who fights with weapons and has no shield.
                local steps = Slots(w, what .. ", nothing on", class, 60)
                check(steps >= 13, what .. ": so many steps, " .. steps)
                if side == "Horde" then
                    local function Next_(name, game, level)
                        game.class = class
                        Slots(Open(game, { set = names[i] }), what .. ", " .. name, class, level or 60)
                    end
                    Next_("the rare set", { worn = blue })
                    Next_("the epic set", { worn = epic, honor = 0 })
                    Next_("all to spend", { honor = 25000, total = 24750, items = { [20558] = 100, [20559] = 100, [20560] = 100 },
                        reputation = { [889] = { 42500, 8, 42000, 42999 }, [510] = { 42500, 8, 42000, 42999 }, [729] = { 42500, 8, 42000, 42999 } } })
                    Next_("at 30", { level = 30 }, 30)
                    Next_("at 50", { level = 50, reputation = { [889] = { 22000, 7, 21000, 42000 } } }, 50)
                end
            end
        end
    end
end

------------------------------------------------------------------ what a piece gives more and less

local AXE, SWORD, SHIELD, REAPER, KROL, DEFLECTOR = 272592, 272604, 272591, 12784, 2244, 12602
-- What it gives beside what he wears, by its number: against the list that is in view.
local function Gives(w, id, want, what)
    local its = To(w, id)
    same(its and Sorted(its.gives) or "not listed", Sorted(want), what .. ", " .. id)
end
do
    -- By the figures of the items: what stands in both cancels out, what is the same is not told; armor and the armor beyond it
    -- are one, a weapon's damage to a tenth. The first figures stand in the row too: three that are more and one that is less.
    local w = Open({ worn = { [1] = 272480, [16] = REAPER }, gold = 40, reputation = { [729] = { 22000, 7, 21000, 42000 }, [510] = { 42500, 8, 42000,
        42999 } } })
    Pick(w, 1)
    Whole(w)
    local list, order = Pieces(w), {}
    for i, its in ipairs(list) do order[i] = its.id end
    same(table.concat(order, " "), "279253 13359 12587 280019 278972 272507 278488 280904",
        "his head: the next step first; the raids' and a far rank's last")
    for id, gives in pairs({ [280019] = "+17 Agility, +24 Stamina, +14 Crit, -208 Armor",
        [12587] = "+15 Strength, +17 Stamina, +21 Crit, +5 Hit, -366 Armor", [13359] = "+25 Stamina, +40 Attack Power, +14 Crit, -208 Armor",
        [279253] = "+21 Agility, +31 Stamina, +21 Crit, -349 Armor", [278972] = "+22 Strength, +20 Agility, +17 Stamina, +17 Hit, -334 Armor",
        [272507] = "+18 Strength, +35 Stamina, +14 Crit, +188 Armor",
        [278488] = "+28 Strength, +20 Agility, +15 Stamina, +21 Crit, +10 Expertise, -329 Armor",
        [280904] = "+30 Strength, +21 Stamina, +15 Crit, +10 Haste, +134 Armor" }) do Gives(w, id, gives, "against the helmet he wears") end
    same(To(w, 279253).shows .. "; " .. To(w, 280904).shows, "+31 Sta, +21 Agi, +21 Crit, -349 Armor; +30 Str, +21 Sta, +15 Crit",
        "what of that is in the row")
    -- All that honor buys is held against what he wears as well, and so is a quartermaster's piece he comes for.
    Bought(w)
    Gives(w, SWORD, "+5.3 DPS, +19 Strength, +36 Stamina, +14 Crit", "one for both hands")
    Gives(w, AXE, "-9.7 DPS, +14 Stamina, +21 Attack Power, +7 Crit", "one for one hand")
    for id, gives in pairs({ [19103] = "-16.7 DPS, +15 Strength", [19106] = "-5.6 DPS", [272079] = "-5.6 DPS, +33 Strength, +8 Stamina" }) do
        w.ns.GearSlots.Open(id)
        same(Pieces(w)[1].id, id, "what he came for is the first one")
        Gives(w, id, gives, "a quartermaster's")
        w.ns.Go("gear")
    end

    -- Against what it would take the place of: a weapon for one hand and a shield, for one that takes both.
    w = Open({ worn = { [16] = KROL, [17] = DEFLECTOR, [11] = 19510, [12] = 272064 } })
    Bought(w)
    Gives(w, SWORD, "+24.0 DPS, +12 Strength, +24 Stamina, -2,153 Armor", "both of his hands")
    Gives(w, AXE, "+9.0 DPS, -7 Strength, +9 Stamina, +21 Attack Power, -7 Crit", "the one hand")
    Gives(w, SHIELD, "+11 Strength, +12 Stamina, +422 Armor", "a shield and a shield")
    Pick(w, 16)
    same(View(w):match("^[^;\n]+"), "Main hand", "as he is armed with one for one hand")
    Pick(w, 17)
    Whole(w)
    same(View(w):match("^[^;\n]+") .. " " .. tostring(To(w, SHIELD) ~= nil) .. " " .. tostring(To(w, AXE)), "Off hand true nil",
        "shields for a shield")
    w.game.worn[17] = 272592
    w.ns.Redraw()
    check(To(w, SHIELD) == nil, "a weapon for a weapon")
    -- Two rings, each place by itself.
    Pick(w, 11)
    Whole(w)
    Gives(w, 19325, "-12 Strength, -11 Agility, +2 Stamina, +14 Attack Power, +14 Crit, +10 Hit", "the first ring")
    check(not To(w, 272064) and not To(w, 19510), "neither of the two he wears")
    Pick(w, 12)
    Whole(w)
    Gives(w, 19325, "-6 Stamina, -3 Attack Power, +14 Crit, +10 Hit", "the second ring")
    -- One the game has yet to tell of, or what he wears there: no figures until it does, not wrong ones.
    w = Open({ strange = { [19578] = true } })
    w.pass(4)
    w.ns.GearSlots.Open(19578)
    same(To(w, 19578).gives, "", "not yet")
    w.named()
    w.pass(0.1)
    Gives(w, 19578, "+323 Armor", "as it comes")
    w = Open({ worn = { [16] = REAPER }, strange = { [REAPER] = true } })
    Bought(w)
    same(To(w, SWORD).gives, "", "not against the unknown")
    w.named()
    w.pass(0.1)
    Gives(w, SWORD, "+5.3 DPS, +19 Strength, +36 Stamina, +14 Crit", "and once it is told of")
    -- His own with an enchantment: held against by what it is without one, as the next can have that too.
    for _, charm in ipairs({ false, 2543 }) do
        w = Open({ worn = { [16] = KROL }, charms = { [16] = charm or nil } })
        Bought(w)
        Gives(w, AXE, "+9.0 DPS, -7 Strength, +9 Stamina, +21 Attack Power, -7 Crit", "held against, " .. tostring(charm))
    end
    -- A weapon for both hands, and nothing for the left one: a shield is held against that one; its place is not shown.
    w = Open({ worn = { [16] = SWORD } })
    check(not Squares(w)[17] and Squares(w)[18], "no left hand")
    Bought(w)
    Gives(w, SHIELD, "-64.8 DPS, -8 Strength, -17 Stamina, -14 Crit, +2,575 Armor", "it goes for that")
    Gives(w, 272594, "+38.9 DPS, +32 Stamina, +64 Attack Power", "nothing there to shoot with")

    -- From a place with much for it to one with little and back: all of it is there again.
    Pick(w, 7)
    local much = View(w)
    Pick(w, 2)
    check(View(w):match("^[^;\n]+") == "Neck", "the neck")
    Pick(w, 7)
    same(View(w), much, "as it was before")

    -- The arena's, one of a rank of the quartermaster's by a quest, the marks he has some of.
    w = Open({ items = { [20560] = 6, [18706] = 7 }, worn = { [13] = 19024 }, reputation = { [729] = { 4000, 5, 3000, 9000 }, [510] = { 42500, 8,
        42000, 42999 } } })
    Pick(w, 14)
    Whole(w)
    same(One(w, 18706) .. "; " .. One(w, 20072) .. "; " .. One(w, 274444), "18706+ | Owned | Less damage taken in the arena, +7 Stamina; "
        .. "20072 | Arathi, Friendly, Rutherford Twing | Shield against physical damage, +12 Stamina; 274444 | honor 5,250 | Breaks crowd control",
        "a trinket's")
    same(To(w, 19024), nil, "not the one he wears in the other place")
    Pick(w, 13)
    same(View(w), Lines("Trinket", "  274444 | honor 5,250 | Breaks crowd control"), "what is better than the one he wears there")
    -- What a tooltip says of each: the game's own, how much he has of each thing it takes, and who sells it.
    local function Takes(id) return (To(w, id).tip:gsub("^.- /   / ", ""):gsub(" /   / Compared with.*$", ""):gsub(" / Click: try it on$", "")) end
    Bought(w)
    same(One(w, 272480), "272480 | marks of Alterac 15?, honor 9,000? | +509 Armor", "some of the marks")
    same(Takes(272480), "Honor = 8,177 of 9,000 / Alterac Valley marks = 6 of 15 / Lady Palanseer = Hall of Legends", "a rare one")
    same(Takes(272507), "Needs the rare piece and its seal / Honor = 8,177 of 11,650 / Alterac Valley marks = 6 of 15 / Rank = 6 of 13 / "
        .. "Lady Palanseer = Hall of Legends", "an epic one")
    same(Takes(272578), "Honor = 8,177 of 4,500 / Arathi Basin marks = 0 of 10 / Rank = 6 of 3 / Brave Stonehide = Hall of Legends", "a cloak")
    same(Takes(SHIELD):match("([^/]+)$"), " Sergeant Thunderhorn = Hall of Legends", "a weapon")
    local _, sold = Sold(w, "bg:30")
    for _, its in ipairs(sold) do
        if its.id == 19087 or its.id == 17909 then
            same(its.tip, Name(its.id) .. " /   / Alterac Valley = Friendly, 1,000 of 6,000 / " .. (its.id == 17909
                and "Quest = The Eye of Command / "
                or "") .. "Jekyll Flandring = Alterac Mountains", "on the battleground's page, and how well they think of him")
        end
    end
    w.game.worn[13] = nil
    w.game.items[18706] = 12
    Told(w)
    Pick(w, 14)
    Whole(w)
    same(Takes(19024) .. "; " .. To(w, 18706).tip:match("^[^/]+/ [^/]+"),
        "Arena Master = 12 of 12 / Short John Mithril = Gurubashi Arena; Arena Master /   ",
        "twelve of them; of what is his the game's own alone")
    -- Of a drop who has it and where, of a token what it is and who trades it; of a made one its trade.
    Pick(w, 1)
    Whole(w)
    same(Takes(12587) .. "; " .. Takes(279253), "Upper Blackrock Spire = Warchief Rend Blackhand; Leatherworking = Crafted", "a drop, and a made one")
    same(Takes(280904), "Onyxia's Lair = Onyxia / Token = Corrupted Helm / Traded by = Loren Ravenlock", "one for a token")
    -- With nothing better there are words for that.
    w = Open({ worn = { [13] = 274444, [14] = 19024 } })
    Pick(w, 13)
    same(View(w), "Trinket; Nothing better for PVP at your level.", "nothing better")
    same(Stands(w, "nothing better"), "", "nothing cut")
end

-- The list is seen from its top as a place is opened, stays where it is as something changes, and leaves room for its bar.
do
    local w = Open({ worn = { [16] = REAPER } })
    local pane = w.ns.Column.Parts().pane
    Bought(w)
    check(pane.line.shown and pane.offset == 0, "longer than the page")
    pane.Move(130)
    w.honor(50)
    w.pass(1)
    same(pane.offset, 130, "still there")
    for _ = 1, 30 do pane.Move(120) end
    same(Stands(w, "its end"), "", "nothing cut")
    local rows, at = Seen(w).Rows(), Seen(w)
    local last = rows[#rows]
    check(last.words:find("Shield", 1, true) and at.Rect(last.frame)[4] <= at.Clip(last.frame)[4] + 0.5, "all of the last one: " .. last.words)
    Pick(w, 1)
    same(pane.offset, 0, "another place: from its top")
    w.game.worn[13], w.game.worn[14] = 274444, 19024
    Pick(w, 13)
    check(not pane.line.shown and not pane.knob.shown, "no bar where there is room for all")
    -- No names longer than there is room for, whatever it takes.
    w = Open({ faction = "Alliance", class = "ROGUE", worn = { [10] = 272706 } })
    Pick(w, 10)
    Whole(w)
    same(To(w, 272763).name .. "; " .. To(w, 272763).tip:match("^[^/]+"), "Leather Handgrips; " .. Name(272763) .. " ",
        "so long a name without the rank's, whole "
        .. "in its tooltip")
end

------------------------------------------------------------------ what is tried on

do
    -- The whole of the set at a click, and off again.
    local ALL = "272507, 272509, 272506, 272512, 272508, 272510, 272511, 272513"
    local w = Open({ worn = { [1] = 272480 }, bags = { 272508 } })
    same(Wears(w) .. tostring(Seen(w).Has("Take off")), "false", "his own at first, and nothing to take off")
    TapSet(w)
    same(Wears(w) .. " / " .. Under(w), ALL .. " / Take off | 1 of 8 epic set / 8,177", "the whole set, and the way to take it off")
    same(SetTip(w):match("[^/]+$") .. "; " .. Seen(w).Tip("Take off"), " Click: take it off; Take off / Your character wears your own gear again.",
        "what a click does now")
    same(Doll(w):gsub("%^", ""),
        "[head 272507*], neck -, shoulders 272509*, cloak -, chest 272506*, wrist 272511*, main -, off -, ranged -, hands 272513*, "
        .. "waist 272512*, legs 272508*, feet 272510*, ring -, ring -, trinket -, trinket -", "and in the places around him")
    same(Stands(w, "with the set on"), "", "nothing cut")
    TapSet(w)
    same(Wears(w) .. " / " .. Under(w), " / 1 of 8 epic set / 8,177", "and off")
    w = Open({ worn = { [1] = 272480 } })
    TapSet(w)
    same(Wears(w), "272480, 272637, 272479, 273324, 272481, 272477, 272579, 272478", "the rare one of who has none of the other")
    Seen(w).Click("Take off")
    same(Wears(w), "", "all of it off")
    -- One piece: a click puts it on him, another one takes it off; one at a time in a place.
    Pick(w, 3)
    Whole(w)
    local id = Pieces(w)[1].id
    same(To(w, id).tip:match("[^/]+$") .. tostring(To(w, id).on), " Click: try it onfalse", "what a click does")
    Click(w, id)
    same(Wears(w) .. " " .. tostring(To(w, id).on) .. To(w, id).tip:match("[^/]+$"), id .. " true Click: take it off", "on him, and lit in the list")
    same(tostring(To(w, 272509).on) .. To(w, 272509).tip:match("[^/]+$"), "false Click: try it on", "the others are not")
    Click(w, id)
    same(Wears(w), "", "off again")
    Click(w, 272509)
    Click(w, 272637)
    same(Wears(w), "272637", "one at a time there")
    -- One on him stays on him as another place is opened.
    Pick(w, 5)
    Whole(w)
    Click(w, 272506)
    same(Wears(w), "272637, 272506", "both")
    Seen(w).Click("Take off")
    same(Wears(w) .. " " .. tostring(Seen(w).Has("Take off")), " false", "all of it off")

    -- Weapons: into their hands, what can not be held with it put away.
    local function Put(slot, id_)
        if Here(w).at ~= slot and Squares(w)[slot] then Pick(w, slot) end
        if Here(w).at == slot then Whole(w) end
        -- What is no better than what he has there is not in the list: that is tried on by its place in the code alone.
        if Here(w).at == slot and To(w, id_) then
            Click(w, id_)
        else
            Here(w).fit.Try(slot, id_)
            w.ns.Redraw()
        end
    end
    for _, its in ipairs({ { 15, 272589, "272589", "a cloak" }, { 16, 272592, "272589, 272592 MAINHANDSLOT", "an axe" },
        { 17, 272591, "272589, 272592 MAINHANDSLOT, 272591 SECONDARYHANDSLOT", "and a shield" },
        { 16, 272452, "272589, 272452 MAINHANDSLOT, 272591 SECONDARYHANDSLOT", "another weapon to the shield" },
        { 16, 272593, "-17, 272589, 272593 MAINHANDSLOT", "one for both hands alone, his own left hand empty" },
        { 17, 272591, "272589, 272591 SECONDARYHANDSLOT", "a shield in place of it" },
        { 18, 272594, "-16, -17, 272589, 272594", "a bow alone, where the game puts it" },
        { 17, 272598, "272589, 272598 SECONDARYHANDSLOT", "the fist weapon for the left hand" },
        { 16, 272602, "-17, 272589, 272602 MAINHANDSLOT", "a polearm in its place" },
        { 18, 272599, "-16, -17, 272589, 272599", "a gun" },
        { 17, 272592, "272589, 272592 SECONDARYHANDSLOT", "an axe in the left hand" },
        { 16, 272592, "272589, 272592 MAINHANDSLOT, 272592 SECONDARYHANDSLOT", "and the same in the right" },
        { 15, 272578, "272578, 272592 MAINHANDSLOT, 272592 SECONDARYHANDSLOT", "one cloak at a time" } }) do
        Put(its[1], its[2])
        same(Wears(w), its[3], its[4])
        same(Here(w).fit.On(its[1]), its[2], "told of there: " .. its[4])
    end
    -- A trinket, a ring and a necklace can not be seen on him: they show in their square alone.
    for _, its in ipairs({ { 13, 274444 }, { 12, 272064 }, { 2, 19095 } }) do
        local slot, one = its[1], its[2]
        local before = Wears(w)
        Put(slot, one)
        Tip(w, slot)
        same(Wears(w) .. " " .. tostring(Pointed(w)), before .. " " .. one, "in its square: " .. Name(one))
        Put(slot, one)
        Tip(w, slot)
        same(tostring(Pointed(w)), "nil", "and out of it")
    end

    -- What he changes meanwhile leaves on what is tried on; so does a look at a battleground's page and the way back. Leaving
    -- by the menu gives him his own again.
    local ON = "272578, 272592 MAINHANDSLOT, 272592 SECONDARYHANDSLOT"
    Pick(w, 6)
    w.fire("UNIT_MODEL_CHANGED", "player")
    same(Wears(w), ON, "still on as he puts on something else")
    w.click(select(2, Squares(w)).On("8,177"))
    local at = Seen(w)
    for _, piece in ipairs(at.Pieces(true)) do if at.Point(piece):find("^Warsong Gulch marks") then w.click(piece) break end end
    same(Read.Where(w), "pvp field", "at a battleground's page")
    Seen(w).Click("\u{2039} Gear")
    same(Read.Where(w) .. " " .. Wears(w), "pvp gear " .. ON, "back, still in it")
    Seen(w).Click("Summary")
    same(Wears(w) .. tostring(next((Squares(w)))), "nil", "his own on the other pages, and nothing around him")
    Seen(w).Click("Gear")
    same(Wears(w) .. tostring(Here(w).at), "1", "and his own as he comes again")
    Click(w, Pieces(w)[1].id)
    check(Wears(w) ~= "", "one on him")
    w.ns.Toggle()
    w.ns.Toggle()
    Seen(w).Click("Gear")
    same(Wears(w), "", "nor after the window was closed")
end

-- The places around him: pictures, tooltips, which one is picked.
do
    local w = Open({ worn = { [1] = 272480, [13] = 274444, [16] = AXE } })
    same(Doll(w):gsub("%^", ""), "[head 272480], neck -, shoulders -, cloak -, chest -, wrist -, main 272592, off -, ranged -, hands -, waist -, "
        .. "legs -, feet -, ring -, ring -, trinket 274444, trinket -", "what he wears")
    for _, its in ipairs({ { 1, 272480 }, { 13, 274444 }, { 16, AXE } }) do
        local by, at = Squares(w)
        same((Drawn(w, at, by[its[1]])), THINGS.items[its[2]][2], "its picture")
        same(Tip(w, its[1]):match("^[^/]+/ [^/]+"):gsub(" $", ""), Name(its[2]) .. " / Durability", "the very one he wears")
    end
    local EMPTY = { [2] = 136519, [3] = 136526, [15] = 136512, [5] = 136512, [9] = 136530, [17] = 136524, [18] = 136520, [10] = 136515, [6] = 136529,
        [7] = 136517, [8] = 136513, [11] = 136514, [12] = 136514, [14] = 136528 }
    local WORDS = { [2] = "Neck", [3] = "Shoulders", [15] = "Cloak", [5] = "Chest", [9] = "Wrist", [17] = "Off hand", [18] = "Ranged", [10] = "Hands",
        [6] = "Waist", [7] = "Legs", [8] = "Feet", [11] = "Ring", [12] = "Ring", [14] = "Trinket" }
    for slot, file in pairs(EMPTY) do
        local by, at = Squares(w)
        same((Drawn(w, at, by[slot])), file, "the game's own picture of an empty place: " .. slot)
        same(Tip(w, slot):match("^[^/]+"):gsub(" $", ""), WORDS[slot], "and its name")
        check(Tip(w, slot):find("Click: every upgrade for this slot$") ~= nil, "what a click does: " .. slot)
    end
    local many = #w.sounds
    Pick(w, 8)
    same(#w.sounds, many + 1, "with a sound")
    check(Doll(w):find(", [feet -^]", 1, true) ~= nil and Doll(w):find("^head 272480") ~= nil, "the one picked stands out: " .. Doll(w))
    same(View(w):match("^[^;\n]+"), "Feet", "what is better there")
    Pick(w, 8)
    same(View(w):match("^[^;\n]+"), "Feet", "a click on it again leaves it")
    -- Something tried on stands in its place, with its own tooltip.
    TapSet(w)
    local by, at = Squares(w)
    same((Drawn(w, at, by[3])), THINGS.items[272637][2], "its picture")
    same(Tip(w, 3):match("^[^/]+/"), Name(272637) .. " /", "what is tried on")
    -- Of two rings the first place is the one a ring is held against, or the empty one, or the one that has it.
    for _, its in ipairs({ { {}, 11 }, { { [11] = 19325 }, 12 }, { { [11] = 19325, [12] = 19510 }, 11 }, { { [12] = 272064 }, 12 },
        { { [11] = 272064 }, 11 } }) do
        w = Open({ worn = its[1] })
        w.ns.GearSlots.Open(272064)
        same(Here(w).at .. " " .. tostring(Here(w).fit.On(its[2])), its[2] .. " 272064", "which place a ring goes in")
    end
    w = Open({ worn = { [13] = 19024 } })
    Bought(w)
    Click(w, 274444)
    same(tostring(Here(w).fit.On(13)) .. " " .. tostring(Here(w).fit.On(14)), "nil 274444", "the empty place for a trinket")
    Click(w, AXE)
    same(tostring(Here(w).honor) .. " " .. Wears(w) .. " " .. tostring(To(w, AXE).on), "true 272592 MAINHANDSLOT true",
        "into the right hand, lit, the list still in view")
    -- Where the game has no pictures for empty places, or no call for them.
    for _, its in ipairs({ { GetInventorySlotInfo = function() end }, {}, false }) do
        w = Scenes.week(addonDir, {})
        w.env.C_PaperDollInfo = its or nil
        w.ns.Toggle()
        w.ns.Go("gear")
        by, at = Squares(w)
        same((Drawn(w, at, by[1])), 134400, "the game's question mark")
    end
end

-- Of his own he puts away what he could not hold beside it: a weapon for both hands for a shield, not for another weapon.
local function Try(w, slot, id)
    Here(w).fit.Try(slot, id)
    w.ns.Redraw()
end
for _, its in ipairs({
    { SWORD, nil, 17, SHIELD, "-16, 272591 SECONDARYHANDSLOT", 16, AXE, "272592 MAINHANDSLOT, 272591 SECONDARYHANDSLOT" },
    { SWORD, nil, 16, AXE, "272592 MAINHANDSLOT", 17, 272598, "272592 MAINHANDSLOT, 272598 SECONDARYHANDSLOT" },
    { AXE, SHIELD, 17, 278469, "278469 SECONDARYHANDSLOT", 16, 272601, "-17, 272601 MAINHANDSLOT" },
    { SWORD, nil, 16, 272601, "-17, 272601 MAINHANDSLOT", 15, 272578, "-17, 272578, 272601 MAINHANDSLOT" },
    { AXE, SHIELD, 18, 272594, "-16, -17, 272594", 17, SHIELD, "272591 SECONDARYHANDSLOT" },
    { nil, nil, 17, 272845, "272845 SECONDARYHANDSLOT", 17, 272838, "272838 SECONDARYHANDSLOT", side = "Alliance" } }) do
    local w = Open({ worn = { [16] = its[1], [17] = its[2] }, bags = { SHIELD, AXE }, faction = its.side })
    for n = 3, 6, 3 do
        Try(w, its[n], its[n + 1])
        same(Wears(w), its[n + 2], ("over %s and %s: %s"):format(tostring(its[1]), tostring(its[2]), Name(its[n + 1])))
    end
end

-- What the game will not put on him is noted, and he stands there all the same; one it has yet to ask for comes on as it does.
do
    local w = Open({ tryOn = { [272507] = 1, [272509] = "error" } })
    Try(w, 1, 272507)
    same(Wears(w) .. " / " .. tostring(Char(w).tried), " / 272507: 1", "not for his race")
    Try(w, 3, 272509)
    check(Wears(w) == "" and Char(w).tried:find("^272509: .*not for an addon to do") ~= nil, "a call that fails: " .. tostring(Char(w).tried))
    Try(w, 5, 272506)
    same(Wears(w), "272506", "the next one all the same")
    check(w.ns.Figure.Scene() ~= nil and w.ns.Figure.Scene().shown, "he still stands there")

    w = Open({ strange = { [272507] = true, [272508] = true } })
    local actor = w.ns.Figure.Scene().actor
    local asked = #(w.wanted or {})
    Try(w, 3, 272509)
    same(tostring(actor.given):match("|H(item:%d+)") .. " " .. #(w.wanted or {}) - asked .. " " .. tostring(Char(w).tried), "item:272509 0 nil",
        "by the game's own link; nothing to ask for, nothing to note")
    Here(w).fit.Clear()
    w.ns.Redraw()
    Try(w, 1, 272507)
    same(Wears(w) .. " " .. tostring(actor.given), " item:272507", "not there yet, by its number")
    check(w.named() >= 1, "asked for")
    same(Wears(w), "272507", "on him as it comes")
    Try(w, 7, 272508)
    Try(w, 7, 272508)
    w.named()
    same(Wears(w), "272507", "not one that was taken off meanwhile")
    w.game.strange[272511] = true
    Try(w, 9, 272511)
    w.quiet = true
    w.named()
    same(Wears(w), "272507, 272507, 272511", "nor forgotten where the other event tells of it")
end

-- As long as the game has yet to tell of the pieces there is no list, and no word that there is nothing; it comes with the
-- last of them, or without those the game does not tell of at all.
do
    local w = Open({ strange = { [17044] = true, [279253] = true } })
    same(View(w), "", "not yet, and no word of nothing")
    w.named()
    w.pass(0.5)
    check(Step(w, 1):find("279253", 1, true) and Step(w, 2):find("17044", 1, true), "as they come: " .. View(w))
    w = Open({ strange = { [17044] = true } })
    w.pass(4)
    local step = Step(w, 2)
    check(step ~= "Neck: -" and not step:find("17044", 1, true), "without the one that never comes: " .. step)
    same(Stands(w, "without it"), "", "nothing cut")
end

-- A role picked takes off what was tried on, and is kept for the next time; another class's is none of his.
do
    local w = Open({ class = "SHAMAN" })
    TapSet(w)
    check(Wears(w) ~= "", "on him")
    Seen(w).Click("Restoration")
    same(Wears(w) .. " / " .. Roles(w), " / Enhancement, Elemental, [Restoration]", "his own again, the other set")
    local restoration = w.ns.HonorGear.Mine()[1].epic
    w = w.again().ready()
    w.ns.Toggle()
    Seen(w).Click("Gear")
    same(Roles(w) .. " " .. w.ns.HonorGear.Mine()[1].epic, "Enhancement, Elemental, [Restoration] " .. restoration, "kept for the next time")
    Whole(w)
    check(To(w, restoration) ~= nil, "its pieces for each place")
    Char(w).set = "Shadow"
    w.ns.Redraw()
    same(Roles(w), "[Enhancement], Elemental, Restoration", "another class's: the first one")
    -- A class nobody tells: no way up, and what there is for all; and no figure to put anything on.
    w = Open({ class = "NOBODY" })
    same(View(w) .. " / " .. Under(w) .. " / " .. Doll(w),
        "Head; Nothing better for PVP at your level. / 8,177 / [head -], neck -, shoulders -, cloak -, "
        .. "chest -, wrist -, main -, off -, ranged -, hands -, waist -, legs -, feet -, ring -, ring -, trinket -, trinket -", "no set and no step")
    same(Bought(w) .. "; " .. (Sold(w, "bg:489")) .. "; " .. (Sold(w, "bg:529")) .. "; " .. (Sold(w, "bg:30")),
        "272578 272589 274444!; ; 20072-; 17909-",
        "what there is for all")
    same(Stands(w, "nobody's"), "", "nothing cut")
    for _, slot in ipairs(SLOTS) do Pick(w, slot) end
    same(Stands(w, "nobody's place"), "", "nothing cut")
    w = Open({ figure = false })
    Click(w, 279253)
    check(To(w, 279253).on, "lit all the same")
end

------------------------------------------------------------------ by his level

-- Each family of the quartermasters' pieces: one name, one place, each asking for the level it stands under, the higher one
-- first; and each of the lists' pieces for the last levels heads one, but for those there is but one of.
do
    local w = Open({})
    local ReputationGear, game = w.ns.ReputationGear, w.game
    local seen, alone = 0, {}
    for _, side in ipairs({ "Horde", "Alliance" }) do
        game.faction = side
        for _, class in ipairs(CLASSES) do
            for _, key in ipairs({ "bg:489", "bg:529", "bg:30", "bg:2997" }) do
                game.level = 60
                for i, top in ipairs(ReputationGear.Of(key, class)) do
                    if not top.level then alone[top.id] = true end
                    local before = top.id
                    for level = 59, 10, -1 do
                        game.level = level
                        local its = ReputationGear.Of(key, class)[i]
                        local thing, most = THINGS.items[its.id], THINGS.items[top.id]
                        if thing[1] ~= most[1] or thing[3] ~= most[3] or its.standing ~= top.standing or its.quest ~= top.quest then
                            check(false, ("%s at %d is another thing than %s"):format(thing[1], level, most[1]))
                        end
                        check(its.quest or w.ns.Prices.Kept(its.id, true), "what a quartermaster asks for it is kept: " .. its.id)
                        if its.level then
                            check(thing[6] == its.level, "the level it is told to ask for is the client's: " .. its.id)
                            if its.id ~= before then
                                seen = seen + 1
                                check(its.level <= level and its.level < THINGS.items[before][6], "the best one he can use: " .. its.id)
                            elseif its.level > level then
                                same(ReputationGear.Version(its.id), its.id, "the lowest there is, as long as he can use none")
                            end
                        end
                        before = its.id
                    end
                end
            end
        end
    end
    same(seen, 842, "so many steps there are on the way down, for all classes of both sides")
    local many = 0
    for _ in pairs(alone) do many = many + 1 end
    same(many, 85, "so many pieces there are but one of")
    check(not w.ns.Prices.Kept(14530, true), "nor is the price of anything else kept that a vendor sells for gold")
end

-- What the page shows on the way up: which level any piece asks for that he can not use yet, and the pieces for his level.
do
    local w = Open({ level = 20, class = "PALADIN", faction = "Alliance", reputation = { [890] = { 21500, 7, 21000, 42000 } } })
    Bought(w)
    check(To(w, 272480) == nil, "a paladin's, not a warrior's")
    local set = w.ns.HonorGear.Mine()
    check(To(w, set[1].blue).from:find("Level 55?", 1, true) and To(w, set[1].epic).from:find("Level 60?", 1, true),
        "the level a set asks for: " .. To(w, set[1].blue).from .. "; " .. To(w, set[1].epic).from)
    same(Rest(w):match("^[^/]+/ [^/]+"), "For the missing pieces / Honor = 8,177 of 59,200 ", "all that it takes")
    local _, sold = Sold(w, "bg:489")
    local tips = {}
    for _, its in ipairs(sold) do tips[its.id] = its.tip end
    same(tips[20439]:match("^[^/]+/   / [^/]+"), Name(20439) .. " /   / Warsong Gulch = Revered, 500 of 21,000 ",
        "the ring for level 18: as well as they think of him")
    same(tips[22672]:match("^[^/]+/   / [^/]+/ [^/]+"), Name(22672) .. " /   / Warsong Gulch = Revered, 500 of 21,000 / Illiyana Moonblaze = "
        .. "Silverwing Grove", "what is for the last level alone")
    same(Stands(w, "at 20"), "", "nothing cut")
    for _, its in ipairs({ { 28, 19517 }, { 37, 19517 }, { 38, 19516 }, { 48, 19515 }, { 58, 19514 }, { 60, 19514 } }) do
        w.game.level = its[1]
        w.ns.GearSlots.Open(its[2])
        same(Pieces(w)[1].id, its[2], ("at %d the one numbered %d"):format(its[1], its[2]))
    end
    -- A level the game does not tell: the last ones, and no level asked for.
    w.game.level = 0
    w.ns.GearSlots.Open(19514)
    Whole(w)
    check(To(w, 19514) ~= nil and not Seen.Whole(w):find("Level", 1, true), "no level told")
    -- A ring of theirs is the step for one so low, by the one he can use.
    w = Open({ level = 20, class = "PALADIN", faction = "Alliance", reputation = { [890] = { 21500, 7, 21000, 42000 } },
        gains = { [20439] = { ITEM_MOD_STAMINA_SHORT = 5 } } })
    same((Step(w, 11)), "Ring: 20439 | Warsong, Honored, Illiyana Moonblaze", "a step on the way up")
end

------------------------------------------------------------------ what he is after

do
    local w = Open({ worn = { [16] = REAPER }, items = { [20558] = 9 } })
    same(Goal(w), "", "none at first")
    Pick(w, 1)
    Whole(w)
    Click(w, 272507)
    local function Its(id) return Line(To(w, id)) end
    local function Hover(id)
        local its, at = To(w, id)
        return at.Tip(its.button)
    end
    same(Its(272507), "272507* | Rank 13?, marks of Alterac 15?, honor 11,650? | +697 Armor, +35 Stamina, +18 Strength, +14 Crit | [Set as goal]",
        "a button on what is on him")
    check(not To(w, 272480).button, "on no other")
    same(Hover(272507), "Set as goal / What you still need for it stays in view under your character.", "what it does")
    same(Stands(w, "with the button"), "", "nothing cut")
    Button(w, 272507)
    same(Char(w).goal, 272507, "kept")
    same(Wears(w), "272507", "still on him")
    same(To(w, 272507).button .. "; " .. Hover(272507), "Remove goal; Remove goal", "the way back")
    same((Goal(w)), "272507 | honor 3,473, marks of Alterac 15, Rank 13", "under him, what he lacks, that of the rare one with it")
    same(Stands(w, "with a goal"), "", "nothing cut")
    Click(w, 272507)
    same(Its(272507), "272507 | Rank 13?, marks of Alterac 15?, honor 11,650? | +697 Armor, +35 Stamina, +18 Strength, +14 Crit | Goal",
        "off him it is told which one it is")
    Click(w, 272507)
    Button(w, 272507)
    same(Goal(w) .. tostring(Char(w).goal), "nil", "gone")
    Button(w, 272507)
    -- It stands on this page alone, whichever place is open.
    Bought(w)
    check(Goal(w) ~= "", "beside all that honor buys too")
    Pick(w, 7)
    check(Goal(w) ~= "", "and beside another place's")
    for _, page in ipairs({ "Summary", "History", "Ranks", "Career", "Macros", "Groups", "Guild", "Settings" }) do
        Seen(w).Click(page)
        check(not ("\n" .. Seen(w).Left() .. "\n"):find("\nGoal", 1, true), "not on " .. page)
    end
    Seen(w).Click("Gear")
    same(select(2, Goal(w)), Name(272507) .. " /   / Your goal / Needs the rare piece and its seal / Honor = 8,177 of 11,650 / Alterac Valley "
        .. "marks = 0 of 15 / Rank = 6 of 13 / Lady Palanseer = Hall of Legends", "all of it in the tooltip")
    Bought(w)
    ToGoal(w)
    same(View(w):match("^[^\n]+\n[^\n]+"):gsub("\n", " ") .. " / " .. Wears(w), "Head; 6 more \u{203a}   272507* | Rank 13?, marks of Alterac 15?, "
        .. "honor 11,650? | +697 Armor, +35 Stamina, +18 Strength, +14 Crit | Goal | [Remove goal] / 272507", "a click leads to it")
    -- The rare one his: the rest is what comes on top; and once he has all of it a word for that.
    w.game.bags[#w.game.bags + 1] = 272480
    Told(w)
    same((Goal(w)), "272507 | Rank 13", "the rare one is his")
    w.game.total = 21750
    w.ns.Changed()
    w.pass(0.1)
    same((Goal(w)), "272507 | You can buy it now", "nothing more")
    same(Stands(w, "all he needs"), "", "nothing cut")
    -- His, it is none any more.
    w.game.bags[#w.game.bags + 1] = 272507
    Told(w)
    same(Goal(w) .. tostring(Char(w).goal), "nil", "gone as it is his")
end

-- For a class with several sets a click on the goal brings the one it is of; what is of the one shown, or of none, leaves it.
do
    local w = Open({ class = "SHAMAN" })
    local sets = w.ns.HonorGear.Sets("SHAMAN")
    same(#sets, 3, "three sets")
    local function Go(id, want, what)
        w.ns.GearGoal.Set(id)
        w.ns.Redraw()
        ToGoal(w)
        same(Here(w).fit.On(Here(w).at), id, what .. ": on him")
        same(Char(w).set, want, what)
        same(Roles(w):match("%[(.-)%]"), want or w.ns.W.SETS[sets[1].role], what .. ", in view")
        same(Pieces(w)[1].id, id, what .. ": the first in its place")
    end
    Go(sets[1][1].blue, nil, "of the first one: that is in view")
    Go(sets[3][1].epic, sets[3].role, "an epic one of the third")
    Go(274444, sets[3].role, "of no set")
    Go(sets[3][2].blue, sets[3].role, "another of the third")
    Go(sets[2][8].blue, sets[2].role, "a rare one of the second")
end

-- Of every other kind: with whom, what for gold, marks; one alone is one; kept for the next time; taken back.
do
    local w = Open({ items = { [20560] = 14 }, reputation = { [729] = { 4000, 5, 3000, 9000 } } })
    local function Aim(id, want)
        w.ns.GearGoal.Set(id)
        w.ns.Redraw()
        same((Goal(w)), id .. " | " .. want, "after " .. Name(id))
        same(Stands(w, "after " .. Name(id)), "", "nothing cut")
    end
    Aim(272480, "honor 823, marks of Alterac 1")
    Aim(19325, "Alterac, Exalted, 76g")
    Aim(272592, "honor 3,823, marks of Darkspear 10, Rank 14")
    Aim(17909, "Alterac, Exalted, Quest")
    Aim(18706, "Arena chest")
    Aim(19024, "item " .. THINGS.items[18706][2] .. " 12")
    Aim(272589, "marks of Arathi 10")
    Aim(274444, "You can buy it now")
    -- One no vendor of PVP has: where it is from; who has it there is told under the pointer.
    Aim(12587, "Upper Blackrock Spire")
    Aim(279253, "Leatherworking")
    Aim(278972, "Barrow Deeps")
    Aim(275981, "The Watchers, Exalted")
    Aim(272414, "Booty Bay")
    w = w.again().ready()
    w.ns.Toggle()
    Seen(w).Click("Gear")
    same((Goal(w)), "272414 | Booty Bay", "kept")
    w.ns.GearGoal.Set(nil)
    w.ns.Redraw()
    same(Goal(w) .. tostring(Char(w).goal), "nil", "none")
    -- What is not for him, or no piece at all, is shown nowhere.
    for _, id in ipairs({ 272706, 14530, 999999 }) do
        Char(w).goal = id
        w.ns.Redraw()
        same(Goal(w), "", "no piece of his: " .. id)
    end
    -- A quartermaster's grows with him; what he has bought of it for a lower level is gone with that level.
    w = Open({ level = 30, reputation = { [889] = { 100, 4, 0, 3000 } } })
    w.ns.GearGoal.Set(19513)
    for _, its in ipairs({ { 30, "19513 | Warsong, Honored" }, { 40, "19512 | Warsong, Honored" }, { 12, "20429 | Warsong, Honored, Level 18" } }) do
        w.game.level = its[1]
        w.ns.Redraw()
        same((Goal(w)), its[2], "at " .. its[1])
        if its[1] == 40 then check(w.ns.GearGoal.Is(19512) and not w.ns.GearGoal.Is(19513), "the one it is by now") end
    end
end

------------------------------------------------------------------ one weapon in each hand, two insignias, another role

-- The step up for a place, by its number: nil for none.
local function Next(w, slot)
    for _, row in ipairs(w.ns.Upgrades.List() or {}) do if row.slot == slot then return row.its.id end end
end

-- The weapon in the right hand is none for the left one, however much better it would be there; nor does it take away what
-- comes before it.
do
    local SMALL = 19542
    for _, case in ipairs({ { "ROGUE", 278220, 279261 }, { "WARRIOR", 278220, 279259 }, { "WARRIOR", 279259, 280029 },
        { "HUNTER", 278220, 279259 } }) do
        local w = Open({ class = case[1], total = 3000, worn = { [16] = case[2], [17] = SMALL } })
        local how = (" (%s with %s)"):format(case[1], Name(case[2]))
        same(Next(w, 17), case[3], "the next one for the left hand" .. how)
        for _, its in ipairs((w.ns.Upgrades.Way(17))) do check(its.id ~= case[2], "never the one in the right hand" .. how) end
    end
end

-- One of the last rank's weapons gives what the one he wears does: its row has nothing to tell but its name and what it takes,
-- which stand in the middle beside its picture; any other's stand higher, over what the piece gives.
do
    local w = Open({ class = "WARRIOR", total = 24750, limit = 14, worn = { [16] = 272604 } })
    local plain, over = 0, 0
    for _, id in ipairs({ 272602, 272593, false }) do
        if id then w.ns.GearSlots.Open(id) else Pick(w, 1) end
        Whole(w)
        for _, its in ipairs((Pieces(w))) do
            if its.shows ~= "" then over = over + 1 else plain = plain + 1 end
            check(its.shows ~= "" and its.higher > 5 or its.shows == "" and math.abs(its.higher) < 2, ("the name's place: %s, %.1f"):format(its.name,
                its.higher))
        end
        same(Stands(w, "rows with nothing to tell"), "", "nothing cut")
    end
    check(plain == 2 and over > 5, ("rows of both kinds: %d and %d"):format(plain, over))
end

-- Each figure a piece gives has a word for it: one without would be left out in silence.
do
    local w, without = Open({ class = "WARRIOR" }), {}
    for id in pairs(THINGS.items) do
        for key in pairs(w.ns.Character.Gives(id) or {}) do
            if type(w.ns.W.STATS[key] or w.env[key]) ~= "string" then without[key] = true end
        end
    end
    same(next(without), nil, "a figure without a word")
end

-- Every step up tells of something that is better than what he wears: more of what it gives, or, of a trinket and a relic,
-- what it does. An insignia frees him.
do
    -- What stands in the row, and in the tooltip, of each piece in a place.
    local function Rows(w, slot)
        Pick(w, slot)
        Whole(w)
        return (Pieces(w))
    end
    for _, class in ipairs(CLASSES) do                                                                              -- in parts
        local w = Open({ class = class, total = 19150, honor = 9000, worn = { [13] = 20072, [14] = 11815, [16] = 278220, [17] = 19542 } })
        for i = 1, #(w.ns.HonorGear.Sets(class) or {}) do
            Char(w).set = w.ns.HonorGear.Sets(class)[i].role
            w.ns.Redraw()
            for slot in pairs((Squares(w))) do
                for _, its in ipairs(Rows(w, slot)) do
                    check(its.shows:gsub("%-[^,]+", ""):find("%a") ~= nil, ("%s, place %d: what is better of %s: %s"):format(class, slot, its.name,
                        its.shows))
                end
            end
        end
    end
    local w = Open({ class = "WARRIOR", total = 19150, worn = { [14] = 20072 } })
    Pick(w, 13)
    Whole(w)
    same(One(w, 274444):match("[^|]+$"), " Breaks crowd control", "an insignia")
    Pick(w, 14)
    Whole(w)
    same(One(w, 13515):match("[^|]+$"), " Stuns the target, -12 Stamina", "one that is better than the trinket he wears")
    w = Open({ class = "DRUID", total = 19150, bags = { 18537 } })
    Char(w).set = "Restoration"
    Pick(w, 18)
    Whole(w)
    same(One(w, 279250):match("[^|]+$"), " Swiftmend sooner", "a relic")
    w.ns.GearSlots.Open(18537)
    same(One(w, 18537):match("[^|]+$"), " +30 Attack Power, disarms an attacker", "a trinket without any figure")
end

-- Who casts or heals is offered nothing of a fighter's, and who fights nothing that is a caster's alone, whoever has it; each
-- has a weapon from elsewhere than the battlegrounds, and of the last rank's the best one for the role: for the right hand,
-- the left one and the ranged one, with nothing in any of them.
do
    local BLOWS = { STRENGTH = true, AGILITY = true, ATTACK_POWER = true, RANGED_ATTACK_POWER = true }
    local POWER = { SPELL_POWER = true, SPELL_DAMAGE_DONE = true, SPELL_HEALING_DONE = true }
    local SPELLS = { INTELLECT = true, SPIRIT = true, MANA_REGENERATION = true, SPELL_PENETRATION = true }
    local LAST = { WARRIOR = "272593 272452 272594", ROGUE = "272452 272452 272594", HUNTER = "272593 272452 272594",
        Retribution = "272593 272591 -", Enhancement = "272593 272591 -", Feral = "272601 - -", Holy = "272681 278469 -",
        Elemental = "272683 278469 -", Balance = "272683 272685 -", Shadow = "272683 272685 -", Healing = "272681 272685 -",
        MAGE = "272683 272685 -", WARLOCK = "272683 272685 -", ["SHAMAN Restoration"] = "272681 278469 -",
        ["DRUID Restoration"] = "272681 272685 -" }
    local FIGHTS = { WARRIOR = true, ROGUE = true, HUNTER = true, Retribution = true, Enhancement = true, Feral = true }
    local many = 0
    for _, class in ipairs(CLASSES) do
        local w = Open({ class = class, total = 24750, limit = 14 })
        for i = 1, #w.ns.HonorGear.Sets(class) do
            local role = w.ns.HonorGear.Sets(class)[i].role or class
            Char(w).set = w.ns.HonorGear.Sets(class)[i].role
            w.ns.Redraw()
            local last, else_ = {}, 0
            for _, slot in ipairs({ 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 11, 16, 17, 18 }) do
                for _, its in ipairs((w.ns.Upgrades.Way(slot))) do
                    local blows, power, spells
                    for word in pairs(w.ns.Character.Gives(its.id) or {}) do
                        word = word:match("^ITEM_MOD_(.+)_SHORT$") or word
                        blows, power, spells = blows or BLOWS[word], power or POWER[word], spells or SPELLS[word]
                    end
                    many = many + 1
                    check(FIGHTS[role] and (blows or not power and not spells) or not FIGHTS[role] and (power or not blows),
                        ("%s %s, place %d: %d is not for him"):format(class, role, slot, its.id))
                    if slot >= 16 and its.key == "rank" then last[slot] = its.id end
                    if slot == 16 and its.from then else_ = else_ + 1 end
                end
            end
            same(("%s %s %s"):format(last[16] or "-", last[17] or "-", last[18] or "-"), LAST[class .. " " .. role] or LAST[role],
                "the last rank's for " .. class .. " " .. role)
            check(else_ >= 3, ("weapons from elsewhere for %s %s: %d"):format(class, role, else_))
        end
    end
    check(many > 800, "pieces looked at: " .. many)
    -- What says nothing to one of his class is not told in a row: who has no mana hears of no spells, who only casts of no
    -- blows; one who does both hears of all.
    local SPEAKS = { WARRIOR = "blows", ROGUE = "blows", MAGE = "spells", WARLOCK = "spells", PRIEST = "spells", HUNTER = "both",
        DRUID = "both", PALADIN = "both", SHAMAN = "both" }
    local KIND = { Strength = "blows", Agility = "blows", ["Attack Power"] = "blows", Intellect = "spells", Spirit = "spells",
        ["Spell Power"] = "spells", ["Spell Damage"] = "spells", Healing = "spells", ["Spell Piercing"] = "spells",
        ["Mana per 5 sec"] = "spells" }
    for class, speaks in pairs(SPEAKS) do
        -- What he wears gives of both.
        local w = Open({ class = class, total = 24750, limit = 14, worn = { [1] = 278972, [7] = 272608, [11] = 21563, [16] = 279260 } })
        local heard = {}
        for slot in pairs((Squares(w))) do
            Pick(w, slot)
            Whole(w)
            for _, its in ipairs((Pieces(w))) do
                for word in (its.shows .. ", " .. its.gives .. ", "):gmatch("[+-][%d,.]+ ([^,]+), ") do
                    if KIND[word] then heard[KIND[word]] = true end
                end
            end
        end
        local said = heard.blows and heard.spells and "both" or heard.blows and "blows" or heard.spells and "spells" or "nothing"
        same(said, speaks, "what the rows of a " .. class .. " speak of")
    end
    -- One he has already that is less than the best of them stays on the list, and the best one is there as well.
    local w = Open({ class = "PALADIN", total = 24750, limit = 14, bags = { 272682 } })
    Char(w).set = "Retribution"
    w.ns.Redraw()
    local there = {}
    for _, its in ipairs((w.ns.Upgrades.Way(16))) do
        if its.key == "rank" then there[#there + 1] = its.id .. (its.mine and "+" or "") end
    end
    same(table.concat(there, " "), "272682+ 272593", "his own of the last rank and the best one")
end

-- Beside an insignia no second one, be it the older kind or the new one, whichever place it is in.
for _, case in ipairs({ { "WARRIOR", "Horde", 18834 }, { "WARRIOR", "Horde", 274444 }, { "MAGE", "Horde", 18850 },
    { "PALADIN", "Alliance", 18864 }, { "PRIEST", "Alliance", 274445 } }) do
    for _, slot in ipairs({ 13, 14 }) do
        local w = Open({ class = case[1], faction = case[2], total = 3000, honor = 9000, worn = { [slot] = case[3], [27 - slot] = 11815 } })
        for _, place in ipairs({ 13, 14 }) do
            for _, its in ipairs((w.ns.Upgrades.Way(place))) do
                check(place == slot or not Name(its.id):find("Insignia", 1, true),
                    ("%s, %s in %d: no insignia for %d"):format(case[1], Name(case[3]), slot, place))
            end
        end
        check(not Name(Next(w, 27 - slot) or 11815):find("Insignia", 1, true), "nor as the next one: " .. case[1] .. slot)
    end
end

-- A goal of one role is there in the others too, with where it is from.
do
    local w = Open({ class = "SHAMAN", total = 3000 })
    local sets = w.ns.HonorGear.Sets("SHAMAN")
    for _, set in ipairs(sets) do
        Char(w).set = set.role
        w.ns.Redraw()
        local id
        for _, row in ipairs(w.ns.Upgrades.List()) do if row.its.from then id = id or row.its.id end end
        check(id, "one from elsewhere: " .. set.role)
        w.ns.GearGoal.Set(id)
        for _, other in ipairs(sets) do
            Char(w).set = other.role
            w.ns.Redraw()
            check(Goal(w):find("^" .. id .. " | %S") ~= nil, ("%s's goal as %s: %s"):format(set.role, other.role, Goal(w)))
        end
    end
end

-- One of the last rank's weapons in his bags: no other of them, which gives the same, is a step up.
do
    local w = Open({ class = "WARRIOR", total = 24750, limit = 14, honor = 25000, worn = { [16] = 19550 }, bags = { 272600 } })
    for _, slot in ipairs({ 16, 17 }) do
        local list, many = w.ns.Upgrades.Way(slot), 0
        for _, its in ipairs(list) do
            if its.key == "rank" then
                many = many + 1
                same(its.id, 272600, "the one he has stands for them, in place " .. slot)
            end
        end
        same(many, 1, "one of them, in place " .. slot)
        local id = Next(w, slot)
        check(id and id ~= 272600 and not (Name(id):find("High Warlord", 1, true)), "none of them as the next one: " .. tostring(id))
    end
end

------------------------------------------------------------------ the vendors' prices

do
    local w = Open({ items = { [20558] = 30 }, goods = {
        { 272480, { "currency", 1792, 8000 }, { "item", 20560, 12 } }, { 275241, { "currency", 1792, 2000 } },
        { 272592, { "currency", 1792, 11111 }, { "item", 274895, 9 } }, { 274444, { "item", 20558, 40 } },
        { 18834, { "currency", 1792, 77 } }, { 272578, { "currency", 1792, 4000 }, { "currency", 1792, 500 }, { "item", 29024, 3 } } } })
    -- What a piece takes, in its tooltip among all that honor buys, and in its row there.
    local function Price(id)
        if not Here(w).honor then Bought(w) end
        local list = {}
        for part in (To(w, id).tip .. " / "):gmatch("(.-) / ") do
            if part:find("^Honor = ") or part:find(" marks = ") or part:find("^Rank = ") then list[#list + 1] = part end
        end
        return table.concat(list, ", ")
    end
    local function Asks(id)
        if not Here(w).honor then Bought(w) end
        local its = To(w, id)
        return its and its.from or "not there"
    end
    local FIRST = "Honor = 8,177 of 9,000, Alterac Valley marks = 0 of 15"
    same(Price(272480), FIRST, "as they were on the first day")
    w.fire("GET_ITEM_INFO_RECEIVED", 14530, true)
    w.pass(0.1)
    same(Price(272480), FIRST, "as long as he is at none")
    w.trade(true)
    same(Price(272480) .. "; " .. Price(272507), "Honor = 8,177 of 8,000, Alterac Valley marks = 0 of 12; Honor = 8,177 of 10,000, "
        .. "Alterac Valley marks = 0 of 12, Rank = 6 of 13",
        "as the vendor has them, the rank as ever")
    same(Asks(272600) .. "; " .. Asks(272598), "Rank 14?, marks of Darkspear 9?, honor 11,111?; Rank 14?, marks of Darkspear 9?, honor 11,111?",
        "the weapons' by the first of them")
    same(Asks(274444), "honor 5,250", "one that takes no honor is another vendor's")
    same(Asks(272589), "honor 4,500", "two sums of honor are one; marks it does not know are left out")
    local kept = {}
    for id in pairs(Char(w).prices) do kept[#kept + 1] = id end
    table.sort(kept)
    same(table.concat(kept, " "), "272480 272578 272592 275241", "only those of this page are kept")
    same(Asks(272999), "not there", "no necklace told of")

    -- The necklaces: learned at the vendor, with their price.
    local Calls = w.env.C_Item
    local Instant, Icon = Calls.GetItemInfoInstant, Calls.GetItemIconByID
    local function IsNeck(id) return id and id >= 272990 and id <= 272999 end
    for id = 272990, 272999 do check(THINGS.items[id] == nil, "a number no other has") end
    function Calls.GetItemInfoInstant(id) if IsNeck(id) then return id, "Armor", "Misc", "INVTYPE_NECK", 133294, 4, 0 end return Instant(id) end
    function Calls.GetItemIconByID(id) if IsNeck(id) then return 133294 end return Icon(id) end
    w.game.goods = { { 272999, { "currency", 1792, 7500 }, { "item", 274895, 10 } } }
    w.trade(true)
    -- Those between the sets and the weapons.
    local function Few() return Bought(w):match(" (272578.-) 272592") end
    same(Few(), "272578! 272589! 272999 274444!", "the necklace, between the cloaks and the trinket")
    same(Asks(272999), "marks of Darkspear 10?, honor 7,500", "what it takes")
    same(Stands(w, "with a necklace"), "", "nothing cut, and room for it")
    w.game.goods = {}
    for i, id in ipairs({ 272995, 272998, 272991, 272993 }) do w.game.goods[i] = { id, { "currency", 1792, 7600 } } end
    w.fire("MERCHANT_UPDATE")
    w.pass(0.1)
    same(Few(), "272578! 272589! 272991! 272993! 272995! 272998! 272999! 274444!", "more of them in their order")
    -- A vendor with nothing for honor leaves them as they were.
    w.game.goods = { { 272480, { "item", 20560, 1 } } }
    w.trade(true)
    same(Char(w).prices[272480].honor, 8000, "kept")

    -- A price the game has yet to ask for a part of is kept once it is all there.
    for _, late in ipairs({ true, "all" }) do
        local its = { "item", 20560, 12, late = late }
        w = Open({ goods = { { 272480, { "currency", 1792, 8000 }, its } } })
        w.trade(true)
        same(Price(272480), FIRST, "not without its marks")
        its.late = nil
        w.fire("GET_ITEM_INFO_RECEIVED", 20560, true)
        w.pass(0.1)
        same(Price(272480), "Honor = 8,177 of 8,000, Alterac Valley marks = 0 of 12", "with them")
    end
    -- Nor where the game counts fewer parts than it shows.
    w = Open({ goods = { { 272480, { "currency", 1792, 8000 }, { "item", 20560, 12, late = true } } } })
    for _, many in ipairs({ 1, 0, false }) do
        w.env.GetMerchantItemCostInfo = function() return many or nil end
        w.trade(true)
        same(Price(272480), FIRST, "a part seen, though not counted: " .. tostring(many))
    end
    -- The Alliance's, and what the other classes wear: kept as well; a set's epic piece, which no one sells, is not.
    w = Open({ faction = "Alliance", goods = { { 272738, { "currency", 1792, 1 } }, { 272737, { "currency", 1792, 2 } },
        { 272698, { "currency", 1792, 3 } }, { 272699, { "currency", 1792, 4 } }, { 274445, { "currency", 1792, 5 } },
        { 272839, { "currency", 1792, 6 } }, { 272787, { "currency", 1792, 7 } } } })
    w.trade(true)
    local told = {}
    for id, its in pairs(Char(w).prices) do told[#told + 1] = id .. " " .. its.honor end
    table.sort(told)
    same(table.concat(told, ", "), "272698 3, 272699 4, 272737 2, 272738 1, 272839 6, 274445 5", "each of them that is sold for honor")

    -- A quartermaster's price in gold: about what the game says he would give for it until one was there, then his own.
    local REP = { [729] = { 42500, 8, 42000, 42999 }, [2798] = { 22000, 7, 21000, 42000 } }
    w = Open({ gold = 0, reputation = REP, goods = { { 19103, gold = 288000 }, { 19099, gold = 4000 }, { 19106, gold = 5000 }, { 14530,
        gold = 7000 },
        { 19325, gold = 900000 } } })
    -- It is told of what he is after, as he has none.
    local function Gold(id)
        w.ns.GearGoal.Set(id)
        w.ns.Redraw()
        return Goal(w):match("([%d,]+)g")
    end
    same(Gold(19103) .. "; " .. Gold(19325) .. "; " .. Gold(272079), "32; 76; 37",
        "five times what he gives, four times for an old ring")
    w.trade(true)
    same(Gold(19103) .. "; " .. Gold(19099) .. "; " .. Gold(19325), "29; 1; 90",
        "as he has them, to the nearest whole one, one at least")
    same(tostring(Char(w).prices[14530]), "nil", "not of any other thing")
    w.game.goods = { { 19103, { "item", 20560, 3 } } }
    w.trade(true)
    same(Gold(19103), "29", "one he would give for marks alone has no price in gold by that")
    -- He can buy it with the last of it, not before.
    w.ns.GearGoal.Set(nil)
    for gold, near in pairs({ [28] = 2, [29] = 1 }) do
        w.game.gold = gold
        w.ns.GearSlots.Open(19103)
        same(To(w, 19103).tip:match("Gold = [^/]+") .. w.ns.Upgrades.Near(w.ns.Upgrades.Find(19103)), "Gold = " .. gold .. " of 29g " .. near,
            "with so much of it")
    end
    w.game.gold = 0
    w = w.again().ready()
    w.ns.Toggle()
    Seen(w).Click("Gear")
    same(Gold(19103), "29", "kept")
    -- What is held in the left hand is an old ring's kind, a shield is not.
    local Info = w.env.C_Item.GetItemInfo
    w.env.C_Item.GetItemInfo = function(id)
        local its = table.pack(Info(id))
        its[11] = 50000
        return table.unpack(its, 1, its.n)
    end
    same(w.ns.Character.Gold(19311) .. " " .. w.ns.Character.Gold(19321) .. " " .. w.ns.Character.Gold(272087), "20 25 25",
        "a tome, a shield, a new tome")
    -- What a machine's reckoning leaves over of two that are alike is no difference.
    local DPS = { [19103] = 0.3, [19099] = 0.1, [19104] = 0.2 }
    w.env.C_Item.GetItemStats = function(link) return { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = DPS[tonumber(link:match("item:(%d+)"))] or 0 } end
    same(#w.ns.ItemValues.Compare({ { id = 19103 } }, { { id = 19099 }, { id = 19104 } }), 0, "0.3 against 0.1 and 0.2")
end

-- What is still to get of a set, in its tooltip: gone with the last piece of it, and there again should he lack one.
do
    local w = Open({ bags = {} })
    local set = w.ns.HonorGear.Sets("WARRIOR")[1]
    check(Rest(w) ~= nil, "much still to get")
    for i, its in ipairs(set) do w.game.bags[i] = its.epic end
    Told(w)
    check(Rest(w) == nil and Under(w):find("^8 of 8 epic set"), "nothing more: " .. Under(w))
    w.game.bags[8] = 14530
    Told(w)
    check(Rest(w) ~= nil and Under(w):find("^7 of 8 epic set"), "one is gone: " .. Under(w))
end

-- The first day: all of it is told, with nothing of his.
do
    local w = Scenes.empty(addonDir, {})
    w.ns.Toggle()
    Seen(w).Click("Gear")
    same(Rest(w), "For the missing pieces / Honor = 0 of 59,200 / Alterac Valley marks = 0 of 15 / Arathi Basin marks = 0 of 35 / "
        .. "Warsong Gulch marks = 0 of 35 / Darkspear Islands marks = 0 of 10", "all of the rare set")
    same(Under(w), "Rare set / 0", "nothing of his to spend")
    same(Stands(w, "the first day"), "", "nothing cut")
end

if failed > 0 then
    print(("pvp gear: %d of %d FAILED"):format(failed, count))
    os.exit(1)
end
print(("pvp gear: ok (%d checks)"):format(count))
