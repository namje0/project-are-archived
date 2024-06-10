--!strict

-- services
local Players = game:GetService("Players")

-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Client")
local TYPES = require("@shared/types")
local PLAYER = Players.LocalPlayer

--local loot_queue = ECR.queue()

--on the clientside, only the local player's inventory is created. ignore all itemOwner signals for any other player

return function(world: ECR.Registry)
	world:on_add(CTS.ItemOwner):connect(function(entity: ECR.entity, player: Player)
		--add item to inventory
		local player_id = player:GetAttribute("id")
		local local_player_id = PLAYER:GetAttribute("id")
		if local_player_id == player_id then
			local inventory = world:try_get(player_id, CTS.Inventory)
			local max_inventory = world:try_get(player_id, CTS.MaxInventory)
			if inventory and max_inventory then
				if #inventory < max_inventory then
					table.insert(inventory, tonumber(entity) :: number)
					world:set(player_id, CTS.Inventory, inventory)
					warn("updated item inventory for on CLIENT " .. player.Name)
					warn(world:try_get(player_id, CTS.Inventory))
				else
					warn("ERROR: inv full")
				end
			else
				warn("ERROR: no inventory?")
			end
		else
			warn("item owned is not for " .. PLAYER.Name .. ", it is for " .. player.Name)
		end
	end)

	--[[

		We don't have "item swapping", its just dropping it onto the ground for another player to grab, which means theres no instance
		where ItemOwner will swap; it will just be destroyed and set again
		world:on_change(CTS.ItemOwner):connect(function(entity: ECR.entity, player: Player) 

		end)
	]]
	world:on_remove(CTS.ItemOwner):connect(function(entity: ECR.entity)
		local player_entity = world:try_get(entity, CTS.ItemOwner)
	end)
	return function() end
end :: TYPES.StatefulSystem
