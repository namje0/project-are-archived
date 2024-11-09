--!strict

--TODO: split this up into multiple systems later

--handles items, inventory slots

-- services
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TouchInputService = game:GetService("TouchInputService")

-- constants
local CHARACTER_MODULE = require("@client/modules/Character")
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
		local player_entity = PLAYER:GetAttribute("id") :: number
		local character = world:try_get(player_entity, CTS.PlayerCharacter)
		if character then
			CHARACTER_MODULE.change_action(character, world, "EquipItem")
			REMOTES.equip_item.fire({ item = item })
		end
	else
		warn("ERROR: invalid ItemOwner for " .. item .. ": ")
		warn(item_owner)
	end
end

local function unequip_item(world: ECR.Registry, item: ECR.entity)
	--check for itemowner
	local item_owner = world:try_get(item, CTS.ItemOwner)
	local player_entity = PLAYER:GetAttribute("id") :: number
	local character = world:try_get(player_entity, CTS.PlayerCharacter)
	if character then
		CHARACTER_MODULE.change_action(character, world, "UnequipItem")
		task.wait(0.4)
	end
	if item_owner and item_owner == PLAYER then
		print("attempt to unequip item: " .. item)
		current_slot = 0
		REMOTES.holster_item.fire({ item = item })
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
		local equipped_item = world:try_get(PLAYER:GetAttribute("id") :: number, CTS.CurrentItem)
		if item == 0 then
			--change to holstered for an empty slot

			if equipped_item then
				print("change to holster")
				unequip_item(world, item)
			end
		else
			equip_item(world, item)
		end
	end
end

local function unequip_slot(world: ECR.Registry, slot: number)
	local equipped_item = world:try_get(PLAYER:GetAttribute("id") :: number, CTS.CurrentItem)
	if not equipped_item then
		return
	end
	local player_id = PLAYER:GetAttribute("id") :: number
	local inv_slots = world:try_get(player_id, CTS.InventorySlots)
	if inv_slots then
		local item = inv_slots[slot]
		unequip_item(world, item)
		task.wait(0.3)
	end
end

local function get_slotted_item(world: ECR.Registry, slot: number): number
	local player_id = PLAYER:GetAttribute("id") :: number
	local inv_slots = world:try_get(player_id, CTS.InventorySlots)
	if inv_slots then
		local item = inv_slots[slot]
		if item then
			return item
		end
	end
	return 0
end

local function get_slot(world: ECR.Registry, item: ECR.entity): number?
	local player_id = PLAYER:GetAttribute("id") :: number
	local inv_slots = world:try_get(player_id, CTS.InventorySlots)
	if inv_slots then
		for i, v in inv_slots do
			warn(v, tonumber(item))
			if tonumber(v) == tonumber(item) then
				return i
			end
		end
	end
	return nil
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

local function remove_slot(world: ECR.Registry, slot: number)
	local player_id = PLAYER:GetAttribute("id") :: number
	local inv_slots = world:try_get(player_id, CTS.InventorySlots)
	if inv_slots then
		local item = inv_slots[slot]
		if item ~= 0 then
			inv_slots[slot] = 0
			world:set(player_id, CTS.InventorySlots, inv_slots)
			warn("slot removed for item")
			warn(world:try_get(player_id, CTS.InventorySlots))
		end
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
		local player = world:try_get(entity, CTS.ItemOwner)
		if not player then
			return
		end
		local player_id = player:GetAttribute("id") :: number
		local local_player_id = PLAYER:GetAttribute("id") :: number
		if local_player_id == player_id then
			local inventory = world:try_get(player_id, CTS.Inventory)
			if inventory then
				--remove from inventory
				local id = tonumber(entity) :: number
				if inventory.items[id] then
					inventory.items[id] = nil
					inventory.amount_of_items -= 1
					world:set(player_id, CTS.Inventory, inventory)
					print("updated item inventory (removal) for on CLIENT " .. player.Name)
					print(world:try_get(player_id, CTS.Inventory))

					--handle item
					local item_slot = get_slot(world, id)
					if not item_slot then
						warn("item slot not found while removing????")
					else
						remove_slot(world, item_slot)
					end
				end
			else
				warn("ERROR: no inventory?")
			end
		else
			print("item owned is not for " .. PLAYER.Name .. ", it is for " .. player.Name)
		end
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
			--TODO: why call equipped_item everytime, get when it changes and put it into a variable
			if key:match("use_item_2") then
				local equipped_item = world:try_get(PLAYER:GetAttribute("id") :: number, CTS.CurrentItem)
				if equipped_item then
					if world:has(PLAYER:GetAttribute("id"), CTS.Holstered) then
						continue
					end
					if not release then
						handled_items[equipped_item].activate2()
					else
						handled_items[equipped_item].deactivate2()
					end
				end
			elseif key:match("use_item") then
				local equipped_item = world:try_get(PLAYER:GetAttribute("id") :: number, CTS.CurrentItem)
				if equipped_item then
					if world:has(PLAYER:GetAttribute("id"), CTS.Holstered) then
						continue
					end
					if not release then
						handled_items[equipped_item].activate(PLAYER, world)
					else
						handled_items[equipped_item].deactivate()
					end
				end
			elseif key:match("reload") then
				--TODO: get item type - only proceed if its ranged (or other item that uses the reload key)
				local equipped_item = world:try_get(PLAYER:GetAttribute("id") :: number, CTS.CurrentItem)
				if equipped_item then
					if world:has(PLAYER:GetAttribute("id"), CTS.Holstered) then
						continue
					end
					if not release then
						handled_items[equipped_item].reload(PLAYER, world)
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
					unequip_slot(world, current_slot)
					continue
				elseif number > max_slots then
					continue
				end
				--[[if get_slotted_item(world, current_slot) ~= 0 and get_slotted_item(world, number) == 0 then
					print(number)
					unequip_slot(world, current_slot)
				end]]
				unequip_slot(world, current_slot)
				equip_slot(world, number)
				current_slot = number
			elseif key:match("pda") and not release then
				local player_id = PLAYER:GetAttribute("id") :: number
				local inv_slots = world:try_get(player_id, CTS.InventorySlots)
				print(inv_slots)
			elseif key:match("drop_item") and not release then
				local player_entity = PLAYER:GetAttribute("id") :: number
				local character = world:try_get(player_entity, CTS.PlayerCharacter)
				if character then
					local equipped_item = world:try_get(PLAYER:GetAttribute("id") :: number, CTS.CurrentItem)
					if equipped_item then
						unequip_item(world, equipped_item)
						CHARACTER_MODULE.change_action(character, world, "LootItem")
						REMOTES.drop_item.fire({ item = equipped_item })
					end
				end
			end
		end
	end
end :: TYPES.StatefulSystem
