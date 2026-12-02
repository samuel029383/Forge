--[[ 
DesyncPanel.lua
LocalScript for Roblox that creates a UI panel with a toggle to enable/disable
desync jumping. When enabled, if the player jumps while looking in a different
direction than the camera, the character will be propelled towards the camera's
look direction.

Place this script inside StarterPlayerScripts.
--]]

-- Services
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")
local camera = workspace.CurrentCamera

-- State
local desyncEnabled = false
local connections = {}

-- UI Creation --------------------------------------------------------------

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DesyncPanelGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local panelFrame = Instance.new("Frame")
panelFrame.Name = "PanelFrame"
panelFrame.Size = UDim2.new(0, 250, 0, 150)
panelFrame.Position = UDim2.new(0, 10, 0, 10)
panelFrame.BackgroundTransparency = 0.3
panelFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
panelFrame.BorderSizePixel = 0
panelFrame.Parent = screenGui

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "TitleLabel"
titleLabel.Size = UDim2.new(1, 0, 0, 30)
titleLabel.Position = UDim2.new(0, 0, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Desync Panel"
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 20
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Parent = panelFrame

local toggleButton = Instance.new("TextButton")
toggleButton.Name = "ToggleButton"
toggleButton.Size = UDim2.new(0, 120, 0, 40)
toggleButton.Position = UDim2.new(0, 15, 0, 45)
toggleButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
toggleButton.Text = "Enable"
toggleButton.Font = Enum.Font.SourceSans
toggleButton.TextSize = 18
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.Parent = panelFrame

local statusLabel = Instance.new("TextLabel")
statusLabel.Name = "StatusLabel"
statusLabel.Size = UDim2.new(1, -30, 0, 30)
statusLabel.Position = UDim2.new(0, 15, 0, 95)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.SourceSans
statusLabel.TextSize = 16
statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
statusLabel.Text = "Desync is OFF"
statusLabel.Parent = panelFrame

-- Functions ----------------------------------------------------------------

-- Update UI according to current state
local function updateUI()
	if desyncEnabled then
		toggleButton.Text = "Disable"
		toggleButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
		statusLabel.Text = "Desync is ON"
	else
		toggleButton.Text = "Enable"
		toggleButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
		statusLabel.Text = "Desync is OFF"
	end
end

-- Calculate horizontal direction vector from a CFrame (ignores Y)
local function getHorizontalDirection(cf)
	local look = cf.LookVector
	look = Vector3.new(look.X, 0, look.Z)
	if look.Magnitude == 0 then
		return Vector3.new(0, 0, 0)
	end
	return look.Unit
end

-- Handle jump input
local function onJumpRequested()
	if not desyncEnabled then return end

	-- Current camera direction
	local camDir = getHorizontalDirection(camera.CFrame)

	-- Character's current look direction (based on HumanoidRootPart orientation)
	local charDir = getHorizontalDirection(rootPart.CFrame)

	-- If directions differ significantly, apply impulse towards camera direction
	if camDir ~= Vector3.new(0,0,0) and (camDir - charDir).Magnitude > 0.1 then
		-- Apply a small upward and forward force
		local jumpPower = humanoid.JumpPower
		local velocity = camDir * (jumpPower * 0.6) + Vector3.new(0, jumpPower, 0)
		rootPart.Velocity = velocity
	end
end

-- Connect input for Space key and Gamepad A button
local function connectInput()
	-- Keyboard
	table.insert(connections, UserInputService.JumpRequest:Connect(onJumpRequested))

	-- Gamepad (ButtonA)
	table.insert(connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonA then
			onJumpRequested()
		end
	end))
end

-- Toggle button handler
local function onToggleClicked()
	desyncEnabled = not desyncEnabled
	updateUI()
end

-- Cleanup function
local function cleanup()
	for _, conn in ipairs(connections) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	connections = {}
	if screenGui then
		screenGui:Destroy()
	end
end

-- Initialization -----------------------------------------------------------

toggleButton.MouseButton1Click:Connect(onToggleClicked)
updateUI()
connectInput()

-- Ensure cleanup when the script is removed or player leaves
script.Destroying:Connect(cleanup)
player.AncestryChanged:Connect(function(_, parent)
	if not parent then
		cleanup()
	end
end)
