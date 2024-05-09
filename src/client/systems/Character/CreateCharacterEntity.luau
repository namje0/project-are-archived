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

local create_character = ECR.queue()

REMOTES.create_character_on_client.set_callback(function(packet)
	create_character:add(packet)
end)

return function(world: ECR.Registry)
	for packet in create_character:iter() do
		local id: any = packet.id

		if world:contains(id) then
			print("the character entity for " .. PLAYER.Name .. " already exists")
			continue
		end

		local character_entity = world:create(id)
		print("character entity created for " .. PLAYER.Name)
		world:add(character_entity, CTS.Character)
	end
end :: TYPES.System
