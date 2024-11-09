local keybinds = {
	[Enum.KeyCode.Space] = "jump",
	[Enum.KeyCode.LeftShift] = "sprint",
	[Enum.KeyCode.LeftControl] = "crouch",
	[Enum.KeyCode.C] = "crouch",
	[Enum.KeyCode.E] = "interact",
	[Enum.KeyCode.F] = "flashlight",
	[Enum.KeyCode.Tab] = "pda",
	[Enum.KeyCode.R] = "reload",
	[Enum.KeyCode.G] = "drop_item",
	[Enum.KeyCode.LeftAlt] = "toggle_hud",
	[Enum.KeyCode.Q] = "swap_channel",

	[Enum.KeyCode.F4] = "debug_mode",

	[Enum.KeyCode.Escape] = "menu",

	[Enum.KeyCode.One] = "slot_1",
	[Enum.KeyCode.Two] = "slot_2",
	[Enum.KeyCode.Three] = "slot_3",
	[Enum.KeyCode.Four] = "slot_4",
	[Enum.KeyCode.Five] = "slot_5",
	[Enum.KeyCode.Six] = "slot_6",
	[Enum.KeyCode.Seven] = "slot_7",
	[Enum.KeyCode.Eight] = "slot_8",
	[Enum.KeyCode.Nine] = "slot_9",
	[Enum.KeyCode.Zero] = "slot_0",
}

local mouse_keybinds = {
	["lmb"] = "use_item",
	["rmb"] = "use_item_2",
}

return { keybinds = keybinds, mouse_keybinds = mouse_keybinds }
