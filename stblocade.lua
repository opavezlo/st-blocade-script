-- St Blockade Battleground Script by Unclear Executor
-- Версия 2.0 - Полет и скорость бега

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

-- Конфигурация цветов
local colors = {
    darkGray = Color3.fromRGB(35, 35, 40),
    mediumGray = Color3.fromRGB(50, 50, 55),
    lightGray = Color3.fromRGB(70, 70, 75),
    accent = Color3.fromRGB(90, 90, 100),
    text = Color3.fromRGB(220, 220, 230),
    success = Color3.fromRGB(85, 170, 85),
    offline = Color3.fromRGB(120, 120, 130)
}

-- Переменные состояния
local flyEnabled = false
local speedEnabled = false
local flySpeed = 50
local walkSpeed = 25
local guiVisible = true

-- Создание GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BlockadeGUI_" .. math.random(10000, 99999)
screenGui.Parent = player.PlayerGui
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Main Container
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 300, 0, 350)
mainFrame.Position = UDim2.new(0.05, 0, 0.3, 0)
mainFrame.BackgroundColor3 = colors.darkGray
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui

-- Rounded corners
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = mainFrame

-- Title Bar
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 35)
titleBar.Position = UDim2.new(0, 0, 0, 0)
titleBar.BackgroundColor3 = colors.mediumGray
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 12)
titleCorner.Parent = titleBar

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, -40, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "BLOCKADE TOOLS"
title.TextColor3 = colors.text
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = titleBar

-- Close Button
local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.Size = UDim2.new(0, 25, 0, 25)
closeButton.Position = UDim2.new(1, -30, 0.5, -12)
closeButton.AnchorPoint = Vector2.new(0, 0.5)
closeButton.BackgroundColor3 = colors.lightGray
closeButton.BorderSizePixel = 0
closeButton.Text = "×"
closeButton.TextColor3 = colors.text
closeButton.Font = Enum.Font.GothamBold
closeButton.TextSize = 18
closeButton.Parent = titleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = closeButton

-- Content Frame
local contentFrame = Instance.new("Frame")
contentFrame.Name = "ContentFrame"
contentFrame.Size = UDim2.new(1, -20, 1, -45)
contentFrame.Position = UDim2.new(0, 10, 0, 40)
contentFrame.BackgroundTransparency = 1
contentFrame.BorderSizePixel = 0
contentFrame.Parent = mainFrame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 15)
layout.Parent = contentFrame

-- Utility Functions
local function createButton(text)
    local button = Instance.new("TextButton")
    button.Name = text .. "Button"
    button.Size = UDim2.new(1, 0, 0, 40)
    button.BackgroundColor3 = colors.mediumGray
    button.BorderSizePixel = 0
    button.Text = "  " .. text
    button.TextColor3 = colors.text
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 13
    button.TextXAlignment = Enum.TextXAlignment.Left
    button.AutoButtonColor = false
    button.Parent = contentFrame
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = button
    
    local status = Instance.new("Frame")
    status.Name = "Status"
    status.Size = UDim2.new(0, 16, 0, 16)
    status.Position = UDim2.new(1, -25, 0.5, -8)
    status.BackgroundColor3 = colors.offline
    status.BorderSizePixel = 0
    status.Parent = button
    
    local statusCorner = Instance.new("UICorner")
    statusCorner.CornerRadius = UDim.new(0, 8)
    statusCorner.Parent = status
    
    -- Hover effect
    button.MouseEnter:Connect(function()
        button.BackgroundColor3 = colors.accent
    end)
    
    button.MouseLeave:Connect(function()
        button.BackgroundColor3 = colors.mediumGray
    end)
    
    return button, status
end

local function createSlider(text, min, max, default, parent)
    local sliderFrame = Instance.new("Frame")
    sliderFrame.Name = text .. "Slider"
    sliderFrame.Size = UDim2.new(1, 0, 0, 50)
    sliderFrame.BackgroundColor3 = colors.mediumGray
    sliderFrame.BorderSizePixel = 0
    sliderFrame.Parent = parent
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = sliderFrame
    
    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.Size = UDim2.new(1, -10, 0, 20)
    label.Position = UDim2.new(0, 5, 0, 5)
    label.BackgroundTransparency = 1
    label.Text = text .. ": " .. default
    label.TextColor3 = colors.text
    label.Font = Enum.Font.Gotham
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = sliderFrame
    
    local track = Instance.new("Frame")
    track.Name = "Track"
    track.Size = UDim2.new(1, -10, 0, 6)
    track.Position = UDim2.new(0, 5, 0, 30)
    track.BackgroundColor3 = colors.lightGray
    track.BorderSizePixel = 0
    track.Parent = sliderFrame
    
    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(0, 3)
    trackCorner.Parent = track
    
    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = colors.accent
    fill.BorderSizePixel = 0
    fill.Parent = track
    
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, 3)
    fillCorner.Parent = fill
    
    local handle = Instance.new("Frame")
    handle.Name = "Handle"
    handle.Size = UDim2.new(0, 12, 0, 12)
    handle.Position = UDim2.new((default - min) / (max - min), -6, 0.5, -6)
    handle.AnchorPoint = Vector2.new(0, 0.5)
    handle.BackgroundColor3 = colors.text
    handle.BorderSizePixel = 0
    handle.Parent = track
    
    local handleCorner = Instance.new("UICorner")
    handleCorner.CornerRadius = UDim.new(0, 6)
    handleCorner.Parent = handle
    
    return sliderFrame, label, fill, handle
end

-- Create UI Elements
local flyButton, flyStatus = createButton("Flight Mode")
local speedButton, speedStatus = createButton("Speed Hack")

-- Create sliders
local flySlider, flyLabel, flyFill, flyHandle = createSlider("Fly Speed", 10, 150, flySpeed, contentFrame)
local speedSlider, speedLabel, speedFill, speedHandle = createSlider("Walk Speed", 16, 100, walkSpeed, contentFrame)

-- Fly Variables
local flyBV, flyBG
local flyConnection

-- Core Functions
local function toggleFlight()
    flyEnabled = not flyEnabled
    
    if flyEnabled then
        flyStatus.BackgroundColor3 = colors.success
        
        -- Create fly physics
        flyBV = Instance.new("BodyVelocity")
        flyBV.Velocity = Vector3.new(0, 0, 0)
        flyBV.MaxForce = Vector3.new(0, 0, 0)
        flyBV.P = 1000
        flyBV.Parent = rootPart
        
        flyBG = Instance.new("BodyGyro")
        flyBG.MaxTorque = Vector3.new(0, 0, 0)
        flyBG.P = 1000
        flyBG.Parent = rootPart
        
        -- Enable flight physics
        flyBV.MaxForce = Vector3.new(40000, 40000, 40000)
        flyBG.MaxTorque = Vector3.new(40000, 40000, 40000)
        
        -- Flight control
        flyConnection = RunService.Heartbeat:Connect(function()
            if not flyEnabled or not character or not rootPart then
                return
            end
            
            local cam = workspace.CurrentCamera
            local moveDir = Vector3.new(0, 0, 0)
            
            -- Movement controls
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                moveDir = moveDir + cam.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                moveDir = moveDir - cam.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                moveDir = moveDir - cam.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                moveDir = moveDir + cam.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                moveDir = moveDir + Vector3.new(0, 1, 0)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                moveDir = moveDir - Vector3.new(0, 1, 0)
            end
            
            -- Apply movement
            if moveDir.Magnitude > 0 then
                flyBV.Velocity = moveDir.Unit * flySpeed
            else
                flyBV.Velocity = Vector3.new(0, 0, 0)
            end
            
            -- Maintain camera orientation
            flyBG.CFrame = cam.CFrame
        end)
        
    else
        flyStatus.BackgroundColor3 = colors.offline
        
        -- Clean up flight
        if flyConnection then
            flyConnection:Disconnect()
            flyConnection = nil
        end
        
        if flyBV then
            flyBV:Destroy()
            flyBV = nil
        end
        
        if flyBG then
            flyBG:Destroy()
            flyBG = nil
        end
    end
end

local function toggleSpeed()
    speedEnabled = not speedEnabled
    
    if speedEnabled then
        speedStatus.BackgroundColor3 = colors.success
        humanoid.WalkSpeed = walkSpeed
    else
        speedStatus.BackgroundColor3 = colors.offline
        humanoid.WalkSpeed = 16 -- Default speed
    end
end

-- Slider Functions
local function updateFlySpeed(value)
    flySpeed = math.clamp(value, 10, 150)
    flyLabel.Text = "Fly Speed: " .. math.floor(flySpeed)
    local ratio = (flySpeed - 10) / 140
    flyFill.Size = UDim2.new(ratio, 0, 1, 0)
    flyHandle.Position = UDim2.new(ratio, -6, 0.5, -6)
end

local function updateWalkSpeed(value)
    walkSpeed = math.clamp(value, 16, 100)
    speedLabel.Text = "Walk Speed: " .. math.floor(walkSpeed)
    local ratio = (walkSpeed - 16) / 84
    speedFill.Size = UDim2.new(ratio, 0, 1, 0)
    speedHandle.Position = UDim2.new(ratio, -6, 0.5, -6)
    
    if speedEnabled then
        humanoid.WalkSpeed = walkSpeed
    end
end

-- Slider Interaction
local flyDragging = false
local speedDragging = false

flyHandle.MouseButton1Down:Connect(function()
    flyDragging = true
end)

speedHandle.MouseButton1Down:Connect(function()
    speedDragging = true
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        flyDragging = false
        speedDragging = false
    end
end)

flySlider.Track.MouseButton1Down:Connect(function(x)
    local relativeX = x - flySlider.Track.AbsolutePosition.X
    local ratio = math.clamp(relativeX / flySlider.Track.AbsoluteSize.X, 0, 1)
    updateFlySpeed(10 + ratio * 140)
end)

speedSlider.Track.MouseButton1Down:Connect(function(x)
    local relativeX = x - speedSlider.Track.AbsolutePosition.X
    local ratio = math.clamp(relativeX / speedSlider.Track.AbsoluteSize.X, 0, 1)
    updateWalkSpeed(16 + ratio * 84)
end)

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        if flyDragging then
            local relativeX = input.Position.X - flySlider.Track.AbsolutePosition.X
            local ratio = math.clamp(relativeX / flySlider.Track.AbsoluteSize.X, 0, 1)
            updateFlySpeed(10 + ratio * 140)
        end
        
        if speedDragging then
            local relativeX = input.Position.X - speedSlider.Track.AbsolutePosition.X
            local ratio = math.clamp(relativeX / speedSlider.Track.AbsoluteSize.X, 0, 1)
            updateWalkSpeed(16 + ratio * 84)
        end
    end
end)

-- Button Events
flyButton.MouseButton1Click:Connect(toggleFlight)
speedButton.MouseButton1Click:Connect(toggleSpeed)

closeButton.MouseButton1Click:Connect(function()
    screenGui:Destroy()
end)

-- GUI Visibility Toggle
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.L then
        guiVisible = not guiVisible
        mainFrame.Visible = guiVisible
    end
end)

-- Draggable Window
local dragging = false
local dragStart, startPos

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Character reconnection
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
    rootPart = character:WaitForChild("HumanoidRootPart")
    
    -- Reapply speed if enabled
    if speedEnabled then
        humanoid.WalkSpeed = walkSpeed
    end
end)

print("🎮 St Blockade Tools loaded!")
print("📌 Press L to hide/show GUI")
print("🚀 Flight: " .. tostring(flyEnabled))
print("💨 Speed: " .. tostring(speedEnabled))
