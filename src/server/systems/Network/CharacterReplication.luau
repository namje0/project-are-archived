--!strict
-- services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- constants
local SHARED = ReplicatedStorage.Shared
local PACKAGES = SHARED.Packages
local ECR = require(PACKAGES.ecr)
local CTS = require(SHARED.CTS)
local REMOTES = require(SHARED.Network.Server)
local TYPES = require(SHARED.Types)

--TODO: add more here
local CHAR_COMPONENTS = {
	"Model",
	"Owner",
	"Active",
	"ModelType",
}

--variables
local queues = {}
local added_queues = {}

local function init_queues(world: ECR.Registry)
	for _, component in CHAR_COMPONENTS do
		local on_changed_queue = ECR.queue(world:on_change(CTS[component]))
		local on_added_queue = ECR.queue(world:on_add(CTS[component]))
		added_queues[component] = on_added_queue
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

		if next(changes) then
			--TODO: possibly make this only fire for the player whose entity has changed
			REMOTES.character_replication.fire_all({
				payload = changes,
			})
		end
	end
end :: TYPES.StatefulSystem
