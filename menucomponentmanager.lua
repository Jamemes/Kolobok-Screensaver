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
	return self.kolobok_image
end

Hooks:PostHook(MenuComponentManager, "update", "KOLOBOKScreenSaver.MenuComponentManager.update.PostHook", function(self, t, dt)
	if not self.kolobok then
		self.kolobok_x = 0
		self.kolobok_y = 0
		self.kolobok_rotation = 0
		self.kolobok = self._ws:panel():bitmap({
			layer = 100000,
			name = "kolobok",
			texture = "guis/textures/pd2/blackmarket/icons/characters/" .. image_shuffle(self),
		})
	end

	if self.kolobok:bottom() - 50 >= self._ws:panel():bottom() then
		self.kolobok_yb = true
		self.kolobok:set_image("guis/textures/pd2/blackmarket/icons/characters/" .. image_shuffle(self))
	elseif self.kolobok:top() + 50 <= self._ws:panel():top() then
		self.kolobok_yb = false
		self.kolobok:set_image("guis/textures/pd2/blackmarket/icons/characters/" .. image_shuffle(self))
	end

	if self.kolobok:right() - 50 >= self._ws:panel():right() then
		self.kolobok_xb = true
		self.kolobok:set_image("guis/textures/pd2/blackmarket/icons/characters/" .. image_shuffle(self))
	elseif self.kolobok:left() + 50 <= self._ws:panel():left() then
		self.kolobok_xb = false
		self.kolobok:set_image("guis/textures/pd2/blackmarket/icons/characters/" .. image_shuffle(self))
	end

	self.kolobok_x = self.kolobok_xb and self.kolobok_x - 3 or self.kolobok_x + 3
	self.kolobok_y = self.kolobok_yb and self.kolobok_y - 3 or self.kolobok_y + 3
	self.kolobok_rotation = self.kolobok_rotation >= 360 and 0 or self.kolobok_rotation + 1

	self.kolobok:set_position(self.kolobok_x, self.kolobok_y)
	self.kolobok:set_rotation(self.kolobok_x, self.kolobok_y)
end)