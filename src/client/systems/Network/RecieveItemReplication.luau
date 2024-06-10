--!strict

-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Client")
local TYPES = require("@shared/types")

--variables
local create_item_queue = ECR.queue()
local item_replication = ECR.queue()

return function(world: ECR.Registry)
	REMOTES.initial_item_replication.set_callback(function(packet)
		warn("initial item spawn packet recieved")
		local item_table = packet.items :: any
		for item_id, item in item_table do
			create_item_queue:add({ id = item_id, info = item })
		end
	end)

	REMOTES.item_replication.set_callback(function(packet)
		item_replication:add(packet)
	end)

	return function()
		for packet: any in create_item_queue:iter() do
			local id = packet.id
			local info = packet.info

			if world:contains(id) then
				--TODO: fix the duplicate id it should never happen
				warn("ID " .. id .. " already exists on the client??? AHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHH")
				continue
			end

			local item = world:create(id)
			world:add(item, CTS.Item)
			world:set(item, CTS.ItemConfig, info.config)
			world:set(item, CTS.ItemIntName, info.int_name)
			--warn("item created on client: " .. item)
		end
		for packet: any in item_replication:iter() do
			for id, component_data in packet.payload do
				if not world:contains(id) then
					warn("item id not in player registry")
					continue
				end

				for name, container in component_data do
					local component = CTS[name]
					warn( --remove this later what is this?
						"set "
							.. name
							.. " data to "
							.. (name == "ItemOwner" and container.data.Name or container.data)
							.. " for "
							.. id
					)
					world:set(id, component, container.data)
				end
			end
		end
	end
end :: TYPES.StatefulSystem
