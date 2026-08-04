-- ==========================================
-- الخدمات الأساسية
-- ==========================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local CoreGui = game:GetService("CoreGui") or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Stats = game:GetService("Stats")
local SoundService = game:GetService("SoundService")

-- ==========================================
-- نظام الصوتيات
-- ==========================================
local SoundSystem = {
    Click = nil,
    Toggle = nil,
    Open = nil,
    Close = nil,
    Notification = nil
}

local function CreateSound(id, volume)
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://" .. id
    sound.Volume = volume or 0.3
    sound.PlayOnRemove = true
    sound.Parent = SoundService
    return sound
end

SoundSystem.Click = CreateSound("9120386737", 0.15)
SoundSystem.Toggle = CreateSound("9120392159", 0.2)
SoundSystem.Open = CreateSound("9120389460", 0.15)
SoundSystem.Close = CreateSound("9120390802", 0.15)
SoundSystem.Notification = CreateSound("9120385397", 0.25)

local function PlaySound(sound)
    if sound then
        local clone = sound:Clone()
        clone.Parent = SoundService
        clone:Play()
        task.spawn(function()
            task.wait(clone.TimeLength + 0.1)
            clone:Destroy()
        end)
    end
end

-- ==========================================
-- الإعدادات والمتغيرات
-- ==========================================
local Settings = {
    Aimbot = {
        Enabled = false,
        ShowFOV = false,
        FOV_Radius = 120,
        TriggerBot = false,
        HitboxExpander = false,
        HitboxSize = 25,
        WallBang = false,
        SmoothSpeed = "Medium",
        SmoothValues = {
            Slow = 0.05,
            Medium = 0.15,
            Fast = 0.35
        }
    },
    ESP = {
        Enabled = false,
        ShowNames = false,
        Chams = false
    },
    Combo = {
        SpeedBoost = false,
        SpeedMultiplier = 2,
        InfiniteJump = false,
        Noclip = false,
        GodMode = false,
        JumpPowerBoost = false,
        JumpPowerMultiplier = 2,
        HidePlayer = false
    },
    Transmission = {
        SavedPosition = nil,
        SavedCFrame = nil
    },
    AutoClicker = {
        Enabled = false,
        ShowIcon = false,
        CPS = 10,
        Connection = nil
    },
    Friends = {}
}

local TargetPartsPriority = {"Head", "UpperTorso", "Torso", "LowerTorso", "RightUpperArm", "RightArm", "LeftUpperArm", "LeftArm", "RightLowerArm", "LeftLowerArm"}

-- ==========================================
-- دالة تأثير ألوان قوس قزح
-- ==========================================
local function RainbowColor(speed)
    local hue = (tick() * (speed or 0.5)) % 1
    return Color3.fromHSV(hue, 1, 1)
end

-- ==========================================
-- شاشة الدخول (Loading Screen)
-- ==========================================
local LoadingScreen = Instance.new("ScreenGui")
LoadingScreen.Name = "HasanLoading"
LoadingScreen.ResetOnSpawn = false
LoadingScreen.IgnoreGuiInset = true
LoadingScreen.Parent = CoreGui

local LoadingBg = Instance.new("Frame")
LoadingBg.Size = UDim2.new(1, 0, 1, 0)
LoadingBg.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
LoadingBg.BorderSizePixel = 0
LoadingBg.Parent = LoadingScreen

local LogoLabel = Instance.new("TextLabel")
LogoLabel.Size = UDim2.new(0, 100, 0, 100)
LogoLabel.AnchorPoint = Vector2.new(0.5, 0.5)
LogoLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
LogoLabel.BackgroundTransparency = 1
LogoLabel.Text = "Z"
LogoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
LogoLabel.Font = Enum.Font.GothamBold
LogoLabel.TextSize = 65
LogoLabel.Parent = LoadingBg

local LoadingText = Instance.new("TextLabel")
LoadingText.Size = UDim2.new(1, 0, 0, 25)
LoadingText.AnchorPoint = Vector2.new(0.5, 0.5)
LoadingText.Position = UDim2.new(0.5, 0, 0.65, 0)
LoadingText.BackgroundTransparency = 1
LoadingText.Text = "Loading..."
LoadingText.TextColor3 = Color3.fromRGB(200, 200, 200)
LoadingText.Font = Enum.Font.GothamMedium
LoadingText.TextSize = 12
LoadingText.Parent = LoadingBg

coroutine.wrap(function()
    LogoLabel.TextTransparency = 1
    TweenService:Create(LogoLabel, TweenInfo.new(0.8, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {TextTransparency = 0}):Play()
    
    local pulseTween = TweenService:Create(LogoLabel, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Size = UDim2.new(0, 115, 0, 115)})
    pulseTween:Play()
    
    task.wait(2.5)
    
    TweenService:Create(LoadingBg, TweenInfo.new(0.6, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {BackgroundTransparency = 1}):Play()
    TweenService:Create(LogoLabel, TweenInfo.new(0.6, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {TextTransparency = 1}):Play()
    TweenService:Create(LoadingText, TweenInfo.new(0.6, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {TextTransparency = 1}):Play()
    
    task.wait(0.6)
    LoadingScreen:Destroy()
end)()

-- ==========================================
-- بناء الواجهة الرئيسية (GUI)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HasanHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = CoreGui

local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "ESP_Folder"
ESPFolder.Parent = ScreenGui

-- دائرة FOV
local FOVCircle = Instance.new("Frame")
FOVCircle.Size = UDim2.new(0, Settings.Aimbot.FOV_Radius * 2, 0, Settings.Aimbot.FOV_Radius * 2)
FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
FOVCircle.BackgroundTransparency = 1
FOVCircle.Visible = false
FOVCircle.Parent = ScreenGui
Instance.new("UICorner", FOVCircle).CornerRadius = UDim.new(1, 0)
local FOVStroke = Instance.new("UIStroke", FOVCircle)
FOVStroke.Color = Color3.fromRGB(255, 255, 255)
FOVStroke.Thickness = 1.5

-- ==========================================
-- الإطار الرئيسي
-- ==========================================
local MAIN_WIDTH = 416
local MAIN_HEIGHT = 320

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, MAIN_WIDTH, 0, MAIN_HEIGHT)
MainFrame.Position = UDim2.new(0.05, 0, 0.15, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
MainFrame.BackgroundTransparency = 0
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local GlassEffect = Instance.new("Frame")
GlassEffect.Size = UDim2.new(1, 0, 1, 0)
GlassEffect.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
GlassEffect.BackgroundTransparency = 0.3
GlassEffect.BorderSizePixel = 0
GlassEffect.ZIndex = 2
GlassEffect.Parent = MainFrame
Instance.new("UICorner", GlassEffect).CornerRadius = UDim.new(0, 10)

-- ==========================================
-- تأثير الرموز الساقطة
-- ==========================================
local matrixSymbols = {"$", "%", "&", "@", "+", "*", "Z", "#", "!", "?", "/", "\\", "~", "=", "<", ">"}
local matrixChars = {}

for i = 1, 20 do
    local char = Instance.new("TextLabel")
    char.Size = UDim2.new(0, 16, 0, 16)
    local randomY = math.random() * 1.1 - 0.1
    char.Position = UDim2.new(math.random() * 0.9, 0, randomY, 0)
    char.BackgroundTransparency = 1
    char.Text = matrixSymbols[math.random(1, #matrixSymbols)]
    char.TextColor3 = Color3.fromRGB(0, math.random(120, 255), math.random(80, 200))
    char.Font = Enum.Font.GothamBold
    char.TextSize = math.random(10, 18)
    char.TextTransparency = math.random(3, 7) / 10
    char.ZIndex = 1
    char.Parent = MainFrame
    
    matrixChars[char] = {
        Speed = math.random(15, 45) / 100,
        XPos = math.random() * 0.9,
        StartY = randomY
    }
end

local lastMatrixUpdate = 0
local matrixUpdateInterval = 0.03

RunService.RenderStepped:Connect(function(dt)
    local currentTime = tick()
    if currentTime - lastMatrixUpdate < matrixUpdateInterval then return end
    lastMatrixUpdate = currentTime
    
    local deltaTime = math.min(dt, 0.1)
    for char, data in pairs(matrixChars) do
        if char and char.Parent then
            local pos = char.Position
            local newY = pos.Y.Scale + (data.Speed * deltaTime)
            
            if newY > 1.05 then
                newY = -0.1
                char.Text = matrixSymbols[math.random(1, #matrixSymbols)]
                char.TextTransparency = math.random(3, 7) / 10
                char.TextColor3 = Color3.fromRGB(0, math.random(120, 255), math.random(80, 200))
                data.Speed = math.random(15, 45) / 100
            end
            
            char.Position = UDim2.new(data.XPos, 0, newY, 0)
        end
    end
end)

-- ==========================================
-- شريط العنوان
-- ==========================================
local TITLE_HEIGHT = 32
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, TITLE_HEIGHT)
TitleBar.BackgroundTransparency = 0.5
TitleBar.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
TitleBar.BorderSizePixel = 0
TitleBar.ZIndex = 10
TitleBar.Parent = MainFrame
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 10)

local LogoSmall = Instance.new("TextLabel")
LogoSmall.Size = UDim2.new(0, 20, 0, 20)
LogoSmall.Position = UDim2.new(0, 6, 0.5, -10)
LogoSmall.BackgroundTransparency = 1
LogoSmall.Text = "Z"
LogoSmall.TextColor3 = Color3.fromRGB(255, 255, 255)
LogoSmall.Font = Enum.Font.GothamBold
LogoSmall.TextSize = 14
LogoSmall.ZIndex = 10
LogoSmall.Parent = TitleBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0, 80, 1, 0)
TitleLabel.Position = UDim2.new(0, 30, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "Hasan Hub"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 10
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 10
TitleLabel.Parent = TitleBar

local FPSLabel = Instance.new("TextLabel")
FPSLabel.Size = UDim2.new(0, 40, 0, 10)
FPSLabel.Position = UDim2.new(0, 30, 0, 18)
FPSLabel.BackgroundTransparency = 1
FPSLabel.Text = "FPS: 60"
FPSLabel.TextColor3 = Color3.fromRGB(50, 255, 100)
FPSLabel.Font = Enum.Font.Gotham
FPSLabel.TextSize = 7
FPSLabel.TextXAlignment = Enum.TextXAlignment.Left
FPSLabel.ZIndex = 10
FPSLabel.Parent = TitleBar

local fpsCounter = 0
local fpsTimer = 0
local currentFPS = 60

RunService.RenderStepped:Connect(function(dt)
    fpsCounter = fpsCounter + 1
    fpsTimer = fpsTimer + dt
    
    if fpsTimer >= 0.5 then
        currentFPS = math.floor(fpsCounter / fpsTimer)
        fpsCounter = 0
        fpsTimer = 0
        
        if currentFPS >= 55 then
            FPSLabel.TextColor3 = Color3.fromRGB(50, 255, 100)
        elseif currentFPS >= 30 then
            FPSLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
        else
            FPSLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
        end
        
        FPSLabel.Text = "FPS: " .. currentFPS
    end
end)

local StatusDot = Instance.new("Frame")
StatusDot.Size = UDim2.new(0, 5, 0, 5)
StatusDot.Position = UDim2.new(0, 120, 0.5, -2.5)
StatusDot.BackgroundColor3 = Color3.fromRGB(50, 255, 50)
StatusDot.ZIndex = 10
StatusDot.Parent = TitleBar
Instance.new("UICorner", StatusDot).CornerRadius = UDim.new(1, 0)

local StatusText = Instance.new("TextLabel")
StatusText.Size = UDim2.new(0, 40, 0, 10)
StatusText.Position = UDim2.new(0, 128, 0.5, -5)
StatusText.BackgroundTransparency = 1
StatusText.Text = "● Online"
StatusText.TextColor3 = Color3.fromRGB(50, 255, 50)
StatusText.Font = Enum.Font.Gotham
StatusText.TextSize = 7
StatusText.TextXAlignment = Enum.TextXAlignment.Left
StatusText.ZIndex = 10
StatusText.Parent = TitleBar

RunService.RenderStepped:Connect(function()
    TitleLabel.TextColor3 = RainbowColor(0.3)
end)

local function CreateTitleBtn(text, color, xOffset)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 20, 0, 20)
    btn.Position = UDim2.new(1, xOffset, 0.5, -10)
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 10
    btn.AutoButtonColor = false
    btn.ZIndex = 10
    btn.Parent = TitleBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
    return btn
end

local CloseBtn = CreateTitleBtn("✕", Color3.fromRGB(255, 65, 65), -24)
local MinBtn = CreateTitleBtn("−", Color3.fromRGB(50, 150, 255), -48)

local isMinimized = false
local MINIMIZED_HEIGHT = 32
MinBtn.MouseButton1Click:Connect(function()
    PlaySound(SoundSystem.Click)
    isMinimized = not isMinimized
    local targetHeight = isMinimized and MINIMIZED_HEIGHT or MAIN_HEIGHT
    local targetWidth = isMinimized and 180 or MAIN_WIDTH
    TweenService:Create(MainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), 
        {Size = UDim2.new(0, targetWidth, 0, targetHeight)}):Play()
    MinBtn.Text = isMinimized and "+" or "−"
    PlaySound(isMinimized and SoundSystem.Close or SoundSystem.Open)
end)

CloseBtn.MouseButton1Click:Connect(function()
    PlaySound(SoundSystem.Click)
    Settings.Aimbot.Enabled = false
    Settings.ESP.Enabled = false
    Settings.Aimbot.HitboxExpander = false
    Settings.Aimbot.WallBang = false
    Settings.AutoClicker.Enabled = false
    Settings.Combo.GodMode = false
    Settings.Combo.Noclip = false
    Settings.Combo.SpeedBoost = false
    Settings.Combo.InfiniteJump = false
    Settings.Combo.JumpPowerBoost = false
    Settings.Combo.HidePlayer = false
    
    if Settings.AutoClicker.Connection then
        Settings.AutoClicker.Connection:Disconnect()
    end
    
    for _, data in pairs(floatingButtons) do
        if data.button and data.button.Parent then
            data.button:Destroy()
        end
    end
    floatingButtons = {}
    
    TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), 
        {Size = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1}):Play()
    task.wait(0.3)
    ScreenGui:Destroy()
end)

-- ==========================================
-- نظام السحب المحسن
-- ==========================================
local function MakeDraggable(gui, dragArea)
    local dragging = false
    local dragStart = nil
    local startPos = nil
    
    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = gui.Position
            gui.ZIndex = 100
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            dragStart = nil
            startPos = nil
            gui.ZIndex = 0
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            local guiSize = gui.AbsoluteSize
            local viewportSize = Camera.ViewportSize
            
            local newX = startPos.X.Offset + delta.X
            local newY = startPos.Y.Offset + delta.Y
            
            newX = math.clamp(newX, -guiSize.X + 20, viewportSize.X - 20)
            newY = math.clamp(newY, 0, viewportSize.Y - TITLE_HEIGHT)
            
            gui.Position = UDim2.new(startPos.X.Scale, newX, startPos.Y.Scale, newY)
        end
    end)
end

MakeDraggable(MainFrame, TitleBar)

-- ==========================================
-- نظام التبويبات (Sidebar + Content)
-- ==========================================

local SIDEBAR_WIDTH = 96
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, SIDEBAR_WIDTH, 1, -TITLE_HEIGHT)
Sidebar.Position = UDim2.new(0, 0, 0, TITLE_HEIGHT)
Sidebar.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
Sidebar.BackgroundTransparency = 0.2
Sidebar.BorderSizePixel = 0
Sidebar.ZIndex = 5
Sidebar.Parent = MainFrame

local SidebarButtons = Instance.new("ScrollingFrame")
SidebarButtons.Size = UDim2.new(1, 0, 1, 0)
SidebarButtons.BackgroundTransparency = 1
SidebarButtons.BorderSizePixel = 0
SidebarButtons.ScrollBarThickness = 2
SidebarButtons.ScrollBarImageColor3 = Color3.fromRGB(0, 170, 255)
SidebarButtons.CanvasSize = UDim2.new(0, 0, 0, 0)
SidebarButtons.ZIndex = 5
SidebarButtons.Parent = Sidebar

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.FillDirection = Enum.FillDirection.Vertical
SidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
SidebarLayout.Padding = UDim.new(0, 4)
SidebarLayout.Parent = SidebarButtons

SidebarLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    SidebarButtons.CanvasSize = UDim2.new(0, 0, 0, SidebarLayout.AbsoluteContentSize.Y + 10)
end)

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -SIDEBAR_WIDTH, 1, -TITLE_HEIGHT)
Content.Position = UDim2.new(0, SIDEBAR_WIDTH, 0, TITLE_HEIGHT)
Content.BackgroundTransparency = 1
Content.ZIndex = 3
Content.Parent = MainFrame

local function CreateContentScroll()
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -6, 1, -6)
    scroll.Position = UDim2.new(0, 3, 0, 3)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 2
    scroll.ScrollBarImageColor3 = Color3.fromRGB(0, 170, 255)
    scroll.ScrollBarImageTransparency = 0.3
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.Visible = false
    scroll.ZIndex = 5
    scroll.Parent = Content
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 4)
    layout.Parent = scroll
    
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
    end)
    
    return scroll
end

local AimbotScroll = CreateContentScroll()
local ESPScroll = CreateContentScroll()
local ComboScroll = CreateContentScroll()
local FriendsScroll = CreateContentScroll()
local TeleportScroll = CreateContentScroll()
local TransmissionScroll = CreateContentScroll()
local FarmScroll = CreateContentScroll()
local AutoClickerScroll = CreateContentScroll()

AimbotScroll.Visible = true

local function CreateSidebarButton(text, icon, targetScroll)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.85, 0, 0, 28)
    btn.BackgroundColor3 = targetScroll.Visible and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(40, 40, 45)
    btn.Text = icon .. " " .. text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 8
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.ZIndex = 5
    btn.Parent = SidebarButtons
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
    
    btn.MouseEnter:Connect(function()
        if btn.BackgroundColor3 ~= Color3.fromRGB(0, 170, 255) then
            TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(50, 50, 55)}):Play()
        end
    end)
    btn.MouseLeave:Connect(function()
        if btn.BackgroundColor3 ~= Color3.fromRGB(0, 170, 255) then
            TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(40, 40, 45)}):Play()
        end
    end)
    
    btn.MouseButton1Click:Connect(function()
        PlaySound(SoundSystem.Click)
        local tabs = {
            AimbotScroll, ESPScroll, ComboScroll, FriendsScroll,
            TeleportScroll, TransmissionScroll, FarmScroll, AutoClickerScroll
        }
        for _, tab in ipairs(tabs) do
            tab.Visible = false
        end
        targetScroll.Visible = true
        
        for _, child in ipairs(SidebarButtons:GetChildren()) do
            if child:IsA("TextButton") then
                TweenService:Create(child, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), 
                    {BackgroundColor3 = (child == btn) and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(40, 40, 45)}):Play()
            end
        end
    end)
end

CreateSidebarButton("Aimbot", "🎯", AimbotScroll)
CreateSidebarButton("ESP", "👁️", ESPScroll)
CreateSidebarButton("Combo", "⚡", ComboScroll)
CreateSidebarButton("Friends", "👥", FriendsScroll)
CreateSidebarButton("TP", "📍", TeleportScroll)
CreateSidebarButton("Trans", "💾", TransmissionScroll)
CreateSidebarButton("Farm", "🤖", FarmScroll)
CreateSidebarButton("Clicker", "🖱️", AutoClickerScroll)

-- ==========================================
-- نظام الأزرار العائمة المحسن
-- ==========================================
local floatingButtons = {}
local floatingButtonPositions = {}

local function SaveFloatingButtonPosition(key, position)
    floatingButtonPositions[key] = position
end

local function GetFloatingButtonPosition(key)
    return floatingButtonPositions[key]
end

local function CreateFloatingButton(featureId, label, toggleFunc, initialState)
    if floatingButtons[featureId] and floatingButtons[featureId].button then
        floatingButtons[featureId].button:Destroy()
        floatingButtons[featureId] = nil
    end
    
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 80, 0, 24)
    
    local savedPos = GetFloatingButtonPosition(featureId)
    if savedPos then
        btn.Position = UDim2.new(0, savedPos.X, 0, savedPos.Y)
    else
        local margin = 10
        local viewport = Camera.ViewportSize
        local x = math.random(margin, viewport.X - 90 - margin)
        local y = math.random(margin + 50, viewport.Y - 30 - margin)
        btn.Position = UDim2.new(0, x, 0, y)
    end
    
    btn.BackgroundColor3 = initialState and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
    btn.Text = (initialState and "ON" or "OFF") .. " " .. label
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 8
    btn.ZIndex = 50
    btn.Parent = ScreenGui
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
    
    local shadow = Instance.new("Frame")
    shadow.Size = UDim2.new(1, 4, 1, 4)
    shadow.Position = UDim2.new(0, -2, 0, -2)
    shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    shadow.BackgroundTransparency = 0.4
    shadow.ZIndex = 49
    shadow.Parent = btn
    Instance.new("UICorner", shadow).CornerRadius = UDim.new(0, 5)
    
    local dragging = false
    local dragStart = nil
    local startPos = nil
    
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = btn.Position
            btn.ZIndex = 100
            PlaySound(SoundSystem.Click)
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if dragging then
                SaveFloatingButtonPosition(featureId, {
                    X = btn.Position.X.Offset,
                    Y = btn.Position.Y.Offset
                })
                dragging = false
                btn.ZIndex = 50
            end
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            local btnSize = btn.AbsoluteSize
            local viewportSize = Camera.ViewportSize
            
            local newX = startPos.X.Offset + delta.X
            local newY = startPos.Y.Offset + delta.Y
            
            newX = math.clamp(newX, 0, viewportSize.X - btnSize.X)
            newY = math.clamp(newY, 0, viewportSize.Y - btnSize.Y)
            
            btn.Position = UDim2.new(0, newX, 0, newY)
        end
    end)
    
    floatingButtons[featureId] = {
        button = btn,
        state = initialState,
        toggleFunc = toggleFunc,
        label = label
    }
    
    btn.MouseButton1Click:Connect(function()
        local data = floatingButtons[featureId]
        if data then
            local newState = not data.state
            data.toggleFunc(newState)
            UpdateFloatingButtonState(featureId, newState)
            PlaySound(SoundSystem.Toggle)
        end
    end)
    
    return btn
end

local function RemoveFloatingButton(featureId)
    if floatingButtons[featureId] and floatingButtons[featureId].button then
        floatingButtons[featureId].button:Destroy()
        floatingButtons[featureId] = nil
    end
end

local function UpdateFloatingButtonState(featureId, newState)
    local data = floatingButtons[featureId]
    if data and data.button then
        data.state = newState
        data.button.BackgroundColor3 = newState and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
        data.button.Text = (newState and "ON" or "OFF") .. " " .. data.label
    end
end

local function IsFloatingButtonActive(featureId)
    return floatingButtons[featureId] ~= nil
end

-- ==========================================
-- عناصر التحكم المحسنة - الإصدار النهائي
-- ==========================================

-- 8.1 Toggle Item مع On Screen منفصل تماماً
local function CreateToggleItem(parentScroll, text, callback, featureId, labelForOnScreen)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -6, 0, 30)
    container.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
    container.BackgroundTransparency = 0.1
    container.ZIndex = 5
    container.Parent = parentScroll
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 4)
    
    -- الزر الأساسي (النص + المؤشر) - منفصل تماماً
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -58, 0, 30)  -- مساحة كافية لزر On Screen
    btn.Position = UDim2.new(0, 0, 0, 0)
    btn.BackgroundTransparency = 1
    btn.Text = "  " .. text
    btn.TextColor3 = Color3.fromRGB(220, 220, 220)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 9
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.ZIndex = 5
    btn.Parent = container
    
    -- المؤشر (ON/OFF)
    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 12, 0, 12)
    indicator.Position = UDim2.new(1, -52, 0.5, -6)
    indicator.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    indicator.ZIndex = 5
    indicator.Parent = container
    Instance.new("UICorner", indicator).CornerRadius = UDim.new(1, 0)
    
    -- زر On Screen - منفصل تماماً في الجهة اليمنى
    local onScreenBtn = Instance.new("TextButton")
    onScreenBtn.Size = UDim2.new(0, 44, 0, 20)
    onScreenBtn.Position = UDim2.new(1, -46, 0.5, -10)
    onScreenBtn.BackgroundColor3 = Color3.fromRGB(200, 180, 0)  -- أصفر
    onScreenBtn.Text = "Off Scr"
    onScreenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    onScreenBtn.Font = Enum.Font.GothamBold
    onScreenBtn.TextSize = 7
    onScreenBtn.ZIndex = 6
    onScreenBtn.Parent = container
    Instance.new("UICorner", onScreenBtn).CornerRadius = UDim.new(0, 3)
    
    -- تأثير hover
    onScreenBtn.MouseEnter:Connect(function()
        TweenService:Create(onScreenBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(220, 200, 50)}):Play()
    end)
    onScreenBtn.MouseLeave:Connect(function()
        local isActive = IsFloatingButtonActive(featureKey)
        TweenService:Create(onScreenBtn, TweenInfo.new(0.15), 
            {BackgroundColor3 = isActive and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 180, 0)}):Play()
    end)
    
    local state = false
    local featureKey = featureId or ("toggle_" .. tostring(#floatingButtons + 1))
    
    -- دالة تحديث حالة زر On Screen
    local function UpdateOnScreenButton()
        local isActive = IsFloatingButtonActive(featureKey)
        onScreenBtn.Text = isActive and "On Scr" or "Off Scr"
        TweenService:Create(onScreenBtn, TweenInfo.new(0.2), 
            {BackgroundColor3 = isActive and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 180, 0)}):Play()
    end
    
    -- دالة تبديل الحالة الرئيسية
    local function toggleState(newState)
        state = newState
        TweenService:Create(indicator, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), 
            {BackgroundColor3 = state and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)}):Play()
        TweenService:Create(btn, TweenInfo.new(0.2), 
            {TextColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(220, 220, 220)}):Play()
        callback(state)
        if IsFloatingButtonActive(featureKey) then
            UpdateFloatingButtonState(featureKey, state)
        end
    end
    
    -- حدث النقر على الزر الأساسي
    btn.MouseButton1Click:Connect(function()
        PlaySound(SoundSystem.Click)
        toggleState(not state)
    end)
    
    -- حدث النقر على زر On Screen
    onScreenBtn.MouseButton1Click:Connect(function()
        PlaySound(SoundSystem.Click)
        local isActive = IsFloatingButtonActive(featureKey)
        
        if isActive then
            -- إزالة الزر العائم
            RemoveFloatingButton(featureKey)
        else
            -- إنشاء زر عائم
            local label = labelForOnScreen or text
            CreateFloatingButton(featureKey, label, toggleState, state)
        end
        
        -- تحديث حالة زر On Screen
        UpdateOnScreenButton()
    end)
    
    -- إرجاع دوال للتحكم الخارجي
    return {
        toggle = toggleState,
        setOnScreen = function(active)
            if active then
                if not IsFloatingButtonActive(featureKey) then
                    local label = labelForOnScreen or text
                    CreateFloatingButton(featureKey, label, toggleState, state)
                    UpdateOnScreenButton()
                end
            else
                if IsFloatingButtonActive(featureKey) then
                    RemoveFloatingButton(featureKey)
                    UpdateOnScreenButton()
                end
            end
        end,
        isOnScreenActive = function()
            return IsFloatingButtonActive(featureKey)
        end
    }
end

-- 8.2 Input Item
local function CreateInputItem(parentScroll, text, placeholder, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -6, 0, 28)
    container.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
    container.BackgroundTransparency = 0.1
    container.ZIndex = 5
    container.Parent = parentScroll
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 4)
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.5, 0, 1, 0)
    label.Position = UDim2.new(0, 8, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 9
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 5
    label.Parent = container
    
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0.4, 0, 0.6, 0)
    box.Position = UDim2.new(0.55, 0, 0.2, 0)
    box.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    box.Text = placeholder
    box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.Font = Enum.Font.Gotham
    box.TextSize = 9
    box.ZIndex = 5
    box.Parent = container
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 3)
    
    box.Focused:Connect(function()
        TweenService:Create(box, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(0, 170, 255)}):Play()
        TweenService:Create(box, TweenInfo.new(0.15), {BackgroundTransparency = 0.3}):Play()
    end)
    
    box.FocusLost:Connect(function()
        TweenService:Create(box, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(30, 30, 35)}):Play()
        TweenService:Create(box, TweenInfo.new(0.15), {BackgroundTransparency = 0}):Play()
        local num = tonumber(box.Text)
        if num then callback(num) else box.Text = placeholder end
    end)
end

-- 8.3 Dropdown Item
local function CreateDropdownItem(parentScroll, text, options, default, callback, featureId, labelForOnScreen)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -6, 0, 28)
    container.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
    container.BackgroundTransparency = 0.1
    container.ZIndex = 5
    container.Parent = parentScroll
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 4)
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.5, 0, 1, 0)
    label.Position = UDim2.new(0, 8, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 9
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 5
    label.Parent = container
    
    local dropdownBtn = Instance.new("TextButton")
    dropdownBtn.Size = UDim2.new(0.4, 0, 0.7, 0)
    dropdownBtn.Position = UDim2.new(0.55, 0, 0.15, 0)
    dropdownBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    dropdownBtn.Text = default
    dropdownBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    dropdownBtn.Font = Enum.Font.GothamSemibold
    dropdownBtn.TextSize = 8
    dropdownBtn.ZIndex = 5
    dropdownBtn.Parent = container
    Instance.new("UICorner", dropdownBtn).CornerRadius = UDim.new(0, 3)
    
    local optionsFrame = Instance.new("Frame")
    optionsFrame.Size = UDim2.new(0.4, 0, 0, #options * 20)
    optionsFrame.Position = UDim2.new(0.55, 0, 0, 28)
    optionsFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
    optionsFrame.BorderSizePixel = 0
    optionsFrame.Visible = false
    optionsFrame.ZIndex = 10
    optionsFrame.Parent = container
    Instance.new("UICorner", optionsFrame).CornerRadius = UDim.new(0, 4)
    
    local optionsLayout = Instance.new("UIListLayout")
    optionsLayout.Parent = optionsFrame
    
    for _, option in ipairs(options) do
        local optionBtn = Instance.new("TextButton")
        optionBtn.Size = UDim2.new(1, 0, 0, 20)
        optionBtn.BackgroundTransparency = 1
        optionBtn.Text = option
        optionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        optionBtn.Font = Enum.Font.Gotham
        optionBtn.TextSize = 8
        optionBtn.ZIndex = 10
        optionBtn.Parent = optionsFrame
        
        optionBtn.MouseButton1Click:Connect(function()
            PlaySound(SoundSystem.Click)
            dropdownBtn.Text = option
            optionsFrame.Visible = false
            callback(option)
        end)
        
        optionBtn.MouseEnter:Connect(function()
            optionBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
            optionBtn.BackgroundTransparency = 0.3
        end)
        
        optionBtn.MouseLeave:Connect(function()
            optionBtn.BackgroundTransparency = 1
        end)
    end
    
    dropdownBtn.MouseButton1Click:Connect(function()
        PlaySound(SoundSystem.Click)
        optionsFrame.Visible = not optionsFrame.Visible
    end)
    
    -- دعم On Screen للـ Dropdown (كميزة إضافية)
    if featureId then
        local onScreenBtn = Instance.new("TextButton")
        onScreenBtn.Size = UDim2.new(0, 44, 0, 20)
        onScreenBtn.Position = UDim2.new(1, -46, 0.5, -10)
        onScreenBtn.BackgroundColor3 = Color3.fromRGB(200, 180, 0)
        onScreenBtn.Text = "Off Scr"
        onScreenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        onScreenBtn.Font = Enum.Font.GothamBold
        onScreenBtn.TextSize = 7
        onScreenBtn.ZIndex = 6
        onScreenBtn.Parent = container
        Instance.new("UICorner", onScreenBtn).CornerRadius = UDim.new(0, 3)
        
        local function UpdateOnScreenButton()
            local isActive = IsFloatingButtonActive(featureId)
            onScreenBtn.Text = isActive and "On Scr" or "Off Scr"
            TweenService:Create(onScreenBtn, TweenInfo.new(0.2), 
                {BackgroundColor3 = isActive and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 180, 0)}):Play()
        end
        
        onScreenBtn.MouseButton1Click:Connect(function()
            PlaySound(SoundSystem.Click)
            local isActive = IsFloatingButtonActive(featureId)
            if isActive then
                RemoveFloatingButton(featureId)
            else
                local label = labelForOnScreen or text
                CreateFloatingButton(featureId, label, function() end, false)
            end
            UpdateOnScreenButton()
        end)
    end
end

-- 8.4 Action Button مع On Screen
local function CreateActionButton(parentScroll, text, color, callback, featureId, labelForOnScreen)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -6, 0, 34)
    container.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
    container.BackgroundTransparency = 0.1
    container.ZIndex = 5
    container.Parent = parentScroll
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 4)
    
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -58, 1, 0)
    btn.Position = UDim2.new(0, 0, 0, 0)
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 9
    btn.ZIndex = 5
    btn.Parent = container
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
    
    local featureKey = featureId or ("action_" .. tostring(#floatingButtons + 1))
    
    local onScreenBtn = Instance.new("TextButton")
    onScreenBtn.Size = UDim2.new(0, 44, 0, 20)
    onScreenBtn.Position = UDim2.new(1, -46, 0.5, -10)
    onScreenBtn.BackgroundColor3 = Color3.fromRGB(200, 180, 0)
    onScreenBtn.Text = "Off Scr"
    onScreenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    onScreenBtn.Font = Enum.Font.GothamBold
    onScreenBtn.TextSize = 7
    onScreenBtn.ZIndex = 6
    onScreenBtn.Parent = container
    Instance.new("UICorner", onScreenBtn).CornerRadius = UDim.new(0, 3)
    
    local function UpdateOnScreenButton()
        local isActive = IsFloatingButtonActive(featureKey)
        onScreenBtn.Text = isActive and "On Scr" or "Off Scr"
        TweenService:Create(onScreenBtn, TweenInfo.new(0.2), 
            {BackgroundColor3 = isActive and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 180, 0)}):Play()
    end
    
    btn.MouseButton1Click:Connect(function()
        PlaySound(SoundSystem.Click)
        callback()
    end)
    
    onScreenBtn.MouseButton1Click:Connect(function()
        PlaySound(SoundSystem.Click)
        local isActive = IsFloatingButtonActive(featureKey)
        if isActive then
            RemoveFloatingButton(featureKey)
        else
            local label = labelForOnScreen or text
            CreateFloatingButton(featureKey, label, function() callback() end, false)
        end
        UpdateOnScreenButton()
    end)
end

-- ==========================================
-- نظام الإشعارات مع صوت
-- ==========================================
local function ShowNotification(text, duration)
    PlaySound(SoundSystem.Notification)
    
    local notif = Instance.new("Frame")
    notif.Size = UDim2.new(0, 180, 0, 30)
    notif.Position = UDim2.new(0.5, -90, -0.1, 0)
    notif.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    notif.BackgroundTransparency = 0.2
    notif.BorderSizePixel = 0
    notif.ZIndex = 100
    notif.Parent = ScreenGui
    Instance.new("UICorner", notif).CornerRadius = UDim.new(0, 6)
    
    local notifText = Instance.new("TextLabel")
    notifText.Size = UDim2.new(1, 0, 1, 0)
    notifText.BackgroundTransparency = 1
    notifText.Text = text
    notifText.TextColor3 = Color3.fromRGB(255, 255, 255)
    notifText.Font = Enum.Font.GothamSemibold
    notifText.TextSize = 10
    notifText.ZIndex = 100
    notifText.Parent = notif
    
    TweenService:Create(notif, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), 
        {Position = UDim2.new(0.5, -90, 0.02, 0)}):Play()
    
    task.spawn(function()
        task.wait(duration or 3)
        TweenService:Create(notif, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.In), 
            {Position = UDim2.new(0.5, -90, -0.1, 0), BackgroundTransparency = 1}):Play()
        task.wait(0.4)
        notif:Destroy()
    end)
end

-- ==========================================
-- قائمة Transmission
-- ==========================================
local function CreateTransmissionButtons(parentScroll)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -6, 0, 100)
    container.BackgroundTransparency = 1
    container.ZIndex = 5
    container.Parent = parentScroll
    
    local SaveBtn = Instance.new("TextButton")
    SaveBtn.Size = UDim2.new(1, 0, 0, 34)
    SaveBtn.Position = UDim2.new(0, 0, 0, 0)
    SaveBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 150)
    SaveBtn.Text = "💾 Save Position"
    SaveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    SaveBtn.Font = Enum.Font.GothamBold
    SaveBtn.TextSize = 10
    SaveBtn.ZIndex = 5
    SaveBtn.Parent = container
    Instance.new("UICorner", SaveBtn).CornerRadius = UDim.new(0, 4)
    
    local TeleportBtn = Instance.new("TextButton")
    TeleportBtn.Size = UDim2.new(1, 0, 0, 34)
    TeleportBtn.Position = UDim2.new(0, 0, 0, 38)
    TeleportBtn.BackgroundColor3 = Color3.fromRGB(255, 100, 50)
    TeleportBtn.Text = "🚀 Teleport"
    TeleportBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    TeleportBtn.Font = Enum.Font.GothamBold
    TeleportBtn.TextSize = 10
    TeleportBtn.ZIndex = 5
    TeleportBtn.Parent = container
    Instance.new("UICorner", TeleportBtn).CornerRadius = UDim.new(0, 4)
    
    local StatusLabel = Instance.new("TextLabel")
    StatusLabel.Size = UDim2.new(1, 0, 0, 14)
    StatusLabel.Position = UDim2.new(0, 0, 1, 6)
    StatusLabel.BackgroundTransparency = 1
    StatusLabel.Text = "⚠️ No position saved"
    StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    StatusLabel.Font = Enum.Font.Gotham
    StatusLabel.TextSize = 8
    StatusLabel.ZIndex = 5
    StatusLabel.Parent = container
    
    SaveBtn.MouseButton1Click:Connect(function()
        PlaySound(SoundSystem.Click)
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            Settings.Transmission.SavedPosition = char.HumanoidRootPart.Position
            Settings.Transmission.SavedCFrame = char.HumanoidRootPart.CFrame
            StatusLabel.Text = "✅ Position saved!"
            StatusLabel.TextColor3 = Color3.fromRGB(50, 255, 50)
            ShowNotification("✅ Position saved successfully", 2)
            task.wait(2)
            StatusLabel.Text = "⚠️ No position saved"
            StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
        end
    end)
    
    TeleportBtn.MouseButton1Click:Connect(function()
        PlaySound(SoundSystem.Click)
        if Settings.Transmission.SavedPosition and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(Settings.Transmission.SavedPosition + Vector3.new(0, 2, 0))
            ShowNotification("🚀 Teleported to saved position", 2)
        end
    end)
end

-- ==========================================
-- نظام Auto Farm
-- ==========================================
local function CreateFarmButtons(parentScroll)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -6, 0, 130)
    container.BackgroundTransparency = 1
    container.ZIndex = 5
    container.Parent = parentScroll
    
    local MacroPath = {}
    local isRecording = false
    local isPlaying = false
    local recordConnection = nil
    
    local function CreateFarmBtn(text, color, yPos)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 34)
        btn.Position = UDim2.new(0, 0, 0, yPos)
        btn.BackgroundColor3 = color
        btn.Text = text
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 10
        btn.ZIndex = 5
        btn.Parent = container
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
        return btn
    end
    
    local RecordBtn = CreateFarmBtn("⏺️ Record", Color3.fromRGB(200, 50, 50), 0)
    local SaveBtn = CreateFarmBtn("💾 Save Farm", Color3.fromRGB(50, 200, 100), 38)
    local PlayBtn = CreateFarmBtn("▶️ Play", Color3.fromRGB(0, 150, 255), 76)
    
    local StatusLabel = Instance.new("TextLabel")
    StatusLabel.Size = UDim2.new(1, 0, 0, 14)
    StatusLabel.Position = UDim2.new(0, 0, 1, 4)
    StatusLabel.BackgroundTransparency = 1
    StatusLabel.Text = "Ready to record..."
    StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    StatusLabel.Font = Enum.Font.Gotham
    StatusLabel.TextSize = 8
    StatusLabel.ZIndex = 5
    StatusLabel.Parent = container
    
    local function Countdown(btn, endText, callback)
        task.spawn(function()
            local originalColor = btn.BackgroundColor3
            btn.BackgroundColor3 = Color3.fromRGB(200, 200, 50)
            for i = 3, 1, -1 do
                btn.Text = tostring(i) .. "..."
                task.wait(1)
            end
            btn.BackgroundColor3 = originalColor
            btn.Text = endText
            callback()
        end)
    end
    
    RecordBtn.MouseButton1Click:Connect(function()
        PlaySound(SoundSystem.Click)
        if isRecording or isPlaying then return end
        Countdown(RecordBtn, "🔴 Recording...", function()
            MacroPath = {}
            isRecording = true
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                recordConnection = RunService.Heartbeat:Connect(function(dt)
                    if isRecording and hrp then
                        table.insert(MacroPath, {cframe = hrp.CFrame, dt = dt})
                    end
                end)
            end
        end)
    end)
    
    SaveBtn.MouseButton1Click:Connect(function()
        PlaySound(SoundSystem.Click)
        if isRecording then
            isRecording = false
            if recordConnection then recordConnection:Disconnect() end
            RecordBtn.Text = "⏺️ Record"
            ShowNotification("✅ Farm saved! (" .. #MacroPath .. " points)", 2)
        end
    end)
    
    PlayBtn.MouseButton1Click:Connect(function()
        PlaySound(SoundSystem.Click)
        if isRecording then return end
        if isPlaying then
            isPlaying = false
            PlayBtn.Text = "▶️ Play"
            PlayBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
            return
        end
        if #MacroPath == 0 then
            ShowNotification("❌ No farm data!", 2)
            return
        end
        Countdown(PlayBtn, "⏹️ Stop", function()
            isPlaying = true
            PlayBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
            task.spawn(function()
                while isPlaying do
                    local char = LocalPlayer.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if hrp and #MacroPath > 0 then
                        hrp.Anchored = true
                        for _, step in ipairs(MacroPath) do
                            if not isPlaying then break end
                            hrp.CFrame = step.cframe
                            task.wait(step.dt)
                        end
                        hrp.Anchored = false
                    end
                    if not isPlaying then break end
                    task.wait(3)
                end
            end)
        end)
    end)
end

-- ==========================================
-- نظام Auto Clicker
-- ==========================================
local ClickerIcon = Instance.new("Frame")
ClickerIcon.Size = UDim2.new(0, 22, 0, 22)
ClickerIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
ClickerIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
ClickerIcon.Visible = false
ClickerIcon.ZIndex = 50
ClickerIcon.Parent = ScreenGui
Instance.new("UICorner", ClickerIcon).CornerRadius = UDim.new(1, 0)
MakeDraggable(ClickerIcon, ClickerIcon)

local ClickerDot = Instance.new("Frame")
ClickerDot.Size = UDim2.new(0, 6, 0, 6)
ClickerDot.AnchorPoint = Vector2.new(0.5, 0.5)
ClickerDot.Position = UDim2.new(0.5, 0, 0.5, 0)
ClickerDot.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
ClickerDot.ZIndex = 51
ClickerDot.Parent = ClickerIcon
Instance.new("UICorner", ClickerDot).CornerRadius = UDim.new(1, 0)

local function PerformClick()
    if not Settings.AutoClicker.Enabled or not ClickerIcon.Visible then return end
    local centerPos = ClickerIcon.AbsolutePosition + (ClickerIcon.AbsoluteSize / 2)
    VirtualUser:ClickButton1(centerPos)
end

local function StartAutoClicker()
    if Settings.AutoClicker.Connection then
        Settings.AutoClicker.Connection:Disconnect()
        Settings.AutoClicker.Connection = nil
    end
    
    if Settings.AutoClicker.Enabled and ClickerIcon.Visible then
        local interval = 1 / math.max(1, Settings.AutoClicker.CPS)
        Settings.AutoClicker.Connection = RunService.Heartbeat:Connect(function()
            PerformClick()
            task.wait(interval)
        end)
    end
end

local function CreateAutoClickerUI(parentScroll)
    local ShowBtn = Instance.new("TextButton")
    ShowBtn.Size = UDim2.new(1, -6, 0, 30)
    ShowBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
    ShowBtn.Text = "Show Icon"
    ShowBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ShowBtn.Font = Enum.Font.GothamBold
    ShowBtn.TextSize = 9
    ShowBtn.ZIndex = 5
    ShowBtn.Parent = parentScroll
    Instance.new("UICorner", ShowBtn).CornerRadius = UDim.new(0, 4)
    
    ShowBtn.MouseButton1Click:Connect(function()
        PlaySound(SoundSystem.Click)
        Settings.AutoClicker.ShowIcon = not Settings.AutoClicker.ShowIcon
        ClickerIcon.Visible = Settings.AutoClicker.ShowIcon
        ShowBtn.Text = Settings.AutoClicker.ShowIcon and "Hide Icon" or "Show Icon"
        TweenService:Create(ShowBtn, TweenInfo.new(0.2), 
            {BackgroundColor3 = Settings.AutoClicker.ShowIcon and Color3.fromRGB(200, 50, 50) or Color3.fromRGB(45, 45, 50)}):Play()
        
        if Settings.AutoClicker.Enabled then
            StartAutoClicker()
        end
    end)
    
    CreateInputItem(parentScroll, "CPS:", "10", function(val)
        Settings.AutoClicker.CPS = math.max(1, tonumber(val) or 10)
        if Settings.AutoClicker.Enabled then
            StartAutoClicker()
        end
    end)
    
    local StartBtn = Instance.new("TextButton")
    StartBtn.Size = UDim2.new(1, -6, 0, 34)
    StartBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    StartBtn.Text = "Start Clicker"
    StartBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    StartBtn.Font = Enum.Font.GothamBold
    StartBtn.TextSize = 10
    StartBtn.ZIndex = 5
    StartBtn.Parent = parentScroll
    Instance.new("UICorner", StartBtn).CornerRadius = UDim.new(0, 4)
    
    StartBtn.MouseButton1Click:Connect(function()
        PlaySound(SoundSystem.Click)
        Settings.AutoClicker.Enabled = not Settings.AutoClicker.Enabled
        StartBtn.Text = Settings.AutoClicker.Enabled and "Stop Clicker" or "Start Clicker"
        TweenService:Create(StartBtn, TweenInfo.new(0.2), 
            {BackgroundColor3 = Settings.AutoClicker.Enabled and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(0, 150, 255)}):Play()
        
        StartAutoClicker()
    end)
end

-- ==========================================
-- قوائم الأصدقاء والانتقال مع On Screen
-- ==========================================
local function CreateFriendRow(parentScroll, player)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -6, 0, 34)
    container.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
    container.BackgroundTransparency = 0.1
    container.ZIndex = 5
    container.Parent = parentScroll
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 4)
    
    local headIcon = Instance.new("ImageLabel")
    headIcon.Size = UDim2.new(0, 22, 0, 22)
    headIcon.Position = UDim2.new(0, 5, 0.5, -11)
    headIcon.BackgroundTransparency = 1
    headIcon.ZIndex = 5
    headIcon.Parent = container
    Instance.new("UICorner", headIcon).CornerRadius = UDim.new(1, 0)
    task.spawn(function()
        local content = Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
        headIcon.Image = content
    end)
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(0, 65, 1, 0)
    nameLabel.Position = UDim2.new(0, 32, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.Name
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.Font = Enum.Font.GothamSemibold
    nameLabel.TextSize = 9
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.ZIndex = 5
    nameLabel.Parent = container
    
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 34, 0, 18)
    btn.Position = UDim2.new(1, -82, 0.5, -9)
    btn.BackgroundColor3 = Settings.Friends[player.UserId] and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)
    btn.Text = Settings.Friends[player.UserId] and "ON" or "OFF"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 8
    btn.ZIndex = 5
    btn.Parent = container
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
    
    local featureKey = "friend_" .. tostring(player.UserId)
    
    local onScreenBtn = Instance.new("TextButton")
    onScreenBtn.Size = UDim2.new(0, 44, 0, 18)
    onScreenBtn.Position = UDim2.new(1, -46, 0.5, -9)
    onScreenBtn.BackgroundColor3 = Color3.fromRGB(200, 180, 0)
    onScreenBtn.Text = "Off Scr"
    onScreenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    onScreenBtn.Font = Enum.Font.GothamBold
    onScreenBtn.TextSize = 7
    onScreenBtn.ZIndex = 6
    onScreenBtn.Parent = container
    Instance.new("UICorner", onScreenBtn).CornerRadius = UDim.new(0, 3)
    
    local function UpdateOnScreenButton()
        local isActive = IsFloatingButtonActive(featureKey)
        onScreenBtn.Text = isActive and "On Scr" or "Off Scr"
        TweenService:Create(onScreenBtn, TweenInfo.new(0.2), 
            {BackgroundColor3 = isActive and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 180, 0)}):Play()
    end
    
    local function toggleFriend(state)
        Settings.Friends[player.UserId] = state
        TweenService:Create(btn, TweenInfo.new(0.2), 
            {BackgroundColor3 = state and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)}):Play()
        btn.Text = state and "ON" or "OFF"
        if IsFloatingButtonActive(featureKey) then
            UpdateFloatingButtonState(featureKey, state)
        end
    end
    
    btn.MouseButton1Click:Connect(function()
        PlaySound(SoundSystem.Click)
        toggleFriend(not Settings.Friends[player.UserId])
    end)
    
    onScreenBtn.MouseButton1Click:Connect(function()
        PlaySound(SoundSystem.Click)
        local isActive = IsFloatingButtonActive(featureKey)
        if isActive then
            RemoveFloatingButton(featureKey)
        else
            CreateFloatingButton(featureKey, "Friend: " .. player.Name, toggleFriend, Settings.Friends[player.UserId] or false)
        end
        UpdateOnScreenButton()
    end)
    
    UpdateOnScreenButton()
end

local function CreateTeleportRow(parentScroll, player)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -6, 0, 34)
    container.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
    container.BackgroundTransparency = 0.1
    container.ZIndex = 5
    container.Parent = parentScroll
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 4)
    
    local headIcon = Instance.new("ImageLabel")
    headIcon.Size = UDim2.new(0, 22, 0, 22)
    headIcon.Position = UDim2.new(0, 5, 0.5, -11)
    headIcon.BackgroundTransparency = 1
    headIcon.ZIndex = 5
    headIcon.Parent = container
    Instance.new("UICorner", headIcon).CornerRadius = UDim.new(1, 0)
    task.spawn(function()
        local content = Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
        headIcon.Image = content
    end)
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(0, 65, 1, 0)
    nameLabel.Position = UDim2.new(0, 32, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.Name
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.Font = Enum.Font.GothamSemibold
    nameLabel.TextSize = 9
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.ZIndex = 5
    nameLabel.Parent = container
    
    local teleportBtn = Instance.new("TextButton")
    teleportBtn.Size = UDim2.new(0, 44, 0, 18)
    teleportBtn.Position = UDim2.new(1, -46, 0.5, -9)
    teleportBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    teleportBtn.Text = "TP"
    teleportBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    teleportBtn.Font = Enum.Font.GothamBold
    teleportBtn.TextSize = 8
    teleportBtn.ZIndex = 5
    teleportBtn.Parent = container
    Instance.new("UICorner", teleportBtn).CornerRadius = UDim.new(0, 4)
    
    teleportBtn.MouseButton1Click:Connect(function()
        PlaySound(SoundSystem.Click)
        local myChar = LocalPlayer.Character
        local targetChar = player.Character
        if myChar and targetChar and myChar:FindFirstChild("HumanoidRootPart") and targetChar:FindFirstChild("HumanoidRootPart") then
            myChar.HumanoidRootPart.CFrame = targetChar.HumanoidRootPart.CFrame + Vector3.new(0, 0, 3)
            ShowNotification("📍 Teleported to " .. player.Name, 2)
        end
    end)
end

local function UpdateLists()
    for _, child in ipairs(FriendsScroll:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
    for _, child in ipairs(TeleportScroll:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            CreateFriendRow(FriendsScroll, player)
            CreateTeleportRow(TeleportScroll, player)
        end
    end
end

Players.PlayerAdded:Connect(UpdateLists)
Players.PlayerRemoving:Connect(UpdateLists)
UpdateLists()

-- ==========================================
-- تعبئة القوائم بالأوامر
-- ==========================================

-- Aimbot Tab
CreateInputItem(AimbotScroll, "FOV Radius:", "120", function(val)
    Settings.Aimbot.FOV_Radius = val
    FOVCircle.Size = UDim2.new(0, val * 2, 0, val * 2)
end)
CreateInputItem(AimbotScroll, "Hitbox Size:", "25", function(val)
    Settings.Aimbot.HitboxSize = val
end)
CreateDropdownItem(AimbotScroll, "Smooth Speed:", {"Slow", "Medium", "Fast"}, Settings.Aimbot.SmoothSpeed, function(val)
    Settings.Aimbot.SmoothSpeed = val
end, "aimbot_smooth", "Smooth")
CreateToggleItem(AimbotScroll, "Smart Aimbot", function(s) Settings.Aimbot.Enabled = s end, "aimbot_enabled", "Aimbot")
CreateToggleItem(AimbotScroll, "Hitbox Expander", function(s) Settings.Aimbot.HitboxExpander = s end, "aimbot_hitbox", "Hitbox")
CreateToggleItem(AimbotScroll, "Trigger Bot", function(s) Settings.Aimbot.TriggerBot = s end, "aimbot_trigger", "Trigger")
CreateToggleItem(AimbotScroll, "Wall Bang", function(s) Settings.Aimbot.WallBang = s end, "aimbot_wallbang", "WallBang")
CreateToggleItem(AimbotScroll, "Show FOV Circle", function(s) Settings.Aimbot.ShowFOV = s; FOVCircle.Visible = s end, "aimbot_fov", "FOV")

-- ESP Tab
CreateToggleItem(ESPScroll, "Enable ESP", function(s) Settings.ESP.Enabled = s end, "esp_enabled", "ESP")
CreateToggleItem(ESPScroll, "Show Names", function(s) Settings.ESP.ShowNames = s end, "esp_names", "Names")
CreateToggleItem(ESPScroll, "Chams", function(s) Settings.ESP.Chams = s end, "esp_chams", "Chams")

-- Combo Tab
CreateInputItem(ComboScroll, "Speed Multiplier:", "2", function(val)
    Settings.Combo.SpeedMultiplier = val
    if Settings.Combo.SpeedBoost and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = 16 * val
    end
end)
CreateInputItem(ComboScroll, "Jump Multiplier:", "2", function(val)
    Settings.Combo.JumpPowerMultiplier = val
    if Settings.Combo.JumpPowerBoost and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.JumpPower = 50 * val
    end
end)
CreateToggleItem(ComboScroll, "Noclip", function(s) Settings.Combo.Noclip = s end, "combo_noclip", "Noclip")
CreateToggleItem(ComboScroll, "Speed Boost", function(s)
    Settings.Combo.SpeedBoost = s
    if not s and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = 16
    end
end, "combo_speed", "Speed")
CreateToggleItem(ComboScroll, "Infinite Jump", function(s) Settings.Combo.InfiniteJump = s end, "combo_infjump", "InfJump")
CreateToggleItem(ComboScroll, "Jump Power Boost", function(s)
    Settings.Combo.JumpPowerBoost = s
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.JumpPower = s and (50 * Settings.Combo.JumpPowerMultiplier) or 50
    end
end, "combo_jumppower", "JumpPower")
CreateToggleItem(ComboScroll, "God Mode", function(s)
    Settings.Combo.GodMode = s
    ToggleGodMode()
end, "combo_godmode", "GodMode")
CreateToggleItem(ComboScroll, "Hide Player", function(s)
    Settings.Combo.HidePlayer = s
    local char = LocalPlayer.Character
    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.LocalTransparencyModifier = s and 1 or 0
            end
        end
        if char:FindFirstChild("Humanoid") then
            char.Humanoid.HealthDisplayDistance = s and 0 or 100
        end
    end
end, "combo_hide", "Hide")

CreateActionButton(ComboScroll, "🎯 TP Nearest", Color3.fromRGB(255, 100, 50), function()
    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    local nearest, dist = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character.Humanoid.Health > 0 then
            local d = (myRoot.Position - p.Character.HumanoidRootPart.Position).Magnitude
            if d < dist then dist, nearest = d, p end
        end
    end
    if nearest then
        myRoot.CFrame = nearest.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
        ShowNotification("🎯 Teleported to nearest player", 2)
    end
end, "combo_tpnearest", "TP Nearest")

-- Transmission & Farm
CreateTransmissionButtons(TransmissionScroll)
CreateFarmButtons(FarmScroll)

-- Auto Clicker
CreateAutoClickerUI(AutoClickerScroll)

-- ==========================================
-- المنطق البرمجي (Aimbot, ESP, Combo)
-- ==========================================

-- God Mode
local godModeConnection = nil

local function EnableGodMode()
    if godModeConnection then
        godModeConnection:Disconnect()
        godModeConnection = nil
    end
    
    if Settings.Combo.GodMode then
        godModeConnection = RunService.Heartbeat:Connect(function()
            local character = LocalPlayer.Character
            if character then
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                if humanoid and humanoid.Health > 0 then
                    if humanoid.Health < humanoid.MaxHealth then
                        humanoid.Health = humanoid.MaxHealth
                    end
                    if not character:FindFirstChild("GodModeForceField") then
                        local forceField = Instance.new("ForceField")
                        forceField.Name = "GodModeForceField"
                        forceField.Visible = false
                        forceField.Parent = character
                    end
                end
            end
        end)
    end
end

local function UpdateJumpPower()
    local character = LocalPlayer.Character
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            if Settings.Combo.JumpPowerBoost then
                humanoid.JumpPower = 50 * Settings.Combo.JumpPowerMultiplier
                humanoid.UseJumpPower = true
            else
                humanoid.JumpPower = 50
                humanoid.UseJumpPower = true
            end
        end
    end
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.1)
    UpdateJumpPower()
    if Settings.Combo.GodMode then
        EnableGodMode()
    end
    if Settings.Combo.HidePlayer then
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.LocalTransparencyModifier = 1
                end
            end
            if char:FindFirstChild("Humanoid") then
                char.Humanoid.HealthDisplayDistance = 0
            end
        end
    end
end)

-- Aimbot System
local function HasLineOfSight(targetPosition)
    local rayOrigin = Camera.CFrame.Position
    local rayDirection = (targetPosition - rayOrigin).Unit * 1000
    
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = {LocalPlayer.Character}
    rayParams.FilterType = Enum.RaycastFilterType.Blacklist
    
    local rayResult = workspace:Raycast(rayOrigin, rayDirection, rayParams)
    
    if rayResult then
        local hitPart = rayResult.Instance
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and hitPart:IsDescendantOf(player.Character) then
                return true, hitPart
            end
        end
        return false, nil
    end
    
    return false, nil
end

local function GetBestTarget()
    local bestTarget = nil
    local shortestDist = Settings.Aimbot.FOV_Radius
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and not Settings.Friends[player.UserId] then
            local humanoid = player.Character:FindFirstChild("Humanoid")
            if humanoid and humanoid.Health > 0 then
                for _, partName in ipairs(TargetPartsPriority) do
                    local part = player.Character:FindFirstChild(partName)
                    if part then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                        if onScreen then
                            local distFromCenter = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                            if distFromCenter <= shortestDist then
                                if Settings.Aimbot.WallBang then
                                    shortestDist = distFromCenter
                                    bestTarget = part
                                    break
                                else
                                    local hasLoS, hitPart = HasLineOfSight(part.Position)
                                    if hasLoS then
                                        shortestDist = distFromCenter
                                        bestTarget = part
                                        break
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    
    return bestTarget
end

RunService:BindToRenderStep("HasanAimbotCore", Enum.RenderPriority.Camera.Value + 1, function()
    if Settings.Aimbot.Enabled then
        local targetPart = GetBestTarget()
        if targetPart then
            local smoothValue = Settings.Aimbot.SmoothValues[Settings.Aimbot.SmoothSpeed] or 0.15
            local targetPosition = targetPart.Position
            
            local newLookAt = Camera.CFrame:Lerp(CFrame.lookAt(Camera.CFrame.Position, targetPosition), smoothValue)
            Camera.CFrame = newLookAt
        end
    end
    
    if Settings.Aimbot.TriggerBot then
        local targetPart = GetBestTarget()
        if targetPart then
            VirtualUser:ClickButton1(Vector2.new())
        end
    end
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and not Settings.Friends[player.UserId] then
            local hrp = player.Character.HumanoidRootPart
            if Settings.Aimbot.HitboxExpander then
                hrp.Size = Vector3.new(Settings.Aimbot.HitboxSize, Settings.Aimbot.HitboxSize, Settings.Aimbot.HitboxSize)
                hrp.Transparency = 0.8
                hrp.BrickColor = BrickColor.new("Bright blue")
                hrp.Material = Enum.Material.ForceField
                hrp.CanCollide = false
            else
                hrp.Size = Vector3.new(2, 2, 1)
                hrp.Transparency = 1
            end
        end
    end
end)

-- ESP System
ESP_Objects = {}
RunService.RenderStepped:Connect(function()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and not Settings.Friends[p.UserId] then
            local char = p.Character
            if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChild("Head") and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
                if not ESP_Objects[p] then
                    ESP_Objects[p] = {
                        Box = Instance.new("Frame"),
                        HealthBG = Instance.new("Frame"),
                        HealthBar = Instance.new("Frame"),
                        Tracer = Instance.new("Frame"),
                        NameTag = Instance.new("TextLabel"),
                        Highlight = Instance.new("Highlight")
                    }
                    
                    ESP_Objects[p].Box.BackgroundTransparency = 1
                    ESP_Objects[p].Box.BorderColor3 = Color3.fromRGB(255, 50, 50)
                    ESP_Objects[p].Box.BorderSizePixel = 2
                    ESP_Objects[p].Box.Parent = ESPFolder
                    
                    ESP_Objects[p].HealthBG.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
                    ESP_Objects[p].HealthBG.BorderSizePixel = 0
                    ESP_Objects[p].HealthBG.Parent = ESPFolder
                    
                    ESP_Objects[p].HealthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
                    ESP_Objects[p].HealthBar.BorderSizePixel = 0
                    ESP_Objects[p].HealthBar.Parent = ESP_Objects[p].HealthBG
                    
                    ESP_Objects[p].Tracer.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    ESP_Objects[p].Tracer.BorderSizePixel = 0
                    ESP_Objects[p].Tracer.AnchorPoint = Vector2.new(0.5, 0.5)
                    ESP_Objects[p].Tracer.Parent = ESPFolder
                    
                    ESP_Objects[p].NameTag.BackgroundTransparency = 1
                    ESP_Objects[p].NameTag.TextColor3 = Color3.fromRGB(255, 255, 255)
                    ESP_Objects[p].NameTag.Font = Enum.Font.GothamBold
                    ESP_Objects[p].NameTag.TextSize = 10
                    ESP_Objects[p].NameTag.Parent = ESPFolder
                    
                    ESP_Objects[p].Highlight.FillColor = Color3.fromRGB(255, 0, 0)
                    ESP_Objects[p].Highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                    ESP_Objects[p].Highlight.Parent = ESPFolder
                end
                
                local objs = ESP_Objects[p]
                local isValid = false
                
                if Settings.ESP.Chams then
                    objs.Highlight.Adornee = char
                    objs.Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                else
                    objs.Highlight.Adornee = nil
                end
                
                if Settings.ESP.Enabled then
                    local topPos = char.Head.Position + Vector3.new(0, 1, 0)
                    local bottomPos = char.HumanoidRootPart.Position - Vector3.new(0, 3, 0)
                    local top2D, onScreen1 = Camera:WorldToViewportPoint(topPos)
                    local bottom2D, onScreen2 = Camera:WorldToViewportPoint(bottomPos)
                    
                    if onScreen1 or onScreen2 then
                        isValid = true
                        local height = math.abs(bottom2D.Y - top2D.Y)
                        local width = height / 2
                        
                        objs.Box.Size = UDim2.new(0, width, 0, height)
                        objs.Box.Position = UDim2.new(0, top2D.X - width/2, 0, top2D.Y)
                        
                        local hpPct = char.Humanoid.Health / char.Humanoid.MaxHealth
                        objs.HealthBG.Size = UDim2.new(0, 3, 0, height)
                        objs.HealthBG.Position = UDim2.new(0, (top2D.X - width/2) - 6, 0, top2D.Y)
                        objs.HealthBar.Size = UDim2.new(1, 0, hpPct, 0)
                        objs.HealthBar.Position = UDim2.new(0, 0, 1 - hpPct, 0)
                        objs.HealthBar.BackgroundColor3 = Color3.fromRGB(255 - (hpPct*255), hpPct*255, 50)
                        
                        local startPos = Vector2.new(Camera.ViewportSize.X / 2, 0)
                        local endPos = Vector2.new(top2D.X, top2D.Y)
                        local dist = (endPos - startPos).Magnitude
                        objs.Tracer.Size = UDim2.new(0, dist, 0, 1)
                        objs.Tracer.Position = UDim2.new(0, (startPos.X + endPos.X)/2, 0, (startPos.Y + endPos.Y)/2)
                        objs.Tracer.Rotation = math.deg(math.atan2(endPos.Y - startPos.Y, endPos.X - startPos.X))
                        
                        if Settings.ESP.ShowNames then
                            objs.NameTag.Visible = true
                            objs.NameTag.Text = p.Name .. " [" .. math.floor((Camera.CFrame.Position - char.HumanoidRootPart.Position).Magnitude) .. "m]"
                            objs.NameTag.Position = UDim2.new(0, top2D.X - 50, 0, top2D.Y - 18)
                            objs.NameTag.Size = UDim2.new(0, 100, 0, 18)
                        else
                            objs.NameTag.Visible = false
                        end
                    end
                end
                
                objs.Box.Visible = isValid
                objs.HealthBG.Visible = isValid
                objs.Tracer.Visible = isValid
                if not isValid then objs.NameTag.Visible = false end
            else
                if ESP_Objects[p] then
                    ESP_Objects[p].Box.Visible = false
                    ESP_Objects[p].HealthBG.Visible = false
                    ESP_Objects[p].Tracer.Visible = false
                    ESP_Objects[p].NameTag.Visible = false
                    ESP_Objects[p].Highlight.Adornee = nil
                end
            end
        end
    end
end)

Players.PlayerRemoving:Connect(function(p)
    if ESP_Objects[p] then
        for _, v in pairs(ESP_Objects[p]) do v:Destroy() end
        ESP_Objects[p] = nil
    end
end)

-- Combo Logic
RunService.Stepped:Connect(function()
    local char = LocalPlayer.Character
    if not char then return end
    
    if Settings.Combo.Noclip then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then 
                part.CanCollide = false 
            end
        end
    end
    
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        if Settings.Combo.SpeedBoost then 
            hum.WalkSpeed = 16 * Settings.Combo.SpeedMultiplier 
        end
        
        if Settings.Combo.JumpPowerBoost then
            hum.JumpPower = 50 * Settings.Combo.JumpPowerMultiplier
            hum.UseJumpPower = true
        end
        
        if Settings.Combo.HidePlayer then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.LocalTransparencyModifier = 1
                end
            end
            hum.HealthDisplayDistance = 0
        else
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.LocalTransparencyModifier = 0
                end
            end
            hum.HealthDisplayDistance = 100
        end
    end
end)

local function ToggleGodMode()
    EnableGodMode()
end

local oldGodMode = Settings.Combo.GodMode
RunService.Heartbeat:Connect(function()
    if Settings.Combo.GodMode ~= oldGodMode then
        oldGodMode = Settings.Combo.GodMode
        ToggleGodMode()
    end
end)

UserInputService.JumpRequest:Connect(function()
    if Settings.Combo.InfiniteJump and LocalPlayer.Character then
        local humanoid = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

-- ==========================================
-- عرض رسالة الترحيب
-- ==========================================
task.wait(3)
ShowNotification("🚀 Hasan Hub v3.0 Loaded Successfully", 3)
