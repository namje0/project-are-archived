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
local MIN_Y, MAX_Y = -1.4, 1.2
local LOOK_SENSITIVITY = Vector2.new(1 / 250, 1 / 250)

--variables
local current_fov = 70
local x, y = 0, 0
local zoom = 18

local camera: ECR.entity
local camera_target_queue = ECR.queue()

CAMERA.CameraType = Enum.CameraType.Scriptable

-- functions
local function Lerp(a, b, d)
	return a + (b - a) * d
end

local function ZoomSensitivity()
	return (CAMERA.FieldOfView / current_fov) ^ 2
end

local function swap_active_character(world, entity, new_character)
	local player_entity_id = PLAYER:GetAttribute("id")
	if tonumber(entity) == player_entity_id then
		local character_entity = new_character["entity_id"]
		local character_model = world:try_get(character_entity, CTS.Model)
		if character_model then
			camera_target_queue:add(character_model)
		end
	end
end

return function(world: ECR.Registry)
	world:on_add(CTS.Camera):connect(function(entity: ECR.entity)
		if camera then
			warn("Attempted to add a camera when there is an existing one. Something has gone horribly wrong")
			return
		end
		camera = entity
	end)
	world:on_change(CTS.ActiveCharacter):connect(function(entity, new_character)
		swap_active_character(world, entity, new_character)
	end)
	world:on_add(CTS.ActiveCharacter):connect(function(entity, new_character)
		swap_active_character(world, entity, new_character)
	end)

	UserInputService.InputChanged:Connect(function(inputObject, processed)
		if not processed then
			if inputObject.UserInputType == Enum.UserInputType.MouseMovement then
				x = (x - inputObject.Delta.X * LOOK_SENSITIVITY.X * ZoomSensitivity()) % (math.pi * 2)
				y = math.clamp(y - inputObject.Delta.Y * LOOK_SENSITIVITY.Y * ZoomSensitivity(), MIN_Y, MAX_Y)
			end
		end
	end)

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude

	return function(dt: number)
		if not camera then
			return
		end

		local camera_target = world:try_get(camera, CTS.CameraTarget)
		if camera_target then
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
			CAMERA.FieldOfView = Lerp(CAMERA.FieldOfView, current_fov, math.min(dt * 10, 1))

			local center = camera_target.PrimaryPart.Position + Vector3.new(0, 2, 0)
			local cframe = CFrame.new(center)
				* CFrame.Angles(0, x, 0)
				* CFrame.Angles(y, 0, 0)
				* CFrame.new(0, 0, zoom - 10 * (1 - (CAMERA.FieldOfView / current_fov)))
			local rotation = cframe - cframe.Position

			raycastParams.FilterDescendantsInstances = {
				CollectionService:GetTagged("CameraIgnore"),
				CollectionService:GetTagged("Character"),
				CollectionService:GetTagged("Enemy"),
			}

			local raycastResult = workspace:Raycast(center, cframe.Position - center, raycastParams)
			local position
			if raycastResult then
				position = raycastResult.Position + raycastResult.Normal * 0.2
			else
				position = center + (cframe.Position - center)
			end

			CAMERA.CFrame = CFrame.new(position) * rotation
			CAMERA.Focus = CAMERA.CFrame * CFrame.new(0, 0, -20)
		else
			for model in camera_target_queue:iter() do
				world:set(camera, CTS.CameraTarget, model)
			end
		end
	end
end :: TYPES.StatefulSystem
