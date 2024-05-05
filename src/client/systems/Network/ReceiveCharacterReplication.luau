--!strict
-- services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- constants
local SHARED = ReplicatedStorage.Shared
local PACKAGES = SHARED.Packages
local ECR = require(PACKAGES.ecr)
local CTS = require(SHARED.CTS)
local REMOTES = require(SHARED.Network.Client)
local TYPES = require(SHARED.Types)

--variables
local character_replication = ECR.queue()
--[[
REMOTES.character_replication.set_callback(function(packet)
	character_replication:add(packet)
end)]]

return function(world: ECR.Registry)
	--[[for packet in character_replication:iter() do
		for id, component_data in packet.payload do
			if not world:contains(id) then
				warn("char id not in player registry")
				continue
			end

			for name, container in component_data do
				local component = CTS[name]
				world:set(id, component, container.data)
			end
		end
	end]]
end :: TYPES.System
