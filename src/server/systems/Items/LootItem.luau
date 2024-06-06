--!strict

-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Server")
local TYPES = require("@shared/types")

local LOOT_DISTANCE = 7.5

--local loot_queue = ECR.queue()
--TODO: probably move this to its own module, once we set the player's inventory on game start to what they had equipped before going in
local function add_item(world: ECR.Registry, player: Player, player_entity: number, item: Instance)
	local item_id = item:GetAttribute("id")
	if world:try_get(item_id, CTS.ItemOwner) then
		local owner = world:try_get(item_id, CTS.ItemOwner) :: Player
		warn("ERROR: Item " .. item_id .. " already has an owner: " .. owner.Name)
	else
		local inventory = world:try_get(player_entity, CTS.Inventory)
		local max_inventory = world:try_get(player_entity, CTS.MaxInventory)
		if inventory and max_inventory then
			if #inventory < max_inventory then
				world:set(item_id, CTS.ItemOwner, player)
				table.insert(inventory, item_id)
				world:set(player_entity, CTS.Inventory, inventory)
				item:Destroy()
			else
				warn("ERROR: inv full")
			end
		else
			warn("ERROR: no inventory?")
		end
	end
end

return function(world: ECR.Registry)
	REMOTES.loot_item.set_callback(function(player, packet)
		local item = packet.item :: BasePart
		print(item)

		local player_entity = player:GetAttribute("id")
		local character = world:try_get(player_entity, CTS.PlayerCharacter)
		if character then
			local character_model = world:try_get(character, CTS.Model) :: Model
			local root_part = character_model.PrimaryPart :: BasePart
			local distance = (root_part.Position - item.Position).Magnitude
			if distance < LOOT_DISTANCE * 1.2 then
				add_item(world, player, player_entity, item)
			else
				warn("player " .. player.Name .. " is not within distance to loot " .. item.Name)
			end
		end
	end)

	return function() end
end :: TYPES.StatefulSystem
