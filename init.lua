-- GENERAL AIMBOT SCRIPT (Self-Cleaning Edition)
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Teams = game:GetService("Teams")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local playerGui = player:WaitForChild("PlayerGui")

local UI_NAME = "GeneralAimbotScript_UI"

--- ==========================================================
--- ANTI-DOUBLE INJECTION / CLEANUP LOGIC
--- ==========================================================
local function cleanupPreviousUI()
    local oldCoreUI = CoreGui:FindFirstChild(UI_NAME)
    if oldCoreUI then oldCoreUI:Destroy() end
    
    local oldPlayerUI = playerGui:FindFirstChild(UI_NAME)
    if oldPlayerUI then oldPlayerUI:Destroy() end
    
    -- Clear any old drawing visualizer loops if they exist globally
    if _G.FovCircle then _G.FovCircle:Remove() _G.FovCircle = nil end
    if _G.SnapLine then _G.SnapLine:Remove() _G.SnapLine = nil end
    if _G.ImpactDot then _G.ImpactDot:Remove() _G.ImpactDot = nil end
end
cleanupPreviousUI()

--- ==========================================================
--- VECTOR GRAPHICS SETUP (DRAWING API INTERFACE)
--- ==========================================================
local FovCircle = Drawing.new("Circle")
FovCircle.Color = Color3.fromRGB(0, 255, 255)
FovCircle.Thickness = 1.5
FovCircle.NumSides = 64
FovCircle.Filled = false
FovCircle.Transparency = 0.6
FovCircle.Visible = false
_G.FovCircle = FovCircle

local SnapLine = Drawing.new("Line")
SnapLine.Color = Color3.fromRGB(255, 0, 128)
SnapLine.Thickness = 1.5
SnapLine.Transparency = 0.8
SnapLine.Visible = false
_G.SnapLine = SnapLine

local ImpactDot = Drawing.new("Circle")
ImpactDot.Color = Color3.fromRGB(255, 255, 0)
ImpactDot.Radius = 3
ImpactDot.NumSides = 16
ImpactDot.Filled = true
ImpactDot.Transparency = 1
ImpactDot.Visible = false
_G.ImpactDot = ImpactDot

--- ==========================================================
--- UI SETUP
--- ==========================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = UI_NAME
ScreenGui.ResetOnSpawn = false
pcall(function() ScreenGui.Parent = CoreGui end)
if not ScreenGui.Parent then ScreenGui.Parent = playerGui end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 350, 0, 560) 
MainFrame.Position = UDim2.new(0.5, -175, 0.5, -280)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -50, 0, 40)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "  GENERAL AIMBOT SCRIPT"
TitleLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
TitleLabel.TextSize = 15
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = MainFrame

local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Position = UDim2.new(1, -35, 0, 5)
CloseButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(200, 70, 70)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.TextSize = 14
CloseButton.Parent = MainFrame

local CBCorner = Instance.new("UICorner")
CBCorner.CornerRadius = UDim.new(0, 6)
CBCorner.Parent = CloseButton

local Container = Instance.new("ScrollingFrame")
Container.Size = UDim2.new(1, -20, 1, -60)
Container.Position = UDim2.new(0, 10, 0, 45)
Container.BackgroundTransparency = 1
Container.CanvasSize = UDim2.new(0, 0, 0, 950) -- Extended scrolling canvas size
Container.ScrollBarThickness = 4
Container.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 8)
UIListLayout.Parent = Container

local function createSectionHeader(title)
    local HeaderLabel = Instance.new("TextLabel")
    HeaderLabel.Size = UDim2.new(1, 0, 0, 25)
    HeaderLabel.BackgroundTransparency = 1
    HeaderLabel.Text = title:upper()
    HeaderLabel.TextColor3 = Color3.fromRGB(120, 120, 120)
    HeaderLabel.TextSize = 11
    HeaderLabel.Font = Enum.Font.GothamBold
    HeaderLabel.TextXAlignment = Enum.TextXAlignment.Left
    HeaderLabel.Parent = Container
end

local function createToggle(name, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -5, 0, 38)
    Frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Frame.Parent = Container
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame
    
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.7, 0, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(200, 200, 200)
    Label.TextSize = 13
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame
    
    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Size = UDim2.new(0, 46, 0, 22)
    ToggleBtn.Position = UDim2.new(1, -56, 0.5, -11)
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    ToggleBtn.Text = ""
    ToggleBtn.Parent = Frame
    
    local TCorner = Instance.new("UICorner")
    TCorner.CornerRadius = UDim.new(1, 0)
    TCorner.Parent = ToggleBtn
    
    local Indicator = Instance.new("Frame")
    Indicator.Size = UDim2.new(0, 16, 0, 16)
    Indicator.Position = UDim2.new(0, 3, 0.5, -8)
    Indicator.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
    Indicator.Parent = ToggleBtn
    
    local ICorner = Instance.new("UICorner")
    ICorner.CornerRadius = UDim.new(1, 0)
    ICorner.Parent = Indicator

    local enabled = false
    ToggleBtn.MouseButton1Click:Connect(function()
        enabled = not enabled
        local targetPos = enabled and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        local targetColor = enabled and Color3.fromRGB(0, 180, 100) or Color3.fromRGB(60, 60, 60)
        
        TweenService:Create(Indicator, TweenInfo.new(0.18), {Position = targetPos}):Play()
        TweenService:Create(ToggleBtn, TweenInfo.new(0.18), {BackgroundColor3 = targetColor}):Play()
        
        callback(enabled)
    end)
end

local function createSlider(name, min, max, default, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -5, 0, 52)
    Frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Frame.Parent = Container
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame
    
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.6, 0, 0, 22)
    Label.Position = UDim2.new(0, 10, 0, 2)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(200, 200, 200)
    Label.TextSize = 13
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame
    
    local ValueLabel = Instance.new("TextLabel")
    ValueLabel.Size = UDim2.new(0.3, 0, 0, 22)
    ValueLabel.Position = UDim2.new(0.7, -10, 0, 2)
    ValueLabel.BackgroundTransparency = 1
    ValueLabel.Text = tostring(default)
    ValueLabel.TextColor3 = Color3.fromRGB(0, 180, 100)
    ValueLabel.TextSize = 13
    ValueLabel.Font = Enum.Font.GothamBold
    ValueLabel.TextXAlignment = Enum.TextXAlignment.Right
    ValueLabel.Parent = Frame

    local SliderBar = Instance.new("TextButton")
    SliderBar.Size = UDim2.new(1, -20, 0, 6)
    SliderBar.Position = UDim2.new(0, 10, 0, 32)
    SliderBar.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    SliderBar.Text = ""
    SliderBar.Parent = Frame
    
    local SCorner = Instance.new("UICorner")
    SCorner.CornerRadius = UDim.new(1, 0)
    SCorner.Parent = SliderBar
    
    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    Fill.BackgroundColor3 = Color3.fromRGB(0, 180, 100)
    Fill.BorderSizePixel = 0
    Fill.Parent = SliderBar
    local FCorner = Instance.new("UICorner")
    FCorner.CornerRadius = UDim.new(1, 0)
    FCorner.Parent = Fill

    local snap = 1
    if max - min <= 10 then snap = 0.1 end
    if max >= 1000 then snap = 25 end

    local function update(input)
        local sizeX = math.clamp((input.Position.X - SliderBar.AbsolutePosition.X) / SliderBar.AbsoluteSize.X, 0, 1)
        local val = min + (sizeX * (max - min))
        val = math.round(val / snap) * snap
        
        Fill.Size = UDim2.new((val - min) / (max - min), 0, 1, 0)
        ValueLabel.Text = tostring(val)
        callback(val)
    end

    local dragging = false
    SliderBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            update(input)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            update(input)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

local function createActionButton(name, callback)
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(1, -5, 0, 38)
    Button.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    Button.Font = Enum.Font.GothamBold
    Button.Text = name
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    Button.TextSize = 13
    Button.Parent = Container
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Button
    
    Button.MouseButton1Click:Connect(callback)
end

--- ==========================================================
--- CONFIGURATION & VISIBILITY INTERFACES
--- ==========================================================
local Settings = {
    AimbotEnabled = false,
    TargetLockEnabled = false,
    TeamCheckEnabled = false,
    WallCheckEnabled = false,
    BulletDropComp = false,
    ShowFovCircle = false,    -- Visualizer Settings
    ShowSnapLines = false,    -- Visualizer Settings
    EspEnabled = false,
    FovRadius = 100,
    Smoothness = 1,
    BulletSpeed = 1000,     
    BulletGravity = 196.2,  
    AutoplayEnabled = false
}

local UI_Visible = true
local function toggleUIVisibility()
    UI_Visible = not UI_Visible
    MainFrame.Visible = UI_Visible
end

CloseButton.MouseButton1Click:Connect(toggleUIVisibility)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.RightShift then
        toggleUIVisibility()
    end
end)

-- Layout Setup
createSectionHeader("Combat Core")
createToggle("Enable Aimbot", function(state) Settings.AimbotEnabled = state end)
createToggle("Target Lock", function(state) Settings.TargetLockEnabled = state end)

createSectionHeader("Aimbot Visualizer overlays")
createToggle("Show FOV Boundary Ring", function(state) Settings.ShowFovCircle = state end)
createToggle("Show Active Target Snapline", function(state) Settings.ShowSnapLines = state end)

createSectionHeader("Ballistics & Environment")
createToggle("Bullet Drop Prediction", function(state) Settings.BulletDropComp = state end)
createSlider("Projectile Velocity", 200, 3000, 1000, function(value) Settings.BulletSpeed = value end)
createSlider("Simulated Gravity", 0, 500, 196.2, function(value) Settings.BulletGravity = value end)

createSectionHeader("Legit / Checks")
createToggle("Team Check", function(state) Settings.TeamCheckEnabled = state end)
createToggle("Wall Check (Visibility Check)", function(state) Settings.WallCheckEnabled = state end)
createSlider("Aimbot FOV", 30, 400, 100, function(value) Settings.FovRadius = value end)
createSlider("Aim Smoothness", 1, 10, 1, function(value) Settings.Smoothness = value end)

createSectionHeader("Visuals")
createToggle("Enemy Only ESP", function(state) Settings.EspEnabled = state end)

createSectionHeader("Automation Tools")
createActionButton("KILL ALL", function() print("Kill All Called") end)
createToggle("Autoplay (Full AI Farm)", function(state) Settings.AutoplayEnabled = state end)


--- ==========================================================
--- VALIDATION & TARGET ACQUISITION ENGINE
--- ==========================================================
local TargetCheck = {}

function TargetCheck.isVisible(targetPart)
    if not targetPart then return false end
    local origin = camera.CFrame.Position
    local destination = targetPart.Position
    local direction = destination - origin
    
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    if player.Character then
        raycastParams.FilterDescendantsInstances = {player.Character}
    end
    raycastParams.IgnoreWater = true
    
    local raycastResult = workspace:Raycast(origin, direction, raycastParams)
    
    if raycastResult then
        local hitInstance = raycastResult.Instance
        if hitInstance:IsDescendantOf(targetPart.Parent) then
            return true
        end
        return false
    end
    return true
end

function TargetCheck.isValid(targetCharacter)
    if not targetCharacter then return false end
    local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
    local humanoid = targetCharacter:FindFirstChildOfClass("Humanoid")
    local head = targetCharacter:FindFirstChild("Head")
    
    if not targetPlayer or targetPlayer == player then return false end
    if not humanoid or humanoid.Health <= 0 then return false end
    if not head then return false end
    
    if Settings.TeamCheckEnabled and targetPlayer.Team == player.Team then return false end
    if Settings.WallCheckEnabled and not TargetCheck.isVisible(head) then return false end
    
    return true
end

local function getClosestPlayerToCursor()
    local closestPlayer = nil
    local shortestDistance = Settings.FovRadius
    local mousePosition = UserInputService:GetMouseLocation()

    for _, p in pairs(Players:GetPlayers()) do
        if p == player then continue end
        local char = p.Character
        if char and TargetCheck.isValid(char) then
            local head = char:FindFirstChild("Head")
            if head then
                local screenPosition, onScreen = camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local distanceToMouse = (Vector2.new(screenPosition.X, screenPosition.Y) - mousePosition).Magnitude
                    if distanceToMouse < shortestDistance then
                        shortestDistance = distanceToMouse
                        closestPlayer = char
                    end
                end
            end
        end
    end
    return closestPlayer
end


--- ==========================================================
--- RUNTIME SYSTEMS (Aimbot, Visualizer, & ESP Loops)
--- ==========================================================
local currentLockedTarget = nil

RunService.RenderStepped:Connect(function()
    local mousePosition = UserInputService:GetMouseLocation()

    -- 1. FOV VISUALIZER VECTOR UPDATE
    if Settings.ShowFovCircle then
        FovCircle.Position = mousePosition
        FovCircle.Radius = Settings.FovRadius
        FovCircle.Visible = true
    else
        FovCircle.Visible = false
    end

    -- 2. AIMBOT EXECUTION LOGIC
    if Settings.AimbotEnabled then
        if Settings.TargetLockEnabled and currentLockedTarget and TargetCheck.isValid(currentLockedTarget) then
            -- Hold existing target lock
        else
            currentLockedTarget = getClosestPlayerToCursor()
        end

        if currentLockedTarget and currentLockedTarget:FindFirstChild("Head") then
            local targetPart = currentLockedTarget.Head
            local targetPosition = targetPart.Position

            -- Apply Ballistics Prediction (Gravity Adjustment)
            if Settings.BulletDropComp and Settings.BulletSpeed > 0 then
                local distance = (targetPosition - camera.CFrame.Position).Magnitude
                local timeOfFlight = distance / Settings.BulletSpeed
                local dropCompensation = 0.5 * Settings.BulletGravity * (timeOfFlight ^ 2)
                targetPosition = targetPosition + Vector3.new(0, dropCompensation, 0)
            end

            -- Convert computed target positions to 2D coordinates for vector tracking overlays
            local screenPosition, onScreen = camera:WorldToViewportPoint(targetPosition)

            -- Handle Snapline Overlay Rendering
            if Settings.ShowSnapLines and onScreen then
                SnapLine.From = mousePosition
                SnapLine.To = Vector2.new(screenPosition.X, screenPosition.Y)
                SnapLine.Visible = true
                
                ImpactDot.Position = Vector2.new(screenPosition.X, screenPosition.Y)
                ImpactDot.Visible = true
            else
                SnapLine.Visible = false
                ImpactDot.Visible = false
            end

            -- Update Camera CFrame positioning matrix transformations
            local targetCFrame = CFrame.new(camera.CFrame.Position, targetPosition)
            if Settings.Smoothness > 1 then
                camera.CFrame = camera.CFrame:Lerp(targetCFrame, 1 / Settings.Smoothness)
            else
                camera.CFrame = targetCFrame
            end
        else
            SnapLine.Visible = false
            ImpactDot.Visible = false
        end
    else
        currentLockedTarget = nil
        SnapLine.Visible = false
        ImpactDot.Visible = false
    end

    -- 3. HIGH-VISIBILITY ESP RUNTIME
    local espStorage = _G.espStorage or {}
    _G.espStorage = espStorage

    for _, p in pairs(Players:GetPlayers()) do
        if p == player then continue end
        local char = p.Character
        local isEnemy = not Settings.TeamCheckEnabled or (p.Team ~= player.Team)
        
        if Settings.EspEnabled and char and isEnemy and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
            if not espStorage[p] then
                local Highlight = Instance.new("Highlight")
                Highlight.Name = "ESP_Highlight"
                Highlight.FillColor = Color3.fromRGB(0, 255, 255)
                Highlight.FillTransparency = 0.2
                Highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                Highlight.OutlineTransparency = 0
                Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                Highlight.Parent = ScreenGui
                
                espStorage[p] = Highlight
            end
            espStorage[p].Adornee = char
        else
            if espStorage[p] then
                espStorage[p]:Destroy()
                espStorage[p] = nil
            end
        end
    end
end)
