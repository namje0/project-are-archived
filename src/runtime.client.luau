-- services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

-- constants
local REMOTES = require("@remotes/Client")
local START = require("@shared/modules/StartWorld")
local TYPES = require("@shared/types")
local SYSTEMS = ReplicatedStorage.Client.Systems

--init
--the player is fully loaded (game:IsLoaded()) at this point.
REMOTES.player_loaded.fire()

--disable coregui.
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)

--no clue how good this system is. Made it like months ago and idk how it works. It does work though.
REMOTES.start_world_on_client.set_callback(function()
	--{ system: any, event: "renderstepped" | "stepped" | "heartbeat", priority: number }
	local systems_to_run: { TYPES.SystemContainer } = {
		{ system = SYSTEMS.Network:GetChildren(), event = "stepped", priority = 500 },

		{ system = { SYSTEMS.Player.Input }, event = "renderstepped", priority = 100 },
		{ system = { SYSTEMS.Player.Camera }, event = "renderstepped", priority = 200 },
		{ system = { SYSTEMS.Player.Viewmodel }, event = "renderstepped", priority = 250 },
		{ system = { SYSTEMS.Player.VMAnimation }, event = "renderstepped", priority = 250 },
		{ system = { SYSTEMS.Character.Control }, event = "renderstepped", priority = 300 },

		{ system = { SYSTEMS.HUD.HUDViewmodel }, event = "renderstepped", priority = 250 },

		{ system = { SYSTEMS.PDA.PDAViewmodel }, event = "renderstepped", priority = 250 },
		{ system = { SYSTEMS.PDA.PDAAnimation }, event = "renderstepped", priority = 250 },
		{ system = { SYSTEMS.PDA.PDAScreen }, event = "renderstepped", priority = 100 },

		{ system = { SYSTEMS.Player.CreatePlayerAndCameraEntity }, event = "stepped" },
		{ system = { SYSTEMS.Player.HandleItem }, event = "stepped" },
		{ system = { SYSTEMS.Character.CreateCharacterEntity }, event = "stepped" },
		{ system = { SYSTEMS.Character.CharacterAnimation }, event = "stepped" },
		{ system = { SYSTEMS.Character.CreateCharacterModel }, event = "stepped" },
	}
	START(systems_to_run)
end)
