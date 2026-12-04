-- Load Rayfield UI Library
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- State Configuration
local Config = {
    AimLock = false,
    TeamCheck = true,
    SafeZoneCheck = true,
    FOVRadius = 150,
    ShowFOV = false,
    Smoothness = 0.25,
    TargetPart = "HumanoidRootPart",
    ESP = false,
    WalkSpeedEnabled = false,
    WalkSpeedValue = 32,
    JumpPowerEnabled = false,
    JumpPowerValue = 75
}

-- Initialize Window with Key System
local Window = Rayfield:CreateWindow({
    Name = "Bench PvP Hub | Blox Fruits",
    LoadingTitle = "Loading PvP Suite...",
    LoadingSubtitle = "by The Bench",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "BenchPvPConfig",
        FileName = "BloxFruitsPvP"
    },
    KeySystem = true,
    KeySettings = {
        Title = "Bench PvP | Key System",
        Subtitle = "Authentication Required",
        Note = "Enter your access key or fetch it from the link.",
        FileName = "BenchPvPKey",
        SaveKey = true,
        GrabKeyFromSite = false, -- Set to true and put a raw Pastebin/GitHub URL in Key if hosting remotely
        Key = {"BENCH-2026-PVP"} -- Replace with your actual key(s) or raw URL
    }
})

-- FOV Circle (Drawing API)
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1.5
FOVCircle.NumSides = 64
FOVCircle.Radius = Config.FOVRadius
FOVCircle.Filled = false
FOVCircle.Visible = false
FOVCircle.Color = Color3.fromRGB(255, 255, 255)
FOVCircle.Transparency = 0.7

-- Helper: Check if player is valid target
local function IsValidTarget(player)
    if player == LocalPlayer then return false end
    if not player.Character or not player.Character:FindFirstChild("Humanoid") or not player.Character:FindFirstChild(Config.TargetPart) then
        return false
    end
    if player.Character.Humanoid.Health <= 0 then return false end
    
    -- Team / Marine-Pirate Check
    if Config.TeamCheck and player.Team == LocalPlayer.Team and tostring(player.Team) == "Marines" then
        return false
    end

    -- Safe Zone Check (ForceField check)
    if Config.SafeZoneCheck and player.Character:FindFirstChildOfClass("ForceField") then
        return false
    end

    return true
end

-- Helper: Get Closest Player to Screen Center / Cursor within FOV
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

-- Tabs
local CombatTab = Window:CreateTab("Combat", 4483362458)
local VisualsTab = Window:CreateTab("Visuals", 4483362458)
local MovementTab = Window:CreateTab("Movement", 4483362458)

-- Combat Elements
CombatTab:CreateSection("Camera Lock")

CombatTab:CreateToggle({
    Name = "Enable CamLock",
    CurrentValue = false,
    Flag = "AimLockToggle",
    Callback = function(Value)
        Config.AimLock = Value
    end,
})

CombatTab:CreateToggle({
    Name = "Ignore Safe Zone (ForceField)",
    CurrentValue = true,
    Flag = "SafeZoneToggle",
    Callback = function(Value)
        Config.SafeZoneCheck = Value
    end,
})

CombatTab:CreateToggle({
    Name = "Team Check (Marines)",
    CurrentValue = true,
    Flag = "TeamCheckToggle",
    Callback = function(Value)
        Config.TeamCheck = Value
    end,
})

CombatTab:CreateSlider({
    Name = "Lock Smoothness",
    Range = {0.05, 1},
    Increment = 0.05,
    CurrentValue = 0.25,
    Flag = "SmoothnessSlider",
    Callback = function(Value)
        Config.Smoothness = Value
    end,
})

CombatTab:CreateSection("FOV Settings")

CombatTab:CreateToggle({
    Name = "Show FOV Circle",
    CurrentValue = false,
    Flag = "ShowFOVToggle",
    Callback = function(Value)
        Config.ShowFOV = Value
        FOVCircle.Visible = Value
    end,
})

CombatTab:CreateSlider({
    Name = "FOV Radius",
    Range = {50, 500},
    Increment = 10,
    CurrentValue = 150,
    Flag = "FOVRadiusSlider",
    Callback = function(Value)
        Config.FOVRadius = Value
        FOVCircle.Radius = Value
    end,
})

-- Visuals Elements
VisualsTab:CreateSection("Player ESP")

local Highlights = {}

local function UpdateESP()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local existing = player.Character:FindFirstChild("BenchESP")
            if Config.ESP and IsValidTarget(player) then
                if not existing then
                    local hl = Instance.new("Highlight")
                    hl.Name = "BenchESP"
                    hl.FillColor = Color3.fromRGB(255, 65, 65)
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    hl.FillTransparency = 0.5
                    hl.OutlineTransparency = 0
                    hl.Parent = player.Character
                end
            else
                if existing then
                    existing:Destroy()
                end
            end
        end
    end
end

VisualsTab:CreateToggle({
    Name = "Player Chams / Highlight",
    CurrentValue = false,
    Flag = "ESPToggle",
    Callback = function(Value)
        Config.ESP = Value
        UpdateESP()
    end,
})

-- Movement Elements
MovementTab:CreateSection("Mobility")

MovementTab:CreateToggle({
    Name = "Speed Boost",
    CurrentValue = false,
    Flag = "SpeedToggle",
    Callback = function(Value)
        Config.WalkSpeedEnabled = Value
    end,
})

MovementTab:CreateSlider({
    Name = "WalkSpeed",
    Range = {16, 150},
    Increment = 2,
    CurrentValue = 32,
    Flag = "SpeedSlider",
    Callback = function(Value)
        Config.WalkSpeedValue = Value
    end,
})

MovementTab:CreateToggle({
    Name = "Jump Boost",
    CurrentValue = false,
    Flag = "JumpToggle",
    Callback = function(Value)
        Config.JumpPowerEnabled = Value
    end,
})

MovementTab:CreateSlider({
    Name = "JumpPower",
    Range = {50, 250},
    Increment = 5,
    CurrentValue = 75,
    Flag = "JumpSlider",
    Callback = function(Value)
        Config.JumpPowerValue = Value
    end,
})

-- Main Render Loop
RunService.RenderStepped:Connect(function()
    -- Update FOV Circle position to screen center
    FOVCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    -- CamLock Execution
    if Config.AimLock then
        local target = GetClosestTarget()
        if target and target.Character and target.Character:FindFirstChild(Config.TargetPart) then
            local targetPos = target.Character[Config.TargetPart].Position
            local targetCFrame = CFrame.new(Camera.CFrame.Position, targetPos)
            Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, Config.Smoothness)
        end
    end

    -- Movement Overrides
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        local hum = LocalPlayer.Character.Humanoid
        if Config.WalkSpeedEnabled then
            hum.WalkSpeed = Config.WalkSpeedValue
        end
        if Config.JumpPowerEnabled then
            hum.UseJumpPower = true
            hum.JumpPower = Config.JumpPowerValue
        end
    end
end)

-- Periodic ESP Refresh
task.spawn(function()
    while task.wait(1) do
        if Config.ESP then
            UpdateESP()
        end
    end
end)

Rayfield:Notify({
    Title = "Loaded",
    Content = "Bench PvP Hub initialized.",
    Duration = 4,
    Image = 4483362458,
})
