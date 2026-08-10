local texture = {
	"dallas",
	"chains",
	"wolf",
	"hoxton"
}

local function image_shuffle(self)
	local image_table = deep_clone(texture)
	if self.kolobok_image then
		table.delete(image_table, self.kolobok_image)
	end

	self.kolobok_image = table.random(image_table)
	self.kolobok:set_image("guis/textures/pd2/blackmarket/icons/characters/" .. self.kolobok_image)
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

	self.kolobok_x, self.kolobok_y = self.kolobok_x + (self.kolobok_xb and -3 or 3), self.kolobok_y + (self.kolobok_yb and -3 or 3)
	self.kolobok_rotation = self.kolobok_rotation >= 360 and 0 or self.kolobok_rotation + 1

	self.kolobok:set_position(self.kolobok_x, self.kolobok_y)
	self.kolobok:set_rotation(self.kolobok_rotation)
end)