--!strict
-- services
local Players = game:GetService("Players")
-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Client")
local TYPES = require("@shared/types")
local PLAYER = Players.LocalPlayer

--variables

local create_character = ECR.queue()

REMOTES.create_character_on_client.set_callback(function(packet)
	create_character:add(packet)
end)

return function(world: ECR.Registry)
	for packet in create_character:iter() do
		local id: any = packet.id

		if world:contains(id) then
			print("the character entity " .. id .. " for local player " .. PLAYER.Name .. " already exists")
			continue
		end

		local character_entity = world:create(id)
		print("character entity created for " .. PLAYER.Name .. ": " .. id)
		world:add(character_entity, CTS.Character)
	end
end :: TYPES.System
