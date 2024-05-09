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

UserInputService.MouseIconEnabled = false

local movement_input = Vector3.new()

local function parse_key(key: string, world: ECR.Registry, _dt: number, release: boolean)
	local player_entity = Player:GetAttribute("id")
	world:set(player_entity, CTS.PlayerInput, release and "-" .. key or "+" .. key)
	--[[if key:match("move_") then
		--local old_input = movement_input
		if key:match("forward") then
			movement_input += Vector3.new(0, 0, (release and 1 or -1))
		end
		if key:match("back") then
			movement_input += Vector3.new(0, 0, (release and -1 or 1))
		end
		if key:match("left") then
			movement_input += Vector3.new((release and 1 or -1), 0, 0)
		end
		if key:match("right") then
			movement_input += Vector3.new((release and -1 or 1), 0, 0)
		end

		--local character = world:try_get(player_ent, CTS.PlayerCharacter)
		world:set(player_ent, CTS.PlayerInput, movement_input)
	elseif key == "jump" and not release then
		print("jump")
	else]]
	if key == "debug_mode" and not release then
		--[[TODO: F4 enables debug mode.
			debug lets you see details like poise, hitboxes, etc. 

			use context entity for debug?]]
		local player_entity_id = Player:GetAttribute("id")
		print("player: ")
		print("char_id: ", world:try_get(player_entity_id, CTS.PlayerCharacter))
	end
end

return function(world: ECR.Registry, dt: number)
	for input_object in input_start:iter() do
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
	for input_object in input_end:iter() do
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
