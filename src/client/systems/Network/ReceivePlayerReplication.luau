--!strict

--Since this code is only run once at the beginning, its probably better to do it outside of a system(?)

-- services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- constants
local SHARED = ReplicatedStorage.Shared
local PACKAGES = SHARED.Packages
local CTS = require(SHARED.CTS)
local ECR = require(PACKAGES.ecr)
local REMOTES = require(SHARED.Network.Client)
local TYPES = require(SHARED.Types)
local PLAYER = Players.LocalPlayer

--variables
local player_replication = ECR.queue()

REMOTES.player_replication.set_callback(function(packet)
	player_replication:add(packet)
end)

return function(world: ECR.Registry)
	for packet: any in player_replication:iter() do
		for id, component_data in packet.payload do
			if not world:contains(id) then
				warn(
					"player ID "
						.. id
						.. " not in client registry for "
						.. PLAYER.Name
						.. ". something has gone horribly wrong"
				)
				continue
			end

			for name, container in component_data do
				local component = CTS[name]
				world:set(id, component, container.data)
			end
		end
	end
end :: TYPES.System
