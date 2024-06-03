--!strict
--Handle item entity creation, item spawning

-- services
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- constants
local SHARED = ReplicatedStorage.Shared
local MODULES = SHARED.Modules
local ITEMS = MODULES.Items
local MAP = workspace.Map
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local LOOT_TABLE = require("@server/modules/Game/ItemLootTables")
local REMOTES = require("@remotes/Server")
local SPAWN_RATES = require("@server/modules/Game/ItemSpawnRates")
local TYPES = require("@shared/types")

local ITEM_MODULES = ITEMS.ItemModules
local ITEM_CONFIGS = ITEMS.ItemConfigs

local GAME_INFO = workspace.GameInfo
local PLAYER_INTERACTABLES = GAME_INFO.PlayerInteractable
local DROPPED_ITEMS = PLAYER_INTERACTABLES.DroppedItems

-- variables
local ItemService = {}

local function create_item(item_id: string, world: ECR.Registry): ECR.entity?
	local base = ITEM_CONFIGS:FindFirstChild(item_id, true)
	if base == nil then
		warn("Could not find item with item_id " .. item_id .. "!")
		return nil
	end

	--TODO: probably cache item configs here, since they dont change between item entities and will save on memory probably
	local config = require(base.Config) :: any
	--local item_type = config.Type

	local item = world:create()
	world:add(item, CTS.Item)
	world:set(item, CTS.ItemConfig, config)
	world:set(item, CTS.ItemIntName, config.ItemIntName)

	if math.random(1, 5) == 1 then
		warn("item " .. item .. " has an empty mag")
		world:set(item, CTS.Magazine, 0)
		task.spawn(function()
			task.wait(math.random(2, 5))
			local mag = math.random(1, 30)
			warn("setting item " .. item .. "'s mag to " .. mag)
			world:set(item, CTS.Magazine, mag)
		end)
	end

	--[[if item_type=="Ammo" then

	else
	end]]

	return item
end

local function spawn_item(item_id: string, pos: Vector3, world: ECR.Registry, initial: boolean): number?
	local item = create_item(item_id, world)
	if not item then
		warn("ERROR: failed to create item for " .. item_id)
		return nil
	end
	--raycast down from the pos until hits a surface
	local raycastResult = workspace:Raycast(pos, Vector3.new(0, -10, 0))

	local item_pos = raycastResult and raycastResult.Position + raycastResult.Normal or pos

	--TODO: move this to its own function later when we implement dropping items
	--TODO: use the item worldmodel instead
	local dropped_item = Instance.new("Part")
	dropped_item.Anchored = true
	dropped_item.CanCollide = false
	dropped_item.Material = Enum.Material.Grass
	dropped_item.Color = Color3.fromRGB(math.random(0, 255), math.random(0, 255), math.random(0, 255))
	dropped_item.Transparency = 0
	dropped_item.Size = Vector3.new(2, 2, 2)
	dropped_item.Name = world:try_get(item, CTS.ItemIntName) :: string
	dropped_item.CFrame = CFrame.new(item_pos)
	dropped_item.Orientation = Vector3.new(0, math.random(-360, 360), 0)

	dropped_item:SetAttribute("id", item)
	dropped_item.Parent = DROPPED_ITEMS

	CollectionService:AddTag(dropped_item, "Item")

	--if not initial then
	--end
	return item
end

function ItemService.spawn_items(world: ECR.Registry)
	local MAP_INFO = MAP:WaitForChild("MapInfo")
	local ITEM_SPAWNS = MAP_INFO:WaitForChild("ItemSpawns")

	local spawn_points = {}
	local item_ent_table = {}

	for _, v in ITEM_SPAWNS:GetChildren() do
		table.insert(spawn_points, { item_type = v.Name, pos = v.Position })
		v:Destroy()
	end

	for _, point in spawn_points do
		local pos = point.pos
		local item_type = point.item_type
		local items = LOOT_TABLE[item_type]
		local pool = {}

		for _, item in items do
			for _ = 1, SPAWN_RATES[item] do
				table.insert(pool, item)
			end
		end

		local item_entity = spawn_item(pool[math.random(#pool)], pos, world, true) :: number
		--table.insert(item_ent_table, item_entity)
		item_ent_table[item_entity] = {
			config = world:try_get(item_entity, CTS.ItemConfig),
			int_name = world:try_get(item_entity, CTS.ItemIntName),
		}
	end

	REMOTES.initial_item_replication.fire_all({ items = item_ent_table })
end

return ItemService
