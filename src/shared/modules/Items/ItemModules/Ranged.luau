local CHARACTER_MODULE = require("@client/modules/Character")
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")

local module = {}

function module.create(self, item)
	local item_module = {
		item = item,
		equipped = false,
		connections = {},
	}

	function item_module.connect()
		-- called when the item is first initialized on the client
		print("basic connected")
	end

	function item_module.disconnect()
		-- called when the item leaves the client's control
		for _, connection in pairs(self.connections) do
			connection:Disconnect()
		end
		self.connections = {}
	end

	function item_module.equip()
		-- called when the item is equipped
		self.equipped = true
	end

	function item_module.unequip()
		-- called when the item is unequipped
		self.equipped = false
	end

	function item_module.reload(player: Player, world: ECR.Registry)
		-- called when the item is activated
		--TODO: get player?
		local player_entity_id = player:GetAttribute("id") :: number
		local character_entity_id = world:try_get(player_entity_id, CTS.PlayerCharacter)
		if character_entity_id then
			CHARACTER_MODULE.change_action(character_entity_id, world, "Reload")
		end
		print("reload")
	end

	function item_module.activate(player: Player, world: ECR.Registry)
		-- called when the item is activated
		--TODO: get player?
		local player_entity_id = player:GetAttribute("id") :: number
		local character_entity_id = world:try_get(player_entity_id, CTS.PlayerCharacter)
		if character_entity_id then
			CHARACTER_MODULE.change_action(character_entity_id, world, "Shoot")
		end
		print("shootgun")
	end

	function item_module.deactivate(player: Player, world: ECR.Registry)
		-- called when then item is deactivated
		print("deactivate shootgun")
	end

	function item_module.activate2(player: Player, world: ECR.Registry)
		-- called when the item is activated RMB
		print("aim")
	end

	function item_module.deactivate2()
		-- called when then item is deactivated RMB
		print("deactivate aim")
	end

	return item_module
end

return module
