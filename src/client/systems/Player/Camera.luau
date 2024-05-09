--!strict
-- services
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

-- constants
local CAMERA = workspace.CurrentCamera
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local TYPES = require("@shared/types")

local PLAYER = Players.LocalPlayer
local MIN_Y, MAX_Y = -1.4, 1.2
local LOOK_SENSITIVITY = Vector2.new(1 / 250, 1 / 250)

--variables
local current_fov = 70
local x, y = 0, 0
local zoom = 18

local camera: ECR.entity
local camera_target_queue = ECR.queue()
local camera_target: Model

CAMERA.CameraType = Enum.CameraType.Scriptable

-- functions
local function Lerp(a: number, b: number, d: number)
	return a + (b - a) * d
end

local function ZoomSensitivity()
	return (CAMERA.FieldOfView / current_fov) ^ 2
end

local function swap_camera(world: ECR.Registry, entity)
	local player_entity_id = PLAYER:GetAttribute("id")
	local player_character = world:try_get(player_entity_id, CTS.PlayerCharacter)
	warn("swap to camera?")
	if tonumber(entity) == player_character then
		warn("swap to camera?")
		local character_model = world:try_get(entity, CTS.Model)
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
	world:on_change(CTS.Active):connect(function(entity, _)
		swap_camera(world, entity)
	end)
	world:on_add(CTS.Active):connect(function(entity, _)
		swap_camera(world, entity)
	end)

	UserInputService.InputChanged:Connect(function(inputObject: InputObject, processed: boolean)
		if not processed and camera and camera_target then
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

		local third_person = world:has(camera, CTS.ThirdPerson)
		if camera_target then
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
			CAMERA.FieldOfView = Lerp(CAMERA.FieldOfView, current_fov, math.min(dt * 10, 1))
			raycastParams.FilterDescendantsInstances = {
				CollectionService:GetTagged("CameraIgnore"),
				CollectionService:GetTagged("Character"),
				CollectionService:GetTagged("Enemy"),
			}

			if third_person then
				local root_part = camera_target.PrimaryPart :: BasePart
				local center = root_part.Position + Vector3.new(0, 2, 0)
				local cframe = CFrame.new(center)
					* CFrame.Angles(0, x, 0)
					* CFrame.Angles(y, 0, 0)
					* CFrame.new(0, 0, zoom - 10 * (1 - (CAMERA.FieldOfView / current_fov)))
				local rotation = cframe - cframe.Position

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
				local root_part = camera_target.PrimaryPart :: BasePart
				local center = root_part.Position + Vector3.new(0, 1.25, 0)
				local cframe = CFrame.new(center)
					* CFrame.Angles(0, x, 0)
					* CFrame.Angles(y, 0, 0)
					* CFrame.new(0, 0, zoom - 10 * (1 - (CAMERA.FieldOfView / current_fov)))
				local rotation = cframe - cframe.Position
				CAMERA.CFrame = CFrame.new(center) * rotation
				CAMERA.Focus = CAMERA.CFrame * CFrame.new(0, 0, -20)
			end
		else
			for model in camera_target_queue:iter() do
				world:set(camera, CTS.CameraTarget, model)
				camera_target = world:try_get(camera, CTS.CameraTarget) :: Model
			end
		end
	end
end :: TYPES.StatefulSystem
