--!strict
-- services
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- constants
local SHARED = ReplicatedStorage.Shared
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local ASSETS = SHARED:WaitForChild("Assets")
local PLAYER_ASSETS = ASSETS.Player
local ROOT_PART = PLAYER_ASSETS.rootpart.RootPart
local TYPES = require("@shared/types")
local GAME_STORAGE = SHARED.GameStorage
local GAME_CHAR_STORAGE = GAME_STORAGE:WaitForChild("CharacterStorage")
local REMOTES = require("@remotes/Server")

local sprint_queue = ECR.queue()

return function(world: ECR.Registry)
	REMOTES.character_sprint_update.set_callback(function(player, packet)
		local player_entity_id: number = player:GetAttribute("id")
		local character_entity = world:try_get(player_entity_id, CTS.PlayerCharacter) :: number
		local sprint: boolean = packet.payload :: boolean
		local package: { id: number, bool: boolean } = { id = character_entity, bool = sprint }
		sprint_queue:add(package)
	end)

	return function(dt: number)
		for package: { id: number, bool: boolean } in sprint_queue:iter() do
			local character = package.id
			local bool = package.bool
			if bool then
				world:add(character, CTS.Sprinting)
			else
				world:remove(character, CTS.Sprinting)
			end
		end
	end
end :: TYPES.StatefulSystem
