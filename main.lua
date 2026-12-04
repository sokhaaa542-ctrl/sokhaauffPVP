-- Services
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = Workspace.CurrentCamera

-- 1. Safe Custom Opening Splash (supports gethui, CoreGui, or PlayerGui)
pcall(function()
    local guiParent = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")
    local SplashGui = Instance.new("ScreenGui")
    SplashGui.Name = "SokhaSplash"
    SplashGui.DisplayOrder = 999
    SplashGui.ResetOnSpawn = false
    SplashGui.Parent = guiParent

    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0, 340, 0, 110)
    Frame.Position = UDim2.new(0.5, -170, 0.5, -55)
    Frame.BackgroundColor3 = Color3.fromRGB(16, 14, 24)
    Frame.BorderSizePixel = 0
    Frame.Parent = SplashGui

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 12)
    Corner.Parent = Frame

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.fromRGB(170, 85, 255)
    Stroke.Thickness = 2
    Stroke.Parent = Frame

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0.58, 0)
    Title.BackgroundTransparency = 1
    Title.Text = "SOKHAAUFF PVP"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.Font = Enum.Font.GothamBlack
    Title.TextSize = 24
    Title.Parent = Frame

    local Sub = Instance.new("TextLabel")
    Sub.Size = UDim2.new(1, 0, 0.35, 0)
    Sub.Position = UDim2.new(0, 0, 0.56, 0)
    Sub.BackgroundTransparency = 1
    Sub.Text = "Loading Combat & Combo Engine..."
    Sub.TextColor3 = Color3.fromRGB(170, 85, 255)
    Sub.Font = Enum.Font.GothamMedium
    Sub.TextSize = 14
    Sub.Parent = Frame

    task.delay(2.0, function()
        TweenService:Create(Frame, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
        TweenService:Create(Stroke, TweenInfo.new(0.4), {Transparency = 1}):Play()
        TweenService:Create(Title, TweenInfo.new(0.4), {TextTransparency = 1}):Play()
        TweenService:Create(Sub, TweenInfo.new(0.4), {TextTransparency = 1}):Play()
        task.wait(0.45)
        SplashGui:Destroy()
    end)
end)

-- 2. Load Rayfield Cleanly (No broken string replacement)
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- 3. State Configuration
local Config = {
    AimLock = false,
    AimbotHardSnap = false,
    SilentAim = false,
    LockMode = "Selected Player",
    SelectedPlayerName = "None",
    TargetPart = "HumanoidRootPart",
    Prediction = 0.145,
    Smoothness = 0.25,
    TeamCheck = true,
    SafeZoneCheck = true,
    FOVRadius = 180,
    ShowFOV = true,
    FOVColor = Color3.fromRGB(170, 85, 255),

    ComboPreset = "Sanguine + Gravity Blade + Fruit",
    CustomComboString = "3:Z:0.45, 3:X:0.4, 1:Z:0.35, 1:C:0.4, 1:X:0.25",
    ComboHotkey = Enum.KeyCode.V,
    ComboRunning = false,
    AutoDashInCombo = true,

    AutoKen = false,
    AutoV3 = false,
    AutoV4 = false,

    ESP = false,
    ShowHealthDist = true,
    TargetTracer = true,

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

-- 4. Initialize Window
local Window = Rayfield:CreateWindow({
    Name = "sokhaauff | Blox Fruits PvP",
    LoadingTitle = "sokhaauff PvP Engine",
    LoadingSubtitle = "Aimbot, Target Lock & Combo Setter",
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

-- Safe Drawing API Setup (won't crash if executor lacks Drawing)
local FOVCircle, TracerLine
pcall(function()
    FOVCircle = Drawing.new("Circle")
    FOVCircle.Thickness = 1.8
    FOVCircle.NumSides = 64
    FOVCircle.Radius = Config.FOVRadius
    FOVCircle.Filled = false
    FOVCircle.Visible = false
    FOVCircle.Color = Config.FOVColor
    FOVCircle.Transparency = 0.85

    TracerLine = Drawing.new("Line")
    TracerLine.Thickness = 1.8
    TracerLine.Color = Color3.fromRGB(255, 70, 120)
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

-- Safe Silent Aim Hook (won't crash if executor lacks hookmetamethod)
pcall(function()
    if hookmetamethod then
        local oldIndex
        oldIndex = hookmetamethod(game, "__index", function(self, key)
            if not checkcaller() and Config.SilentAim and self == Mouse then
                local target = LockedTarget or ResolveTarget()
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
    end
end)

-- Helper: Equip Tool by Hotbar Slot
local function EquipSlot(slotNum)
    local slotKeyMap = {
        ["1"] = Enum.KeyCode.One,
        ["2"] = Enum.KeyCode.Two,
        ["3"] = Enum.KeyCode.Three,
        ["4"] = Enum.KeyCode.Four
    }

    local keyEnum = slotKeyMap[tostring(slotNum)]
    if keyEnum then
        VirtualInputManager:SendKeyEvent(true, keyEnum, false, game)
        task.wait(0.03)
        VirtualInputManager:SendKeyEvent(false, keyEnum, false, game)
    end
end

-- Helper: Press Skill Key
local function PressSkill(skillChar)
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
        task.wait(0.06)
        VirtualInputManager:SendKeyEvent(false, keyEnum, false, game)
    end
end

-- Helper: Execute Combo String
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
            local slot, key, delayStr = trimmed:match("^(%d+):([A-Za-z]):([%d%.]+)$")

            if slot and key and delayStr then
                EquipSlot(slot)
                task.wait(0.08)

                if Config.AutoDashInCombo and LockedTarget and LockedTarget.Character and LockedTarget.Character:FindFirstChild("HumanoidRootPart") then
                    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if myRoot then
                        local dist = (myRoot.Position - LockedTarget.Character.HumanoidRootPart.Position).Magnitude
                        if dist > 28 and dist < 110 then
                            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.R, false, game)
                            task.wait(0.03)
                            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.R, false, game)
                        end
                    end
                end

                PressSkill(key)
                task.wait(tonumber(delayStr) or 0.35)
            end
        end

        Config.AimLock = prevAim
        Config.SilentAim = prevSilent
        Config.ComboRunning = false
    end)
end

-- Tabs
local AimTab = Window:CreateTab("Aim & Lock", 4483362458)
local ComboTab = Window:CreateTab("Combo Setter", 4483362458)
local CombatTab = Window:CreateTab("Auto Combat", 4483362458)
local VisualsTab = Window:CreateTab("Visuals", 4483362458)
local MoveTab = Window:CreateTab("Movement", 4483362458)

-- ==================== AIM & LOCK TAB ====================
AimTab:CreateSection("Player-Specific CamLock")

local PlayerDropdown = AimTab:CreateDropdown({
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
                Title = "Target Selected",
                Content = "Locked onto: " .. Config.SelectedPlayerName,
                Duration = 2.5,
                Image = 4483362458
            })
        end
    end,
})

AimTab:CreateButton({
    Name = "Refresh Player List",
    Callback = function()
        PlayerDropdown:Refresh(GetPlayerNames())
        Rayfield:Notify({
            Title = "Player List Updated",
            Content = "Dropdown refreshed with current server players.",
            Duration = 2,
            Image = 4483362458
        })
    end,
})

AimTab:CreateDropdown({
    Name = "Lock Mode",
    Options = {"Selected Player", "FOV Closest"},
    CurrentOption = {"Selected Player"},
    MultipleOptions = false,
    Flag = "LockModeDropdown",
    Callback = function(Options)
        local chosen = type(Options) == "table" and Options[1] or Options
        Config.LockMode = chosen or "Selected Player"
    end,
})

AimTab:CreateToggle({
    Name = "Enable CamLock (Tracks Target)",
    CurrentValue = false,
    Flag = "AimLockToggle",
    Callback = function(Value)
        Config.AimLock = Value
    end,
})

AimTab:CreateSection("Aimbot & Silent Skill")

AimTab:CreateToggle({
    Name = "Hard Aimbot (Instant Snap)",
    CurrentValue = false,
    Flag = "HardAimbotToggle",
    Callback = function(Value)
        Config.AimbotHardSnap = Value
    end,
})

AimTab:CreateToggle({
    Name = "Silent Aim (Fruit / Gun Redirect)",
    CurrentValue = false,
    Flag = "SilentAimToggle",
    Callback = function(Value)
        Config.SilentAim = Value
    end,
})

AimTab:CreateDropdown({
    Name = "Target Hitbox",
    Options = {"HumanoidRootPart", "Head", "UpperTorso"},
    CurrentOption = {"HumanoidRootPart"},
    MultipleOptions = false,
    Flag = "HitboxDropdown",
    Callback = function(Options)
        local chosen = type(Options) == "table" and Options[1] or Options
        Config.TargetPart = chosen or "HumanoidRootPart"
    end,
})

AimTab:CreateSlider({
    Name = "Velocity Prediction",
    Range = {0, 0.35},
    Increment = 0.005,
    CurrentValue = 0.145,
    Flag = "PredictionSlider",
    Callback = function(Value)
        Config.Prediction = Value
    end,
})

AimTab:CreateSlider({
    Name = "CamLock Smoothness",
    Range = {0.05, 1},
    Increment = 0.05,
    CurrentValue = 0.25,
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
    Name = "Marine Team Check (FOV Mode)",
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
        if FOVCircle then FOVCircle.Visible = Value end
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
        if FOVCircle then FOVCircle.Radius = Value end
    end,
})

-- ==================== COMBO SETTER TAB ====================
ComboTab:CreateSection("Combo Execution")

local PresetCombos = {
    ["Sanguine + Gravity Blade + Fruit"] = "3:Z:0.45, 3:X:0.4, 1:Z:0.35, 1:C:0.4, 1:X:0.25",
    ["Dough + Godhuman + CDK"] = "2:V:0.55, 2:X:0.45, 3:Z:0.4, 1:Z:0.35, 1:C:0.4, 1:X:0.25",
    ["Kitsune + Sanguine + Yama"] = "2:C:0.4, 2:Z:0.35, 3:X:0.35, 1:Z:0.35, 1:C:0.4, 1:X:0.25",
    ["Portal + TTK + Godhuman"] = "2:Z:0.4, 3:X:0.45, 3:Z:0.4, 1:Z:0.35, 1:C:0.4, 1:X:0.25",
    ["Custom Sequence"] = Config.CustomComboString
}

ComboTab:CreateDropdown({
    Name = "Combo Preset",
    Options = {
        "Sanguine + Gravity Blade + Fruit",
        "Dough + Godhuman + CDK",
        "Kitsune + Sanguine + Yama",
        "Portal + TTK + Godhuman",
        "Custom Sequence"
    },
    CurrentOption = {"Sanguine + Gravity Blade + Fruit"},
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
    Name = "Custom Sequence (Slot:Key:Delay)",
    CurrentValue = Config.CustomComboString,
    PlaceholderText = "e.g. 3:Z:0.45, 1:Z:0.35, 1:C:0.4",
    RemoveTextAfterFocusLost = false,
    Flag = "CustomComboInput",
    Callback = function(Text)
        Config.CustomComboString = Text
    end,
})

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
    Name = "Emergency Stop Combo",
    Callback = function()
        Config.ComboRunning = false
    end,
})

ComboTab:CreateLabel("Slot Guide: 1 = Melee | 2 = Fruit | 3 = Sword | 4 = Gun")

-- ==================== AUTO COMBAT TAB ====================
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
            local isSelected = (Config.LockMode == "Selected Player" and player.Name == Config.SelectedPlayerName)
            if Config.ESP and (IsValidTarget(player, false) or isSelected) then
                local hl = char:FindFirstChild("SokhaESP")
                if not hl then
                    hl = Instance.new("Highlight")
                    hl.Name = "SokhaESP"
                    hl.FillTransparency = 0.5
                    hl.OutlineTransparency = 0
                    hl.Parent = char
                end
                if isSelected then
                    hl.FillColor = Color3.fromRGB(255, 60, 90)
                    hl.OutlineColor = Color3.fromRGB(255, 220, 80)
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
                    local prefix = isSelected and "[LOCKED] " or ""
                    tag.Info.TextColor3 = isSelected and Color3.fromRGB(255, 220, 80) or Color3.fromRGB(255, 255, 255)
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

-- ==================== MOVEMENT TAB ====================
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
RunService.RenderStepped:Connect(function()
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    if FOVCircle then
        FOVCircle.Position = screenCenter
        FOVCircle.Visible = Config.ShowFOV and (Config.LockMode == "FOV Closest")
    end

    local target = ResolveTarget()
    LockedTarget = target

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
        local predictedPos = part.Position + (part.AssemblyLinearVelocity * Config.Prediction)
        local targetCFrame = CFrame.new(Camera.CFrame.Position, predictedPos)

        if Config.AimbotHardSnap then
            Camera.CFrame = targetCFrame
        else
            Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, Config.Smoothness)
        end
    end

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
    while task.wait(0.8) do
        if Config.ESP then
            UpdateESP()
        end

        local char = LocalPlayer.Character
        if char then
            if Config.AutoKen and not char:FindFirstChild("Highlight") then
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
    Title = "sokhaauff PvP v2 Loaded",
    Content = "Target CamLock, Aimbot & Combo Setter ready.",
    Duration = 4,
    Image = 4483362458,
})
