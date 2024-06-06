--!strict
--Handle main gameplay loop

-- services
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

-- constants
local SYSTEMS = ServerScriptService.Server.Systems
local ITEM_SERVICE = require("@server/modules/Game/ItemService")
local PLAYER_SERVICE = require("@server/modules/Game/PlayerService")
local REMOTES = require("@remotes/Server")
local START = require("@shared/modules/StartWorld")
local TYPES = require("@shared/types")
local ASSETS = ServerStorage.Source:WaitForChild("Assets")
local MAP_STORAGE = ASSETS:WaitForChild("Maps")

-- variables
local world

-- functions
local GameService = {}

--TODO: Make separate mapservice?
-- not nessecary unless the map needs to actually be managed
local function load_map(mapToLoad: string)
	local findMap = MAP_STORAGE:FindFirstChild(mapToLoad)
	if findMap then
		local mapFolder
		if not workspace:FindFirstChild("Map") then
			mapFolder = Instance.new("Folder")
			mapFolder.Name = "Map"
			mapFolder.Parent = workspace
		else
			mapFolder = workspace:FindFirstChild("Map")
		end
		local map = findMap:Clone()
		map:SetPrimaryPartCFrame(CFrame.new(0, 0, 0))
		map.Parent = workspace
		for _, v in pairs(map:GetChildren()) do
			v.Parent = mapFolder
		end
		map:Destroy()
	else
		warn("error: map doesnt exist")
	end
end

function GameService:start_game()
	print("Game Manager: Start game")
	--create the world here
	local systems_to_run: { TYPES.SystemContainer } = {
		{ system = SYSTEMS.Network:GetChildren(), event = "stepped" },
		{ system = SYSTEMS.Character:GetChildren(), event = "stepped" },
		{ system = SYSTEMS.Items:GetChildren(), event = "stepped" },
	}
	world = START(systems_to_run)

	REMOTES.start_world_on_client.fire_all()

	--for now, only load testmap
	load_map("flatgrass")
	ITEM_SERVICE.spawn_items(world)

	--set up player parties, player entities
	--this wait is so playerReplication can get the on_added components... just keep the waits for now
	task.wait(0.1)
	PLAYER_SERVICE:set_up_players(world)

	--deploy player
	task.wait(0.4)
	print("deploy players")
	PLAYER_SERVICE:deploy_players(world)

	--test
	--[[for _ = 1, 10 do
		local id = world:create()
		world:set(id, CTS.Health, 40)
		world:set(id, CTS.Poisoned, math.random(3, 5)) -- poison randomly for 3-5 seconds
	end]]
end

return GameService
