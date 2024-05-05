-- services
local ServerScriptService = game:GetService("ServerScriptService")

-- constants
local MODULES = ServerScriptService.Server.Modules
local GAME = MODULES.Game
local DATA = MODULES.Data

local START_SERVICE = require(GAME.StartService)
local DATA_SERVICE = require(DATA.DataService)

-- init
START_SERVICE:init()
DATA_SERVICE:init()
