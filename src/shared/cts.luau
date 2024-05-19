local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SHARED = ReplicatedStorage.Shared
local PACKAGES = SHARED.Packages
local TYPES = require(SHARED.Types)
local ecr = require(PACKAGES.ecr)

return ecr.name({
	--player
	PlayerCharacter = ecr.component() :: number,
	PlayerInput = ecr.component() :: string,
	CurrentItem = ecr.component() :: string,

	--camera
	CameraTarget = ecr.component() :: Instance,
	Viewmodel = ecr.component() :: TYPES.Viewmodel,
	ThirdPerson = ecr.tag(),

	--group?
	Player = ecr.tag(),
	Enemy = ecr.tag(),
	Character = ecr.tag(),
	Camera = ecr.tag(),
	Spectator = ecr.tag(),

	--character
	Owner = ecr.component() :: Player,
	ModelType = ecr.component() :: string,
	Active = ecr.tag(),
	Sprinting = ecr.tag(),

	--player statuses
	VisorActive = ecr.tag(),
	FlashlightActive = ecr.tag(),
	RecorderActive = ecr.tag(),

	Health = ecr.component() :: number,

	Model = ecr.component() :: Model,
})
