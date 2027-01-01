-- menu.lua

dofile(ModPath .. "lua/core.lua")

local function es_espanol()
    local blt_lang = BLT.Localization:get_language()
    if blt_lang and blt_lang.language == "es" then
        return true
    end
    return SystemInfo:language():key() == Idstring("spanish"):key()
end

Hooks:Add("LocalizationManagerPostInit", "CustomCrosshairsPD2_Localization", function(loc)
    loc:load_localization_file(CustomCrosshairs.mod_path .. "loc/english.json")

    if es_espanol() then
        loc:load_localization_file(CustomCrosshairs.mod_path .. "loc/spanish.json")
    end
end)

local toggle_menu_state = MenuManager.toggle_menu_state

function MenuManager:toggle_menu_state(...)
    if CustomCrosshairs.ui then
        CustomCrosshairs:close_menu()
        return
    end
    return toggle_menu_state(self, ...)
end

Hooks:Add("MenuManagerInitialize", "CustomCrosshairsPD2_Menu", function()
    local bind = BLT.Keybinds and BLT.Keybinds:get_keybind("custom_crosshairs_pd2_menu")

    if bind and not bind:HasKey() then
        bind:SetKey("f9")
    end

    MenuCallbackHandler.custom_crosshairs_pd2_library = function()
        CustomCrosshairs:open_menu()
    end

    MenuCallbackHandler.custom_crosshairs_pd2_toggle = function(self, item)
        CustomCrosshairs:change("enabled", item:value() == "on")
    end

    MenuCallbackHandler.custom_crosshairs_pd2_color = function(self, item)
        CustomCrosshairs:change("color", item:value())
    end

    for _, key in ipairs({ "size", "thickness", "red", "green", "blue" }) do
        MenuCallbackHandler["custom_crosshairs_pd2_" .. key] = function(self, item)
            CustomCrosshairs:change(key, item:value())
            item:set_value(CustomCrosshairs.settings[key])
        end
    end

    MenuHelper:LoadFromJsonFile(CustomCrosshairs.mod_path .. "menu/options.json", CustomCrosshairs, CustomCrosshairs.settings)
end)
