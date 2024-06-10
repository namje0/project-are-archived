--!strict

-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Server")
local TYPES = require("@shared/types")

--local loot_queue = ECR.queue()

return function(world: ECR.Registry)
	world:on_add(CTS.ItemOwner):connect(function(entity: ECR.entity, player: Player)
		--add item to inventory
		local player_entity = player:GetAttribute("id")
		local inventory = world:try_get(player_entity, CTS.Inventory)
		local max_inventory = world:try_get(player_entity, CTS.MaxInventory)
		if inventory and max_inventory then
			if #inventory < max_inventory then
				table.insert(inventory, entity)
				world:set(player_entity, CTS.Inventory, inventory)
				warn("updated item inventory for on SERVER " .. player.Name)
				warn(world:try_get(player_entity, CTS.Inventory))
			else
				warn("ERROR: inv full")
			end
		else
			warn("ERROR: no inventory?")
		end
	end)

	world:on_remove(CTS.ItemOwner):connect(function(entity: ECR.entity)
		local player = world:try_get(entity, CTS.ItemOwner)
		if player then
			local player_entity = player:GetAttribute("id")
			local inventory = world:try_get(player_entity, CTS.Inventory)
		end
	end)
	return function() end
end :: TYPES.StatefulSystem
