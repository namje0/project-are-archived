--!strict

--TODO: make sure constantly updating the speed isnt causing performance issues here

-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local TYPES = require("@shared/types")

local BASE_MOVE_SPEED = 14

local speed_modifiers: { number } = {
	Sprinting = 2,
	Crouching = 0.6,
}

return function(world: ECR.Registry)
	return function(dt: number)
		for id, _ in world:view(CTS.Character, CTS.Active) do
			local modifier = 1
			for component, value in speed_modifiers do
				local result = world:has(id, CTS[component])
				if result then
					modifier *= value
				end
			end
			local speed = math.ceil(BASE_MOVE_SPEED * modifier)

			world:set(id, CTS.MovementSpeed, speed)
		end
		for _, model, speed in world:view(CTS.Model, CTS.MovementSpeed, CTS.Character, CTS.Active) do
			local controller_manager = model:FindFirstChild("ControllerManager")
			if controller_manager then
				controller_manager.BaseMoveSpeed = speed
				local ground_controller = controller_manager.GroundController
				if speed > BASE_MOVE_SPEED then
					ground_controller.AccelerationTime = 0.1 * (speed / BASE_MOVE_SPEED)
					ground_controller.DecelerationTime = 0.1 * (speed / BASE_MOVE_SPEED)
				else
					ground_controller.AccelerationTime = 0.1
					ground_controller.DecelerationTime = 0.12
				end
			end
		end
	end
end :: TYPES.StatefulSystem
