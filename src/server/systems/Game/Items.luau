--!strict

-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Server")
local TYPES = require("@shared/types")

local item_queue = ECR.queue()

return function(world: ECR.Registry)
	REMOTES.loot_item.set_callback(function(player, packet)
		local item = packet.item
		print(item)
	end)

	return function() end
end :: TYPES.StatefulSystem
