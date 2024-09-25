-- services
local PhysicsService = game:GetService("PhysicsService")
local ServerScriptService = game:GetService("ServerScriptService")

-- constants
local MODULES = ServerScriptService.Server.Modules
local GAME = MODULES.Game

local START_SERVICE = require(GAME.StartService)

-- init
START_SERVICE:init()

-- register collision groups

--collsion groups
PhysicsService:RegisterCollisionGroup("Item")
PhysicsService:RegisterCollisionGroup("Players")
PhysicsService:RegisterCollisionGroup("Enemies")

--collision rules
PhysicsService:CollisionGroupSetCollidable("Item", "Players", false)
PhysicsService:CollisionGroupSetCollidable("Item", "Enemies", false)
