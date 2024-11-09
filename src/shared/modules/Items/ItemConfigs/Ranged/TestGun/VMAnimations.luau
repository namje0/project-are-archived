local anims = {
	--Movement Animations; these are present in every VMAnimation file
	Movement = {
		Idle = "rbxassetid://18720505443",
		Walk = "rbxassetid://18720505443",
		Sprint = "rbxassetid://18720571104",
		Crouch = "rbxassetid://18720505443",
	},
	--Main Animations; these are present in every VMAnimation file
	Main = {
		AirIdle = "rbxassetid://18720505443",

		Equip = "rbxassetid://83877021537327",
		Unequip = "rbxassetid://123458195170312",
		HolsterUnequip = "rbxassetid://73234456013291",

		UseItem = "rbxassetid://14559565965",
		UseItem2 = "rbxassetid://14559565965",

		Drop = "rbxassetid://18195999336",

		--offhand animations
		--Holstered only affects the right arm; use Action4
		Holstered = "rbxassetid://140627920854458",
		HolsterStart = "rbxassetid://97020662090186",
		ToggleVisor = "rbxassetid://17563691552",
		LootItem = "rbxassetid://17564141260",
	},
	--Ranged Animations
	Ranged = {
		Fire = "rbxassetid://18720499620",
		Reload = "rbxassetid://80653885409728",
		PanicReload = "rbxassetid://139314759630047",
		TacReload = "rbxassetid://80653885409728",
	},
}
return anims
