local module = {}

function module.Create(self, item)
	local itemModule = {}

	function itemModule.Connect()
		-- called when the item is first initialized on the client
	end

	function itemModule.Disconnect() end

	function itemModule.Equip() end

	function itemModule.Unequip() end

	function itemModule.Activate() end

	function itemModule.Deactivate() end

	return itemModule
end

return module
