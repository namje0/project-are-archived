--!strict
-- services
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

-- constants
local CAMERA = workspace.CurrentCamera
local CHARACTER_MODULE = require("@client/modules/Character")
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local TYPES = require("@shared/types")

local PLAYER = Players.LocalPlayer
local MIN_Y, MAX_Y = -1.2, 1.2
local LOOK_SENSITIVITY = Vector2.new(1 / 250, 1 / 250)

--for sprint; change if we ever change the default walkspeed on CharacterSpeed.luau
local BASE_MOVE_SPEED = 13
local SPRINT_INTENSITY = 0.75

--variables
local current_fov = 70
local current_y = 0
local x, y = 0, 0
local zoom = 18
local offset: CFrame = CFrame.new()
local sprint_cos1: number, sprint_cos2: number
local viewbob: CFrame = CFrame.new()

local camera_entity: ECR.entity
local current_camera_viewmodel: Model?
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
	local player_entity_id = PLAYER:GetAttribute("id") :: number
	local player_character = world:try_get(player_entity_id, CTS.PlayerCharacter)

	if not player_character then
		repeat
			task.wait()
		until world:try_get(player_entity_id, CTS.PlayerCharacter) ~= nil
		player_character = world:try_get(player_entity_id, CTS.PlayerCharacter)
	end

	print("swap to camera_entity?")
	if tonumber(entity) == player_character then
		print("swapping")
		local character_model = world:try_get(entity, CTS.Model)
		if character_model then
			camera_target_queue:add(character_model)
		end
	else
		warn("ERROR: target is not player character")
		warn(tonumber(entity))
		warn(player_character)
	end
end

local function swap_viewmodel(_, viewmodel: TYPES.Viewmodel)
	current_camera_viewmodel = viewmodel.camera_viewmodel
end

return function(world: ECR.Registry)
	world:on_add(CTS.Camera):connect(function(entity: ECR.entity)
		if camera_entity then
			warn("Attempted to add a camera_entity when there is an existing one. Something has gone horribly wrong")
			return
		end
		camera_entity = entity
	end)
	world:on_change(CTS.Active):connect(function(entity, _)
		swap_camera(world, entity)
	end)
	world:on_add(CTS.Active):connect(function(entity, _)
		warn("Camera: Character now active")
		swap_camera(world, entity)
	end)

	world:on_change(CTS.Viewmodel):connect(function(_, model)
		swap_viewmodel(world, model)
	end)
	world:on_add(CTS.Viewmodel):connect(function(_, model)
		swap_viewmodel(world, model)
	end)

	UserInputService.InputChanged:Connect(function(inputObject: InputObject, processed: boolean)
		if not processed and camera_entity and camera_target then
			if inputObject.UserInputType == Enum.UserInputType.MouseMovement then
				x = (x - inputObject.Delta.X * LOOK_SENSITIVITY.X * ZoomSensitivity()) % (math.pi * 2)
				y = math.clamp(y - inputObject.Delta.Y * LOOK_SENSITIVITY.Y * ZoomSensitivity(), MIN_Y, MAX_Y)
			end
		end
	end)

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude

	return function(dt: number)
		if not camera_entity then
			return
		end

		if camera_target then
			local third_person = world:has(camera_entity, CTS.ThirdPerson)
			--UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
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
				local player_entity_id = PLAYER:GetAttribute("id") :: number
				local player_character = world:try_get(player_entity_id, CTS.PlayerCharacter)
				if player_character then
					local crouching = world:has(player_character, CTS.Crouching)
					local sprinting = world:has(player_character, CTS.Sprinting)
					local char_model = world:try_get(player_character, CTS.Model)

					--sprinting bob
					local root_part = camera_target.PrimaryPart :: BasePart
					local velocity = Vector3.new(
						root_part.AssemblyLinearVelocity.X,
						root_part.AssemblyLinearVelocity.Y,
						root_part.AssemblyLinearVelocity.Z
					)
					local local_velocity = root_part.CFrame:VectorToObjectSpace(velocity)
					local speed = local_velocity.Magnitude

					if char_model then
						if sprinting and CHARACTER_MODULE.grounded(char_model) and speed > BASE_MOVE_SPEED * 0.5 then
							sprint_cos1 = math.cos(os.clock() * 20)
							sprint_cos2 = math.cos(os.clock() * 15)
							print(sprint_cos1)
							viewbob = viewbob:Lerp(
								CFrame.Angles(
									(sprint_cos1 * 0.25 * SPRINT_INTENSITY),
									(sprint_cos2 * 0.15 * SPRINT_INTENSITY),
									0
								),
								dt * 0.5
							)
						else
							viewbob = viewbob:Lerp(CFrame.new(0, 0, 0), dt * 0.5)
						end
					end

					if current_camera_viewmodel :: Model then
						--TODO: figure out why the camera animation plays inverted when looking at negative axis

						local vm_root_part = current_camera_viewmodel.PrimaryPart :: BasePart
						local vm_cam_offset = current_camera_viewmodel:FindFirstChild("camera_point") :: BasePart
						--vm sway
						offset = vm_root_part.CFrame:ToObjectSpace(vm_cam_offset.CFrame)

						local center = root_part.Position
						current_y = Lerp(current_y, crouching and -0.3 or 1.25, math.min(dt * 10, 1))

						local cframe = (CFrame.new(center) * offset)
							* CFrame.Angles(0, x, 0)
							* CFrame.Angles(y, 0, 0)
							* CFrame.new(0, 0, zoom - 10 * (1 - (CAMERA.FieldOfView / current_fov)))

						local rotation = cframe - cframe.Position

						CAMERA.CFrame = (CFrame.new(Vector3.new(center.X, center.Y + current_y, center.Z)) * rotation)
							* viewbob
					else
						warn("no viewmodel: this should only happen at the start")
						local center = root_part.Position
						current_y = Lerp(current_y, crouching and -0.3 or 1.25, math.min(dt * 10, 1))

						local cframe = CFrame.new(center)
							* CFrame.Angles(0, x, 0)
							* CFrame.Angles(y, 0, 0)
							* CFrame.new(0, 0, zoom - 10 * (1 - (CAMERA.FieldOfView / current_fov)))

						local rotation = cframe - cframe.Position

						CAMERA.CFrame = (CFrame.new(Vector3.new(center.X, center.Y + current_y, center.Z)) * rotation)
					end
					CAMERA.Focus = CAMERA.CFrame * CFrame.new(0, 0, -20)
				end
			end
		else
			for model in camera_target_queue:iter() do
				world:set(camera_entity, CTS.CameraTarget, model)
				camera_target = world:try_get(camera_entity, CTS.CameraTarget) :: Model
			end
		end
	end
end :: TYPES.StatefulSystem
