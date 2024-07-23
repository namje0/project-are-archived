--!strict
-- services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Player = game:GetService("Players").LocalPlayer

-- constants
local SHARED = ReplicatedStorage.Shared
local PACKAGES = SHARED.Packages
local CTS = require(SHARED.CTS)
local ECR = require(PACKAGES.ecr)
local KEYBINDS = require(SHARED.Keybinds)
local REMOTES = require(ReplicatedStorage.Shared.Network.Client)
local TYPES = require(SHARED.Types)
local CAMERA = workspace.CurrentCamera

--variables
local input_start = ECR.queue(UserInputService.InputBegan)
local input_end = ECR.queue(UserInputService.InputEnded)

--sometimes the released input will be triggered even though apparently in the game, the button was never pressed in the first place.
--seen occuring on studio test start and when opening the menu(handle release input on menu open)
--this is a TEMPORARY solution by adding all the initial button presses to a table. change it later.
local initial_presses: { string } = {}

UserInputService.MouseIconEnabled = false

local function parse_key(key: string, world: ECR.Registry, _dt: number, release: boolean)
	local player_entity = Player:GetAttribute("id") :: number
	local input = release and "-" .. key or "+" .. key
	local initial_pressed = table.find(initial_presses, input)
	if not release and not initial_pressed and not input:match("menu") then
		table.insert(initial_presses, input)
	end
	if release and not table.find(initial_presses, "+" .. key) then
		warn(
			"tried releasing input when it was never pressed: if this happens past the game start its not good: "
				.. input
		)
		return
	end
	world:set(player_entity, CTS.PlayerInput, input)

	if key == "debug_mode" and not release then
		--[[TODO: F4 enables debug mode.
			debug lets you see details like poise, hitboxes, etc. 

			use context entity for debug?]]
		local player_entity_id = Player:GetAttribute("id") :: number
		print("player: ")
		print("char_id: ", world:try_get(player_entity_id, CTS.PlayerCharacter))
	end
end

return function(world: ECR.Registry, dt: number)
	for input_object, gameProcessedEvent in input_start:iter() do
		if gameProcessedEvent then
			continue
		end
		local type = input_object.UserInputType
		if type == Enum.UserInputType.MouseButton1 or type == Enum.UserInputType.MouseButton2 then
			if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
				local key = KEYBINDS[type]
				if key then
					parse_key(key, world, dt, false)
				end
			end
		elseif type == Enum.UserInputType.Keyboard then
			local key = KEYBINDS[input_object.KeyCode]
			if key then
				parse_key(key, world, dt, false)
			end
		end
	end
	for input_object, gameProcessedEvent in input_end:iter() do
		if gameProcessedEvent then
			continue
		end
		local type = input_object.UserInputType
		if type == Enum.UserInputType.MouseButton1 or type == Enum.UserInputType.MouseButton2 then
			if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
				local key = KEYBINDS[type]
				if key then
					parse_key(key, world, dt, true)
				end
			end
		elseif type == Enum.UserInputType.Keyboard then
			local key = KEYBINDS[input_object.KeyCode]
			if key then
				parse_key(key, world, dt, true)
			end
		end
	end
end :: TYPES.System
