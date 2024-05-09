--!strict
-- services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- constants
local SHARED = ReplicatedStorage.Shared
local PACKAGES = SHARED.Packages
local CTS = require(SHARED.CTS)
local ECR = require(PACKAGES.ecr)
local REMOTES = require(ReplicatedStorage.Shared.Network.Client)
local PLAYER = Players.LocalPlayer
local TYPES = require(SHARED.Types)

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

		local camera_entity = world:create()
		world:add(camera_entity, CTS.Camera)
	end
end :: TYPES.System
