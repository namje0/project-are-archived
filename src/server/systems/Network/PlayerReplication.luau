--!strict
--services
local PLAYERS = game:GetService("Players")

-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Server")
local TYPES = require("@shared/types")

local PLAYER_COMPONENTS = {
	"PlayerCharacter",
	"CurrentItem",
	"MaxInventory",
	"Holstered",
}

--variables
local queues = {}
local added_queues = {}
local remove_queues = {}

local function init_queues(world: ECR.Registry)
	for _, component in PLAYER_COMPONENTS do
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
					--[[local player
					for _,v in PLAYERS:GetPlayers() do
						local id = v:GetAttribute("id")
						if id == tonumber(entity_id) then
							player = v
						end
					end]]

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
					changes[entity_id][key] = { data = "remove" }
				end
			end
		end

		--TODO: see if the changes are only for one player's components, and then do fire_except that player.
		--If there are multiple players, then continue with fire_all

		if next(changes) then
			REMOTES.player_replication.fire_all({
				payload = changes,
			})
		end
	end
end :: TYPES.StatefulSystem
