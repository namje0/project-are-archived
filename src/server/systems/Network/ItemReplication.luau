--!strict

-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Server")
local TYPES = require("@shared/types")

local ITEM_COMPONENTS = {
	"ItemStack",
	"Magazine",
	"ItemOwner",
	"ItemType",
}

--variables
local queues = {}
local added_queues = {}
local remove_queues = {}

local function init_queues(world: ECR.Registry)
	for _, component in ITEM_COMPONENTS do
		local on_changed_queue = ECR.queue(world:on_change(CTS[component]))
		local on_added_queue = ECR.queue(world:on_add(CTS[component]))
		local on_remove_queue = ECR.queue(world:on_remove(CTS[component]))
		added_queues[component] = on_added_queue
		remove_queues[component] = on_remove_queue
		queues[component] = on_changed_queue
	end
end

return function(world: ECR.Registry)
	init_queues(world)

	return function()
		local changes = {}
		for key, queue in added_queues do
			for entity_id, new_record in queue:iter() do
				if not changes[entity_id] then
					changes[entity_id] = {}
				end

				if world:contains(entity_id) then
					changes[entity_id][key] = { data = new_record }
				end
			end
		end

		for key, queue in queues do
			for entity_id, new_record in queue:iter() do
				if not changes[entity_id] then
					changes[entity_id] = {}
				end

				if world:contains(entity_id) then
					changes[entity_id][key] = { data = new_record }
				end
			end
		end

		for key, queue in remove_queues do
			for entity_id, _ in queue:iter() do
				if not changes[entity_id] then
					changes[entity_id] = {}
				end

				if world:contains(entity_id) then
					changes[entity_id][key] = { data = nil }
				end
			end
		end

		if next(changes) then
			REMOTES.item_replication.fire_all({
				payload = changes,
			})
		end
	end
end :: TYPES.StatefulSystem
