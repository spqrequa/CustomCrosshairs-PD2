-- Dynamic Crosshairs by spqrequa.
-- Shared data and settings. Loaded by hudmanager.lua, menu.lua and keybind.lua.

-- This file can be requested more than once, so only set things up the first time.
if CustomCrosshairs then
	return
end

CustomCrosshairs = {
	-- ModPath and SavePath are provided by SuperBLT while our hook files run.
	mod_path = ModPath,
	save_file = SavePath .. "custom_crosshairs_pd2.json",

	-- Default values, used until the player changes something.
	settings = {
		enabled = true,
		crosshair = 0, -- 0 = classic lines, 1 to 229 = image from assets/
		color = 2, -- position in the color list below (2 = green)
		red = 255, -- custom color, only used when color = 6
		green = 0,
		blue = 255,
		size = 8, -- length of each line
		thickness = 2 -- width of each line
	},

	-- Allowed range of every number. Keep in sync with menu/options.json.
	limits = {
		crosshair = { 0, 229 },
		color = { 1, 6 },
		red = { 0, 255 },
		green = { 0, 255 },
		blue = { 0, 255 },
		size = { 2, 30 },
		thickness = { 1, 8 }
	},

	-- Same order as the "items" of the color option in menu/options.json.
	-- Each entry is { red, green, blue } from 0 to 1.
	presets = {
		{ 1, 0, 0 }, -- 1 red
		{ 0, 1, 0 }, -- 2 green
		{ 0, 0, 1 }, -- 3 blue
		{ 1, 1, 1 }, -- 4 white
		{ 1, 1, 0 } -- 5 yellow
		-- 6 custom (RGB sliders)
	},

	image_count = 229,

	-- Images after this one are white (Kenney) and take the chosen color.
	original_count = 29,

	-- Pixel size of the images that are not 256x256.
	image_sizes = { [26] = 28, [27] = 28, [28] = 16, [29] = 52 }
}

-- Store a setting after checking it. Returns true only if the value changed.
function CustomCrosshairs:set(key, value)
	local current = self.settings[key]

	if current == nil or type(value) ~= type(current) then
		return false
	end

	local limit = self.limits[key]

	if limit then
		-- Sliders can give decimals, so round and keep inside the range.
		value = math.floor(value + 0.5)
		value = math.max(limit[1], math.min(limit[2], value))
	end

	if value == current then
		return false
	end

	self.settings[key] = value
	return true
end

-- Returns red, green, blue (0 to 1) of the selected color.
function CustomCrosshairs:get_rgb()
	local preset = self.presets[self.settings.color]

	if preset then
		return preset[1], preset[2], preset[3]
	end

	local s = self.settings
	return s.red / 255, s.green / 255, s.blue / 255
end

function CustomCrosshairs:image_size(index)
	return self.image_sizes[index] or (index > self.original_count and 128 or 256)
end

-- Color to multiply an image by. The original images keep their own colors.
function CustomCrosshairs:tint(index)
	if index > self.original_count then
		return Color(self:get_rgb())
	end

	return Color.white
end

-- Path under which an image is known to the game.
function CustomCrosshairs:texture(index)
	return string.format("guis/textures/custom_crosshairs_pd2/mira_%02d", index)
end

-- Add our images to the game's file database (SuperBLT asset manager).
function CustomCrosshairs:register_textures()
	for i = 1, self.image_count do
		local file = self.mod_path .. string.format("assets/mira_%02d.texture", i)

		if io.file_is_readable(file) then
			BLT.AssetManager:CreateEntry(Idstring(self:texture(i)), Idstring("texture"), file)
		else
			log("[Dynamic Crosshairs] Missing file: " .. file)
		end
	end
end

-- Change a setting, then save and redraw, but only if the value is really different.
function CustomCrosshairs:change(key, value)
	if not self:set(key, value) then
		return
	end

	self:save()

	-- rebuild() only exists once the in-game HUD code is loaded.
	if self.rebuild then
		self:rebuild()
	end
end

-- Read the saved settings. A missing or damaged file keeps the defaults.
function CustomCrosshairs:load()
	if not io.file_is_readable(self.save_file) then
		return
	end

	local ok, data = pcall(io.load_as_json, self.save_file)

	if not ok or type(data) ~= "table" then
		log("[Dynamic Crosshairs] Could not read settings, using defaults")
		return
	end

	-- set() ignores unknown keys and wrong types.
	for key, value in pairs(data) do
		self:set(key, value)
	end
end

function CustomCrosshairs:save()
	if not io.save_as_json(self.settings, self.save_file) then
		log("[Dynamic Crosshairs] Could not save settings")
	end
end

CustomCrosshairs:load()
CustomCrosshairs:register_textures()
dofile(ModPath .. "lua/library.lua")
