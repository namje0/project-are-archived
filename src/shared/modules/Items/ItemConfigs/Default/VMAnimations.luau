local anims = {
	--Movement Animations; these are present in every VMAnimation file
	Movement = {
		Idle = "rbxassetid://18195999336",
		Walk = "rbxassetid://18195999336",
		Sprint = "rbxassetid://18720571104",
		Crouch = "rbxassetid://18195999336",
	},
	--Main Animations; these are present in every VMAnimation file
	Main = {
		AirIdle = "rbxassetid://18195999336",

		Equip = "rbxassetid://18195999336",
		Unequip = "rbxassetid://123458195170312",

		UseItem = "rbxassetid://14559565965",
		UseItem2 = "rbxassetid://14559565965",

		Drop = "rbxassetid://18195999336",

		--offhand animations
		--Holstered only affects the right arm; use Action4
		Holstered = "rbxassetid://18195999336",
		HolsterStart = "rbxassetid://97020662090186",
		ToggleVisor = "rbxassetid://17563691552",
		LootItem = "rbxassetid://17564141260",
	},
}
return anims
