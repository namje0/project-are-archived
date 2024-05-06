local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SHARED = ReplicatedStorage.Shared
local PACKAGES = SHARED.Packages
local TYPES = require(SHARED.Types)
local ecr = require(PACKAGES.ecr)

return ecr.name({
	--player
	PlayerCharacter = ecr.component() :: number, 
	MovementInput = ecr.component() :: Vector3,
	
	--camera
	CameraTarget = ecr.component() :: Instance,

	--group?
	Player = ecr.tag(),
	Enemy = ecr.tag(),
	Character = ecr.tag(),
	Camera = ecr.tag(),
	Spectator = ecr.tag(),

	--character
	Owner = ecr.component() :: Player,
	Active = ecr.tag(),

	--player statuses
	VisorActive = ecr.tag(),
	FlashlightActive = ecr.tag(),
	RecorderActive = ecr.tag(),

	Health = ecr.component() :: number,

	Model = ecr.component() :: Instance,
})
