--!strict

-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Server")
local TYPES = require("@shared/types")

local function equip_item(world: ECR.Registry, player: Player, item: ECR.entity)
	print("equipping item " .. item .. " for " .. player.Name)
	local player_id = player:GetAttribute("id") :: number
	world:set(player_id, CTS.CurrentItem, item)
end

return function(world: ECR.Registry)
	REMOTES.equip_item.set_callback(function(player, packet)
		local item = packet.item :: number
		local item_owner = world:try_get(item, CTS.ItemOwner)
		if item_owner == player then
			equip_item(world, player, item)
		end
	end)

	return function() end
end :: TYPES.StatefulSystem
