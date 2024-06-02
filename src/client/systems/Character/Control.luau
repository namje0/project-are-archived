--!strict
-- services
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

-- constants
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

local input_queue = ECR.queue()

CAMERA.CameraType = Enum.CameraType.Scriptable

local function add_character(world: ECR.Registry, entity: ECR.entity)
	local player_entity_id = PLAYER:GetAttribute("id")
	local player_character = world:try_get(player_entity_id, CTS.PlayerCharacter)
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

return function(world: ECR.Registry)
	local keyboard = KEYBOARD.new()

	world:on_add(CTS.Active):connect(function(entity, _)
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
					this means the input is split between two systems (Input.luau and this one) but thats probably not too taxing

					if key:match("move_") then
						--TODO: this will sometimes bug and make you perpetually move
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
					end
				]]
				if key:match("+jump") then
					--dont forget to make it so you cant jump in the air...
					root_part:ApplyImpulse(Vector3.new(0, 50 * root_part.Mass, 0))
					--TODO: apply directional movement to the impulse to.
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
				elseif key:match("+menu") then
					holding_sprint = false
					stop_sprinting()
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
