-- Dynamic Crosshairs by spqrequa.
-- Adds the options menu under Options > Mod Options.

dofile(ModPath .. "lua/core.lua")

-- The game itself (not only SuperBLT) can be set to Spanish.
local function is_spanish()
	local blt_language = BLT.Localization:get_language()

	if blt_language and blt_language.language == "es" then
		return true
	end

	return SystemInfo:language():key() == Idstring("spanish"):key()
end

-- Load our texts. English first, so there is always a fallback.
Hooks:Add("LocalizationManagerPostInit", "CustomCrosshairsPD2_Localization", function(loc)
	loc:load_localization_file(CustomCrosshairs.mod_path .. "loc/english.json")

	if is_spanish() then
		loc:load_localization_file(CustomCrosshairs.mod_path .. "loc/spanish.json")
	end
end)

-- While the library is open, Esc closes it instead of opening the pause menu.
local toggle_menu_state = MenuManager.toggle_menu_state

function MenuManager:toggle_menu_state(...)
	if CustomCrosshairs.ui then
		CustomCrosshairs:close_menu()
		return
	end

	return toggle_menu_state(self, ...)
end

Hooks:Add("MenuManagerInitialize", "CustomCrosshairsPD2_Menu", function()
	-- F9 is the default key. It can be changed in Options > Mod Keybinds.
	local bind = BLT.Keybinds and BLT.Keybinds:get_keybind("custom_crosshairs_pd2_menu")

	if bind and not bind:HasKey() then
		bind:SetKey("f9")
	end

	MenuCallbackHandler.custom_crosshairs_pd2_library = function()
		CustomCrosshairs:open_menu()
	end

	-- Checkbox: its value is the text "on" or "off".
	MenuCallbackHandler.custom_crosshairs_pd2_toggle = function(self, item)
		CustomCrosshairs:change("enabled", item:value() == "on")
	end

	-- Color list: its value is the position of the chosen color.
	MenuCallbackHandler.custom_crosshairs_pd2_color = function(self, item)
		CustomCrosshairs:change("color", item:value())
	end

	-- Sliders: all work the same way.
	for _, key in ipairs({ "size", "thickness", "red", "green", "blue" }) do
		MenuCallbackHandler["custom_crosshairs_pd2_" .. key] = function(self, item)
			CustomCrosshairs:change(key, item:value())

			-- Show the rounded number that was actually saved.
			item:set_value(CustomCrosshairs.settings[key])
		end
	end

	MenuHelper:LoadFromJsonFile(CustomCrosshairs.mod_path .. "menu/options.json", CustomCrosshairs, CustomCrosshairs.settings)
end)
