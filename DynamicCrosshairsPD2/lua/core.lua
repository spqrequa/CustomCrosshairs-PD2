-- core.lua

if CustomCrosshairs then
    return
end

CustomCrosshairs = {}

CustomCrosshairs.mod_path = ModPath
CustomCrosshairs.save_file = SavePath .. "custom_crosshairs_pd2.json"

CustomCrosshairs.settings = {
    enabled = true,
    crosshair = 0,   
    color = 2,       
    red = 255,
    green = 0,
    blue = 255,
    size = 8,
    thickness = 2
}

CustomCrosshairs.limits = {
    crosshair = { 0, 229 },
    color = { 1, 6 },
    red = { 0, 255 },
    green = { 0, 255 },
    blue = { 0, 255 },
    size = { 2, 30 },
    thickness = { 1, 8 }
}

CustomCrosshairs.presets = {
    { 1, 0, 0 }, -- rojo
    { 0, 1, 0 }, -- verde
    { 0, 0, 1 }, -- azul
    { 1, 1, 1 }, -- blanco
    { 1, 1, 0 }  -- amarillo
}

CustomCrosshairs.image_count = 229
CustomCrosshairs.original_count = 29
CustomCrosshairs.image_sizes = { [26] = 28, [27] = 28, [28] = 16, [29] = 52 }

function CustomCrosshairs:set(key, value)
    local actual = self.settings[key]
    if actual == nil or type(value) ~= type(actual) then
        return false
    end

    local rango = self.limits[key]
    if rango then
        value = math.floor(value + 0.5)
        value = math.max(rango[1], math.min(rango[2], value))
    end

    if value == actual then
        return false
    end

    self.settings[key] = value
    return true
end

function CustomCrosshairs:get_rgb()
    local pre = self.presets[self.settings.color]
    if pre then
        return pre[1], pre[2], pre[3]
    end

    local s = self.settings
    return s.red / 255, s.green / 255, s.blue / 255
end

function CustomCrosshairs:image_size(index)
    return self.image_sizes[index] or (index > self.original_count and 128 or 256)
end

function CustomCrosshairs:tint(index)
    if index > self.original_count then
        return Color(self:get_rgb())
    end
    return Color.white
end

function CustomCrosshairs:texture(index)
    return string.format("guis/textures/custom_crosshairs_pd2/mira_%02d", index)
end

function CustomCrosshairs:register_textures()
    for i = 1, self.image_count do
        local archivo = self.mod_path .. string.format("assets/mira_%02d.texture", i)
        if io.file_is_readable(archivo) then
            BLT.AssetManager:CreateEntry(Idstring(self:texture(i)), Idstring("texture"), archivo)
        else
            log("[Dynamic Crosshairs] Falta el archivo: " .. archivo)
        end
    end
end

function CustomCrosshairs:change(key, value)
    if not self:set(key, value) then
        return
    end

    self:save()

    if self.rebuild then
        self:rebuild()
    end
end

function CustomCrosshairs:load()
    if not io.file_is_readable(self.save_file) then
        return
    end

    local ok, data = pcall(io.load_as_json, self.save_file)
    if not ok or type(data) ~= "table" then
        log("[Dynamic Crosshairs] No se pudo leer el archivo de ajustes, uso los defaults")
        return
    end

    for key, value in pairs(data) do
        self:set(key, value)
    end
end

function CustomCrosshairs:save()
    if not io.save_as_json(self.settings, self.save_file) then
        log("[Dynamic Crosshairs] No se pudieron guardar los ajustes")
    end
end

CustomCrosshairs:load()
CustomCrosshairs:register_textures()
dofile(ModPath .. "lua/library.lua")
