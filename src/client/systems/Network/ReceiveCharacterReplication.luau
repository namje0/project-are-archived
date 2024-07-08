--!strict

-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Client")
local TYPES = require("@shared/types")

--variables
local character_replication = ECR.queue()

REMOTES.character_replication.set_callback(function(packet)
	character_replication:add(packet)
end)

return function(world: ECR.Registry)
	for packet: any in character_replication:iter() do
		for id, component_data in packet.payload do
			if not world:contains(id) then
				warn("char id not in player registry")
				continue
			end

			for name, container in component_data do
				local component = CTS[name]
				if container.data == "remove" then
					world:remove(id, component)
				else
					world:set(id, component, container.data)
					--warn("set character data for " .. id .. "'s component " .. name .. " to: ")
					--warn(container.data)
				end
			end
		end
	end
end :: TYPES.System
