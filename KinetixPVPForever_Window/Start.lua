local _, ns = ...

-- The first of the window's files. All of them work on the addon's own table, as if both folders were one: what they ask of
-- ns is found there, and what they put into it goes there. How and when this folder is loaded is in Loader.lua.
-- Updated while he plays, the addon is still the older version in the game's memory, while these files are read only now,
-- and are the newer one. The two are not made for each other: ns then stays empty, and each of the files that follow leaves
-- off at its second line. Loader.lua tells him that the interface has to be loaded anew.

local VERSION = "2.3.0"
local whole = KinetixPVPForever
if whole and whole.VERSION == VERSION then setmetatable(ns, { __index = whole, __newindex = whole }) end
