--!strict
-- services
local Players = game:GetService("Players")

-- constants
local CAMERA = workspace.CurrentCamera
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Client")
local TYPES = require("@shared/types")
local PLAYER = Players.LocalPlayer
-- variables
local character: number
local model: Model
local root_part: BasePart

local controller_manager: ControllerManager

local rotation = Vector3.new()
local movement_input = Vector3.new()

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

return function(world: ECR.Registry)
	--[[world:on_change(CTS.Active):connect(function(entity, new_character)
		swap_active_character(world, entity, new_character)
	end)]]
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
				if key:match("move_") then
					--TODO: this will sometimes bug and make you perpetually move, this system sucks. remake it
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
				elseif key:match("+jump") then
					root_part:ApplyImpulse(Vector3.new(0, 50 * root_part.Mass, 0))
				elseif key:match("sprint") then
					if not release then
						--start sprinting
						REMOTES.character_sprint_update.fire({
							payload = true,
						})
					else
						REMOTES.character_sprint_update.fire({
							payload = false,
						})
					end
				end
			end

			local movement = movement_input
			local dir = CAMERA.CFrame:VectorToWorldSpace(movement)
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
