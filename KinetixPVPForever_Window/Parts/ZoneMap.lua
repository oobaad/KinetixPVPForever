local _, ns = ...
if not ns.NAME then return end

-- A zone's map, as small as there is room for: its art in the game's own tiles, over that what he has explored of it, and
-- a dot for each kill and each death there (WorldPvp.lua), the kills green, the deaths red.

local ZoneMap = {}
ns.ZoneMap = ZoneMap
local W, Game, Look = ns.W, ns.Game, ns.Look
local TILE = 256                                    -- the pieces of what is explored are cut so large
local LEAST = 16                                    -- the smallest file one of them has at its end
local DOT, RING, MOST = 4.5, 6, 400                 -- how far a dot reaches, and the dark around it; so many at the most
local SPOT = 1.7                                    -- a spot is so much larger

-- The art of a map: how large it is, its tiles and what is explored of it; nil where the game has none.
local function Art(map)
    local Ask = Game.Ask
    local layers = map and Ask(C_Map and C_Map.GetMapArtLayers, map)
    local layer = type(layers) == "table" and layers[1]
    local files = type(layer) == "table" and Ask(C_Map.GetMapArtLayerTextures, map, 1)
    if type(files) ~= "table" or not files[1] then return nil end
    local parts = Ask(C_MapExplorationInfo and C_MapExplorationInfo.GetExploredMapTextures, map)
    return { wide = layer.layerWidth, high = layer.layerHeight, tileWide = layer.tileWidth, tileHigh = layer.tileHeight,
        files = files, parts = type(parts) == "table" and parts or ns.EMPTY }
end

-- The file a rest of so many dots is kept in: 16, 32, 64, 128 or 256 of them.
local function File(rest)
    local size = LEAST
    while size < rest do size = size * 2 end
    return size
end

-- On a piece of the window. Can(map): whether there is a map of it. Put(map, dots, x, y, wide, Tip): its left, its top, how
-- wide it is; dots: { x, y (shares of its width and height), death, spot (a place
-- to go to, in gold) } each. How high it is then. Hide().
function ZoneMap.New(parent)
    local room = CreateFrame("Frame", nil, parent)
    local chart, tiles = { room = room }, { {}, {} }                  -- the art, and over it what is explored
    local dots = { {}, {} }                         -- of the kills; and over them of the deaths, and a spot
    local rim, Told, shown = Look.Rim(room, "OVERLAY", Look.BRONZE), nil, nil
    Look.Tip(room, function() return Told and Told() end)
    room:Hide()

    -- A piece of the art: its file, where on the map it begins and how large it is there, and how much of the file that is.
    local function Tile(level, i, file, x, y, wide, high, across, down, scale)
        local tile = tiles[level][i] or Look.Picture(room, nil, "BACKGROUND", level)
        tiles[level][i] = tile
        Look.Show(tile, file)
        tile:SetTexCoord(0, wide / across, 0, high / down)
        Look.Place(tile, x * scale, y * scale, wide * scale, high * scale)
        tile:Show()
    end
    local function Dot(over, i)
        local dot = dots[over][i]
        if not dot then
            dot = { ring = Look.Flat(room, "ARTWORK", 2 * over - 2, Look.BLACK, 0.8),
                its = Look.Flat(room, "ARTWORK", 2 * over - 1, Look.WHITE) }
            Look.Round(dot.ring)
            Look.Round(dot.its)
            dots[over][i] = dot
        end
        return dot
    end

    function chart.Can(map) return Art(map) ~= nil end
    function chart.Put(map, list, x, y, wide, Tip)
        local art, many = Art(map), { 0, 0 }
        room:SetShown(art ~= nil)
        if not art then return nil end
        Told, shown = Tip, map
        local scale = wide / art.wide
        local high = art.high * scale
        Look.Place(room, x, y, wide, high)
        local across = math.ceil(art.wide / art.tileWide)
        for i, file in ipairs(art.files) do
            local left, top = (i - 1) % across * art.tileWide, math.floor((i - 1) / across) * art.tileHigh
            local long, tall = math.min(art.tileWide, art.wide - left), math.min(art.tileHigh, art.high - top)
            if long > 0 and tall > 0 then
                many[1] = many[1] + 1
                Tile(1, many[1], file, left, top, long, tall, art.tileWide, art.tileHigh, scale)
            end
        end
        for _, part in ipairs(art.parts) do
            local columns, lines = math.ceil(part.textureWidth / TILE), math.ceil(part.textureHeight / TILE)
            for i, file in ipairs(part.fileDataIDs or ns.EMPTY) do
                local left, top = (i - 1) % columns, math.floor((i - 1) / columns)
                if top < lines then
                    local long = math.min(TILE, part.textureWidth - left * TILE)
                    local tall = math.min(TILE, part.textureHeight - top * TILE)
                    many[2] = many[2] + 1
                    Tile(2, many[2], file, part.offsetX + left * TILE, part.offsetY + top * TILE, long, tall, File(long),
                        File(tall), scale)
                end
            end
        end
        for level = 1, 2 do
            for i = many[level] + 1, #tiles[level] do tiles[level][i]:Hide() end
        end
        -- Of more than there is room for the last ones.
        many = { 0, 0 }
        for i = math.max(1, #list - MOST + 1), #list do
            local its = list[i]
            local over, size = (its.death or its.spot) and 2 or 1, its.spot and SPOT or 1
            many[over] = many[over] + 1
            local dot = Dot(over, many[over])
            Look.Around(dot.ring, its.x * wide, its.y * high, RING * size)
            Look.Around(dot.its, its.x * wide, its.y * high, DOT * size)
            Look.Tint(dot.its, its.spot and Look.BRIGHT or its.death and Look.RED or Look.GREEN)
            dot.ring:Show()
            dot.its:Show()
        end
        for over, some in ipairs(dots) do
            for i = many[over] + 1, #some do
                some[i].ring:Hide()
                some[i].its:Hide()
            end
        end
        rim.Put(wide, high, 0.8)
        return high
    end
    function chart.Hide() room:Hide() end
    -- Its pieces and which map it is, for the tests.
    function chart.Parts() return { room = room, tiles = tiles, dots = dots, map = shown } end
    return chart
end

-- What the dots are, for its tooltip: so many kills, so many deaths.
function ZoneMap.Tell(name, kills, deaths)
    local lines = { name }
    if kills > 0 then lines[2] = { W.CAREER.kills, ns.Thousands(kills), tone = Look.GREEN } end
    if deaths > 0 then lines[#lines + 1] = { W.CAREER.deaths, ns.Thousands(deaths), tone = Look.RED } end
    return lines
end
