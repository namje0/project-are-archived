local keybinds = {
	[Enum.KeyCode.Space] = "jump",
	[Enum.KeyCode.LeftShift] = "sprint",
	[Enum.KeyCode.E] = "interact",
	[Enum.KeyCode.F] = "flashlight",
	[Enum.KeyCode.Q] = "camera",
	[Enum.KeyCode.LeftAlt] = "toggle_hud",

	[Enum.KeyCode.F4] = "debug_mode",

	[Enum.KeyCode.Escape] = "menu",
}

local mouse_keybinds = {
	["lmb"] = "use_item",
	["rmb"] = "use_item_2",
}
--[[
local movement_keybinds = {
	[Enum.KeyCode.W] = "move_forward",
	[Enum.KeyCode.A] = "move_left",
	[Enum.KeyCode.S] = "move_back",
	[Enum.KeyCode.D] = "move_right",
	[Enum.KeyCode.Up] = "move_forward",
	[Enum.KeyCode.Left] = "move_left",
	[Enum.KeyCode.Down] = "move_back",
	[Enum.KeyCode.Right] = "move_right",
}]]

return { keybinds = keybinds, mouse_keybinds = mouse_keybinds }
