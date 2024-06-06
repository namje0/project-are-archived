--!strict
-- services
local Players = game:GetService("Players")

-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Client")
local PLAYER = Players.LocalPlayer
local TYPES = require("@shared/types")

--variables
local create_player = ECR.queue()

REMOTES.create_player_on_client.set_callback(function(packet)
	create_player:add(packet)
end)

return function(world: ECR.Registry)
	for packet in create_player:iter() do
		local id: any = packet.id
		if world:contains(id) then
			warn("the player entity for " .. PLAYER.Name .. " already exists, that shouldnt happen!")
			return
		end

		print("the player entity for " .. PLAYER.Name .. " has been created")
		local player_entity = world:create(id)
		world:add(player_entity, CTS.Player)
		world:set(player_entity, CTS.Inventory, {})
		world:set(player_entity, CTS.MaxInventory, 6) --TODO: find player max slot when added
		print("player id: " .. tostring(player_entity))

		local camera_entity = world:create()
		world:add(camera_entity, CTS.Camera)
		PLAYER:SetAttribute("camera_id", camera_entity)
	end
end :: TYPES.System
