local anims = {
	--Movement Animations; these are present in every VMAnimation file
	Movement = {
		Idle = "rbxassetid://18720505443",
		Walk = "rbxassetid://18195999336",
		Sprint = "rbxassetid://17562847431",
		Crouch = "rbxassetid://18195999336",
	},
	--Main Animations; these are present in every VMAnimation file
	Main = {
		AirIdle = "rbxassetid://17475328072",

		Equip = "rbxassetid://83877021537327",

		UseItem = "rbxassetid://14559565965",
		UseItem2 = "rbxassetid://14559565965",

		Drop = "rbxassetid://18195999336",

		--offhand animations
		--Holstered only affects the right arm; use Action4
		Holstered = "rbxassetid://18195999336",
		ToggleVisor = "rbxassetid://17563691552",
		LootItem = "rbxassetid://17564141260",
	},
}
return anims
