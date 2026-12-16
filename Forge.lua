--[[ 
Brookhaven Fun Panel
Creates an interactive logo that opens a main panel with a "Diversão" category.
The "Skin All" button copies the local player's current appearance to all other players in the server.
Place this LocalScript inside a ScreenGui.
--]]

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- Helper function to create UI elements
local function createInstance(className, props, parent)
    local obj = Instance.new(className)
    for prop, value in pairs(props or {}) do
        obj[prop] = value
    end
    if parent then
        obj.Parent = parent
    end
    return obj
end

-- UI constants
local LOGO_SIZE = UDim2.new(0, 100, 0, 100)
local PANEL_SIZE = UDim2.new(0, 300, 0, 400)
local PANEL_BG_COLOR = Color3.fromRGB(30, 30, 30)
local PANEL_TRANSPARENCY = 0.2
local BUTTON_COLOR = Color3.fromRGB(50, 150, 250)
local BUTTON_HOVER_COLOR = Color3.fromRGB(70, 170, 255)
local TEXT_COLOR = Color3.fromRGB(255, 255, 255)

-- Create ScreenGui if not already present
local screenGui = createInstance("ScreenGui", {
    Name = "BrookhavenFunPanelGui",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, playerGui)

-- Create interactive logo (ImageButton)
local logoButton = createInstance("ImageButton", {
    Name = "FunLogo",
    Size = LOGO_SIZE,
    Position = UDim2.new(0, 10, 0, 10),
    BackgroundTransparency = 1,
    Image = "rbxassetid://6031075935", -- generic Roblox logo placeholder
    ScaleType = Enum.ScaleType.Fit,
    AnchorPoint = Vector2.new(0,0)
}, screenGui)

-- Hover effect for logo
logoButton.MouseEnter:Connect(function()
    logoButton.ImageColor3 = Color3.fromRGB(200,200,200)
end)
logoButton.MouseLeave:Connect(function()
    logoButton.ImageColor3 = Color3.fromRGB(255,255,255)
end)

-- Main panel (initially hidden)
local mainPanel = createInstance("Frame", {
    Name = "MainPanel",
    Size = PANEL_SIZE,
    Position = UDim2.new(0.5, -PANEL_SIZE.X.Offset/2, 0.5, -PANEL_SIZE.Y.Offset/2),
    BackgroundColor3 = PANEL_BG_COLOR,
    BackgroundTransparency = PANEL_TRANSPARENCY,
    Visible = false,
    BorderSizePixel = 0,
    Active = true,
    Draggable = true
}, screenGui)

-- Title label
local titleLabel = createInstance("TextLabel", {
    Name = "Title",
    Size = UDim2.new(1,0,0,40),
    BackgroundTransparency = 1,
    Text = "Brookhaven Fun Panel",
    Font = Enum.Font.SourceSansBold,
    TextSize = 24,
    TextColor3 = TEXT_COLOR,
    TextXAlignment = Enum.TextXAlignment.Center,
    Position = UDim2.new(0,0,0,0)
}, mainPanel)

-- Category label
local categoryLabel = createInstance("TextLabel", {
    Name = "CategoryLabel",
    Size = UDim2.new(1,0,0,30),
    BackgroundTransparency = 1,
    Text = "Diversão",
    Font = Enum.Font.SourceSans,
    TextSize = 20,
    TextColor3 = TEXT_COLOR,
    TextXAlignment = Enum.TextXAlignment.Left,
    Position = UDim2.new(0,10,0,50)
}, mainPanel)

-- Skin All button
local skinAllButton = createInstance("TextButton", {
    Name = "SkinAllButton",
    Size = UDim2.new(1, -20, 0, 40),
    Position = UDim2.new(0,10,0,90),
    BackgroundColor3 = BUTTON_COLOR,
    Text = "Skin All",
    Font = Enum.Font.SourceSans,
    TextSize = 18,
    TextColor3 = TEXT_COLOR,
    BorderSizePixel = 0
}, mainPanel)

-- Hover effect for button
local function setButtonHover(button, normalColor, hoverColor)
    button.MouseEnter:Connect(function()
        button.BackgroundColor3 = hoverColor
    end)
    button.MouseLeave:Connect(function()
        button.BackgroundColor3 = normalColor
    end)
end
setButtonHover(skinAllButton, BUTTON_COLOR, BUTTON_HOVER_COLOR)

-- Function to copy appearance
local function applySkinToAll()
    local description = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("HumanoidDescription")
    if not description then
        -- Fallback: get description from player
        description = Players:GetHumanoidDescriptionFromUserId(localPlayer.UserId)
    end
    if not description then
        warn("Could not obtain local player's appearance.")
        return
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= localPlayer then
            -- Ensure character exists
            if plr.Character then
                local humanoid = plr.Character:FindFirstChildOfClass("Humanoid")
                if humanoid then
                    humanoid:ApplyDescription(description)
                end
            else
                -- Force character load then apply
                plr:LoadCharacter()
                plr.CharacterAdded:Wait()
                local humanoid = plr.Character:FindFirstChildOfClass("Humanoid")
                if humanoid then
                    humanoid:ApplyDescription(description)
                end
            end
        end
    end
end

-- Button click handler
skinAllButton.MouseButton1Click:Connect(function()
    applySkinToAll()
    -- Optional feedback
    StarterGui:SetCore("SendNotification", {
        Title = "Brookhaven Fun Panel",
        Text = "Your skin has been applied to everyone!",
        Duration = 3
    })
end)

-- Toggle panel visibility when logo is clicked
logoButton.MouseButton1Click:Connect(function()
    mainPanel.Visible = not mainPanel.Visible
end)

-- Close panel when clicking outside (optional)
local function onInputBegan(input, gameProcessed)
    if gameProcessed then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        if mainPanel.Visible and not mainPanel:IsAncestorOf(game:GetService("UserInputService"):GetMouseLocation()) then
            -- Simple check: if click not on panel, hide it
            mainPanel.Visible = false
        end
    end
end
-- Not adding global listener to avoid interfering with other UI; user can close via logo click again.
