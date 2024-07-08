--!strict

-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Server")
local TYPES = require("@shared/types")

--TODO: add more here
local CHAR_COMPONENTS = {
	"Model",
	"Owner",
	"Active",
	"ModelType",
	"Crouching",
	"Sprinting",
	"LastAction",
}

--variables
local queues = {}
local added_queues = {}
local removed_queues = {}

local function init_queues(world: ECR.Registry)
	for _, component in CHAR_COMPONENTS do
		local on_changed_queue = ECR.queue(world:on_change(CTS[component]))
		local on_added_queue = ECR.queue(world:on_add(CTS[component]))
		local on_removed_queue = ECR.queue(world:on_remove(CTS[component]))
		added_queues[component] = on_added_queue
		removed_queues[component] = on_removed_queue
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

		for key, queue in removed_queues do
			for entity_id, _ in queue:iter() do
				if not changes[entity_id] then
					changes[entity_id] = {}
				end

				if world:contains(entity_id) then
					changes[entity_id][key] = { data = "remove" }
				end
			end
		end

		if next(changes) then
			--TODO: possibly make this only fire for the player whose entity has changed
			REMOTES.character_replication.fire_all({
				payload = changes,
			})
		end
	end
end :: TYPES.StatefulSystem
