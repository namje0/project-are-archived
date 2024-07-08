--!strict
-- services
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

-- constants
local CHARACTER_MODULE = require("@client/modules/Character")
local CAMERA = workspace.CurrentCamera
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local INPUT = require("@packages/input")
local REMOTES = require("@remotes/Client")
local TYPES = require("@shared/types")
local PLAYER = Players.LocalPlayer

local KEYBOARD = INPUT.Keyboard

-- variables
local character: number
local model: Model
local root_part: BasePart

local controller_manager: ControllerManager

local rotation = Vector3.new()
local movement_input = Vector3.new()

local sprinting = false
local holding_sprint = false

local crouching = false
local holding_crouch = false
local crouch_params = RaycastParams.new()
crouch_params.FilterType = Enum.RaycastFilterType.Exclude

local input_queue = ECR.queue()

CAMERA.CameraType = Enum.CameraType.Scriptable

local function add_character(world: ECR.Registry, entity: ECR.entity)
	local player_entity_id = PLAYER:GetAttribute("id")
	local player_character = world:try_get(player_entity_id, CTS.PlayerCharacter)

	if not player_character then
		repeat
			task.wait()
		until world:try_get(player_entity_id, CTS.PlayerCharacter) ~= nil
		player_character = world:try_get(player_entity_id, CTS.PlayerCharacter)
	end

	if tonumber(entity) == player_character then
		print("set character for movement")
		character = entity
		model = world:try_get(character, CTS.Model) :: Model
		root_part = model.PrimaryPart :: BasePart
		if model then
			controller_manager = model:FindFirstChild("ControllerManager") :: ControllerManager
		end
	end
end

--checks forward based on the CAMERA's cframe
local function is_forward_direction(vector: Vector3)
	local dir = CAMERA.CFrame:VectorToWorldSpace(vector)
	dir = dir.Magnitude > 0 and Vector3.new(dir.X, 0, dir.Z).Unit or Vector3.new(dir.X, 0, dir.Z)
	local forward = CAMERA.CFrame:VectorToWorldSpace(Vector3.new(0, 0, -1)):Dot(dir) >= 0.6
	return forward
end

local function start_sprinting()
	sprinting = true
	REMOTES.character_sprint_update.fire({
		payload = sprinting,
	})
end

local function stop_sprinting()
	if sprinting then
		sprinting = false
		REMOTES.character_sprint_update.fire({
			payload = sprinting,
		})
	end
end

local function start_crouching()
	crouching = true
	REMOTES.character_crouch_update.fire({
		payload = crouching,
	})
end

local function stop_crouching()
	if crouching then
		crouching = false
		REMOTES.character_crouch_update.fire({
			payload = crouching,
		})
	end
end

local function can_uncrouch()
	crouch_params.FilterDescendantsInstances = { CollectionService:GetTagged("CameraIgnore") }

	--check if spherecast is too costly, use multiple raycasts instead?
	local radius
	if holding_crouch then
		radius = 2
	else
		radius = 1
	end
	local raycastResult =
		workspace:Spherecast(root_part.Position - Vector3.new(0, 1, 0), radius, Vector3.yAxis * 1.8, crouch_params)
	if raycastResult then
		return false
	end
	return true
end

return function(world: ECR.Registry)
	local keyboard = KEYBOARD.new()

	world:on_add(CTS.Active):connect(function(entity, _)
		warn("Control: Character now active")
		add_character(world, entity)
	end)
	world:on_add(CTS.PlayerInput):connect(function(_, input: string)
		input_queue:add(input)
	end)
	world:on_change(CTS.PlayerInput):connect(function(_, input: string)
		input_queue:add(input)
	end)
	return function(dt: number)
		if character then
			for key in input_queue:iter() do
				local release = key:match("-") and true or false
				--[[
					the player's directional movement can't be handled properly with this system because of a few things:
					1. this input is only read ONCE in this fifo system
					2. trying to grab the last input just wont work due to being able to press multiple buttons at once

					swap back to the older system we made for anatta, detect the movement input separately and in the loop itself
					this means the input is split between two systems (Input.luau and this one) but thats probably fine
				]]
				if key:match("+jump") then
					if crouching then
						continue
					end

					if CHARACTER_MODULE.grounded(model) then
						local dir = controller_manager.MovingDirection
						root_part:ApplyImpulse(Vector3.new(0, 40 * root_part.Mass, 0) * Vector3.new(dir.X, 1, dir.Z))
					end
					local player_entity_id = PLAYER:GetAttribute("id")
					local character_entity_id = world:try_get(player_entity_id, CTS.PlayerCharacter)
					if character_entity_id then
						CHARACTER_MODULE.change_action(character_entity_id, world, "Jump")
					end
				elseif key:match("sprint") then
					if not release then
						holding_sprint = true
						--start_sprinting()
						--if is_forward_direction(movement_input) then
						--end
					else
						holding_sprint = false
						stop_sprinting()
					end
				elseif key:match("crouch") then
					if not release then
						holding_crouch = true
					else
						holding_crouch = false
					end
				elseif key:match("+menu") then
					holding_sprint = false
					stop_sprinting()
				end
			end

			if holding_crouch then
				if not crouching then
					start_crouching()
				end
			end
			if can_uncrouch() then
				if crouching and not holding_crouch then
					stop_crouching()
				end
			else
				if not crouching and not holding_crouch then
					start_crouching()
				end
			end

			if holding_sprint then
				if not is_forward_direction(movement_input) then
					stop_sprinting()
				else
					if not sprinting then
						start_sprinting()
					end
				end
			end

			movement_input = Vector3.zero
			if not UserInputService:GetFocusedTextBox() then
				if keyboard:IsKeyDown(Enum.KeyCode.W) or keyboard:IsKeyDown(Enum.KeyCode.Up) then
					movement_input += Vector3.new(0, 0, -1)
				end
				if keyboard:IsKeyDown(Enum.KeyCode.S) or keyboard:IsKeyDown(Enum.KeyCode.Down) then
					movement_input += Vector3.new(0, 0, 1)
				end
				if keyboard:IsKeyDown(Enum.KeyCode.A) or keyboard:IsKeyDown(Enum.KeyCode.Left) then
					movement_input += Vector3.new(-1, 0, 0)
				end
				if keyboard:IsKeyDown(Enum.KeyCode.D) or keyboard:IsKeyDown(Enum.KeyCode.Right) then
					movement_input += Vector3.new(1, 0, 0)
				end
			end

			local dir = CAMERA.CFrame:VectorToWorldSpace(movement_input)
			dir = Vector3.new(dir.X, 0, dir.Z)
			if dir.Magnitude > 0 then
				dir = dir.Unit
			end
			controller_manager.MovingDirection = dir

			--body rotation
			local lerp = math.min(dt * 20, 1)

			local lookVector = CAMERA.CFrame.lookVector
			rotation = rotation:Lerp(Vector3.new(lookVector.X, 0, lookVector.Z), lerp)
			--rotation = Vector3.new(lookVector.X, 0, lookVector.Z)
			controller_manager.FacingDirection = rotation
		end
	end
end :: TYPES.StatefulSystem
