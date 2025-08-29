-- Fly Script with Toggle Menu and Square Logo
-- Made by ChatGPT

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local humanoidRootPart = char:WaitForChild("HumanoidRootPart")

local flying = false
local flySpeed = 10 -- default speed
local bodyGyro, bodyVelocity

-- 📁 UI Setup
local screenGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
screenGui.Name = "FlyGUI"
screenGui.ResetOnSpawn = false

-- 🖼️ Logo (Menu Button)
local logoButton = Instance.new("ImageButton")
logoButton.Name = "LogoButton"
logoButton.Size = UDim2.new(0, 60, 0, 60)
logoButton.Position = UDim2.new(0, 20, 0, 20)
logoButton.Image = "rbxassetid://101869924814584" -- ✅ đã chèn mã logo
logoButton.BackgroundTransparency = 1
logoButton.Parent = screenGui

-- 🧭 Fly Menu (ẩn hiện khi click logo)
local flyMenu = Instance.new("Frame")
flyMenu.Name = "FlyMenu"
flyMenu.Size = UDim2.new(0, 220, 0, 130)
flyMenu.Position = UDim2.new(0, 20, 0, 90)
flyMenu.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
flyMenu.Visible = false
flyMenu.BorderSizePixel = 0
flyMenu.Parent = screenGui

-- 🕊️ Button Fly
local flyButton = Instance.new("TextButton")
flyButton.Size = UDim2.new(0, 200, 0, 40)
flyButton.Position = UDim2.new(0, 10, 0, 10)
flyButton.Text = "🕊️ Bật/Tắt Bay"
flyButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
flyButton.TextColor3 = Color3.new(1, 1, 1)
flyButton.TextScaled = true
flyButton.Parent = flyMenu

-- 🧪 Slider + Speed Label
local slider = Instance.new("TextButton")
slider.Size = UDim2.new(0, 180, 0, 20)
slider.Position = UDim2.new(0, 20, 0, 60)
slider.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
slider.Text = ""
slider.AutoButtonColor = false
slider.Parent = flyMenu

local knob = Instance.new("Frame")
knob.Size = UDim2.new(0, 10, 1, 0)
knob.Position = UDim2.new(flySpeed / 15, -5, 0, 0)
knob.BackgroundColor3 = Color3.new(1, 1, 1)
knob.BorderSizePixel = 0
knob.Parent = slider

local percentLabel = Instance.new("TextLabel")
percentLabel.Size = UDim2.new(1, 0, 0, 20)
percentLabel.Position = UDim2.new(0, 0, 1, 5)
percentLabel.Text = "Tốc độ: " .. math.floor((flySpeed / 15) * 100) .. "%"
percentLabel.TextColor3 = Color3.new(1, 1, 1)
percentLabel.BackgroundTransparency = 1
percentLabel.TextScaled = true
percentLabel.Parent = flyMenu

-- 🔘 Toggle menu visibility
logoButton.MouseButton1Click:Connect(function()
	flyMenu.Visible = not flyMenu.Visible
end)

-- 🔘 Toggle fly
local function toggleFly()
	if flying then
		if bodyGyro then bodyGyro:Destroy() end
		if bodyVelocity then bodyVelocity:Destroy() end
		char.Humanoid.PlatformStand = false
	else
		bodyGyro = Instance.new("BodyGyro")
		bodyGyro.D = 9e4
		bodyGyro.P = 9e4
		bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
		bodyGyro.CFrame = humanoidRootPart.CFrame
		bodyGyro.Parent = humanoidRootPart

		bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.Velocity = Vector3.zero
		bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
		bodyVelocity.Parent = humanoidRootPart

		char.Humanoid.PlatformStand = true
	end
end

flyButton.MouseButton1Click:Connect(function()
	flying = not flying
	toggleFly()
end)

-- 🎮 PC: F key
UIS.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.F then
		flying = not flying
		toggleFly()
	end
end)

-- 🕹️ Drag to set speed
local dragging = false
slider.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)

RunService.RenderStepped:Connect(function()
	if flying and bodyVelocity and bodyGyro then
		local move = Vector3.zero
		if UIS:IsKeyDown(Enum.KeyCode.W) then move += workspace.CurrentCamera.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.S) then move -= workspace.CurrentCamera.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.A) then move -= workspace.CurrentCamera.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.D) then move += workspace.CurrentCamera.CFrame.RightVector end
		if move.Magnitude > 0 then
			bodyVelocity.Velocity = move.Unit * flySpeed
		else
			bodyVelocity.Velocity = Vector3.zero
		end
		bodyGyro.CFrame = workspace.CurrentCamera.CFrame
	end

	-- update speed if dragging
	if dragging then
		local mouseX = UIS:GetMouseLocation().X
		local absX = slider.AbsolutePosition.X
		local width = slider.AbsoluteSize.X
		local pos = math.clamp(mouseX - absX, 0, width)
		local percent = math.floor((pos / width) * 100)
		local newSpeed = math.clamp(math.floor((percent / 100) * 15), 1, 15)
		flySpeed = newSpeed
		knob.Position = UDim2.new(pos / width, -5, 0, 0)
		percentLabel.Text = "Tốc độ: " .. percent .. "%"
	end
end)
