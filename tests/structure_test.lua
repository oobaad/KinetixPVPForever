-- How the addon is put together, looked at file by file: whoever adds something and forgets a part of it is told here what is
-- missing, in plain words. Its two folders and their .toc files; the order the files are read in; what each says it is for;
-- that nothing asks for a word or a function there is none of, and that the part that is always on gets by without the
-- window; that every page has its words and its switch; and that the prices of all the gear for honor or gold are kept.
-- usage (from the project's folder): lua tests/structure_test.lua KinetixPVPForever [stop]
local addonDir = arg[1] or "KinetixPVPForever"
local World = dofile("tests/madeup_game.lua")
local NAME, WINDOW = "KinetixPVPForever", "KinetixPVPForever_Window"
local DIRS = { [NAME] = addonDir, [WINDOW] = addonDir .. "_Window" }

local count, failed = 0, 0
local function check(ok, what)
    count = count + 1
    if not ok then
        failed = failed + 1
        if failed < 60 then print("FAIL " .. what) end
        if arg[2] == "stop" then os.exit(1) end
    end
end
local function same(got, want, what)
    check(got == want, ("%s: it is [%s], and should be [%s]"):format(what, tostring(got), tostring(want)))
end
local function Read(path)
    local file = io.open(path, "rb")
    if not file then return nil end
    local text = file:read("a")
    file:close()
    return (text:gsub("\r", ""))
end

------------------------------------------------------------------ the two folders

local files, says = {}, {}                          -- by the folder: { name, text } each in their order; what its .toc says
local there = {}                                    -- the files' names, without their folders
for name, dir in pairs(DIRS) do
    local toc, seen = assert(Read(dir .. "/" .. name .. ".toc"), "no " .. name .. ".toc"), {}
    files[name], says[name] = {}, {}
    for line in toc:gmatch("[^\n]+") do
        local what, value = line:match("^## ([%w%-]+):%s*(.-)%s*$")
        if what then
            says[name][what] = value
        elseif line:sub(1, 1) ~= "#" then
            local path = line:gsub("\\", "/")
            local text = Read(dir .. "/" .. path)
            check(text, name .. ".toc lists " .. path .. ", which is not there")
            check(not seen[path], name .. ".toc lists " .. path .. " twice")
            seen[path], there[path:match("[^/]+$")] = true, true
            files[name][#files[name] + 1] = { name = path, text = text or "" }
        end
    end
end
-- And what lies in the folders and is in no list: the game does not read it.
for name, dir in pairs(DIRS) do
    local windows = package.config:sub(1, 1) == "\\"
    local list = assert(io.popen(windows and ('dir /b /s /a-d "%s"'):format((dir:gsub("/", "\\"))) or ('find "%s" -type f'):format(dir)))
    local own, many = dir:gsub("\\", "/"):gsub("/+$", ""):match("[^/]+$"), 0
    for line in list:lines() do
        -- (The one gives whole paths, the other what it was asked for, with nothing before the folder's name.)
        local whole = "/" .. line:gsub("\\", "/"):gsub("%s+$", "")
        local path = whole:match("^.*/" .. own:gsub("%p", "%%%0") .. "/(.+%.lua)$")
        local known = not path
        for _, its in ipairs(files[name]) do known = known or its.name == path end
        check(known, ("%s is not listed in %s.toc, so the game does not read it"):format(path or line, name))
        many = many + (path and 1 or 0)
    end
    list:close()
    check(many >= #files[name], ("the files in %s: %d found, %d listed"):format(name, many, #files[name]))
end
-- The version stands in four places, as the game may have the one folder of another version than the other (Start.lua).
local version = says[NAME].Version
same(says[WINDOW].Version, version, "the version in " .. WINDOW .. ".toc")
same(Read(addonDir .. "/Core/Core.lua"):match('ns%.VERSION = "([^"]+)"'), version, "the version in Core/Core.lua")
same(Read(DIRS[WINDOW] .. "/Start.lua"):match('local VERSION = "([^"]+)"'), version, "the version in the window's Start.lua")
same(says[WINDOW].Interface, says[NAME].Interface, "the versions of the game in " .. WINDOW .. ".toc")
same(says[WINDOW].LoadOnDemand, "1", "the window is loaded on demand")
same(says[WINDOW].Dependencies, NAME, "the window needs the addon")
same(files[WINDOW][1].name, "Start.lua", "the first of the window's files")

------------------------------------------------------------------ each file by itself

-- Its code alone: what is written in quotes, and every comment, is taken out, line by line as it was.
local function Code(text)
    local out, at = {}, 1
    while at <= #text do
        local from = text:find("[%-\"'%[]", at)
        if not from then
            out[#out + 1] = text:sub(at)
            break
        end
        out[#out + 1] = text:sub(at, from - 1)
        local two, to = text:sub(from, from + 1), from
        if two == "--" then
            local level = text:match("^%[(=*)%[", from + 2)
            to = level and select(2, text:find("]" .. level .. "]", from, true)) or (text:find("\n", from, true) or #text + 1) - 1
        elseif text:sub(from, from):find("[\"']") then
            to = from + 1
            while text:sub(to, to) ~= text:sub(from, from) do to = to + (text:sub(to, to) == "\\" and 2 or 1) end
        elseif text:match("^%[=*%[", from) then
            to = select(2, text:find("]" .. text:match("^%[(=*)%[", from) .. "]", from, true))
        else
            out[#out + 1] = text:sub(from, from)
        end
        -- What was there leaves its line ends, and a sign that something stood there.
        if text:sub(from, from) ~= "[" or to > from then out[#out + 1] = (two == "--" and "" or '""') .. text:sub(from, to):gsub("[^\n]", "") end
        at = to + 1
    end
    return table.concat(out)
end
for name, list in pairs(files) do
    for _, its in ipairs(list) do
        local lines = {}
        for line in (its.text .. "\n"):gmatch("(.-)\n") do
            lines[#lines + 1] = line
            if #lines == 6 then break end
        end
        check(lines[1]:find("^local [%w_]+, ns = %.%.%.$"), its.name .. " does not begin with: local _, ns = ...")
        if name == WINDOW and its.name ~= "Start.lua" then
            same(lines[2], "if not ns.NAME then return end", its.name .. ", its second line (why: Start.lua)")
        end
        check(table.concat(lines, "\n"):find("\n%-%- %u"), its.name .. " does not say at its top what it is for")
        its.code = Code(its.text)
        for number in its.text:gmatch("()\n") do if its.text:sub(number - 1, number - 1):find("[ \t]") then its.ends = true end end
        check(not its.ends, its.name .. " has a line that ends in a space")
        -- The other files it speaks of, so that nobody is sent to one that has another name by now.
        for file in its.text:gmatch("%f[%w_]([%u][%w_]*%.lua)") do
            check(there[file], ("%s speaks of %s, and there is no such file"):format(its.name, file))
        end
    end
end

-- A word is given once. All of them are in one table (ns.W): where a second file gives another word under the same name, the
-- first is gone, for the cards and the chat too, from the moment the window is loaded.
do
    local given = {}
    for _, name in ipairs({ NAME, WINDOW }) do
        for _, its in ipairs(files[name]) do
            if its.name:find("^Words/") then
                for line in (its.text .. "\n"):gmatch("(.-)\n") do
                    -- (Words.lua is one table of them; the others add to it, one by one or a few at once.)
                    local words = its.name == "Words/Words.lua" and line:match("^    ([%u][%u%d_]*) = ")
                        or line:match("^(W%.[W%u%d_%., ]*) = ") or ""
                    for word in (words .. ","):gsub("W%.", ""):gmatch("%f[^%z ]([%u%d_]+),") do
                        check(not given[word], ("%s gives the word %s, which %s has given already: take another name"):format(its.name,
                            word, given[word] or ""))
                        given[word] = given[word] or its.name
                    end
                end
            end
        end
    end
    check(given.HONOR and given.PAGES and given.SWITCHES, "the words were found")
end

------------------------------------------------------------------ what each asks for

-- The names a file gives to modules: local Game, Look = ns.Game, ns.Look; and local W = ns.W.
local function Names(code)
    local names = {}
    for left, right in code:gmatch("local ([%w_, \n]-) = ([^\n]*\n?[^\n]*)") do
        local gets = {}
        for word in left:gmatch("[%w_]+") do gets[#gets + 1] = word end
        local place = 0
        for part in (right .. ","):gmatch("%s*([^,]*),") do
            place = place + 1
            local key = part:match("^ns%.(%u[%w_]*)%s*$") or part:match("^ns%.(%u[%w_]*)\n")
            if key and gets[place] then names[gets[place]] = key end
        end
    end
    return names
end
-- What may be nothing while it is asked for: what is told of the player, and what a module keeps for a while.
local STATE = { char = true, db = true, new = true, Window = true }
-- Every member of a module, and every word, that a file names, and there is none of: "Look.Gold" each.
local function Missing(its, ns)
    local missing, names = {}, Names(its.code)
    local function Tell(what)
        if not missing[what] then missing[#missing + 1] = what end
        missing[what] = true
    end
    local function Look(module, member, called)
        local from = ns[module]
        if from == nil then
            Tell("ns." .. module)
        elseif type(from) == "table" and member and from[member] == nil and called then
            Tell(module .. "." .. member)
        end
    end
    -- What it writes into a module is its own to name.
    local writes = {}
    for name, member in its.code:gmatch("([%w_]+)%.([%w_]+)%s*=[^=]") do writes[name .. "." .. member] = true end
    for before, name, member, after in its.code:gmatch("([^%w_%.:])([%w_]+)%.([%w_]+)()") do
        local sign = its.code:match("^%s*(.)", after)
        if names[name] and before then
            Look(names[name], member, (names[name] == "W" or sign == "(" or member:find("^%u")) and not writes[name .. "." .. member])
        end
    end
    for module, after in its.code:gmatch("[^%w_]ns%.([%w_]+)()") do
        local member = its.code:match("^%.([%w_]+)", after)
        if not STATE[module] and not writes["ns." .. module] then
            Look(module, member, member and (module == "W" or member:find("^%u")) and not writes[module .. "." .. member])
        end
    end
    return missing
end
-- Each file is read as the game reads it, by a table that says what it lacked: what a later file of the list makes is not
-- there yet. Then each is asked whether all it names is there; those that are always on before the window's are read.
local env, ns = World(addonDir, { game = { level = 60 } }).env, {}
local function InOrder(name, where)
    for _, its in ipairs(files[name]) do
        local asked = {}
        local seen = setmetatable({}, { __newindex = ns, __index = function(_, key)
            if ns[key] == nil and not STATE[key] then asked[#asked + 1] = key end
            return ns[key]
        end })
        local chunk, why = load(its.text, "@" .. its.name, "t", env)
        local went = false
        if chunk then went, why = pcall(chunk, name, seen) end
        for _, key in ipairs(asked) do
            check(false, ("%s asks for ns.%s as it is read, but the file that makes it comes later in %s.toc, or there is none"):format(
                its.name, key, name))
        end
        check(went, "it broke off as it was read: " .. tostring(why))
    end
    for _, its in ipairs(files[name]) do
        for _, what in ipairs(Missing(its, ns)) do check(false, ("%s asks for %s, and there is none of it%s"):format(its.name, what, where)) end
        count = count + 1
    end
end
InOrder(NAME, " while the window is not loaded; is it a slip of the pen, or does it belong in this folder?")
check(ns.Window == nil, "the window is not there as the game starts")
InOrder(WINDOW, "; is it a slip of the pen?")
check(ns.Window ~= nil, "the window is there once its files are read")

------------------------------------------------------------------ the pages, and the gear

-- With one of those wrong, the addon would not run, and there is nothing more to be said of it.
local function End()
    print(("pvp structure: %s"):format(failed == 0 and ("ok (%d checks)"):format(count) or ("%d of %d FAILED"):format(failed, count)))
    os.exit(failed == 0)
end
if failed > 0 then End() end
local w = World(addonDir, { game = { level = 60 } }):load():ready()
local own = w.own
w.ns.Toggle()

-- Every page of the register: what it must have, its words, and its switch (Pages/Pages.lua says what all of it is for).
local W, switches = own.W, {}
for _, group in ipairs(own.Switches.GROUPS) do
    for _, part in ipairs(group) do
        for _, key in ipairs(part) do switches[key] = group.key end
    end
end
local places, listed = {}, {}
for _, page in ipairs(own.Pages.List()) do
    local name = ("the page %q"):format(tostring(page.key))
    for _, what in ipairs(page.alone and { "Draw" } or { "Left", "Right" }) do
        check(type(page.page[what]) == "function", name .. " has no function " .. what .. " (Pages/Pages.lua says what it is for)")
    end
    for _, what in ipairs({ "Name", "Make", "Draw", "Show" }) do
        local kind = type(page.page[what])
        check(kind == "nil" or kind == "function", ("%s: %s is a function, or left out"):format(name, what))
    end
    check(page.side == nil or page.side == "pvp" or page.side == "pve", name .. ": side is \"pvp\", \"pve\" or left out")
    check(page.menu or page.under or page.alone, name .. " has no place in the menu: say under which page it is, by under = \"...\"")
    for _, side in ipairs({ "pvp", "pve" }) do
        if page.under and (page.side or side) == side then
            local over = own.Pages.Get(page.under, side)
            check(over and over.menu, ("%s is under %q, which has no word in the menu of that tab"):format(name, page.under))
        end
    end
    check(page.menu or page.alone or page.page.Name or W.PAGES[page.key], name .. " has no name for the way back to it: give it Name, or "
        .. "a word in Words/WordsPages.lua, PAGES")
    if page.keeps then
        check(own.Pages.Get(page.key, "pvp") and own.Pages.Get(page.key, "pve"), name .. " keeps something for its like in the other tab, "
            .. "which has none")
    end
    if page.menu then
        check(W.PAGES[page.key], name .. " has no word for the menu: Words/WordsPages.lua, PAGES")
        for _, side in ipairs({ "pvp", "pve" }) do
            if (page.side or side) == side then
                local tips = side == "pve" and "PVE_TIPS" or "PAGE_TIPS"
                check(W[tips][page.key], ("%s says nothing under the pointer: Words/%s, %s"):format(name, side == "pve" and "WordsPagesPve.lua"
                    or "WordsPages.lua", tips))
                local place = side .. page.menu
                check(not places[place], name .. " has the same place in the menu as another one")
                places[place] = true
            end
        end
        local switch = "page:" .. page.key
        listed[switch] = true
        if page.stays then
            check(not switches[switch], name .. " stays in the menu, and needs no switch")
        else
            same(switches[switch], "pages", name .. ": its switch \"" .. switch .. "\" in Core/Switches.lua, group \"pages\"; the group")
        end
    end
end
-- Every switch: its words on the page Settings. A battleground has its own name, the version its number.
for key in pairs(switches) do
    if not key:find("^bg:") and key ~= "version" then
        check((W.SWITCHES[key] or {})[1], ("the switch %q has no words: Words/WordsSettings.lua, SWITCHES"):format(key))
    end
    -- One about dungeons and raids alone, or about battlegrounds alone, stands on the page Settings of that tab only.
    local half = (W.SWITCHES[key] or {}).half
    check(half == nil or half == "pvp" or half == "pve", ("the switch %q: half is \"pvp\", \"pve\" or left out"):format(key))
    local page = key:match("^page:(%a+)$")
    if page and page ~= "pvp" and page ~= "pve" then
        local both = own.Pages.Get(page, "pvp") and own.Pages.Get(page, "pve")
        same(half, not both and (own.Pages.Get(page, "pvp") and "pvp" or "pve") or nil, ("half of the switch %q, as its page is"):format(key))
    end
end
for key, group in pairs(switches) do
    if group == "pages" and key ~= "page:pvp" and key ~= "page:pve" then
        check(listed[key], "Core/Switches.lua has the switch " .. key .. ", but no page is called so")
    end
end

-- Every piece of gear that is sold for honor: its price is kept as he stands at the vendor (Log/Prices.lua). The epic ones of a
-- set are not sold: they are made of a blue one and a seal.
do
    local classes = { "WARRIOR", "ROGUE", "MAGE", "WARLOCK", "HUNTER", "PRIEST", "DRUID", "PALADIN", "SHAMAN" }
    for _, side in ipairs({ "Horde", "Alliance" }) do
        for _, class in ipairs(classes) do
            local his = World(addonDir, { game = { level = 60, faction = side, class = class } }):load():ready()
            his.ns.Toggle()
            local Gear, ids = his.own.HonorGear, {}
            for _, set in ipairs(Gear.Sets(class)) do
                for _, piece in ipairs(set) do
                    for _, key in ipairs({ "blue", "seal" }) do ids[#ids + 1] = piece[key] end
                end
            end
            for _, list in ipairs({ Gear.Others(), Gear.Arms(class) }) do
                for _, its in ipairs(list) do for _, id in ipairs(its.ids) do ids[#ids + 1] = id end end
            end
            check(#ids > 20, "gear for a " .. class)
            for _, id in ipairs(ids) do
                check(his.own.Prices.Kept(id), ("the price of the piece %d is not kept: Log/Prices.lua, HONOR"):format(id))
            end
        end
    end
end

End()
