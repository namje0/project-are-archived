-- services

-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Client")

-- variables
local ground_params = RaycastParams.new()

local Character = {}

function Character.grounded(character: Model)
	local controller_manager = character:FindFirstChild("ControllerManager") :: ControllerManager
	local ground_sensor = controller_manager.GroundSensor :: ControllerPartSensor
	if ground_sensor then
		if ground_sensor.SensedPart then
			return true
		end
	end
	return false
end

--raycast version for other characters, other player groundsensors do not work properly
function Character.grounded_ray(character: Model)
	local root_part = character.PrimaryPart
	if root_part then
		ground_params.FilterDescendantsInstances = { character }
		ground_params.FilterType = Enum.RaycastFilterType.Exclude

		--swap to raycast if too expensive
		local raycastResult = workspace:Spherecast(root_part.Position, 1, Vector3.new(0, -5, 0), ground_params)
		if raycastResult then
			return true
		end
	end
	return false
end

function Character.change_action(entity: ECR.entity, world: ECR.Registry, action: string)
	--world:set(entity, CTS.LastAction, action)
	--TODO: this is why animations play twice, change server replication to not replicate to this client; if theres multiple player packets ignore this clients packet
	REMOTES.character_action_update.fire({
		payload = action,
	})
end

return Character
