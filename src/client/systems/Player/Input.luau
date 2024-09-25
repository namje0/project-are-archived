--!strict

-- services
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

-- constants
local CHARACTER_MODULE = require("@client/modules/Character")
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local INPUT = require("@packages/input")
local KEYBINDS = require("@shared/keybinds")
local REMOTES = require("@remotes/Client")
local TYPES = require("@shared/types")
local PLAYER = Players.LocalPlayer

local FADE_IN = TweenInfo.new(0.4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
local LOOT_DISTANCE = 7.5

local KEYBOARD = INPUT.Keyboard
local MOUSE = INPUT.Mouse

--variables
--local input_start = ECR.queue()
--local input_end = ECR.queue()
local params = RaycastParams.new()
local current_item: Instance? = nil
local unlocked_mouse = false

UserInputService.MouseIconEnabled = false
--item highlights
local function create_highlight(item: Instance)
	local highlight = Instance.new("Highlight")
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Enabled = true
	highlight.FillColor = Color3.new(0, 0, 0)
	highlight.FillTransparency = 1
	highlight.Name = "Outline"
	highlight.OutlineColor = Color3.new(1, 1, 1)
	highlight.OutlineTransparency = 1
	highlight.Parent = item

	local fadeInTween = TweenService:Create(highlight, FADE_IN, { OutlineTransparency = 0.3 })
	fadeInTween:Play()
end

local function destroy_highlight(item: Instance)
	local highlight = item:FindFirstChild("Outline")
	if highlight then
		highlight:Destroy()
	end
end

local function parse_key(world: ECR.Registry, keybind: string, release: boolean)
	if not keybind then
		return
	end
	local player_entity = PLAYER:GetAttribute("id") :: number
	local input = release and "-" .. keybind or "+" .. keybind

	--print(input)

	--do the looting function here.
	if input == "+interact" and current_item then
		print("loot")
		local character = world:try_get(player_entity, CTS.PlayerCharacter)
		if character then
			CHARACTER_MODULE.change_action(character, world, "LootItem")
			REMOTES.loot_item.fire({ item = current_item })
		end
	elseif input == "+debug_mode" then
		UserInputService.MouseIconEnabled = not UserInputService.MouseIconEnabled
		unlocked_mouse = not unlocked_mouse
	end

	world:set(player_entity, CTS.PlayerInput, input)
end

return function(world: ECR.Registry)
	local keyboard = KEYBOARD.new()
	local mouse = MOUSE.new()

	--this inputBegan is for opening the esc menu or it'll mess up holding inputs (it will not register the key release). KeyDown doesnt register pressing esc it apparently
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

	return function()
		UserInputService.MouseBehavior = unlocked_mouse and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter

		--TODO: performance improvements
		local item = CollectionService:GetTagged("Item")
		params.FilterDescendantsInstances = { item }
		params.FilterType = Enum.RaycastFilterType.Include
		--detect loot
		local result = mouse:Raycast(params, LOOT_DISTANCE)
		if result then
			local instance = result.Instance.Parent :: Instance
			if instance ~= current_item then
				if current_item then
					destroy_highlight(current_item)
					current_item = nil
				end
				--if CollectionService:HasTag(instance, "Item") then
				create_highlight(instance)
				current_item = instance
				--end
			end
		else
			if current_item then
				destroy_highlight(current_item)
				current_item = nil
			end
		end
	end
end :: TYPES.StatefulSystem
