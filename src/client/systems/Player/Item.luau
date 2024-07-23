--!strict

--TODO: split this up into multiple systems later

--handles items, inventory slots

-- services
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TouchInputService = game:GetService("TouchInputService")

-- constants
local SHARED = ReplicatedStorage.Shared
local MODULES = SHARED.Modules
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Client")
local TYPES = require("@shared/types")
local PLAYER = Players.LocalPlayer
local ASSETS = SHARED:WaitForChild("Assets")
local ITEMS = MODULES.Items
local ITEMS_ASSETS = ASSETS.Items
local ITEM_CONFIGS = ITEMS.ItemConfigs
local ITEM_MODULES = ITEMS.ItemModules

--variables
local input_queue = ECR.queue()
--local item_queue = ECR.queue()

local cached_configs = {}
local handled_items = {}

--slot 0 = holster
local max_slots = 0
local current_slot = 0

local function handle_item(world: ECR.Registry, item: ECR.entity)
	local config = world:try_get(item, CTS.ItemConfig)
	local module
	if cached_configs[config.Type] then
		module = cached_configs[config.Type]
	else
		if ITEM_MODULES:FindFirstChild(config.Type) then
			module = require(ITEM_MODULES:FindFirstChild(config.Type)) :: any
			cached_configs[config.Type] = module
		end
	end
	if module then
		local item_module = module:create(item)

		handled_items[item] = item_module
		item_module:connect()
	else
		warn("ERROR: Item module for " .. config.Type .. " not FOUND")
	end
end

local function equip_item(world: ECR.Registry, item: ECR.entity)
	--check for itemowner
	local item_owner = world:try_get(item, CTS.ItemOwner)
	if item_owner and item_owner == PLAYER then
		print("attempt to equip item: " .. item)
		REMOTES.equip_item.fire({ item = item })
	else
		warn("ERROR: invalid ItemOwner for " .. item .. ": ")
		warn(item_owner)
	end
end

local function update_slots(world: ECR.Registry, new_max_slots: number)
	local slots
	local player_id = PLAYER:GetAttribute("id") :: number
	local inv_slots = world:try_get(player_id, CTS.InventorySlots)
	if inv_slots then
		slots = inv_slots
	else
		slots = {}
	end
	for i = 1, new_max_slots do
		if not slots[i] then
			slots[i] = 0
		end
	end
	max_slots = new_max_slots
	world:set(player_id, CTS.InventorySlots, slots)
end

local function equip_slot(world: ECR.Registry, slot: number)
	local player_id = PLAYER:GetAttribute("id") :: number
	local inv_slots = world:try_get(player_id, CTS.InventorySlots)
	if inv_slots then
		local item = inv_slots[slot]
		if item == 0 then
			--change to holstered for an empty slot
			print("change to holster")
		else
			equip_item(world, item)
		end
	end
end

local function slot_item(world: ECR.Registry, item: ECR.entity)
	local player_id = PLAYER:GetAttribute("id") :: number
	local inv_slots = world:try_get(player_id, CTS.InventorySlots)
	if inv_slots then
		local slot = inv_slots[current_slot]

		if slot == 0 and current_slot ~= 0 then
			print("item sloted into slot " .. current_slot)
			inv_slots[current_slot] = item
			equip_slot(world, current_slot)
		else
			for k, v in pairs(inv_slots) do
				if v == 0 then
					inv_slots[k] = item
					print("vitem sloted into slot " .. k)
					break
				end
			end
		end
		world:set(player_id, CTS.InventorySlots, inv_slots)
		print(world:try_get(player_id, CTS.InventorySlots))
	end
end

return function(world: ECR.Registry)
	world:on_add(CTS.MaxInventory):connect(function(entity: ECR.entity, num)
		local player_id = PLAYER:GetAttribute("id") :: number
		if entity == player_id then
			update_slots(world, num)
		end
	end)

	world:on_change(CTS.MaxInventory):connect(function(entity: ECR.entity, num)
		local player_id = PLAYER:GetAttribute("id") :: number
		if entity == player_id then
			update_slots(world, num)
		end
	end)

	world:on_add(CTS.ItemOwner):connect(function(entity: ECR.entity, player: Player)
		local player_id = player:GetAttribute("id") :: number
		local local_player_id = PLAYER:GetAttribute("id") :: number
		if local_player_id == player_id then
			local inventory = world:try_get(player_id, CTS.Inventory)
			local max_inventory = world:try_get(player_id, CTS.MaxInventory)
			if inventory and max_inventory then
				local item_amount = inventory.amount_of_items
				if item_amount < max_inventory then
					--add to inventory
					local id = tonumber(entity) :: number
					inventory.items[id] = id
					inventory.amount_of_items += 1
					world:set(player_id, CTS.Inventory, inventory)
					print("updated item inventory for on CLIENT " .. player.Name)
					print(world:try_get(player_id, CTS.Inventory))

					--handle item
					print("handle item " .. entity)
					handle_item(world, entity)
					slot_item(world, entity)
				else
					warn("ERROR: inv full")
				end
			else
				warn("ERROR: no inventory?")
			end
		else
			print("item owned is not for " .. PLAYER.Name .. ", it is for " .. player.Name)
		end
	end)

	world:on_remove(CTS.ItemOwner):connect(function(entity: ECR.entity)
		--disconnect the item when the player drops it
	end)

	world:on_add(CTS.PlayerInput):connect(function(_, input: string)
		input_queue:add(input)
	end)
	world:on_change(CTS.PlayerInput):connect(function(_, input: string)
		input_queue:add(input)
	end)

	return function()
		for key in input_queue:iter() do
			local release = string.find(key, "-") and true or false
			if key:match("use_item_2") then
				local equipped_item = world:try_get(PLAYER:GetAttribute("id") :: number, CTS.CurrentItem)
				if equipped_item then
					if not release then
						handled_items[equipped_item].activate2()
					else
						handled_items[equipped_item].deactivate2()
					end
				end
			elseif key:match("use_item") then
				local equipped_item = world:try_get(PLAYER:GetAttribute("id") :: number, CTS.CurrentItem)
				if equipped_item then
					if not release then
						handled_items[equipped_item].activate()
					else
						handled_items[equipped_item].deactivate()
					end
				end
			elseif key:match("slot_") and not release then
				local number = tonumber(string.sub(key, -1)) :: number

				if number == 0 then
					number = 10
				end
				if number == current_slot then
					--unequip later
					warn("tried equipping the same slot as current_slot; set to slot 0 (holster)")
					return
				elseif number > max_slots then
					return
				end
				current_slot = number
				equip_slot(world, current_slot)
			elseif key:match("camera") and not release then
				local player_id = PLAYER:GetAttribute("id") :: number
				local inv_slots = world:try_get(player_id, CTS.InventorySlots)
				print(inv_slots)
			end
		end
	end
end :: TYPES.StatefulSystem
