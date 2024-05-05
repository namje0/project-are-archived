--!strict
-- services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- constants
local SHARED = ReplicatedStorage.Shared
local PACKAGES = SHARED.Packages
local ECR = require(PACKAGES.ecr)
local CTS = require(SHARED.CTS)
local TYPES = require(SHARED.Types)
local GAME_STORAGE = SHARED.GameStorage
local GAME_CHAR_STORAGE = GAME_STORAGE:WaitForChild("CharacterStorage")
local GAME_INFO = workspace:WaitForChild("GameInfo")
local PARTY_MEMBERS = GAME_INFO:WaitForChild("PartyMembers")

return function(world: ECR.Registry)
	--deploy active character
	for id, _ in world:view(CTS.Character, CTS.Active) do
		local owner = world:try_get(id, CTS.Owner)
		local model = world:try_get(id, CTS.Model)
		local char_storage = GAME_CHAR_STORAGE:FindFirstChild(owner.UserId .. "_storage")

		if model.Parent == char_storage then
			model.Parent = PARTY_MEMBERS

			--if world:has(id, CTS.InitialSpawn) then
			--world:remove(id, CTS.InitialSpawn)
			local Map = workspace:WaitForChild("Map")
			local MapInfo = Map:WaitForChild("MapInfo")
			local CharSpawns = MapInfo:WaitForChild("CharacterSpawns")
			local spawnLocation = CharSpawns:GetChildren()[math.random(1, #CharSpawns:GetChildren())]
			model:SetPrimaryPartCFrame(CFrame.new(spawnLocation.Position))
			model.PrimaryPart:SetNetworkOwner(owner)
			spawnLocation:Destroy()
			--	end
		end
	end
end :: TYPES.System
