--only for testing place
--
local Lighting = game:GetService("Lighting")

local skybox = Instance.new("Sky")
skybox.CelestialBodiesShown = true
skybox.SkyboxBk = "rbxassetid://6444884337"
skybox.SkyboxDn = "rbxassetid://6444884785"
skybox.SkyboxFt = "rbxassetid://6444884337"
skybox.SkyboxRt = "rbxassetid://6444884337"
skybox.SkyboxLf = "rbxassetid://6444884337"
skybox.SkyboxUp = "rbxassetid://6412503613"
skybox.Parent = Lighting

local atmo = Instance.new("Atmosphere")
atmo.Density = 0.7
atmo.Offset = 0
atmo.Color = Color3.fromRGB(200, 200, 200)
atmo.Decay = Color3.fromRGB(106, 112, 125)
atmo.Glare = 0
atmo.Haze = 3
atmo.Parent = Lighting

Lighting.GlobalShadows = true
Lighting.Brightness = 0.5
--[[
local sunRay = Instance.new("SunRaysEffect")
sunRay.Enabled = true
sunRay.Intensity = 0.01
sunRay.Spread = 0.1
sunRay.Parent = Lighting]]
