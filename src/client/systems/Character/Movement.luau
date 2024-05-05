--!strict
-- services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

-- constants
local CAMERA = workspace.CurrentCamera
local SHARED = ReplicatedStorage.Shared
local PACKAGES = SHARED.Packages
local ECR = require(PACKAGES.ecr)
local TYPES = require(SHARED.Types)
local CTS = require(SHARED.CTS)

local PLAYER = Players.LocalPlayer
--variables
local camera_target_queue = ECR.queue()

CAMERA.CameraType = Enum.CameraType.Scriptable

-- functions

local active_character: number
local model: Instance
local controller_manager: ControllerManager

local function swap_active_character(world, entity, new_character)
	local player_entity_id = PLAYER:GetAttribute("id")
	if tonumber(entity) == player_entity_id then
		print("swapped active character for movement")
		active_character = new_character["entity_id"]
		model = world:try_get(active_character, CTS.Model)
		controller_manager = model.ControllerManager
	end
end

return function(world: ECR.Registry)
	world:on_change(CTS.ActiveCharacter):connect(function(entity, new_character)
		swap_active_character(world, entity, new_character)
	end)
	world:on_add(CTS.ActiveCharacter):connect(function(entity, new_character)
		swap_active_character(world, entity, new_character)
	end)
	return function(dt: number)
		if active_character then
			local movement_input = world:try_get(active_character, CTS.MovementInput)
			if movement_input then
				local dir = CAMERA.CFrame:VectorToWorldSpace(movement_input)
				dir = Vector3.new(dir.X, 0, dir.Z)
				controller_manager.MovingDirection = dir
				controller_manager.FacingDirection = dir
			end
		end
	end
end :: TYPES.StatefulSystem
