--!strict

--TODO: nothing actually runs in the system, maybe make it a normal module later and turn it into a function that takes in a world parameter

-- services
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local INPUT = require("@packages/input")
local KEYBINDS = require("@shared/keybinds")
local TYPES = require("@shared/types")
local PLAYER = Players.LocalPlayer

local KEYBOARD = INPUT.Keyboard
local MOUSE = INPUT.Mouse

--variables
--local input_start = ECR.queue()
--local input_end = ECR.queue()

UserInputService.MouseIconEnabled = false

local function parse_key(world: ECR.Registry, keybind: string, release: boolean)
	if not keybind then
		return
	end
	local player_entity = PLAYER:GetAttribute("id")
	local input = release and "-" .. keybind or "+" .. keybind
	print(input)
	world:set(player_entity, CTS.PlayerInput, input)
end

return function(world: ECR.Registry)
	local keyboard = KEYBOARD.new()
	local mouse = MOUSE.new()

	--TODO: add inputBegan for opening the esc menu or it'll mess up holding inputs (it will not register the key release)
	UserInputService.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Keyboard then
			if input.KeyCode == Enum.KeyCode.Escape then
				parse_key(world, "menu", false)
			end
		end
	end)

	keyboard.KeyDown:Connect(function(key: Enum.KeyCode)
		local keybind = KEYBINDS.keybinds[key]
		parse_key(world, keybind, false)
	end)

	keyboard.KeyUp:Connect(function(key: Enum.KeyCode)
		local keybind = KEYBINDS.keybinds[key]
		parse_key(world, keybind, true)
	end)

	mouse.LeftDown:Connect(function()
		local keybind = KEYBINDS.mouse_keybinds["lmb"]
		parse_key(world, keybind, false)
	end)

	mouse.LeftUp:Connect(function()
		local keybind = KEYBINDS.mouse_keybinds["lmb"]
		parse_key(world, keybind, true)
	end)

	mouse.RightDown:Connect(function()
		local keybind = KEYBINDS.mouse_keybinds["rmb"]
		parse_key(world, keybind, false)
	end)

	mouse.RightUp:Connect(function()
		local keybind = KEYBINDS.mouse_keybinds["rmb"]
		parse_key(world, keybind, true)
	end)

	return function() end
end :: TYPES.StatefulSystem
