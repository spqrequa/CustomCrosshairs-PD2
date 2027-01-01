-- hudmanager.lua

dofile(ModPath .. "lua/core.lua")

local PANEL_NAME = "custom_crosshairs_pd2"
local GAP = 4

local VISIBLE_STATES = {
    standard = true,
    carry = true,
    bipod = true,
    player_turret = true,
    tased = true,
    bleed_out = true
}

local function should_show()
    if not CustomCrosshairs.settings.enabled then
        return false
    end

    local pm = managers.player
    if not pm or not VISIBLE_STATES[pm:current_state()] then
        return false
    end

    local unit = pm:player_unit()
    if not alive(unit) then
        return false
    end

    if not alive(unit:inventory():equipped_unit()) then
        return false
    end

    local st = unit:movement():current_state()
    if not st then
        return false
    end

    if st.in_steelsight and st:in_steelsight() then
        return false
    end

    local d = st._state_data or {}
    if (st._changing_weapon and st:_changing_weapon())
        or (st._is_meleeing and st:_is_meleeing())
        or (st._interacting and st:_interacting())
        or (st._is_throwing_grenade and st:_is_throwing_grenade())
        or d.throwing_projectile
        or d.projectile_expire_t
        or st._use_item_expire_t then
        return false
    end

    return true
end

local function create_image(parent, index)
    local native = CustomCrosshairs:image_size(index)
    local size = native * (native >= 128 and 0.5 or 1) * CustomCrosshairs.settings.size / 8

    local panel = parent:panel({
        name = PANEL_NAME,
        w = size,
        h = size,
        layer = 0,
        visible = false
    })

    panel:bitmap({
        texture = CustomCrosshairs:texture(index),
        color = CustomCrosshairs:tint(index),
        w = size,
        h = size
    })

    return panel
end

local function create_crosshair(parent)
    local viejo = parent:child(PANEL_NAME)
    if viejo then
        parent:remove(viejo)
    end

    if CustomCrosshairs.settings.crosshair > 0 then
        return create_image(parent, CustomCrosshairs.settings.crosshair)
    end

    local largo = CustomCrosshairs.settings.size
    local grosor = CustomCrosshairs.settings.thickness
    local color = Color(CustomCrosshairs:get_rgb())

    local size = (GAP + largo) * 2
    local panel = parent:panel({
        name = PANEL_NAME,
        w = size,
        h = size,
        layer = 0,
        visible = false
    })

    local mid = size / 2
    local off = mid - grosor / 2

    local lineas = {
        { x = off, y = 0, w = grosor, h = largo },
        { x = off, y = mid + GAP, w = grosor, h = largo },
        { x = 0, y = off, w = largo, h = grosor },
        { x = mid + GAP, y = off, w = largo, h = grosor }
    }

    for _, l in ipairs(lineas) do
        l.color = color
        panel:rect(l)
    end

    return panel
end

function CustomCrosshairs:refresh()
    self:check_menu_state()

    local panel = self.panel
    if not panel or not alive(panel) then
        return
    end

    local parent = panel:parent()
    panel:set_center(parent:w() / 2, parent:h() / 2)
    panel:set_visible(should_show())
end

function CustomCrosshairs:rebuild()
    if not self.parent or not alive(self.parent) then
        return
    end

    local ok, err = pcall(function()
        self.panel = create_crosshair(self.parent)
        self:refresh()
    end)

    if not ok then
        log("[Dynamic Crosshairs] Error al dibujar la mira: " .. tostring(err))
    end
end

Hooks:PostHook(HUDManager, "_setup_player_info_hud_pd2", "CustomCrosshairsPD2_Setup", function(self)
    local ok, err = pcall(function()
        local hud = self:script(PlayerBase.PLAYER_INFO_HUD_PD2)

        CustomCrosshairs.parent = hud.panel
        CustomCrosshairs:rebuild()

        self:add_updator("CustomCrosshairsPD2_Update", function()
            CustomCrosshairs:refresh()
        end)
    end)

    if not ok then
        log("[Dynamic Crosshairs] Fallo al montar el HUD: " .. tostring(err))
    end
end)
