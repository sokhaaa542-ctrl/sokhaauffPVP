-- Services
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = Workspace.CurrentCamera

-- 1. Animated CentuDox-Style Intro Splash
pcall(function()
    local guiParent = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")
    if guiParent:FindFirstChild("SokhaCentuSplash") then
        guiParent.SokhaCentuSplash:Destroy()
    end

    local SplashGui = Instance.new("ScreenGui")
    SplashGui.Name = "SokhaCentuSplash"
    SplashGui.DisplayOrder = 999
    SplashGui.ResetOnSpawn = false
    SplashGui.Parent = guiParent

    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0, 0, 0, 0)
    Frame.Position = UDim2.new(0.5, 0, 0.5, 0)
    Frame.AnchorPoint = Vector2.new(0.5, 0.5)
    Frame.BackgroundColor3 = Color3.fromRGB(10, 11, 16)
    Frame.BackgroundTransparency = 0.05
    Frame.ClipsDescendants = true
    Frame.BorderSizePixel = 0
    Frame.Parent = SplashGui

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 12)
    Corner.Parent = Frame

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.fromRGB(0, 215, 255)
    Stroke.Thickness = 1.8
    Stroke.Parent = Frame

    local Gradient = Instance.new("UIGradient")
    Gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 215, 255)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(140, 80, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 215, 255))
    })
    Gradient.Parent = Stroke

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0.52, 0)
    Title.Position = UDim2.new(0, 0, 0.08, 0)
    Title.BackgroundTransparency = 1
    Title.Text = "SOKHAAUFF // PVP"
    Title.TextColor3 = Color3.fromRGB(245, 248, 255)
    Title.Font = Enum.Font.GothamBlack
    Title.TextSize = 23
    Title.TextTransparency = 1
    Title.Parent = Frame

    local Sub = Instance.new("TextLabel")
    Sub.Size = UDim2.new(1, 0, 0.28, 0)
    Sub.Position = UDim2.new(0, 0, 0.54, 0)
    Sub.BackgroundTransparency = 1
    Sub.Text = "CentuDox Combat Architecture • v4.5"
    Sub.TextColor3 = Color3.fromRGB(0, 215, 255)
    Sub.Font = Enum.Font.Code
    Sub.TextSize = 12
    Sub.TextTransparency = 1
    Sub.Parent = Frame

    local BarBg = Instance.new("Frame")
    BarBg.Size = UDim2.new(0.78, 0, 0, 4)
    BarBg.Position = UDim2.new(0.11, 0, 0.85, 0)
    BarBg.BackgroundColor3 = Color3.fromRGB(28, 32, 46)
    BarBg.BorderSizePixel = 0
    BarBg.Parent = Frame

    local BarBgCorner = Instance.new("UICorner")
    BarBgCorner.CornerRadius = UDim.new(1, 0)
    BarBgCorner.Parent = BarBg

    local BarFill = Instance.new("Frame")
    BarFill.Size = UDim2.new(0, 0, 1, 0)
    BarFill.BackgroundColor3 = Color3.fromRGB(0, 215, 255)
    BarFill.BorderSizePixel = 0
    BarFill.Parent = BarBg

    local BarFillCorner = Instance.new("UICorner")
    BarFillCorner.CornerRadius = UDim.new(1, 0)
    BarFillCorner.Parent = BarFill

    -- Spring pop-in & loading sweep
    TweenService:Create(Frame, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 340, 0, 108)
    }):Play()

    task.delay(0.15, function()
        TweenService:Create(Title, TweenInfo.new(0.35, Enum.EasingStyle.Quad), {TextTransparency = 0}):Play()
        TweenService:Create(Sub, TweenInfo.new(0.35, Enum.EasingStyle.Quad), {TextTransparency = 0}):Play()
        TweenService:Create(BarFill, TweenInfo.new(1.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = UDim2.new(1, 0, 1, 0)
        }):Play()
    end)

    task.spawn(function()
        while SplashGui and SplashGui.Parent do
            Gradient.Rotation = (Gradient.Rotation + 4) % 360
            task.wait(0.02)
        end
    end)

    task.delay(1.85, function()
        TweenService:Create(Frame, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
            Size = UDim2.new(0, 300, 0, 0),
            BackgroundTransparency = 1
        }):Play()
        TweenService:Create(Stroke, TweenInfo.new(0.3), {Transparency = 1}):Play()
        TweenService:Create(Title, TweenInfo.new(0.25), {TextTransparency = 1}):Play()
        TweenService:Create(Sub, TweenInfo.new(0.25), {TextTransparency = 1}):Play()
        TweenService:Create(BarBg, TweenInfo.new(0.25), {BackgroundTransparency = 1}):Play()
        TweenService:Create(BarFill, TweenInfo.new(0.25), {BackgroundTransparency = 1}):Play()
        task.wait(0.4)
        SplashGui:Destroy()
    end)
end)

-- 2. Load Rayfield
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- 3. State Configuration
local Config = {
    -- Aim & Prediction
    AimLock = false,
    LegitStickyMode = true,
    AimbotHardSnap = false,
    SilentAim = false,
    LockMode = "Selected Player", -- "Selected Player", "FOV Closest", "Auto Bounty Nearest"
    SelectedPlayerName = "None",
    TargetPart = "HumanoidRootPart",
    Prediction = 0.145,
    AirPredictionBoost = 1.22,
    Smoothness = 0.22,
    TeamCheck = true,
    SafeZoneCheck = true,
    FOVRadius = 190,
    ShowFOV = true,
    FOVColor = Color3.fromRGB(0, 215, 255),

    -- Hitbox & Reach
    HitboxExpander = false,
    HitboxSize = 14,
    HitboxTransparency = 0.8,

    -- Auto-Combo & Bounty Hunter (M=Melee, F=Fruit, S=Sword, G=Gun)
    ComboPreset = "Portal + Buddy Sword + Godhuman (1-Shot)",
    CustomComboString = "F:Z:0.42, S:X:0.35, S:Z:0.32, M:Z:0.35, M:C:0.42:0.32, M:X:0.25",
    ComboHotkey = Enum.KeyCode.V,
    ComboRunning = false,
    AutoDashInCombo = true,
    AutoBountyLoop = false,

    -- Orbit / Strafe
    TargetOrbit = false,
    OrbitRadius = 13,
    OrbitSpeed = 4.5,

    -- Combat Automation
    AutoKen = false,
    KenTrickPulse = false,
    AutoV3 = false,
    AutoV4 = false,
    AntiStun = true,
    AutoGG = false,

    -- Visuals
    ESP = false,
    ShowHealthDist = true,
    TargetTracer = true,

    -- Mobility & Survival
    WalkSpeedEnabled = false,
    WalkSpeedValue = 36,
    JumpPowerEnabled = false,
    JumpPowerValue = 75,
    InfSkyJump = false,
    AirWalk = false,
    AirWalkHeight = 0,
    LowHPEscape = false,
    EscapeThreshold = 25
}

local LockedTarget = nil
local AirPart = nil
local OrbitAngle = 0
local LastTargetAlive = false

-- 4. Initialize Window
local Window = Rayfield:CreateWindow({
    Name = "sokhaauff // PvP v4.5",
    LoadingTitle = "sokhaauff // PvP",
    LoadingSubtitle = "CentuDox Aim, 1-Shot Combo & Hunter Suite",
    Theme = "Ocean",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "sokhaauffPvP",
        FileName = "BloxFruitsConfigV45"
    },
    KeySystem = true,
    KeySettings = {
        Title = "sokhaauff // Authentication",
        Subtitle = "Key System",
        Note = "Enter your access key to initialize.",
        FileName = "sokhaauffKey",
        SaveKey = true,
        GrabKeyFromSite = false,
        Key = {"BENCH-2026-PVP"}
    }
})

-- Safe Drawing API Setup
local FOVCircle, TracerLine
pcall(function()
    FOVCircle = Drawing.new("Circle")
    FOVCircle.Thickness = 1.6
    FOVCircle.NumSides = 64
    FOVCircle.Radius = Config.FOVRadius
    FOVCircle.Filled = false
    FOVCircle.Visible = false
    FOVCircle.Color = Config.FOVColor
    FOVCircle.Transparency = 0.85

    TracerLine = Drawing.new("Line")
    TracerLine.Thickness = 1.6
    TracerLine.Color = Color3.fromRGB(0, 215, 255)
    TracerLine.Transparency = 0.85
    TracerLine.Visible = false
end)

-- Helper: Player List Builder
local function GetPlayerNames()
    local list = {"None"}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            table.insert(list, plr.Name)
        end
    end
    return list
end

-- Helper: Target Validation
local function IsValidTarget(player, ignoreFilters)
    if not player or player == LocalPlayer then return false end
    local char = player.Character
    if not char or not char:FindFirstChild("Humanoid") or not char:FindFirstChild(Config.TargetPart) then
        return false
    end
    if char.Humanoid.Health <= 0 then return false end

    if not ignoreFilters then
        if Config.TeamCheck and player.Team == LocalPlayer.Team and tostring(player.Team) == "Marines" then
            return false
        end
        if Config.SafeZoneCheck and char:FindFirstChildOfClass("ForceField") then
            return false
        end
    end

    return true
end

-- Helper: Smart Adaptive Prediction
local function GetPredictedPosition(part)
    local vel = part.AssemblyLinearVelocity
    local mult = Config.Prediction
    if math.abs(vel.Y) > 12 or vel.Magnitude > 55 then
        mult = mult * Config.AirPredictionBoost
    end
    return part.Position + (vel * mult)
end

-- Helper: Resolve Active Target
local function ResolveTarget()
    if Config.LockMode == "Selected Player" then
        if Config.SelectedPlayerName == "None" then return nil end
        local targetPlr = Players:FindFirstChild(Config.SelectedPlayerName)
        if targetPlr and targetPlr.Character and targetPlr.Character:FindFirstChild("Humanoid") and targetPlr.Character:FindFirstChild(Config.TargetPart) then
            if targetPlr.Character.Humanoid.Health > 0 then
                if Config.SafeZoneCheck and targetPlr.Character:FindFirstChildOfClass("ForceField") then
                    return nil
                end
                return targetPlr
            end
        end
        return nil

    elseif Config.LockMode == "Auto Bounty Nearest" then
        local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not myRoot then return nil end
        local nearestPlr = nil
        local nearestDist = math.huge
        for _, player in ipairs(Players:GetPlayers()) do
            if IsValidTarget(player, false) then
                local dist = (myRoot.Position - player.Character[Config.TargetPart].Position).Magnitude
                if dist < nearestDist then
                    nearestDist = dist
                    nearestPlr = player
                end
            end
        end
        return nearestPlr

    else
        local closestPlayer = nil
        local shortestDistance = Config.FOVRadius
        local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

        for _, player in ipairs(Players:GetPlayers()) do
            if IsValidTarget(player, false) then
                local targetPart = player.Character[Config.TargetPart]
                local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                if onScreen then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                    if distance < shortestDistance then
                        shortestDistance = distance
                        closestPlayer = player
                    end
                end
            end
        end
        return closestPlayer
    end
end

-- Safe Silent Aim Hook
pcall(function()
    if hookmetamethod then
        local oldIndex
        oldIndex = hookmetamethod(game, "__index", function(self, key)
            if not checkcaller() and Config.SilentAim and self == Mouse then
                local target = LockedTarget or ResolveTarget()
                if target and target.Character and target.Character:FindFirstChild(Config.TargetPart) then
                    local part = target.Character[Config.TargetPart]
                    local predictedPos = GetPredictedPosition(part)
                    if key == "Hit" then
                        return CFrame.new(predictedPos)
                    elseif key == "Target" then
                        return part
                    end
                end
            end
            return oldIndex(self, key)
        end)
    end
end)

-- Smart Tool Equipper by ToolTip (M = Melee, F = Blox Fruit, S = Sword, G = Gun) or Slot Number (1-4)
local function EquipWeapon(code)
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not char or not backpack or not hum then return end

    local upper = string.upper(tostring(code))
    local typeMap = {
        ["M"] = "Melee",
        ["F"] = "Blox Fruit",
        ["S"] = "Sword",
        ["G"] = "Gun"
    }

    local targetType = typeMap[upper]
    if targetType then
        local held = char:FindFirstChildOfClass("Tool")
        if held and held.ToolTip == targetType then return end

        for _, tool in ipairs(backpack:GetChildren()) do
            if tool:IsA("Tool") and tool.ToolTip == targetType then
                hum:EquipTool(tool)
                return
            end
        end
    else
        local slotKeyMap = {
            ["1"] = Enum.KeyCode.One,
            ["2"] = Enum.KeyCode.Two,
            ["3"] = Enum.KeyCode.Three,
            ["4"] = Enum.KeyCode.Four
        }
        local keyEnum = slotKeyMap[upper]
        if keyEnum then
            VirtualInputManager:SendKeyEvent(true, keyEnum, false, game)
            task.wait(0.03)
            VirtualInputManager:SendKeyEvent(false, keyEnum, false, game)
        end
    end
end

local function PressSkill(skillChar, holdTime)
    local upper = string.upper(tostring(skillChar))
    local keyMap = {
        ["Z"] = Enum.KeyCode.Z,
        ["X"] = Enum.KeyCode.X,
        ["C"] = Enum.KeyCode.C,
        ["V"] = Enum.KeyCode.V,
        ["F"] = Enum.KeyCode.F
    }
    local keyEnum = keyMap[upper]
    if keyEnum then
        VirtualInputManager:SendKeyEvent(true, keyEnum, false, game)
        task.wait(holdTime or 0.05)
        VirtualInputManager:SendKeyEvent(false, keyEnum, false, game)
    end
end

-- Execute Combo String ("Weapon:Key:Delay" or "Weapon:Key:Delay:Hold")
local function ExecuteCombo(comboStr)
    if Config.ComboRunning then return end
    Config.ComboRunning = true

    task.spawn(function()
        local prevAim = Config.AimLock
        local prevSilent = Config.SilentAim
        if ResolveTarget() then
            Config.AimLock = true
            Config.SilentAim = true
        end

        for step in string.gmatch(comboStr, "([^,]+)") do
            if not Config.ComboRunning then break end
            local trimmed = step:match("^%s*(.-)%s*$")
            local parts = {}
            for token in string.gmatch(trimmed, "([^:]+)") do
                table.insert(parts, token)
            end

            local weaponCode = parts[1]
            local key = parts[2]
            local delayStr = parts[3]
            local holdStr = parts[4]

            if weaponCode and key and delayStr then
                EquipWeapon(weaponCode)
                task.wait(0.07)

                if Config.AutoDashInCombo and LockedTarget and LockedTarget.Character and LockedTarget.Character:FindFirstChild("HumanoidRootPart") then
                    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if myRoot then
                        local dist = (myRoot.Position - LockedTarget.Character.HumanoidRootPart.Position).Magnitude
                        if dist > 26 and dist < 115 then
                            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.R, false, game)
                            task.wait(0.03)
                            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.R, false, game)
                        end
                    end
                end

                PressSkill(key, tonumber(holdStr))
                task.wait(tonumber(delayStr) or 0.35)
            end
        end

        Config.AimLock = prevAim
        Config.SilentAim = prevSilent
        Config.ComboRunning = false
    end)
end

-- Animated CentuDox Floating Pill HUD (Collapsible + Spring Tactile Feedback)
local QuickHUDGui, LockBtn, HuntBtn
pcall(function()
    local guiParent = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")
    if guiParent:FindFirstChild("SokhaCentuHUD") then
        guiParent.SokhaCentuHUD:Destroy()
    end

    QuickHUDGui = Instance.new("ScreenGui")
    QuickHUDGui.Name = "SokhaCentuHUD"
    QuickHUDGui.ResetOnSpawn = false
    QuickHUDGui.Parent = guiParent

    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.new(0, 322, 0, 40)
    Bar.Position = UDim2.new(0.5, -161, -0.1, 0) -- Starts off-screen for smooth drop-in
    Bar.BackgroundColor3 = Color3.fromRGB(11, 13, 19)
    Bar.BackgroundTransparency = 0.08
    Bar.ClipsDescendants = true
    Bar.Active = true
    Bar.Draggable = true
    Bar.Parent = QuickHUDGui

    -- Slide-down entrance animation
    TweenService:Create(Bar, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, -161, 0.055, 0)
    }):Play()

    local BarCorner = Instance.new("UICorner")
    BarCorner.CornerRadius = UDim.new(0, 10)
    BarCorner.Parent = Bar

    local BarStroke = Instance.new("UIStroke")
    BarStroke.Color = Color3.fromRGB(0, 215, 255)
    BarStroke.Thickness = 1.5
    BarStroke.Parent = Bar

    -- Ambient breathing border pulse
    task.spawn(function()
        while Bar and Bar.Parent do
            TweenService:Create(BarStroke, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Transparency = 0.55
            }):Play()
            task.wait(1.4)
            TweenService:Create(BarStroke, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Transparency = 0.05
            }):Play()
            task.wait(1.4)
        end
    end)

    local function AnimateTap(btn)
        local origSize = btn.Size
        local shrink = UDim2.new(origSize.X.Scale, origSize.X.Offset - 4, origSize.Y.Scale, origSize.Y.Offset - 3)
        TweenService:Create(btn, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = shrink}):Play()
        task.delay(0.08, function()
            TweenService:Create(btn, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = origSize}):Play()
        end)
    end

    local function MakePillBtn(text, posX, width, color, onClick)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, width, 0, 28)
        btn.Position = UDim2.new(0, posX, 0, 6)
        btn.BackgroundColor3 = color
        btn.Text = text
        btn.TextColor3 = Color3.fromRGB(245, 248, 255)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 11
        btn.AutoButtonColor = false
        btn.Parent = Bar

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 7)
        c.Parent = btn

        btn.MouseButton1Click:Connect(function()
            AnimateTap(btn)
            onClick()
        end)
        return btn
    end

    LockBtn = MakePillBtn("LOCK: OFF", 6, 74, Color3.fromRGB(30, 36, 50), function()
        Config.AimLock = not Config.AimLock
        LockBtn.Text = Config.AimLock and "LOCK: ON" or "LOCK: OFF"
        TweenService:Create(LockBtn, TweenInfo.new(0.2), {
            BackgroundColor3 = Config.AimLock and Color3.fromRGB(0, 170, 225) or Color3.fromRGB(30, 36, 50)
        }):Play()
    end)

    MakePillBtn("COMBO", 85, 64, Color3.fromRGB(215, 48, 95), function()
        ExecuteCombo(Config.CustomComboString)
    end)

    HuntBtn = MakePillBtn("HUNT: OFF", 154, 74, Color3.fromRGB(30, 36, 50), function()
                Config.AutoBountyLoop = not Config.AutoBountyLoop
        if Config.AutoBountyLoop then
            Config.LockMode = "Auto Bounty Nearest"
            Config.AimLock = true
            Config.SilentAim = true
        end
        HuntBtn.Text = Config.AutoBountyLoop and "HUNT: ON" or "HUNT: OFF"
        TweenService:Create(HuntBtn, TweenInfo.new(0.2), {
            BackgroundColor3 = Config.AutoBountyLoop and Color3.fromRGB(165, 70, 240) or Color3.fromRGB(30, 36, 50)
        }):Play()
    end)

    MakePillBtn("UP", 233, 46, Color3.fromRGB(35, 110, 185), function()
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if root then
            root.CFrame = root.CFrame + Vector3.new(0, 180, 0)
        end
    end)

    -- Collapse / Expand Pill Toggle
    local Collapsed = false
    local MinBtn
    MinBtn = MakePillBtn("–", 284, 32, Color3.fromRGB(24, 28, 40), function()
        Collapsed = not Collapsed
        MinBtn.Text = Collapsed and "+" or "–"
        if Collapsed then
            TweenService:Create(Bar, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Size = UDim2.new(0, 44, 0, 40)
            }):Play()
            TweenService:Create(MinBtn, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 6, 0, 6)
            }):Play()
        else
            TweenService:Create(Bar, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Size = UDim2.new(0, 322, 0, 40)
            }):Play()
            TweenService:Create(MinBtn, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 284, 0, 6)
            }):Play()
        end
    end)
end)

-- Clean 4-Tab CentuDox Layout
local MainTab = Window:CreateTab("Aim & Lock", 4483362458)
local ComboTab = Window:CreateTab("Combo & Hunt", 4483362458)
local VisualsTab = Window:CreateTab("Visuals", 4483362458)
local MiscTab = Window:CreateTab("Movement & Auto", 4483362458)
-- ==================== AIM & LOCK TAB ====================
MainTab:CreateSection("Target Locking")

local PlayerDropdown = MainTab:CreateDropdown({
    Name = "Select Target Player",
    Options = GetPlayerNames(),
    CurrentOption = {"None"},
    MultipleOptions = false,
    Flag = "TargetPlayerDropdown",
    Callback = function(Options)
        local chosen = type(Options) == "table" and Options[1] or Options
        Config.SelectedPlayerName = chosen or "None"
        if Config.SelectedPlayerName ~= "None" then
            Rayfield:Notify({
                Title = "Target Locked",
                Content = "Tracking: " .. Config.SelectedPlayerName,
                Duration = 2,
                Image = 4483362458
            })
        end
    end,
})

MainTab:CreateButton({
    Name = "Refresh Player List",
    Callback = function()
        PlayerDropdown:Refresh(GetPlayerNames())
    end,
})

MainTab:CreateDropdown({
    Name = "Target Mode",
    Options = {"Selected Player", "FOV Closest", "Auto Bounty Nearest"},
    CurrentOption = {"Selected Player"},
    MultipleOptions = false,
    Flag = "LockModeDropdown",
    Callback = function(Options)
        local chosen = type(Options) == "table" and Options[1] or Options
        Config.LockMode = chosen or "Selected Player"
    end,
})

MainTab:CreateToggle({
    Name = "Enable CamLock",
    CurrentValue = false,
    Flag = "AimLockToggle",
    Callback = function(Value)
        Config.AimLock = Value
        if LockBtn then
            LockBtn.Text = Value and "LOCK: ON" or "LOCK: OFF"
            TweenService:Create(LockBtn, TweenInfo.new(0.2), {
                BackgroundColor3 = Value and Color3.fromRGB(0, 170, 225) or Color3.fromRGB(30, 36, 50)
            }):Play()
        end
    end,
})

MainTab:CreateToggle({
    Name = "Legit Sticky Aim (Smooth Human Curve)",
    CurrentValue = true,
    Flag = "LegitStickyToggle",
    Callback = function(Value)
        Config.LegitStickyMode = Value
    end,
})

MainTab:CreateToggle({
    Name = "Hard Aimbot (Instant Snap)",
    CurrentValue = false,
    Flag = "HardAimbotToggle",
    Callback = function(Value)
        Config.AimbotHardSnap = Value
    end,
})

MainTab:CreateToggle({
    Name = "Silent Skill Aim (Fruit / Gun)",
    CurrentValue = false,
    Flag = "SilentAimToggle",
    Callback = function(Value)
        Config.SilentAim = Value
    end,
})

MainTab:CreateSection("Prediction & Hitbox")

MainTab:CreateSlider({
    Name = "Base Prediction",
    Range = {0, 0.35},
    Increment = 0.005,
    CurrentValue = 0.145,
    Flag = "PredictionSlider",
    Callback = function(Value)
        Config.Prediction = Value
    end,
})

MainTab:CreateSlider({
    Name = "Lock Smoothness",
    Range = {0.05, 1},
    Increment = 0.05,
    CurrentValue = 0.22,
    Flag = "SmoothnessSlider",
    Callback = function(Value)
        Config.Smoothness = Value
    end,
})

MainTab:CreateToggle({
    Name = "Hitbox Expander (Melee & Sword)",
    CurrentValue = false,
    Flag = "HitboxToggle",
    Callback = function(Value)
        Config.HitboxExpander = Value
        if not Value then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                    plr.Character.HumanoidRootPart.Size = Vector3.new(2, 2, 1)
                    plr.Character.HumanoidRootPart.Transparency = 1
                end
            end
        end
    end,
})

MainTab:CreateSlider({
    Name = "Hitbox Size (Studs)",
    Range = {4, 30},
    Increment = 1,
    CurrentValue = 14,
    Flag = "HitboxSizeSlider",
    Callback = function(Value)
        Config.HitboxSize = Value
    end,
})

MainTab:CreateToggle({
    Name = "Show FOV Circle",
    CurrentValue = true,
    Flag = "ShowFOVToggle",
    Callback = function(Value)
        Config.ShowFOV = Value
        if FOVCircle then FOVCircle.Visible = Value end
    end,
})

MainTab:CreateSlider({
    Name = "FOV Radius",
    Range = {60, 500},
    Increment = 10,
    CurrentValue = 190,
    Flag = "FOVRadiusSlider",
    Callback = function(Value)
        Config.FOVRadius = Value
        if FOVCircle then FOVCircle.Radius = Value end
    end,
})

-- ==================== COMBO & HUNT TAB ====================
ComboTab:CreateSection("Weapon-Type Combo Engine")

local PresetCombos = {
    ["Portal + Buddy Sword + Godhuman (1-Shot)"] = "F:Z:0.42, S:X:0.35, S:Z:0.32, M:Z:0.35, M:C:0.42:0.32, M:X:0.25",
    ["Sanguine + Gravity Blade + Fruit"] = "S:Z:0.42, S:X:0.38, M:Z:0.32, M:C:0.38, M:X:0.25",
    ["Dough + Godhuman + CDK"] = "F:V:0.55, F:X:0.45, S:Z:0.4, M:Z:0.35, M:C:0.4, M:X:0.25",
    ["Kitsune + Sanguine + Yama"] = "F:C:0.4, F:Z:0.35, S:X:0.35, M:Z:0.35, M:C:0.4, M:X:0.25",
    ["Portal + TTK + Godhuman"] = "F:Z:0.4, S:X:0.45, S:Z:0.4, M:Z:0.35, M:C:0.4, M:X:0.25",
    ["Dragon + Sanguine + Gravity Blade"] = "F:C:0.5, S:Z:0.4, M:Z:0.35, M:C:0.4, F:X:0.3",
    ["Custom Sequence"] = Config.CustomComboString
}

ComboTab:CreateDropdown({
    Name = "Combo Preset",
    Options = {
        "Portal + Buddy Sword + Godhuman (1-Shot)",
        "Sanguine + Gravity Blade + Fruit",
        "Dough + Godhuman + CDK",
        "Kitsune + Sanguine + Yama",
        "Portal + TTK + Godhuman",
        "Dragon + Sanguine + Gravity Blade",
        "Custom Sequence"
    },
    CurrentOption = {"Portal + Buddy Sword + Godhuman (1-Shot)"},
    MultipleOptions = false,
    Flag = "ComboPresetDropdown",
    Callback = function(Options)
        local chosen = type(Options) == "table" and Options[1] or Options
        Config.ComboPreset = chosen
        if PresetCombos[chosen] then
            Config.CustomComboString = PresetCombos[chosen]
        end
    end,
})

ComboTab:CreateInput({
    Name = "Custom Sequence (Weapon:Key:Delay[:Hold])",
    CurrentValue = Config.CustomComboString,
    PlaceholderText = "M=Melee | F=Fruit | S=Sword | G=Gun",
    RemoveTextAfterFocusLost = false,
    Flag = "CustomComboInput",
    Callback = function(Text)
        Config.CustomComboString = Text
    end,
})

ComboTab:CreateLabel("Codes: M = Melee | F = Fruit | S = Sword | G = Gun")

ComboTab:CreateToggle({
    Name = "Auto Soru / Flash Step Toward Target",
    CurrentValue = true,
    Flag = "AutoDashComboToggle",
    Callback = function(Value)
        Config.AutoDashInCombo = Value
    end,
})

ComboTab:CreateButton({
    Name = "Fire Combo Now (or Press V)",
    Callback = function()
        ExecuteCombo(Config.CustomComboString)
    end,
})

ComboTab:CreateButton({
    Name = "Stop Active Combo",
    Callback = function()
        Config.ComboRunning = false
    end,
})

ComboTab:CreateSection("Auto-Bounty Hunter & Orbit")

ComboTab:CreateToggle({
    Name = "Auto-Bounty Hunter Loop (Nearest Enemy)",
    CurrentValue = false,
    Flag = "AutoBountyToggle",
    Callback = function(Value)
        Config.AutoBountyLoop = Value
        if Value then
            Config.LockMode = "Auto Bounty Nearest"
            Config.AimLock = true
            Config.SilentAim = true
        end
        if HuntBtn then
            HuntBtn.Text = Value and "HUNT: ON" or "HUNT: OFF"
            TweenService:Create(HuntBtn, TweenInfo.new(0.2), {
                BackgroundColor3 = Value and Color3.fromRGB(165, 70, 240) or Color3.fromRGB(30, 36, 50)
            }):Play()
        end
    end,
})

ComboTab:CreateToggle({
    Name = "Orbit / Strafe Around Target",
    CurrentValue = false,
    Flag = "OrbitToggle",
    Callback = function(Value)
        Config.TargetOrbit = Value
    end,
})

ComboTab:CreateSlider({
    Name = "Orbit Radius",
    Range = {6, 35},
    Increment = 1,
    CurrentValue = 13,
    Flag = "OrbitRadiusSlider",
    Callback = function(Value)
        Config.OrbitRadius = Value
    end,
})
-- ==================== VISUALS TAB ====================
VisualsTab:CreateSection("Enemy Telemetry")

local function ClearESP(char)
    if not char then return end
    local hl = char:FindFirstChild("SokhaESP")
    if hl then hl:Destroy() end
    local head = char:FindFirstChild("Head")
    if head and head:FindFirstChild("SokhaTag") then
        head.SokhaTag:Destroy()
    end
end

local function UpdateESP()
    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character
            local isSelected = (LockedTarget == player)
            if Config.ESP and (IsValidTarget(player, false) or isSelected) then
                local hl = char:FindFirstChild("SokhaESP")
                if not hl then
                    hl = Instance.new("Highlight")
                    hl.Name = "SokhaESP"
                    hl.FillTransparency = 0.55
                    hl.OutlineTransparency = 0
                    hl.Parent = char
                end
                if isSelected then
                    hl.FillColor = Color3.fromRGB(255, 60, 90)
                    hl.OutlineColor = Color3.fromRGB(0, 215, 255)
                else
                    hl.FillColor = Color3.fromRGB(0, 170, 255)
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                end

                local head = char:FindFirstChild("Head")
                local hum = char:FindFirstChild("Humanoid")
                local root = char:FindFirstChild("HumanoidRootPart")
                if head and hum and root and Config.ShowHealthDist then
                    local tag = head:FindFirstChild("SokhaTag")
                    if not tag then
                        tag = Instance.new("BillboardGui")
                        tag.Name = "SokhaTag"
                        tag.Size = UDim2.new(0, 170, 0, 42)
                        tag.StudsOffset = Vector3.new(0, 3.2, 0)
                        tag.AlwaysOnTop = true
                        tag.Parent = head

                        local lbl = Instance.new("TextLabel")
                        lbl.Name = "Info"
                        lbl.Size = UDim2.new(1, 0, 1, 0)
                        lbl.BackgroundTransparency = 1
                        lbl.TextStrokeTransparency = 0.25
                        lbl.Font = Enum.Font.GothamBold
                        lbl.TextSize = 13
                        lbl.Parent = tag
                    end

                    local dist = myRoot and math.floor((myRoot.Position - root.Position).Magnitude) or 0
                    local hp = math.floor(hum.Health)
                    local maxHp = math.floor(hum.MaxHealth)
                    local prefix = isSelected and "[TARGET] " or ""
                    tag.Info.TextColor3 = isSelected and Color3.fromRGB(0, 225, 255) or Color3.fromRGB(255, 255, 255)
                    tag.Info.Text = string.format("%s%s\n[%d/%d HP] • %dm", prefix, player.DisplayName, hp, maxHp, dist)
                end
            else
                ClearESP(char)
            end
        end
    end
end

VisualsTab:CreateToggle({
    Name = "Player Chams + HP/Distance Tag",
    CurrentValue = false,
    Flag = "ESPToggle",
    Callback = function(Value)
        Config.ESP = Value
        UpdateESP()
    end,
})

VisualsTab:CreateToggle({
    Name = "Target Snap Line (Tracer)",
    CurrentValue = true,
    Flag = "TracerToggle",
    Callback = function(Value)
        Config.TargetTracer = Value
        if not Value and TracerLine then TracerLine.Visible = false end
    end,
})

VisualsTab:CreateToggle({
    Name = "Floating Pill HUD",
    CurrentValue = true,
    Flag = "QuickHUDToggle",
    Callback = function(Value)
        if QuickHUDGui then QuickHUDGui.Enabled = Value end
    end,
})

-- ==================== MOVEMENT & AUTO TAB ====================
MiscTab:CreateSection("Combat Automation")

MiscTab:CreateToggle({
    Name = "Auto Observation Haki (Ken)",
    CurrentValue = false,
    Flag = "AutoKenToggle",
    Callback = function(Value)
        Config.AutoKen = Value
    end,
})

MiscTab:CreateToggle({
    Name = "Ken-Trick Dodge Pulse (Rapid Toggle)",
    CurrentValue = false,
    Flag = "KenPulseToggle",
    Callback = function(Value)
        Config.KenTrickPulse = Value
    end,
})

MiscTab:CreateToggle({
    Name = "Auto Race V3 Ability",
    CurrentValue = false,
    Flag = "AutoV3Toggle",
    Callback = function(Value)
        Config.AutoV3 = Value
    end,
})

MiscTab:CreateToggle({
    Name = "Auto Race V4 Awakening",
    CurrentValue = false,
    Flag = "AutoV4Toggle",
    Callback = function(Value)
        Config.AutoV4 = Value
    end,
})

MiscTab:CreateToggle({
    Name = "Anti-Stun / No-Slowdown",
    CurrentValue = true,
    Flag = "AntiStunToggle",
    Callback = function(Value)
        Config.AntiStun = Value
    end,
})

MiscTab:CreateToggle({
    Name = "Auto 'gg' on Target Kill",
    CurrentValue = false,
    Flag = "AutoGGToggle",
    Callback = function(Value)
        Config.AutoGG = Value
    end,
})

MiscTab:CreateSection("Mobility & Escape")

MiscTab:CreateToggle({
    Name = "Infinite Sky Jump (Geppo)",
    CurrentValue = false,
    Flag = "InfJumpToggle",
    Callback = function(Value)
        Config.InfSkyJump = Value
    end,
})

MiscTab:CreateToggle({
    Name = "Air-Walk Platform (Sky Camp)",
    CurrentValue = false,
    Flag = "AirWalkToggle",
    Callback = function(Value)
        Config.AirWalk = Value
        if Value and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            Config.AirWalkHeight = LocalPlayer.Character.HumanoidRootPart.Position.Y - 3.2
            if not AirPart then
                AirPart = Instance.new("Part")
                AirPart.Name = "SokhaAirPlatform"
                AirPart.Size = Vector3.new(12, 1, 12)
                AirPart.Anchored = true
                AirPart.Transparency = 0.85
                AirPart.Material = Enum.Material.Neon
                AirPart.Color = Color3.fromRGB(0, 215, 255)
                AirPart.Parent = Workspace
            end
        else
            if AirPart then
                AirPart:Destroy()
                AirPart = nil
            end
        end
    end,
})

MiscTab:CreateToggle({
    Name = "Speed Boost",
    CurrentValue = false,
    Flag = "SpeedToggle",
    Callback = function(Value)
        Config.WalkSpeedEnabled = Value
    end,
})

MiscTab:CreateSlider({
    Name = "WalkSpeed",
    Range = {16, 140},
    Increment = 2,
    CurrentValue = 36,
    Flag = "SpeedSlider",
    Callback = function(Value)
        Config.WalkSpeedValue = Value
    end,
})

MiscTab:CreateToggle({
    Name = "Low-HP Sky Escape",
    CurrentValue = false,
    Flag = "LowHPEscapeToggle",
    Callback = function(Value)
        Config.LowHPEscape = Value
    end,
})

MiscTab:CreateSlider({
    Name = "Escape HP Threshold (%)",
    Range = {10, 60},
    Increment = 5,
    CurrentValue = 25,
    Flag = "EscapeThresholdSlider",
    Callback = function(Value)
        Config.EscapeThreshold = Value
    end,
})

-- Infinite Jump Listener
UserInputService.JumpRequest:Connect(function()
    if Config.InfSkyJump and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- Hotkey Listener
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Config.ComboHotkey then
        ExecuteCombo(Config.CustomComboString)
    end
end)

-- Auto-refresh player list
Players.PlayerAdded:Connect(function()
    task.wait(0.5)
    PlayerDropdown:Refresh(GetPlayerNames())
end)
Players.PlayerRemoving:Connect(function(plr)
    if plr.Name == Config.SelectedPlayerName then
        Config.SelectedPlayerName = "None"
    end
    task.wait(0.2)
    PlayerDropdown:Refresh(GetPlayerNames())
end)

-- Main Render Loop
RunService.RenderStepped:Connect(function(dt)
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    if FOVCircle then
        FOVCircle.Position = screenCenter
        FOVCircle.Visible = Config.ShowFOV and (Config.LockMode == "FOV Closest")
    end

    local target = ResolveTarget()
    LockedTarget = target

    if target and target.Character and target.Character:FindFirstChild("Humanoid") then
        local alive = target.Character.Humanoid.Health > 0
        if LastTargetAlive and not alive then
            Rayfield:Notify({
                Title = "Target Eliminated",
                Content = target.DisplayName .. " defeated.",
                Duration = 3,
                Image = 4483362458
            })
            if Config.AutoGG then
                pcall(function()
                    local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
                    if chatEvents and chatEvents:FindFirstChild("SayMessageRequest") then
                        chatEvents.SayMessageRequest:FireServer("gg", "All")
                    end
                end)
            end
        end
        LastTargetAlive = alive
    else
        LastTargetAlive = false
    end

    if TracerLine then
        if Config.TargetTracer and target and target.Character and target.Character:FindFirstChild(Config.TargetPart) then
            local pos, onScreen = Camera:WorldToViewportPoint(target.Character[Config.TargetPart].Position)
            if onScreen then
                TracerLine.From = screenCenter
                TracerLine.To = Vector2.new(pos.X, pos.Y)
                TracerLine.Visible = true
            else
                TracerLine.Visible = false
            end
        else
            TracerLine.Visible = false
        end
    end

    if (Config.AimLock or Config.AimbotHardSnap) and target and target.Character and target.Character:FindFirstChild(Config.TargetPart) then
        local part = target.Character[Config.TargetPart]
        local predictedPos = GetPredictedPosition(part)
        local targetCFrame = CFrame.new(Camera.CFrame.Position, predictedPos)

        if Config.AimbotHardSnap then
            Camera.CFrame = targetCFrame
        else
            local smooth = Config.LegitStickyMode and math.clamp(Config.Smoothness * 0.85, 0.05, 0.6) or Config.Smoothness
            Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, smooth)
        end
    end

    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") and char:FindFirstChild("HumanoidRootPart") then
        local hum = char.Humanoid
        local root = char.HumanoidRootPart

        if Config.AntiStun then
            hum.PlatformStand = false
            if hum.WalkSpeed < 16 then
                hum.WalkSpeed = Config.WalkSpeedEnabled and Config.WalkSpeedValue or 20
            end
        end

        if Config.WalkSpeedEnabled then
            hum.WalkSpeed = Config.WalkSpeedValue
        end

        if Config.AutoBountyLoop and target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            local tRoot = target.Character.HumanoidRootPart
            local dist = (root.Position - tRoot.Position).Magnitude
            if dist > 18 then
                local approachPos = tRoot.Position + Vector3.new(0, 3, 0)
                root.CFrame = root.CFrame:Lerp(CFrame.new(approachPos, tRoot.Position), 0.12)
            elseif not Config.ComboRunning then
                ExecuteCombo(Config.CustomComboString)
            end
        end

        if Config.TargetOrbit and target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            local tRoot = target.Character.HumanoidRootPart
            OrbitAngle = OrbitAngle + (Config.OrbitSpeed * dt)
            local offsetX = math.cos(OrbitAngle) * Config.OrbitRadius
            local offsetZ = math.sin(OrbitAngle) * Config.OrbitRadius
            local orbitPos = Vector3.new(tRoot.Position.X + offsetX, tRoot.Position.Y + 2, tRoot.Position.Z + offsetZ)
            root.CFrame = CFrame.new(orbitPos, tRoot.Position)
        end

        if Config.AirWalk and AirPart then
            AirPart.Position = Vector3.new(root.Position.X, Config.AirWalkHeight, root.Position.Z)
        end

        if Config.LowHPEscape and hum.Health > 0 then
            local hpPercent = (hum.Health / hum.MaxHealth) * 100
            if hpPercent <= Config.EscapeThreshold then
                root.CFrame = root.CFrame + Vector3.new(0, 180, 0)
            end
        end
    end
end)

-- Automation Loop
task.spawn(function()
    while task.wait(0.55) do
        if Config.ESP then
            UpdateESP()
        end

        if Config.HitboxExpander then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and IsValidTarget(plr, false) then
                    local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        hrp.Size = Vector3.new(Config.HitboxSize, Config.HitboxSize, Config.HitboxSize)
                        hrp.Transparency = Config.HitboxTransparency
                        hrp.CanCollide = false
                    end
                end
            end
        end

        local char = LocalPlayer.Character
        if char then
            if Config.KenTrickPulse then
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                task.wait(0.04)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
            elseif Config.AutoKen and not char:FindFirstChild("Highlight") then
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                task.wait(0.05)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
            end

            if Config.AutoV3 then
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.T, false, game)
                task.wait(0.05)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.T, false, game)
            end

            if Config.AutoV4 then
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Y, false, game)
                task.wait(0.05)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Y, false, game)
            end
        end
    end
end)

Rayfield:Notify({
    Title = "sokhaauff // PvP v4.5 Ready",
    Content = "Portal + Buddy + Godhuman 1-Shot & Animated HUD active.",
    Duration = 4,
    Image = 4483362458,
})
