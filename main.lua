-- Load Rayfield UI Library
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = Workspace.CurrentCamera

-- State Configuration
local Config = {
    AimLock = false,
    SilentAim = false,
    Prediction = 0.145,
    TeamCheck = true,
    SafeZoneCheck = true,
    FOVRadius = 180,
    ShowFOV = true,
    FOVColor = Color3.fromRGB(170, 85, 255),
    Smoothness = 0.22,
    TargetPart = "HumanoidRootPart",

    -- Combat Automation
    AutoKen = false,
    AutoV3 = false,
    AutoV4 = false,
    FastAttack = false,

    -- Visuals
    ESP = false,
    ShowHealthDist = true,
    TargetTracer = false,

    -- Mobility & Survival
    WalkSpeedEnabled = false,
    WalkSpeedValue = 38,
    JumpPowerEnabled = false,
    JumpPowerValue = 80,
    AirWalk = false,
    AirWalkHeight = 0,
    LowHPEscape = false,
    EscapeThreshold = 25
}

local LockedTarget = nil
local AirPart = nil

-- Initialize Window with Amethyst Theme & Key System
local Window = Rayfield:CreateWindow({
    Name = "sokhaauff | Blox Fruits PvP",
    LoadingTitle = "sokhaauff PvP Engine",
    LoadingSubtitle = "Combat & Prediction Suite",
    Theme = "Amethyst",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "sokhaauffPvP",
        FileName = "BloxFruitsConfig"
    },
    KeySystem = true,
    KeySettings = {
        Title = "sokhaauff PvP | Access",
        Subtitle = "Key Verification",
        Note = "Enter your access key to unlock the hub.",
        FileName = "sokhaauffKey",
        SaveKey = true,
        GrabKeyFromSite = false,
        Key = {"BENCH-2026-PVP"}
    }
})

-- Drawing API Elements (FOV Circle + Target Tracer)
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1.8
FOVCircle.NumSides = 64
FOVCircle.Radius = Config.FOVRadius
FOVCircle.Filled = false
FOVCircle.Visible = false
FOVCircle.Color = Config.FOVColor
FOVCircle.Transparency = 0.85

local TracerLine = Drawing.new("Line")
TracerLine.Thickness = 1.5
TracerLine.Color = Color3.fromRGB(255, 80, 120)
TracerLine.Transparency = 0.8
TracerLine.Visible = false

-- Helper: Target Validation
local function IsValidTarget(player)
    if player == LocalPlayer then return false end
    local char = player.Character
    if not char or not char:FindFirstChild("Humanoid") or not char:FindFirstChild(Config.TargetPart) then
        return false
    end
    if char.Humanoid.Health <= 0 then return false end

    if Config.TeamCheck and player.Team == LocalPlayer.Team and tostring(player.Team) == "Marines" then
        return false
    end

    if Config.SafeZoneCheck and char:FindFirstChildOfClass("ForceField") then
        return false
    end

    return true
end

-- Helper: Closest Target inside FOV
local function GetClosestTarget()
    local closestPlayer = nil
    local shortestDistance = Config.FOVRadius
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, player in ipairs(Players:GetPlayers()) do
        if IsValidTarget(player) then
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

-- Silent Aim Hook (Redirects Mouse.Hit / Mouse.Target for Fruit & Gun Skills)
local oldIndex
oldIndex = hookmetamethod(game, "__index", function(self, key)
    if not checkcaller() and Config.SilentAim and self == Mouse then
        local target = LockedTarget or GetClosestTarget()
        if target and target.Character and target.Character:FindFirstChild(Config.TargetPart) then
            local part = target.Character[Config.TargetPart]
            local predictedPos = part.Position + (part.AssemblyLinearVelocity * Config.Prediction)
            if key == "Hit" then
                return CFrame.new(predictedPos)
            elseif key == "Target" then
                return part
            end
        end
    end
    return oldIndex(self, key)
end)

-- Tabs
local AimTab = Window:CreateTab("Aim & Lock", 4483362458)
local CombatTab = Window:CreateTab("Auto Combat", 4483362458)
local VisualsTab = Window:CreateTab("Visuals", 4483362458)
local MoveTab = Window:CreateTab("Movement", 4483362458)

-- Aim & Lock Tab
AimTab:CreateSection("Predictive Targeting")

AimTab:CreateToggle({
    Name = "Predictive CamLock",
    CurrentValue = false,
    Flag = "AimLockToggle",
    Callback = function(Value)
        Config.AimLock = Value
        if not Value then LockedTarget = nil end
    end,
})

AimTab:CreateToggle({
    Name = "Silent Skill Aim (Fruit / Gun)",
    CurrentValue = false,
    Flag = "SilentAimToggle",
    Callback = function(Value)
        Config.SilentAim = Value
    end,
})

AimTab:CreateSlider({
    Name = "Movement Prediction",
    Range = {0, 0.35},
    Increment = 0.005,
    CurrentValue = 0.145,
    Flag = "PredictionSlider",
    Callback = function(Value)
        Config.Prediction = Value
    end,
})

AimTab:CreateSlider({
    Name = "Camera Smoothness",
    Range = {0.05, 1},
    Increment = 0.05,
    CurrentValue = 0.22,
    Flag = "SmoothnessSlider",
    Callback = function(Value)
        Config.Smoothness = Value
    end,
})

AimTab:CreateSection("Filters & FOV")

AimTab:CreateToggle({
    Name = "Ignore Safe Zone (ForceField)",
    CurrentValue = true,
    Flag = "SafeZoneToggle",
    Callback = function(Value)
        Config.SafeZoneCheck = Value
    end,
})

AimTab:CreateToggle({
    Name = "Marine Team Check",
    CurrentValue = true,
    Flag = "TeamCheckToggle",
    Callback = function(Value)
        Config.TeamCheck = Value
    end,
})

AimTab:CreateToggle({
    Name = "Show FOV Circle",
    CurrentValue = true,
    Flag = "ShowFOVToggle",
    Callback = function(Value)
        Config.ShowFOV = Value
        FOVCircle.Visible = Value
    end,
})

AimTab:CreateSlider({
    Name = "FOV Radius",
    Range = {60, 500},
    Increment = 10,
    CurrentValue = 180,
    Flag = "FOVRadiusSlider",
    Callback = function(Value)
        Config.FOVRadius = Value
        FOVCircle.Radius = Value
    end,
})

-- Auto Combat Tab
CombatTab:CreateSection("Haki & Race Abilities")

CombatTab:CreateToggle({
    Name = "Auto Observation Haki (Ken)",
    CurrentValue = false,
    Flag = "AutoKenToggle",
    Callback = function(Value)
        Config.AutoKen = Value
    end,
})

CombatTab:CreateToggle({
    Name = "Auto Race V3 Ability",
    CurrentValue = false,
    Flag = "AutoV3Toggle",
    Callback = function(Value)
        Config.AutoV3 = Value
    end,
})

CombatTab:CreateToggle({
    Name = "Auto Race V4 Awakening",
    CurrentValue = false,
    Flag = "AutoV4Toggle",
    Callback = function(Value)
        Config.AutoV4 = Value
    end,
})

CombatTab:CreateSection("Emergency Survival")

CombatTab:CreateToggle({
    Name = "Low-HP Sky Escape",
    CurrentValue = false,
    Flag = "LowHPEscapeToggle",
    Callback = function(Value)
        Config.LowHPEscape = Value
    end,
})

CombatTab:CreateSlider({
    Name = "Escape HP Threshold (%)",
    Range = {10, 60},
    Increment = 5,
    CurrentValue = 25,
    Flag = "EscapeThresholdSlider",
    Callback = function(Value)
        Config.EscapeThreshold = Value
    end,
})

-- Visuals Tab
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
            if Config.ESP and IsValidTarget(player) then
                -- Highlight
                if not char:FindFirstChild("SokhaESP") then
                    local hl = Instance.new("Highlight")
                    hl.Name = "SokhaESP"
                    hl.FillColor = Color3.fromRGB(170, 85, 255)
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    hl.FillTransparency = 0.55
                    hl.OutlineTransparency = 0
                    hl.Parent = char
                end

                -- Health & Distance Billboard
                local head = char:FindFirstChild("Head")
                local hum = char:FindFirstChild("Humanoid")
                local root = char:FindFirstChild("HumanoidRootPart")
                if head and hum and root and Config.ShowHealthDist then
                    local tag = head:FindFirstChild("SokhaTag")
                    if not tag then
                        tag = Instance.new("BillboardGui")
                        tag.Name = "SokhaTag"
                        tag.Size = UDim2.new(0, 160, 0, 40)
                        tag.StudsOffset = Vector3.new(0, 3, 0)
                        tag.AlwaysOnTop = true
                        tag.Parent = head

                        local lbl = Instance.new("TextLabel")
                        lbl.Name = "Info"
                        lbl.Size = UDim2.new(1, 0, 1, 0)
                        lbl.BackgroundTransparency = 1
                        lbl.TextStrokeTransparency = 0.3
                        lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
                        lbl.Font = Enum.Font.GothamBold
                        lbl.TextSize = 13
                        lbl.Parent = tag
                    end

                    local dist = myRoot and math.floor((myRoot.Position - root.Position).Magnitude) or 0
                    local hp = math.floor(hum.Health)
                    local maxHp = math.floor(hum.MaxHealth)
                    tag.Info.Text = string.format("%s\n[%d/%d HP] • %dm", player.DisplayName, hp, maxHp, dist)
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
    CurrentValue = false,
    Flag = "TracerToggle",
    Callback = function(Value)
        Config.TargetTracer = Value
        if not Value then TracerLine.Visible = false end
    end,
})

-- Movement Tab
MoveTab:CreateSection("Air & Ground Control")

MoveTab:CreateToggle({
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
                AirPart.Color = Color3.fromRGB(170, 85, 255)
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

MoveTab:CreateToggle({
    Name = "Speed Boost",
    CurrentValue = false,
    Flag = "SpeedToggle",
    Callback = function(Value)
        Config.WalkSpeedEnabled = Value
    end,
})

MoveTab:CreateSlider({
    Name = "WalkSpeed",
    Range = {16, 140},
    Increment = 2,
    CurrentValue = 38,
    Flag = "SpeedSlider",
    Callback = function(Value)
        Config.WalkSpeedValue = Value
    end,
})

MoveTab:CreateToggle({
    Name = "Jump Boost",
    CurrentValue = false,
    Flag = "JumpToggle",
    Callback = function(Value)
        Config.JumpPowerEnabled = Value
    end,
})

MoveTab:CreateSlider({
    Name = "JumpPower",
    Range = {50, 240},
    Increment = 5,
    CurrentValue = 80,
    Flag = "JumpSlider",
    Callback = function(Value)
        Config.JumpPowerValue = Value
    end,
})

-- Main Render Loop
RunService.RenderStepped:Connect(function()
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    FOVCircle.Position = screenCenter
    FOVCircle.Visible = Config.ShowFOV

    local target = GetClosestTarget()
    LockedTarget = target

    -- Tracer Line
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

    -- Predictive CamLock
    if Config.AimLock and target and target.Character and target.Character:FindFirstChild(Config.TargetPart) then
        local part = target.Character[Config.TargetPart]
        local predictedPos = part.Position + (part.AssemblyLinearVelocity * Config.Prediction)
        local targetCFrame = CFrame.new(Camera.CFrame.Position, predictedPos)
        Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, Config.Smoothness)
    end

    -- Character Loops
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") and char:FindFirstChild("HumanoidRootPart") then
        local hum = char.Humanoid
        local root = char.HumanoidRootPart

        if Config.WalkSpeedEnabled then
            hum.WalkSpeed = Config.WalkSpeedValue
        end
        if Config.JumpPowerEnabled then
            hum.UseJumpPower = true
            hum.JumpPower = Config.JumpPowerValue
        end

        -- Air-Walk Platform Follow
        if Config.AirWalk and AirPart then
            AirPart.Position = Vector3.new(root.Position.X, Config.AirWalkHeight, root.Position.Z)
        end

        -- Low-HP Sky Escape
        if Config.LowHPEscape and hum.Health > 0 then
            local hpPercent = (hum.Health / hum.MaxHealth) * 100
            if hpPercent <= Config.EscapeThreshold then
                root.CFrame = root.CFrame + Vector3.new(0, 180, 0)
            end
        end
    end
end)

-- Automation Loop (Ken, V3, V4, ESP Refresh)
task.spawn(function()
    while task.wait(0.8) do
        if Config.ESP then
            UpdateESP()
        end

        local char = LocalPlayer.Character
        if char then
            -- Auto Ken (Presses E if Observation Haki isn't active)
            if Config.AutoKen and not char:FindFirstChild("Highlight") then
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                task.wait(0.05)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
            end

            -- Auto Race V3 (Presses T)
            if Config.AutoV3 then
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.T, false, game)
                task.wait(0.05)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.T, false, game)
            end

            -- Auto Race V4 (Presses Y)
            if Config.AutoV4 then
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Y, false, game)
                task.wait(0.05)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Y, false, game)
            end
        end
    end
end)

Rayfield:Notify({
    Title = "sokhaauff PvP Loaded",
    Content = "Silent Aim, Prediction & Auto-Race ready.",
    Duration = 4,
    Image = 4483362458,
})
