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
			warn("the player entity " .. id .. " already exists, that shouldnt happen!")
			return
		end

		print("the player entity for " .. id .. " has been created")
		local player_entity = world:create(id)
		world:add(player_entity, CTS.Player)
		world:set(player_entity, CTS.Inventory, {
			["amount_of_items"] = 0,
			["items"] = {},
		})
		world:set(player_entity, CTS.MaxInventory, 8) --TODO: find player max slot when added
		print("player id: " .. tostring(player_entity))

		local player_id = PLAYER:GetAttribute("id")
		if player_id then
			if player_id == id then
				print("the player entity: " .. id .. " is for " .. PLAYER.Name)
				local camera_entity = world:create()
				world:add(camera_entity, CTS.Camera)
				PLAYER:SetAttribute("camera_id", camera_entity)
			end
		else
			warn("player id attribute on " .. PLAYER.Name .. " isnt made yet")
		end
	end
end :: TYPES.System
