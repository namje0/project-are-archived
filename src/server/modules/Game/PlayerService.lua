--!strict
--Handle player entities

-- services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- constants
local SHARED = ReplicatedStorage.Shared
local PACKAGES = SHARED.Packages
local ECR = require(PACKAGES.ecr)
local CTS = require(SHARED.CTS)
local SERVER_MODULES = ServerScriptService.Server.Modules
local GAME = SERVER_MODULES.Game
local TYPES = require(SHARED.Types)
local REMOTES = require(SHARED.Network.Server)

local GAME_STORAGE = SHARED.GameStorage
local GAME_CHAR_STORAGE = GAME_STORAGE:WaitForChild("CharacterStorage")

-- variables

-- functions
local PlayerService = {}

--if we want open-world gameplay dont make this local
local function init_player(player: Player, world: ECR.Registry)
	print("setting up entities and party for " .. player.Name)
	--find the players party in data here; use a testing party for now
	local player_entity = world:create()
	world:add(player_entity, CTS.Player)

	player:SetAttribute("id", player_entity)

	local character = world:create()
	world:add(character, CTS.Character)
	world:set(character, CTS.Owner, player)
	world:set(player_entity, CTS.PlayerCharacter, character)
	REMOTES.create_player_on_client.fire(player, { id = player_entity })
	REMOTES.create_character_on_client.fire(player, { id = character })
end

local function deploy_player(player: Player, world: ECR.Registry)
	local player_entity = player:GetAttribute("id")
	local character_entity = world:try_get(player_entity, CTS.PlayerCharacter)
	world:add(character_entity, CTS.Active)
end

function PlayerService:set_up_players(world: ECR.Registry)
	for _, player in Players:GetPlayers() do
		init_player(player, world)
	end
end

function PlayerService:deploy_players(world: ECR.Registry)
	for _, player in Players:GetPlayers() do
		deploy_player(player, world)
	end
end

return PlayerService
