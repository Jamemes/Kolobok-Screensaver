_G.Kolobok_Screensaver = _G.Kolobok_Screensaver or {}
Kolobok_Screensaver._setting_path = SavePath .. "Kolobok_Screensaver.json"
Kolobok_Screensaver.settings = Kolobok_Screensaver.settings or {}
function Kolobok_Screensaver:Save()
	local file = io.open(self._setting_path, "w+")
	if file then
		file:write(json.encode(self.settings))
		file:close()
	end
end

function Kolobok_Screensaver:Load()
	local file = io.open(self._setting_path, "r")
	if file then
		for k, v in pairs(json.decode(file:read("*all")) or {}) do
			self.settings[k] = v
		end
		file:close()
	else
		self.settings = {
			size = 128,
			speed = 1.5,
			rotation = 0.5
		}
		self:Save()
	end
end


Hooks:Add("LocalizationManagerPostInit", "Kolobok_Screensaver_loc", function(...)
	LocalizationManager:add_localized_strings({
		menu_Kolobok_Screensaver = "Kolobok Screensaver",
		kss_size = "Size",
		kss_speed = "Speed",
		kss_rotation = "Rotation",
	})

	if Idstring("russian"):key() == SystemInfo:language():key() then
		LocalizationManager:add_localized_strings({
			kss_size = "Размер",
			kss_speed = "Скорость",
			kss_rotation = "Вращение",
		})
	end
end)


Hooks:Add("MenuManagerInitialize", "MenuManagerInitialize_Kolobok_Screensaver", function(...)
	Kolobok_Screensaver:Load()
end)

Hooks:Add("MenuManagerBuildCustomMenus", "MenuManagerBuildCustomMenus_Kolobok_Screensaver", function(menu_manager, nodes)
	function MenuCallbackHandler:set_kss_values_callback(item)
		Kolobok_Screensaver.settings[item:parameters().name:gsub("kss_", "")] = tonumber(item:value())
		Kolobok_Screensaver:Save()
	end

	local menu_id = "kolobok_screensaver_info_options"
	MenuHelper:NewMenu(menu_id)

	MenuHelper:AddSlider({
		id = "kss_size",
		title = "kss_size",
		callback = "set_kss_values_callback",
		value = Kolobok_Screensaver.settings.size or 128,
		max = 512,
		min = 64,
		step = 1,
		show_value = true,
		menu_id = menu_id,
		priority = 1
	})

	MenuHelper:AddSlider({
		id = "kss_speed",
		title = "kss_speed",
		callback = "set_kss_values_callback",
		value = Kolobok_Screensaver.settings.speed or 1.5,
		max = 100,
		min = 0,
		step = 0.1,
		show_value = true,
		menu_id = menu_id,
		priority = 1
	})
	
	MenuHelper:AddSlider({
		id = "kss_rotation",
		title = "kss_rotation",
		callback = "set_kss_values_callback",
		value = Kolobok_Screensaver.settings.rotation or 0.5,
		max = 10,
		min = 0,
		step = 0.1,
		show_value = true,
		menu_id = menu_id,
		priority = 1
	})

	nodes[menu_id] = MenuHelper:BuildMenu(menu_id)

	MenuHelper:AddMenuItem(nodes["blt_options"], menu_id, "menu_Kolobok_Screensaver")
end)

local texture = {}
for i = 1, 7 do
	table.insert(texture, "kolobok" .. i)
end

local function image_shuffle(self)
	local image_table = deep_clone(texture)
	if self.kolobok_image then
		table.delete(image_table, self.kolobok_image)
	end

	self.kolobok_image = table.random(image_table)
	self.kolobok:set_image("guis/" .. self.kolobok_image)
end

Hooks:PostHook(MenuComponentManager, "update", "KOLOBOKScreenSaver.MenuComponentManager.update.PostHook", function(self, t, dt)
	if not self.kolobok then
		self.kolobok_workspace = managers.gui_data:create_fullscreen_workspace()
		self.kolobok_x = 0
		self.kolobok_y = 0
		self.kolobok_rotation = 0
		self.kolobok = self.kolobok_workspace:panel():bitmap({
			layer = 10^10,
			texture = "guis/textures/pd2/blackmarket/icons/characters/hoxton",
		})
		image_shuffle(self)
	end

	if self.kolobok:bottom() >= self.kolobok_workspace:panel():bottom() then
		self.kolobok_yb = true
		image_shuffle(self)
	elseif self.kolobok:top() <= self.kolobok_workspace:panel():top() then
		self.kolobok_yb = false
		image_shuffle(self)
	end

	if self.kolobok:right() >= self.kolobok_workspace:panel():right() then
		self.kolobok_xb = true
		image_shuffle(self)
	elseif self.kolobok:left() <= self.kolobok_workspace:panel():left() then
		self.kolobok_xb = false
		image_shuffle(self)
	end

	self.kolobok_x, self.kolobok_y = self.kolobok_x + (self.kolobok_xb and -Kolobok_Screensaver.settings.speed or Kolobok_Screensaver.settings.speed), self.kolobok_y + (self.kolobok_yb and -Kolobok_Screensaver.settings.speed or Kolobok_Screensaver.settings.speed)
	self.kolobok_rotation = self.kolobok_rotation >= 360 and 0 or self.kolobok_rotation + Kolobok_Screensaver.settings.rotation

	self.kolobok:set_position(self.kolobok_x, self.kolobok_y)
	self.kolobok:set_rotation(self.kolobok_rotation)

	if self.kolobok:h() ~= Kolobok_Screensaver.settings.size then
		self.kolobok:set_size(Kolobok_Screensaver.settings.size, Kolobok_Screensaver.settings.size)
	end 
end)