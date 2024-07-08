--!strict

-- constants
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Server")
local TYPES = require("@shared/types")

local look_queue = ECR.queue()

return function(world: ECR.Registry)
	REMOTES.character_update_look.set_callback(function(player, packet)
		local id: number = packet.id :: number
		local angle: CFrame = packet.angle :: CFrame
		local package: { player: Player, id: number, angle: CFrame } = { player = player, id = id, angle = angle }
		look_queue:add(package)
	end)

	return function()
		for package: { player: Player, id: number, angle: CFrame } in look_queue:iter() do
			local player = package.player
			local character = package.id
			local angle = package.angle

			--TODO: potentially get all nearby players instead, as far players dont see this

			REMOTES.character_send_look_data.fire_except(player, {
				id = character,
				angle = angle,
			})
		end
	end
end :: TYPES.StatefulSystem
