local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SHARED = ReplicatedStorage.Shared
local PACKAGES = SHARED.Packages
local TYPES = require(SHARED.Types)
local ecr = require(PACKAGES.ecr)

return ecr.name({
	--player
	PlayerCharacter = ecr.component() :: number,
	PlayerInput = ecr.component() :: string,
	PlayerLastAction = ecr.component() :: string,

	--player inventory
	CurrentItem = ecr.component() :: number,
	MaxInventory = ecr.component() :: number,
	Inventory = ecr.component() :: TYPES.Inventory,
	InventorySlots = ecr.component() :: TYPES.InventorySlots,

	--player PDA
	PDAFocused = ecr.tag(),
	PDAOpen = ecr.tag(),

	--camera
	CameraTarget = ecr.component() :: Instance,
	Viewmodel = ecr.component() :: TYPES.Viewmodel,
	PDAViewmodel = ecr.component() :: Model?,
	HUDViewmodel = ecr.component() :: Model?,
	ThirdPerson = ecr.tag(),

	--group?
	Player = ecr.tag(),
	Enemy = ecr.tag(),
	Character = ecr.tag(),
	Camera = ecr.tag(),
	Spectator = ecr.tag(),

	--item
	Item = ecr.tag(),
	ItemHolstered = ecr.tag(),
	ItemType = ecr.component() :: string,
	ItemIntName = ecr.component() :: string,
	ItemConfig = ecr.component() :: any, --TODO: type this to itemConfig table
	ItemOwner = ecr.component() :: Player,
	--Ammo/Basic
	ItemStack = ecr.component() :: number,
	--ranged weapon
	Magazine = ecr.component() :: number,

	--character
	Owner = ecr.component() :: Player,
	ModelType = ecr.component() :: string,
	MovementSpeed = ecr.component() :: number,
	Active = ecr.tag(),
	Sprinting = ecr.tag(),
	Crouching = ecr.tag(),
	LastAction = ecr.component() :: string,
	Holstered = ecr.tag(),

	--player statuses
	LightActive = ecr.tag(),
	RecorderActive = ecr.tag(),

	Health = ecr.component() :: number,
	Stamina = ecr.component() :: number,

	--generic
	Model = ecr.component() :: Model,
})
