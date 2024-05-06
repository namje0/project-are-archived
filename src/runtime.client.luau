--#selene: allow(unused_variable)
-- services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- constants
local SHARED = ReplicatedStorage.Shared
local MODULES = SHARED.Modules
local NETWORK = SHARED.Network
local REMOTES = require(NETWORK.Client)
local START = require(MODULES.StartWorld)
local SYSTEMS = ReplicatedStorage.Client.Systems
--[[
	keep this CTS require here or ECR will error with "cannot use component __, component must be created before registry creation"
	i guess the CTS table needs to be on the client by any means before the registry is created.
]]
local CTS = require(SHARED.CTS)
--init

--the player is fully loaded (game:IsLoaded()) at this point.
REMOTES.player_loaded.fire()

--do this somewhere else probably
REMOTES.start_world_on_client.set_callback(function()
	--{ system: any, event: "renderstepped" | "stepped" | "heartbeat", priority: number }
	START({
		{ system = SYSTEMS.Network:GetChildren(), event = "stepped", priority = 500 },

		{ system = { SYSTEMS.Player.Input }, event = "renderstepped", priority = 100 },
		{ system = { SYSTEMS.Player.Camera }, event = "renderstepped", priority = 200 },
		--{ system = { SYSTEMS.Character.Movement }, event = "renderstepped", priority = 300 },

		{ system = { SYSTEMS.Player.CreatePlayerAndCameraEntity }, event = "stepped" },
		--{ system = { SYSTEMS.Character.CreateCharacterEntity }, event = "stepped" },
		--{ system = { SYSTEMS.Character.CreateCharacterModel }, event = "stepped" },
	})
end)
