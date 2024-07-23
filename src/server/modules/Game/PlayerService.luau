--!strict
--Handle player entities

-- services
local Players = game:GetService("Players")

-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Server")

local MAX_SLOTS = 8

-- variables

-- functions
local PlayerService = {}

--if we want open-world gameplay dont make this local
local function init_player(player: Player, world: ECR.Registry)
	print("setting up entities and party for " .. player.Name)
	--find the players player_model in data here; use 'Default' for now
	local player_model = "Default"
	local player_entity = world:create()
	world:add(player_entity, CTS.Player)
	world:set(player_entity, CTS.Inventory, {
		["amount_of_items"] = 0,
		["items"] = {},
	})
	world:set(player_entity, CTS.MaxInventory, MAX_SLOTS) --TODO: find players max slots perk when thats added
	player:SetAttribute("id", player_entity)

	local character = world:create()
	world:add(character, CTS.Character)
	world:set(character, CTS.Owner, player)
	world:set(character, CTS.ModelType, player_model)
	--REMOTES.create_player_on_client.fire(player, { id = player_entity })
	REMOTES.create_player_on_client.fire_all({ id = player_entity })
	print("sending create player request to clients for: " .. player_entity)
	REMOTES.create_character_on_client.fire_all({ id = character })
	world:set(player_entity, CTS.PlayerCharacter, character)
end

local function deploy_player(player: Player, world: ECR.Registry)
	local player_entity = player:GetAttribute("id") :: number
	local character_entity = world:try_get(player_entity, CTS.PlayerCharacter) :: number
	world:add(character_entity, CTS.Active)
end

function PlayerService:set_up_players(world: ECR.Registry)
	for _, player in Players:GetPlayers() do
		init_player(player, world)
		task.wait(0.1)
	end
end

function PlayerService:deploy_players(world: ECR.Registry)
	for _, player in Players:GetPlayers() do
		deploy_player(player, world)
	end
end

return PlayerService
