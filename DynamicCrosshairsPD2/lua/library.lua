-- library.lua

local MOUSE_ID = "custom_crosshairs_pd2_mouse"
local COLUMNAS = 6
local POR_PAGINA = 30
local CELDA_W, CELDA_H, HUECO = 150, 100, 6

local NORMAL = Color(0.9, 0.12, 0.12, 0.12)
local HOVER = Color(0.95, 0.25, 0.25, 0.25)
local SELECCIONADA = Color(0.95, 0.1, 0.4, 0.55)

local function txt(key)
    return managers.localization:text("custom_crosshairs_pd2_" .. key)
end

local function etiqueta(panel, params)
    params.font = tweak_data.menu.pd2_small_font
    params.font_size = tweak_data.menu.pd2_small_font_size
    params.align = "center"
    params.vertical = "center"
    params.layer = 3
    params.color = params.color or Color.white
    return panel:text(params)
end

local function nombre_de(index)
    if index == 0 then
        return txt("classic")
    end
    return string.format("%s %02d", txt("image"), index)
end

local function vista_clasica(tile)
    local color = Color(CustomCrosshairs:get_rgb())
    local x, y = tile:w() / 2, 40

    for _, r in ipairs({ { -1, -12, 2, 8 }, { -1, 4, 2, 8 }, { -12, -1, 8, 2 }, { 4, -1, 8, 2 } }) do
        tile:rect({ x = x + r[1], y = y + r[2], w = r[3], h = r[4], color = color, layer = 1 })
    end
end

local function add_boton(ui, key, x, y, w, accion)
    local panel = ui.root:panel({ x = x, y = y, w = w, h = 32, layer = 1 })
    local fondo = panel:rect({ color = NORMAL })
    local caption = etiqueta(panel, { text = "" })

    local boton = {
        panel = panel,
        back = fondo,
        caption = caption,
        action = accion,
        color = NORMAL
    }

    caption:set_text(txt(key))
    table.insert(ui.botones, boton)
    return boton
end

local function update_selection(ui)
    local s = CustomCrosshairs.settings

    for _, b in ipairs(ui.botones) do
        if b.index then
            b.color = b.index == s.crosshair and SELECCIONADA or NORMAL
            b.back:set_color(b.color)
        end
    end

    ui.title:set_text(txt("library_title") .. "  -  " .. txt("selected") .. ": " .. nombre_de(s.crosshair))
    ui.toggle.caption:set_text(txt(s.enabled and "on" or "off"))
end

local build

local function cambiar_pagina(ui, paso)
    ui.page = (ui.page + paso) % ui.pages
    ui.root:clear()
    ui.botones = {}
    build(ui)
end

function build(ui)
    local root = ui.root
    local filas = POR_PAGINA / COLUMNAS
    local ancho = COLUMNAS * (CELDA_W + HUECO) - HUECO
    local alto = filas * (CELDA_H + HUECO) - HUECO
    local left = (root:w() - ancho) / 2
    local top = (root:h() - alto) / 2

    root:rect({ color = Color(0.85, 0, 0, 0) })
    ui.title = etiqueta(root, { text = "", x = left, y = top - 40, w = ancho, h = 32 })

    local first = ui.page * POR_PAGINA

    for index = first, math.min(first + POR_PAGINA - 1, CustomCrosshairs.image_count) do
        local slot = index - first
        local x = left + (slot % COLUMNAS) * (CELDA_W + HUECO)
        local y = top + math.floor(slot / COLUMNAS) * (CELDA_H + HUECO)

        local tile = root:panel({ x = x, y = y, w = CELDA_W, h = CELDA_H, layer = 1 })
        local fondo = tile:rect({ color = NORMAL })

        if index == 0 then
            vista_clasica(tile)
        else
            local native = CustomCrosshairs:image_size(index)
            local size = native == 128 and 64 or math.min(native, CELDA_W)

            local img = tile:bitmap({
                texture = CustomCrosshairs:texture(index),
                w = size,
                h = size,
                color = CustomCrosshairs:tint(index),
                layer = 1
            })

            img:set_center(CELDA_W / 2, 40)
        end

        etiqueta(tile, { text = nombre_de(index), y = CELDA_H - 22, h = 20 })
        table.insert(ui.botones, { panel = tile, back = fondo, index = index, color = NORMAL })
    end

    local bottom = top + alto + 10

    ui.toggle = add_boton(ui, "on", left, bottom, 260, function()
        CustomCrosshairs:change("enabled", not CustomCrosshairs.settings.enabled)

        local node = MenuHelper.menus and MenuHelper.menus.custom_crosshairs_pd2_options
        local item = node and node:item("custom_crosshairs_pd2_enabled")

        if item then
            item:set_value(CustomCrosshairs.settings.enabled and "on" or "off")
        end
    end)

    add_boton(ui, "close", left + ancho - 160, bottom, 160, function()
        CustomCrosshairs:close_menu()
    end)

    add_boton(ui, "prev", left + 270, bottom, 110, function()
        cambiar_pagina(ui, -1)
    end)

    add_boton(ui, "next", left + 390, bottom, 110, function()
        cambiar_pagina(ui, 1)
    end)

    etiqueta(root, { text = (ui.page + 1) .. " / " .. ui.pages, x = left + 510, y = bottom, w = 90, h = 32 })

    update_selection(ui)
end

local function boton_en(x, y)
    local ui = CustomCrosshairs.ui

    for _, b in ipairs(ui and ui.botones or {}) do
        if b.panel:inside(x, y) then
            return b
        end
    end
end

local function mouse_move(o, x, y)
    local ui = CustomCrosshairs.ui
    if not ui then
        return
    end

    local hover = boton_en(x, y)

    for _, b in ipairs(ui.botones) do
        b.back:set_color(b == hover and b.color ~= SELECCIONADA and HOVER or b.color)
    end

    managers.mouse_pointer:set_pointer_image(hover and "link" or "arrow")
end

local function mouse_press(o, boton, x, y)
    local b = boton == Idstring("0") and boton_en(x, y)
    if not b then
        return
    end

    if b.index then
        CustomCrosshairs:change("crosshair", b.index)
    else
        b.action()
    end

    if CustomCrosshairs.ui then
        update_selection(CustomCrosshairs.ui)
    end
end

local function estado_actual()
    return game_state_machine and game_state_machine:current_state_name()
end

function CustomCrosshairs:open_menu()
    if self.ui or not managers.mouse_pointer or not managers.gui_data then
        return
    end

    local ok, err = pcall(function()
        local ws = managers.gui_data:create_fullscreen_workspace()

        self.ui = { ws = ws, botones = {}, state = estado_actual() }
        self.ui.pages = math.ceil((self.image_count + 1) / POR_PAGINA)
        self.ui.page = math.floor(self.settings.crosshair / POR_PAGINA)
        self.ui.root = ws:panel():panel({ layer = 1500 })

        build(self.ui)

        managers.mouse_pointer:use_mouse({
            id = MOUSE_ID,
            mouse_move = mouse_move,
            mouse_press = mouse_press
        })
        self.ui.mouse = true

        local en_partida = managers.player and alive(managers.player:player_unit())

        if en_partida and not managers.menu:active_menu() then
            game_state_machine:current_state():set_controller_enabled(false)
            self.ui.disabled_input = true
        end
    end)

    if not ok then
        log("[Dynamic Crosshairs] No se pudo abrir la biblioteca: " .. tostring(err))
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

function CustomCrosshairs:check_menu_state()
    if self.ui and self.ui.state ~= estado_actual() then
        self:close_menu()
    end
end

Hooks:Add("MenuUpdate", "CustomCrosshairsPD2_MenuUpdate", function()
    if not CustomCrosshairs.ui then
        return
    end

    CustomCrosshairs:check_menu_state()

    local en_partida = managers.player and alive(managers.player:player_unit())
    if not en_partida and Input:keyboard():pressed(Idstring("esc")) then
        CustomCrosshairs:close_menu()
    end
end)

Hooks:Add("GameSetupPausedUpdate", "CustomCrosshairsPD2_PausedUpdate", function()
    local bind = CustomCrosshairs.ui and BLT.Keybinds:get_keybind("custom_crosshairs_pd2_menu")

    if bind and bind:HasKey() and Input:keyboard():pressed(Idstring(bind:Key())) then
        CustomCrosshairs:close_menu()
    end
end)
