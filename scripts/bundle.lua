-- Combines compiled dist/promises.lua and dist/main.lua into a single drop-in dist/bundle.lua.

local function read_all(path)
	local f, err = io.open(path, "rb")
	if not f then
		error("Failed to open " .. path .. ": " .. tostring(err))
	end
	local content = f:read("*a")
	f:close()
	return content
end

local promises_lua = read_all("dist/promises.lua")
local main_lua = read_all("dist/main.lua")

local bundled = table.concat({
	"-- Generated from MoonScript sources by scripts/bundle.lua",
	"package.preload[\"promises\"] = function(...)",
	promises_lua,
	"end",
	"",
	main_lua
}, "\n")

local out, err = io.open("dist/bundle.lua", "wb")
if not out then
	error("Failed to write dist/bundle.lua: " .. tostring(err))
end
out:write(bundled)
out:close()

print("Built dist/bundle.lua")
