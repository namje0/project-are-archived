--!strict

-- constants
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local ITEM_MODULE = require("@server/modules/Game/ItemService")
local REMOTES = require("@remotes/Server")
local TYPES = require("@shared/types")
local LOOT_DISTANCE = 7.5

local function equip_item(world: ECR.Registry, player: Player, item: ECR.entity)
	print("equipping item " .. item .. " for " .. player.Name)
	local player_id = player:GetAttribute("id") :: number
	world:set(player_id, CTS.CurrentItem, item)
end

local function unequip_item(world: ECR.Registry, player: Player, item: ECR.entity)
	print("unequipping item " .. item .. " for " .. player.Name)
	local player_id = player:GetAttribute("id") :: number
	world:remove(player_id, CTS.CurrentItem)
end

--TODO: probably move these to its own module, once we set the player's inventory on game start to what they had equipped before going in
local function add_item(world: ECR.Registry, player: Player, player_entity: number, item: Instance)
	local item_id = item:GetAttribute("id") :: number
	if world:try_get(item_id, CTS.ItemOwner) then
		local owner = world:try_get(item_id, CTS.ItemOwner) :: Player
		warn("ERROR: Item " .. item_id .. " already has an owner: " .. owner.Name)
	else
		local inventory = world:try_get(player_entity, CTS.Inventory)
		local max_inventory = world:try_get(player_entity, CTS.MaxInventory)
		if inventory and max_inventory then
			local item_amount = inventory.amount_of_items
			if item_amount < max_inventory then
				world:set(item_id, CTS.ItemOwner, player)
				item:Destroy()
			else
				warn("ERROR: inv full")
			end
		else
			warn("ERROR: no inventory?")
		end
	end
end

local function drop_item(
	world: ECR.Registry,
	player: Player,
	player_entity: number,
	item: ECR.entity,
	position: Vector3
)
	local owner = world:try_get(item, CTS.ItemOwner) :: Player
	if not owner then
		warn("ERROR: " .. item .. " has no owner when " .. player.Name .. "attempted to drop it")
		return
	elseif owner ~= player then
		warn("ERROR: " .. player.Name .. " attempted to drop item  " .. item .. " which belongs to: " .. owner.Name)
		return
	end

	world:remove(item, CTS.ItemOwner)
	ITEM_MODULE.spawn_item(item, position, world)
end

return function(world: ECR.Registry)
	REMOTES.equip_item.set_callback(function(player, packet)
		local item = packet.item :: number
		local item_owner = world:try_get(item, CTS.ItemOwner)
		if item_owner == player then
			equip_item(world, player, item)
		end
	end)

	REMOTES.holster_item.set_callback(function(player, packet)
		local item = packet.item :: number
		local item_owner = world:try_get(item, CTS.ItemOwner)
		if item_owner == player then
			unequip_item(world, player, item)
		end
	end)

	REMOTES.loot_item.set_callback(function(player, packet)
		local item = packet.item :: Model

		local player_entity = player:GetAttribute("id") :: number
		local character = world:try_get(player_entity, CTS.PlayerCharacter)
		if character then
			local character_model = world:try_get(character, CTS.Model) :: Model
			local root_part = character_model.PrimaryPart :: BasePart
			local item_part = item.PrimaryPart :: BasePart
			local distance = (root_part.Position - item_part.Position).Magnitude
			if distance < LOOT_DISTANCE * 1.2 then
				add_item(world, player, player_entity, item)
			else
				warn("player " .. player.Name .. " is not within distance to loot " .. item.Name)
			end
		end
	end)

	REMOTES.drop_item.set_callback(function(player, packet)
		local item = packet.item :: ECR.entity

		local player_entity = player:GetAttribute("id") :: number
		local character = world:try_get(player_entity, CTS.PlayerCharacter)
		if character then
			local character_model = world:try_get(character, CTS.Model) :: Model
			local root_part = character_model.PrimaryPart :: BasePart
			local test = world:try_get(item, CTS.ItemIntName) :: string
			warn("player " .. player.Name .. " is trying to drop " .. test)
			drop_item(world, player, player_entity, item, root_part.Position)
		end
	end)

	return function() end
end :: TYPES.StatefulSystem
