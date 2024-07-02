--!strict

-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Server")
local TYPES = require("@shared/types")

local sprint_queue = ECR.queue()
local crouch_queue = ECR.queue()

return function(world: ECR.Registry)
	REMOTES.character_sprint_update.set_callback(function(player, packet)
		local player_entity_id: number = player:GetAttribute("id")
		local character_entity = world:try_get(player_entity_id, CTS.PlayerCharacter) :: number
		local sprint: boolean = packet.payload :: boolean
		local package: { id: number, bool: boolean } = { id = character_entity, bool = sprint }
		sprint_queue:add(package)
	end)

	REMOTES.character_crouch_update.set_callback(function(player, packet)
		local player_entity_id: number = player:GetAttribute("id")
		local character_entity = world:try_get(player_entity_id, CTS.PlayerCharacter) :: number
		local crouch: boolean = packet.payload :: boolean
		local package: { id: number, bool: boolean } = { id = character_entity, bool = crouch }
		crouch_queue:add(package)
	end)

	return function()
		for package: { id: number, bool: boolean } in sprint_queue:iter() do
			local character = package.id
			local bool = package.bool

			if bool then
				world:add(character, CTS.Sprinting)
			else
				world:remove(character, CTS.Sprinting)
			end
		end
		for package: { id: number, bool: boolean } in crouch_queue:iter() do
			local character = package.id
			local bool = package.bool

			--create a separate crouch hitbox that activates, the physics involved with resizing the main hitbox looks bad on other clients.
			local model = world:try_get(character, CTS.Model)
			if model then
				local root_part = model.PrimaryPart :: BasePart
				local crouch_box = root_part:FindFirstChild("CrouchBox") :: BasePart
				if crouch_box then
					if bool then
						world:add(character, CTS.Crouching)

						crouch_box.Transparency = 1
						root_part.Transparency = 1
						root_part.CanCollide = false
						crouch_box.CanCollide = true

						print("start crouching")
					else
						world:remove(character, CTS.Crouching)

						crouch_box.Transparency = 1
						root_part.Transparency = 1
						root_part.CanCollide = true
						crouch_box.CanCollide = false
					end
				end
			end
		end
	end
end :: TYPES.StatefulSystem
