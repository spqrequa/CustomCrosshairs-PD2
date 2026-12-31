-- Dynamic Crosshairs by spqrequa.
-- The crosshair library: a clickable grid drawn over the screen.

local MOUSE_ID = "custom_crosshairs_pd2_mouse"
local COLUMNS = 6
local PER_PAGE = 30
local CELL_W, CELL_H, GAP = 150, 100, 6
local NORMAL = Color(0.9, 0.12, 0.12, 0.12)
local HOVER = Color(0.95, 0.25, 0.25, 0.25)
local SELECTED = Color(0.95, 0.1, 0.4, 0.55)

local function text(key)
	return managers.localization:text("custom_crosshairs_pd2_" .. key)
end

local function label(panel, params)
	params.font = tweak_data.menu.pd2_small_font
	params.font_size = tweak_data.menu.pd2_small_font_size
	params.align = "center"
	params.vertical = "center"
	params.layer = 3
	params.color = params.color or Color.white
	return panel:text(params)
end

local function name_of(index)
	if index == 0 then
		return text("classic")
	end

	return string.format("%s %02d", text("image"), index)
end

-- Small preview of the classic crosshair, in the chosen color.
local function classic_preview(tile)
	local color = Color(CustomCrosshairs:get_rgb())
	local x, y = tile:w() / 2, 40

	for _, r in ipairs({ { -1, -12, 2, 8 }, { -1, 4, 2, 8 }, { -12, -1, 8, 2 }, { 4, -1, 8, 2 } }) do
		tile:rect({ x = x + r[1], y = y + r[2], w = r[3], h = r[4], color = color, layer = 1 })
	end
end

local function add_button(ui, key, x, y, w, action)
	local panel = ui.root:panel({ x = x, y = y, w = w, h = 32, layer = 1 })
	local back = panel:rect({ color = NORMAL })
	local caption = label(panel, { text = "" })
	local button = { panel = panel, back = back, caption = caption, action = action, color = NORMAL }

	caption:set_text(text(key))
	table.insert(ui.buttons, button)
	return button
end

local function update_selection(ui)
	local settings = CustomCrosshairs.settings

	for _, button in ipairs(ui.buttons) do
		if button.index then
			button.color = button.index == settings.crosshair and SELECTED or NORMAL
			button.back:set_color(button.color)
		end
	end

	ui.title:set_text(text("library_title") .. "  -  " .. text("selected") .. ": " .. name_of(settings.crosshair))
	ui.toggle.caption:set_text(text(settings.enabled and "on" or "off"))
end

local build

local function change_page(ui, step)
	ui.page = (ui.page + step) % ui.pages
	ui.root:clear()
	ui.buttons = {}
	build(ui)
end

function build(ui)
	local root = ui.root
	local rows = PER_PAGE / COLUMNS
	local width = COLUMNS * (CELL_W + GAP) - GAP
	local height = rows * (CELL_H + GAP) - GAP
	local left = (root:w() - width) / 2
	local top = (root:h() - height) / 2

	root:rect({ color = Color(0.85, 0, 0, 0) })
	ui.title = label(root, { text = "", x = left, y = top - 40, w = width, h = 32 })

	local first = ui.page * PER_PAGE

	for index = first, math.min(first + PER_PAGE - 1, CustomCrosshairs.image_count) do
		local slot = index - first
		local x = left + (slot % COLUMNS) * (CELL_W + GAP)
		local y = top + math.floor(slot / COLUMNS) * (CELL_H + GAP)
		local tile = root:panel({ x = x, y = y, w = CELL_W, h = CELL_H, layer = 1 })
		local back = tile:rect({ color = NORMAL })

		if index == 0 then
			classic_preview(tile)
		else
			-- Large images are previewed at half size if 128px.
			-- 256px images have wide transparent margins, so the canvas may be
			-- larger than the tile. Small images are shown at their real size.
			local native = CustomCrosshairs:image_size(index)
			local size = native == 128 and 64 or math.min(native, CELL_W)
			local image = tile:bitmap({ texture = CustomCrosshairs:texture(index), w = size, h = size, color = CustomCrosshairs:tint(index), layer = 1 })

			image:set_center(CELL_W / 2, 40)
		end

		label(tile, { text = name_of(index), y = CELL_H - 22, h = 20 })
		table.insert(ui.buttons, { panel = tile, back = back, index = index, color = NORMAL })
	end

	local bottom = top + height + 10

	ui.toggle = add_button(ui, "on", left, bottom, 260, function()
		CustomCrosshairs:change("enabled", not CustomCrosshairs.settings.enabled)

		-- Keep the checkbox in Mod Options in step, if that menu was built.
		local node = MenuHelper.menus and MenuHelper.menus.custom_crosshairs_pd2_options
		local item = node and node:item("custom_crosshairs_pd2_enabled")

		if item then
			item:set_value(CustomCrosshairs.settings.enabled and "on" or "off")
		end
	end)

	add_button(ui, "close", left + width - 160, bottom, 160, function()
		CustomCrosshairs:close_menu()
	end)

	add_button(ui, "prev", left + 270, bottom, 110, function()
		change_page(ui, -1)
	end)

	add_button(ui, "next", left + 390, bottom, 110, function()
		change_page(ui, 1)
	end)

	label(root, { text = (ui.page + 1) .. " / " .. ui.pages, x = left + 510, y = bottom, w = 90, h = 32 })

	update_selection(ui)
end

local function button_at(x, y)
	local ui = CustomCrosshairs.ui

	for _, button in ipairs(ui and ui.buttons or {}) do
		if button.panel:inside(x, y) then
			return button
		end
	end
end

local function mouse_move(o, x, y)
	local ui = CustomCrosshairs.ui

	if not ui then
		return
	end

	local hovered = button_at(x, y)

	for _, button in ipairs(ui.buttons) do
		button.back:set_color(button == hovered and button.color ~= SELECTED and HOVER or button.color)
	end

	managers.mouse_pointer:set_pointer_image(hovered and "link" or "arrow")
end

local function mouse_press(o, mouse_button, x, y)
	local button = mouse_button == Idstring("0") and button_at(x, y)

	if not button then
		return
	end

	if button.index then
		CustomCrosshairs:change("crosshair", button.index)
	else
		button.action()
	end

	if CustomCrosshairs.ui then
		update_selection(CustomCrosshairs.ui)
	end
end

local function state_name()
	return game_state_machine and game_state_machine:current_state_name()
end

function CustomCrosshairs:open_menu()
	if self.ui or not managers.mouse_pointer or not managers.gui_data then
		return
	end

	local ok, err = pcall(function()
		local ws = managers.gui_data:create_fullscreen_workspace()

		self.ui = { ws = ws, buttons = {}, state = state_name() }
		self.ui.pages = math.ceil((self.image_count + 1) / PER_PAGE)
		self.ui.page = math.floor(self.settings.crosshair / PER_PAGE)
		self.ui.root = ws:panel():panel({ layer = 1500 })
		build(self.ui)

		managers.mouse_pointer:use_mouse({
			id = MOUSE_ID,
			mouse_move = mouse_move,
			mouse_press = mouse_press
		})
		self.ui.mouse = true

		-- In a heist, stop the player from moving and shooting while choosing.
		local in_heist = managers.player and alive(managers.player:player_unit())

		if in_heist and not managers.menu:active_menu() then
			game_state_machine:current_state():set_controller_enabled(false)
			self.ui.disabled_input = true
		end
	end)

	if not ok then
		log("[Dynamic Crosshairs] Could not open the library: " .. tostring(err))
		self:close_menu()
	end
end

function CustomCrosshairs:close_menu()
	local ui = self.ui

	if not ui then
		return
	end

	self.ui = nil

	if ui.mouse then
		managers.mouse_pointer:remove_mouse(MOUSE_ID)
	end

	-- A game menu that is still open keeps the input disabled by itself.
	if ui.disabled_input and not managers.menu:active_menu() then
		game_state_machine:current_state():set_controller_enabled(true)
	end

	managers.gui_data:destroy_workspace(ui.ws)
end

function CustomCrosshairs:toggle_menu()
	if self.ui then
		self:close_menu()
	else
		self:open_menu()
	end
end

-- Close the library if the player goes down, the heist ends, etc.
function CustomCrosshairs:check_menu_state()
	if self.ui and self.ui.state ~= state_name() then
		self:close_menu()
	end
end

-- Outside a heist there is no pause menu key, so check Esc here.
Hooks:Add("MenuUpdate", "CustomCrosshairsPD2_MenuUpdate", function()
	if not CustomCrosshairs.ui then
		return
	end

	CustomCrosshairs:check_menu_state()

	local in_heist = managers.player and alive(managers.player:player_unit())

	if not in_heist and Input:keyboard():pressed(Idstring("esc")) then
		CustomCrosshairs:close_menu()
	end
end)

-- SuperBLT does not run keybinds while a solo heist is paused, so close from here.
Hooks:Add("GameSetupPausedUpdate", "CustomCrosshairsPD2_PausedUpdate", function()
	local bind = CustomCrosshairs.ui and BLT.Keybinds:get_keybind("custom_crosshairs_pd2_menu")

	if bind and bind:HasKey() and Input:keyboard():pressed(Idstring(bind:Key())) then
		CustomCrosshairs:close_menu()
	end
end)
