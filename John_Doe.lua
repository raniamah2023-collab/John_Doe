local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")

local remote = ReplicatedStorage:WaitForChild("JohnDoeSlash")

local COOLDOWN_TIME = 1.1
local SLASH_RANGE = 8
local cooldowns = {}

-- Play a sound
local function playSound(soundId, parent, volume)
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://" .. soundId
	sound.Volume = volume or 1
	sound.Parent = parent
	sound:Play()
	Debris:AddItem(sound, 3)
end

-- Red slash visual
local function createRedSlash(position)
	local slash = Instance.new("Part")
	slash.Size = Vector3.new(0.3, 4, 0.3)
	slash.Anchored = true
	slash.CanCollide = false
	slash.Material = Enum.Material.Neon
	slash.Color = Color3.fromRGB(255, 0, 0)
	slash.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(45))
	slash.Parent = workspace

	local particle = Instance.new("ParticleEmitter")
	particle.Color = ColorSequence.new(Color3.fromRGB(255, 0, 0))
	particle.Size = NumberSequence.new(0.7, 0)
	particle.Lifetime = 0.4
	particle.Rate = 90
	particle.Speed = NumberRange.new(10, 18)
	particle.SpreadAngle = Vector2.new(40, 40)
	particle.Parent = slash

	Debris:AddItem(slash, 0.4)
end

-- Turn into John Doe + red sky
local function turnIntoJohnDoe(character)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end

	for _, item in pairs(character:GetChildren()) do
		if item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") or item:IsA("Accessory") then
			item:Destroy()
		end
	end

	local bodyColors = character:FindFirstChildOfClass("BodyColors") or Instance.new("BodyColors")
	bodyColors.Parent = character

	bodyColors.HeadColor3 = Color3.fromRGB(255, 230, 140)
	bodyColors.TorsoColor3 = Color3.fromRGB(255, 230, 140)
	bodyColors.LeftArmColor3 = Color3.fromRGB(20, 20, 20)
	bodyColors.RightArmColor3 = Color3.fromRGB(20, 20, 20)
	bodyColors.LeftLegColor3 = Color3.fromRGB(140, 200, 255)
	bodyColors.RightLegColor3 = Color3.fromRGB(140, 200, 255)

	local head = character:FindFirstChild("Head")
	if head then
		local face = head:FindFirstChildOfClass("Decal") or Instance.new("Decal")
		face.Name = "face"
		face.Texture = "rbxasset://textures/face.png"
		face.Parent = head
	end

	local torso = character:FindFirstChild("Torso")
	if torso and not character:FindFirstChild("Corruption") then
		local corruption = Instance.new("Part")
		corruption.Name = "Corruption"
		corruption.Size = Vector3.new(1.2, 2.2, 0.6)
		corruption.Color = Color3.fromRGB(15, 15, 15)
		corruption.Material = Enum.Material.SmoothPlastic
		corruption.CanCollide = false
		corruption.Parent = character

		local weld = Instance.new("Weld")
		weld.Part0 = torso
		weld.Part1 = corruption
		weld.C0 = CFrame.new(1.1, 0, 0)
		weld.Parent = corruption
	end

	local root = character:FindFirstChild("HumanoidRootPart")
	if root and not root:FindFirstChild("Aura") then
		local aura = Instance.new("ParticleEmitter")
		aura.Name = "Aura"
		aura.Color = ColorSequence.new(Color3.fromRGB(255, 50, 50))
		aura.Size = NumberSequence.new(0.35, 0)
		aura.Lifetime = 1.2
		aura.Rate = 25
		aura.Speed = NumberRange.new(2, 5)
		aura.SpreadAngle = Vector2.new(60, 60)
		aura.Parent = root
	end

	-- Red sky
	Lighting.FogColor = Color3.fromRGB(180, 0, 0)
	Lighting.FogEnd = 600
	Lighting.Ambient = Color3.fromRGB(90, 0, 0)
	Lighting.OutdoorAmbient = Color3.fromRGB(120, 0, 0)
	Lighting.Brightness = 1.5
end

-- When player spawns
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		task.wait(0.5)
		turnIntoJohnDoe(character)
	end)
end)

-- Slash + sounds
remote.OnServerEvent:Connect(function(player)
	if cooldowns[player] then return end

	local character = player.Character
	if not character then return end

	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	cooldowns[player] = true

	-- Slash sound
	playSound("12222216", root, 1.5) -- swing / slash sound

	local slashPos = root.Position + (root.CFrame.LookVector * 4) + Vector3.new(0, 1, 0)
	createRedSlash(slashPos)

	for _, otherPlayer in pairs(Players:GetPlayers()) do
		if otherPlayer \~= player then
			local otherChar = otherPlayer.Character
			if otherChar then
				local otherRoot = otherChar:FindFirstChild("HumanoidRootPart")
				local otherHumanoid = otherChar:FindFirstChildOfClass("Humanoid")

				if otherRoot and otherHumanoid and otherHumanoid.Health > 0 then
					local distance = (otherRoot.Position - root.Position).Magnitude
					local direction = (otherRoot.Position - root.Position).Unit
					local look = root.CFrame.LookVector

					if distance <= SLASH_RANGE and direction:Dot(look) > 0.5 then
						otherHumanoid.Health = 0
						createRedSlash(otherRoot.Position)

						-- Kill sound
						playSound("12222225", otherRoot, 2)
					end
				end
			end
		end
	end

	task.wait(COOLDOWN_TIME)
	cooldowns[player] = nil
end)-- Slash + sounds
remote.OnServerEvent:Connect(function(player)
	if cooldowns[player] then return end

	local character = player.Character
	if not character then return end

	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	cooldowns[player] = true

	-- Better slash sound
	local slashSound = Instance.new("Sound")
	slashSound.SoundId = "rbxassetid://12222216" -- slash / swing sound
	slashSound.Volume = 2
	slashSound.Parent = root
	slashSound:Play()
	game:GetService("Debris"):AddItem(slashSound, 2)

	local slashPos = root.Position + (root.CFrame.LookVector * 4) + Vector3.new(0, 1, 0)
	createRedSlash(slashPos)

	for _, otherPlayer in pairs(Players:GetPlayers()) do
		if otherPlayer \~= player then
			local otherChar = otherPlayer.Character
			if otherChar then
				local otherRoot = otherChar:FindFirstChild("HumanoidRootPart")
				local otherHumanoid = otherChar:FindFirstChildOfClass("Humanoid")

				if otherRoot and otherHumanoid and otherHumanoid.Health > 0 then
					local distance = (otherRoot.Position - root.Position).Magnitude
					local direction = (otherRoot.Position - root.Position).Unit
					local look = root.CFrame.LookVector

					if distance <= SLASH_RANGE and direction:Dot(look) > 0.5 then
						otherHumanoid.Health = 0
						createRedSlash(otherRoot.Position)

						-- Kill sound
						local killSound = Instance.new("Sound")
						killSound.SoundId = "rbxassetid://12222225"
						killSound.Volume = 2.5
						killSound.Parent = otherRoot
						killSound:Play()
						game:GetService("Debris"):AddItem(killSound, 2)
					end
				end
			end
		end
	end

	task.wait(COOLDOWN_TIME)
	cooldowns[player] = nil
end)
