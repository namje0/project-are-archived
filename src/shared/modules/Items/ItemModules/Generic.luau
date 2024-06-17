local module = {}

function module.create(self, item)
	local item_module = {
		item = item,
		equipped = false,
		connections = {},
	}

	function item_module.connect()
		-- called when the item is first initialized on the client
		-- not sure what could be needed here, leave it for now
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

	function item_module.activate()
		-- called when the item is activated
		print("activate basic")
	end

	function item_module.deactivate()
		-- called when then item is deactivated
		print("deactivate basic")
	end

	return item_module
end

return module
