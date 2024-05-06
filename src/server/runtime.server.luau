-- services
local ServerScriptService = game:GetService("ServerScriptService")

-- constants
local MODULES = ServerScriptService.Server.Modules
local GAME = MODULES.Game

local START_SERVICE = require(GAME.StartService)
-- init
START_SERVICE:init()
