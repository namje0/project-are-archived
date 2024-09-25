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

		UseItem = "rbxassetid://14559565965",
		UseItem2 = "rbxassetid://14559565965",

		Drop = "rbxassetid://18195999336",

		--offhand animations
		--Holstered only affects the right arm; use Action4
		Holstered = "rbxassetid://93123283887310",
		ToggleVisor = "rbxassetid://17563691552",
		LootItem = "rbxassetid://17564141260",
	},
	--Ranged Animations
	Ranged = {
		Fire = "rbxassetid://18720499620",
		Reload = "rbxassetid://18720492652",
		TacReload = "rbxassetid://18720492652",
	},
}
return anims
