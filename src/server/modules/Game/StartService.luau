--!strict
--When players join and are fully loaded, send a confirmation to this service. When all players load, start the game.

-- constants
local GAME_SERVICE = require("@server/modules/Game/GameService")
local REMOTES = require("@remotes/Server")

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
			task.wait(1)
			GAME_SERVICE:start_game()
		end
	end)
end

return StartService
