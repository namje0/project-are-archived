--!strict

-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Server")
local TYPES = require("@shared/types")

local action_queue = ECR.queue()

return function(world: ECR.Registry)
	REMOTES.character_action_update.set_callback(function(player, packet)
		local player_entity_id: number = player:GetAttribute("id") :: number
		local character_entity = world:try_get(player_entity_id, CTS.PlayerCharacter) :: number
		local action: string = packet.payload :: string
		local package: { id: number, action: string } = { id = character_entity, action = action }
		action_queue:add(package)

		--test
		if action == "LootItem" then
			task.spawn(function()
				warn("holster test")
				world:add(player_entity_id, CTS.Holstered)
				task.wait(0.8)
				world:remove(player_entity_id, CTS.Holstered)
			end)
		end
	end)

	return function()
		for package: { id: number, action: string } in action_queue:iter() do
			local character = package.id
			local action = package.action

			if action then
				world:set(character, CTS.LastAction, action)
			end
		end
	end
end :: TYPES.StatefulSystem
