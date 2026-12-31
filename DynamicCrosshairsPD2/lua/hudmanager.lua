-- Dynamic Crosshairs by spqrequa.
-- Draws the crosshair on the game HUD and decides when it is visible.

dofile(ModPath .. "lua/core.lua")

local PANEL_NAME = "custom_crosshairs_pd2"

local GAP = 4 -- empty space between the center and each line

-- Player states in which the player can fight.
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

	local player_manager = managers.player

	if not player_manager or not VISIBLE_STATES[player_manager:current_state()] then
		return false
	end

	local unit = player_manager:player_unit()

	if not alive(unit) then
		return false
	end

	-- A weapon must be equipped.
	if not alive(unit:inventory():equipped_unit()) then
		return false
	end

	local state = unit:movement():current_state()

	if not state then
		return false
	end

	-- Hide while aiming down sights.
	if state.in_steelsight and state:in_steelsight() then
		return false
	end

	-- Hide while the weapon is put away: switching, melee, throwing,
	-- interacting or deploying equipment.
	local data = state._state_data or {}

	if (state._changing_weapon and state:_changing_weapon())
		or (state._is_meleeing and state:_is_meleeing())
		or (state._interacting and state:_interacting())
		or (state._is_throwing_grenade and state:_is_throwing_grenade())
		or data.throwing_projectile
		or data.projectile_expire_t
		or state._use_item_expire_t then
		return false
	end

	return true
end

-- The selected image (Kenney ones are tinted). The size slider scales it (8 = default).
-- At the default, 256px images are drawn at half size and small ones at 1:1.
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

-- Draw the selected crosshair: an image, or the classic four lines.
local function create_crosshair(parent)
	local old = parent:child(PANEL_NAME)

	if old then
		parent:remove(old)
	end

	if CustomCrosshairs.settings.crosshair > 0 then
		return create_image(parent, CustomCrosshairs.settings.crosshair)
	end

	local length = CustomCrosshairs.settings.size
	local thickness = CustomCrosshairs.settings.thickness
	local color = Color(CustomCrosshairs:get_rgb())

	local size = (GAP + length) * 2
	local panel = parent:panel({
		name = PANEL_NAME,
		w = size,
		h = size,
		layer = 0,
		visible = false
	})
	local middle = size / 2
	local offset = middle - thickness / 2
	local lines = {
		{ x = offset, y = 0, w = thickness, h = length }, -- top
		{ x = offset, y = middle + GAP, w = thickness, h = length }, -- bottom
		{ x = 0, y = offset, w = length, h = thickness }, -- left
		{ x = middle + GAP, y = offset, w = length, h = thickness } -- right
	}

	for _, line in ipairs(lines) do
		line.color = color
		panel:rect(line)
	end

	return panel
end

-- Cheap check: keeps the crosshair centered and shows or hides it.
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

-- Redraws the crosshair. Called only when the HUD is built or a setting changes.
function CustomCrosshairs:rebuild()
	-- There is no HUD in the main menu; the settings apply in the next heist.
	if not self.parent or not alive(self.parent) then
		return
	end

	-- If anything fails, write it to the log instead of crashing the game.
	local ok, err = pcall(function()
		self.panel = create_crosshair(self.parent)
		self:refresh()
	end)

	if not ok then
		log("[Dynamic Crosshairs] Could not draw the crosshair: " .. tostring(err))
	end
end

-- Runs right after the game builds its in-game HUD.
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
		log("[Dynamic Crosshairs] HUD setup failed: " .. tostring(err))
	end
end)
