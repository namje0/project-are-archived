--!strict
--When players join and are fully loaded, send a confirmation to this service. When all players load, start the game.

-- services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- constants
local REMOTES = require(ReplicatedStorage.Shared.Network.Server)
local MODULES = ServerScriptService.Server.Modules
local GAME = MODULES.Game
local GAME_SERVICE = require(GAME.GameService)

-- variables
local playersLoaded = 0
local playersNeeded = 0

-- functions
local StartService = {}

--TODO: find the amount of players who are in the lobby and change PlayersNeeded to it; right now set it to 1, since we're testing singleplayer ATM
playersNeeded = 1

function StartService:init()
	REMOTES.player_loaded.set_callback(function(player: Player)
		playersLoaded += 1
		print(player.Name .. " has loaded in")
		if playersLoaded == playersNeeded then
			print("all players in, start")
			GAME_SERVICE:start_game()
		end
	end)
end

return StartService
