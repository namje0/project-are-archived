--!strict
-- services
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- constants
local SHARED = ReplicatedStorage.Shared
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local ASSETS = SHARED:WaitForChild("Assets")
local PLAYER_ASSETS = ASSETS.Player
local ROOT_PART = PLAYER_ASSETS.rootpart.RootPart
local TYPES = require("@shared/types")
local GAME_STORAGE = SHARED.GameStorage
local GAME_CHAR_STORAGE = GAME_STORAGE:WaitForChild("CharacterStorage")
local REMOTES = require("@remotes/Server")

local sprint_queue = ECR.queue()

return function(world: ECR.Registry)
	return function(dt: number) end
end :: TYPES.StatefulSystem
