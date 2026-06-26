-- ============================================================
-- DEVELOPER ADMIN PANEL
-- Place this LocalScript inside StarterGui
-- Toggle with: Left Control
-- Author: Built for Zino's Obstacle Map Testing
-- ============================================================

-- [ SERVICES ]
local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local TweenService   = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting       = game:GetService("Lighting")

-- [ PLAYER REFERENCES ]
local LocalPlayer = Players.LocalPlayer
local Character   = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid    = Character:WaitForChild("Humanoid")
local HRP         = Character:WaitForChild("HumanoidRootPart")

-- Re-acquire references on respawn
LocalPlayer.CharacterAdded:Connect(function(newChar)
    Character = newChar
    Humanoid  = newChar:WaitForChild("Humanoid")
    HRP       = newChar:WaitForChild("HumanoidRootPart")
end)

-- ============================================================
-- [ GUI CONSTRUCTION ]
-- ============================================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name            = "DevAdminPanel"
ScreenGui.ResetOnSpawn    = false
ScreenGui.ZIndexBehavior  = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent          = LocalPlayer.PlayerGui

-- Main panel frame (left side of screen)
local MainFrame = Instance.new("Frame")
MainFrame.Name            = "MainFrame"
MainFrame.Size            = UDim2.new(0, 240, 0, 420)
MainFrame.Position        = UDim2.new(0, -250, 0.5, -210) -- hidden off-screen to start
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
MainFrame.BorderSizePixel = 0
MainFrame.Parent          = ScreenGui

-- Rounded corners
local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent       = MainFrame

-- Thin accent bar on the left edge
local AccentBar = Instance.new("Frame")
AccentBar.Size              = UDim2.new(0, 3, 1, 0)
AccentBar.Position          = UDim2.new(0, 0, 0, 0)
AccentBar.BackgroundColor3  = Color3.fromRGB(90, 160, 255)
AccentBar.BorderSizePixel   = 0
AccentBar.Parent            = MainFrame
Instance.new("UICorner", AccentBar).CornerRadius = UDim.new(0, 4)

-- Title bar
local TitleBar = Instance.new("Frame")
TitleBar.Size             = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundColor3 = Color3.fromRGB(24, 24, 34)
TitleBar.BorderSizePixel  = 0
TitleBar.Parent           = MainFrame
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 10)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size            = UDim2.new(1, -10, 1, 0)
TitleLabel.Position        = UDim2.new(0, 10, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text            = "⚙  Dev Admin Panel"
TitleLabel.TextColor3      = Color3.fromRGB(200, 210, 255)
TitleLabel.TextSize        = 14
TitleLabel.Font            = Enum.Font.GothamBold
TitleLabel.TextXAlignment  = Enum.TextXAlignment.Left
TitleLabel.Parent          = TitleBar

-- Keybind hint
local HintLabel = Instance.new("TextLabel")
HintLabel.Size             = UDim2.new(1, -10, 0, 16)
HintLabel.Position         = UDim2.new(0, 10, 0, 42)
HintLabel.BackgroundTransparency = 1
HintLabel.Text             = "Toggle: Left Ctrl"
HintLabel.TextColor3       = Color3.fromRGB(100, 110, 140)
HintLabel.TextSize         = 11
HintLabel.Font             = Enum.Font.Gotham
HintLabel.TextXAlignment   = Enum.TextXAlignment.Left
HintLabel.Parent           = MainFrame

-- ============================================================
-- [ TAB BUTTONS ]
-- ============================================================

local TabBar = Instance.new("Frame")
TabBar.Size             = UDim2.new(1, -20, 0, 30)
TabBar.Position         = UDim2.new(0, 10, 0, 64)
TabBar.BackgroundTransparency = 1
TabBar.Parent           = MainFrame

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding       = UDim.new(0, 6)
TabLayout.Parent        = TabBar

local tabNames   = {"Main", "Movement", "Visuals"}
local tabButtons = {}
local tabFrames  = {}

local ACTIVE_TAB_COLOR   = Color3.fromRGB(90, 160, 255)
local INACTIVE_TAB_COLOR = Color3.fromRGB(35, 35, 50)

-- Content area (below tabs)
local ContentArea = Instance.new("Frame")
ContentArea.Size             = UDim2.new(1, -20, 0, 290)
ContentArea.Position         = UDim2.new(0, 10, 0, 100)
ContentArea.BackgroundTransparency = 1
ContentArea.ClipsDescendants = true
ContentArea.Parent           = MainFrame

-- Helper: Create a tab button
local function makeTabButton(name, index)
    local btn = Instance.new("TextButton")
    btn.Size             = UDim2.new(0, 68, 1, 0)
    btn.BackgroundColor3 = INACTIVE_TAB_COLOR
    btn.BorderSizePixel  = 0
    btn.Text             = name
    btn.TextColor3       = Color3.fromRGB(170, 180, 210)
    btn.TextSize         = 12
    btn.Font             = Enum.Font.GothamSemibold
    btn.Parent           = TabBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    return btn
end

-- Helper: Create a tab content frame
local function makeTabFrame()
    local f = Instance.new("ScrollingFrame")
    f.Size                 = UDim2.new(1, 0, 1, 0)
    f.BackgroundTransparency = 1
    f.BorderSizePixel      = 0
    f.ScrollBarThickness   = 3
    f.ScrollBarImageColor3 = Color3.fromRGB(90, 160, 255)
    f.CanvasSize           = UDim2.new(0, 0, 0, 0)
    f.AutomaticCanvasSize  = Enum.AutomaticSize.Y
    f.Visible              = false
    f.Parent               = ContentArea
    local layout = Instance.new("UIListLayout")
    layout.Padding         = UDim.new(0, 8)
    layout.SortOrder       = Enum.SortOrder.LayoutOrder
    layout.Parent          = f
    return f
end

for i, name in ipairs(tabNames) do
    tabButtons[i] = makeTabButton(name, i)
    tabFrames[i]  = makeTabFrame()
end

local currentTab = 1

local function switchTab(index)
    for i, btn in ipairs(tabButtons) do
        local isActive = (i == index)
        btn.BackgroundColor3 = isActive and ACTIVE_TAB_COLOR or INACTIVE_TAB_COLOR
        btn.TextColor3       = isActive
            and Color3.fromRGB(255, 255, 255)
            or  Color3.fromRGB(170, 180, 210)
        tabFrames[i].Visible = isActive
    end
    currentTab = index
end

for i, btn in ipairs(tabButtons) do
    btn.MouseButton1Click:Connect(function() switchTab(i) end)
end

switchTab(1) -- Show Main tab by default

-- ============================================================
-- [ UI HELPER FUNCTIONS ]
-- ============================================================

-- Creates a labelled toggle row; returns the button
local function makeToggle(parent, labelText, order)
    local row = Instance.new("Frame")
    row.Size             = UDim2.new(1, 0, 0, 34)
    row.BackgroundColor3 = Color3.fromRGB(28, 28, 40)
    row.BorderSizePixel  = 0
    row.LayoutOrder      = order
    row.Parent           = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

    local lbl = Instance.new("TextLabel")
    lbl.Size             = UDim2.new(0.6, 0, 1, 0)
    lbl.Position         = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text             = labelText
    lbl.TextColor3       = Color3.fromRGB(200, 210, 240)
    lbl.TextSize         = 13
    lbl.Font             = Enum.Font.Gotham
    lbl.TextXAlignment   = Enum.TextXAlignment.Left
    lbl.Parent           = row

    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size             = UDim2.new(0, 46, 0, 22)
    toggleBtn.Position         = UDim2.new(1, -56, 0.5, -11)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    toggleBtn.BorderSizePixel  = 0
    toggleBtn.Text             = "OFF"
    toggleBtn.TextColor3       = Color3.fromRGB(150, 150, 170)
    toggleBtn.TextSize         = 11
    toggleBtn.Font             = Enum.Font.GothamBold
    toggleBtn.Parent           = row
    Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 11)

    return toggleBtn
end

-- Tweens a toggle button between ON (blue) and OFF (grey)
local function setToggleVisual(btn, state)
    TweenService:Create(btn, TweenInfo.new(0.15), {
        BackgroundColor3 = state
            and Color3.fromRGB(90, 160, 255)
            or  Color3.fromRGB(60, 60, 80),
        TextColor3 = state
            and Color3.fromRGB(255, 255, 255)
            or  Color3.fromRGB(150, 150, 170),
    }):Play()
    btn.Text = state and "ON" or "OFF"
end

-- Creates a labelled slider; returns a function to read its value
local function makeSlider(parent, labelText, minVal, maxVal, defaultVal, order)
    local container = Instance.new("Frame")
    container.Size             = UDim2.new(1, 0, 0, 48)
    container.BackgroundColor3 = Color3.fromRGB(28, 28, 40)
    container.BorderSizePixel  = 0
    container.LayoutOrder      = order
    container.Parent           = parent
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 7)

    local lbl = Instance.new("TextLabel")
    lbl.Size       = UDim2.new(0.65, 0, 0, 20)
    lbl.Position   = UDim2.new(0, 10, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text       = labelText
    lbl.TextColor3 = Color3.fromRGB(200, 210, 240)
    lbl.TextSize   = 13
    lbl.Font       = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent     = container

    local valLabel = Instance.new("TextLabel")
    valLabel.Size     = UDim2.new(0.3, -10, 0, 20)
    valLabel.Position = UDim2.new(0.7, 0, 0, 4)
    valLabel.BackgroundTransparency = 1
    valLabel.Text     = tostring(defaultVal)
    valLabel.TextColor3 = Color3.fromRGB(90, 160, 255)
    valLabel.TextSize = 13
    valLabel.Font     = Enum.Font.GothamBold
    valLabel.TextXAlignment = Enum.TextXAlignment.Right
    valLabel.Parent   = container

    -- Track (background bar)
    local track = Instance.new("Frame")
    track.Size             = UDim2.new(1, -20, 0, 6)
    track.Position         = UDim2.new(0, 10, 0, 34)
    track.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    track.BorderSizePixel  = 0
    track.Parent           = container
    Instance.new("UICorner", track).CornerRadius = UDim.new(0, 3)

    -- Fill bar
    local fill = Instance.new("Frame")
    local startFraction = (defaultVal - minVal) / (maxVal - minVal)
    fill.Size             = UDim2.new(startFraction, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(90, 160, 255)
    fill.BorderSizePixel  = 0
    fill.Parent           = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 3)

    -- Knob
    local knob = Instance.new("Frame")
    knob.Size             = UDim2.new(0, 14, 0, 14)
    knob.Position         = UDim2.new(startFraction, -7, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(220, 230, 255)
    knob.BorderSizePixel  = 0
    knob.ZIndex           = 5
    knob.Parent           = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local currentValue = defaultVal
    local dragging     = false

    -- Drag logic
    knob.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local trackPos  = track.AbsolutePosition.X
            local trackSize = track.AbsoluteSize.X
            local relative  = math.clamp((input.Position.X - trackPos) / trackSize, 0, 1)
            currentValue    = math.floor(minVal + relative * (maxVal - minVal))
            fill.Size       = UDim2.new(relative, 0, 1, 0)
            knob.Position   = UDim2.new(relative, -7, 0.5, -7)
            valLabel.Text   = tostring(currentValue)
        end
    end)

    return function() return currentValue end
end

-- ============================================================
-- [ MAIN TAB ]
-- ============================================================

local mainTab = tabFrames[1]

-- --- ESP (Highlight) ---
local espEnabled    = false
local espHighlights = {}

local function clearESP()
    for _, h in pairs(espHighlights) do
        if h and h.Parent then h:Destroy() end
    end
    espHighlights = {}
end

local function updateESP()
    if not espEnabled then clearESP() return end
    -- Remove highlights for players who left
    for player, h in pairs(espHighlights) do
        if not Players:FindFirstChild(player.Name) then
            h:Destroy()
            espHighlights[player] = nil
        end
    end
    -- Add highlights for all other players
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            if not espHighlights[player] then
                local highlight = Instance.new("Highlight")
                highlight.FillColor    = Color3.fromRGB(90, 160, 255)
                highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                highlight.FillTransparency    = 0.4
                highlight.OutlineTransparency = 0
                highlight.Adornee  = player.Character
                highlight.Parent   = player.Character
                espHighlights[player] = highlight
            end
        end
    end
end

local espToggleBtn = makeToggle(mainTab, "ESP  (Highlight)", 1)
local espState     = false
espToggleBtn.MouseButton1Click:Connect(function()
    espState = not espState
    espEnabled = espState
    setToggleVisual(espToggleBtn, espState)
    if not espState then clearESP() end
end)

-- Run ESP update loop
RunService.Heartbeat:Connect(updateESP)

-- --- WalkSpeed Slider ---
local getWalkSpeed = makeSlider(mainTab, "WalkSpeed", 16, 100, 16, 2)

-- --- JumpPower Slider ---
local getJumpPower = makeSlider(mainTab, "JumpPower", 50, 200, 50, 3)

-- Apply speed/jump continuously so they survive animation resets
RunService.Heartbeat:Connect(function()
    if Humanoid then
        Humanoid.WalkSpeed = getWalkSpeed()
        Humanoid.JumpPower = getJumpPower()
    end
end)

-- ============================================================
-- [ MOVEMENT TAB ]
-- ============================================================

local moveTab = tabFrames[2]

-- --- FLY ---
local flyEnabled  = false
local flyVelocity = nil
local flyGyro     = nil

local getFlySpeed = makeSlider(moveTab, "Fly Speed", 10, 120, 40, 1)

local flyToggleBtn = makeToggle(moveTab, "Fly", 2)
local flyState     = false

local function enableFly()
    if not HRP then return end
    flyVelocity          = Instance.new("BodyVelocity")
    flyVelocity.Velocity = Vector3.new(0, 0, 0)
    flyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyVelocity.Parent   = HRP

    flyGyro              = Instance.new("BodyGyro")
    flyGyro.MaxTorque    = Vector3.new(1e5, 1e5, 1e5)
    flyGyro.D            = 50
    flyGyro.Parent       = HRP

    Humanoid.PlatformStand = true
end

local function disableFly()
    if flyVelocity then flyVelocity:Destroy() flyVelocity = nil end
    if flyGyro     then flyGyro:Destroy()     flyGyro     = nil end
    if Humanoid    then Humanoid.PlatformStand = false end
end

flyToggleBtn.MouseButton1Click:Connect(function()
    flyState = not flyState
    setToggleVisual(flyToggleBtn, flyState)
    flyEnabled = flyState
    if flyEnabled then enableFly() else disableFly() end
end)

-- Fly update loop: steer with camera direction
RunService.Heartbeat:Connect(function()
    if not flyEnabled or not flyVelocity or not flyGyro then return end
    local cam    = workspace.CurrentCamera
    local speed  = getFlySpeed()
    local moveVec = Vector3.new(0, 0, 0)

    -- WASD detection for fly direction
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
        moveVec = moveVec + cam.CFrame.LookVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then
        moveVec = moveVec - cam.CFrame.LookVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then
        moveVec = moveVec - cam.CFrame.RightVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then
        moveVec = moveVec + cam.CFrame.RightVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
        moveVec = moveVec + Vector3.new(0, 1, 0)
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
        moveVec = moveVec - Vector3.new(0, 1, 0)
    end

    -- Normalise to avoid diagonal speed boost
    if moveVec.Magnitude > 0 then
        moveVec = moveVec.Unit * speed
    end

    flyVelocity.Velocity = moveVec
    flyGyro.CFrame       = cam.CFrame
end)

-- --- NOCLIP ---
local noclipEnabled = false
local noclipToggleBtn = makeToggle(moveTab, "Noclip", 3)
local noclipState     = false

noclipToggleBtn.MouseButton1Click:Connect(function()
    noclipState   = not noclipState
    noclipEnabled = noclipState
    setToggleVisual(noclipToggleBtn, noclipState)
end)

-- Override collision each physics step
RunService.Stepped:Connect(function()
    if noclipEnabled and Character then
        for _, part in ipairs(Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

-- ============================================================
-- [ VISUALS TAB ]
-- ============================================================

local visTab = tabFrames[3]

-- --- FULLBRIGHT ---
local originalAmbient   = Lighting.Ambient
local originalBrightness = Lighting.Brightness
local originalClockTime = Lighting.ClockTime
local fullbrightState   = false

local fullbrightBtn = makeToggle(visTab, "Fullbright", 1)
fullbrightBtn.MouseButton1Click:Connect(function()
    fullbrightState = not fullbrightState
    setToggleVisual(fullbrightBtn, fullbrightState)
    if fullbrightState then
        Lighting.Ambient    = Color3.fromRGB(255, 255, 255)
        Lighting.Brightness = 2
        Lighting.ClockTime  = 14
    else
        Lighting.Ambient    = originalAmbient
        Lighting.Brightness = originalBrightness
        Lighting.ClockTime  = originalClockTime
    end
end)

-- --- TIME OF DAY SLIDER ---
local getTimeOfDay = makeSlider(visTab, "Time of Day (hr)", 0, 24, 14, 2)

-- Time slider: apply only when Fullbright is OFF
RunService.Heartbeat:Connect(function()
    if not fullbrightState then
        Lighting.ClockTime = getTimeOfDay()
    end
end)

-- --- TELEPORT ---
-- Simple coordinate input boxes + button
local teleportHeader = Instance.new("TextLabel")
teleportHeader.Size             = UDim2.new(1, 0, 0, 20)
teleportHeader.BackgroundTransparency = 1
teleportHeader.Text             = "Teleport to Coordinates"
teleportHeader.TextColor3       = Color3.fromRGB(150, 165, 200)
teleportHeader.TextSize         = 12
teleportHeader.Font             = Enum.Font.GothamSemibold
teleportHeader.TextXAlignment   = Enum.TextXAlignment.Left
teleportHeader.LayoutOrder      = 3
teleportHeader.Parent           = visTab

local coordFrame = Instance.new("Frame")
coordFrame.Size             = UDim2.new(1, 0, 0, 60)
coordFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 40)
coordFrame.BorderSizePixel  = 0
coordFrame.LayoutOrder      = 4
coordFrame.Parent           = visTab
Instance.new("UICorner", coordFrame).CornerRadius = UDim.new(0, 7)

local function makeCoordBox(placeholderText, xOffset)
    local box = Instance.new("TextBox")
    box.Size             = UDim2.new(0, 58, 0, 26)
    box.Position         = UDim2.new(0, xOffset, 0, 6)
    box.BackgroundColor3 = Color3.fromRGB(40, 40, 58)
    box.BorderSizePixel  = 0
    box.Text             = ""
    box.PlaceholderText  = placeholderText
    box.PlaceholderColor3 = Color3.fromRGB(100, 110, 140)
    box.TextColor3       = Color3.fromRGB(220, 230, 255)
    box.TextSize         = 13
    box.Font             = Enum.Font.Gotham
    box.Parent           = coordFrame
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)
    return box
end

local xBox = makeCoordBox("  X", 8)
local yBox = makeCoordBox("  Y", 74)
local zBox = makeCoordBox("  Z", 140)

local tpButton = Instance.new("TextButton")
tpButton.Size             = UDim2.new(0, 46, 0, 26)
tpButton.Position         = UDim2.new(1, -54, 0, 6)
tpButton.BackgroundColor3 = Color3.fromRGB(90, 160, 255)
tpButton.BorderSizePixel  = 0
tpButton.Text             = "Go"
tpButton.TextColor3       = Color3.fromRGB(255, 255, 255)
tpButton.TextSize         = 13
tpButton.Font             = Enum.Font.GothamBold
tpButton.Parent           = coordFrame
Instance.new("UICorner", tpButton).CornerRadius = UDim.new(0, 5)

tpButton.MouseButton1Click:Connect(function()
    local x = tonumber(xBox.Text)
    local y = tonumber(yBox.Text)
    local z = tonumber(zBox.Text)
    if x and y and z and HRP then
        -- Nudge Y up by 3 studs to avoid spawning inside geometry
        HRP.CFrame = CFrame.new(x, y + 3, z)
    end
end)

-- ============================================================
-- [ PANEL OPEN / CLOSE TOGGLE  (Left Ctrl) ]
-- ============================================================

local panelOpen = false
local OPEN_POS  = UDim2.new(0, 10, 0.5, -210)
local CLOSE_POS = UDim2.new(0, -250, 0.5, -210)
local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function togglePanel()
    panelOpen = not panelOpen
    local targetPos = panelOpen and OPEN_POS or CLOSE_POS
    TweenService:Create(MainFrame, tweenInfo, {Position = targetPos}):Play()
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.LeftControl then
        togglePanel()
    end
end)

-- ============================================================
-- END OF SCRIPT
-- Press Left Ctrl in-game to open / close the panel.
-- ============================================================
