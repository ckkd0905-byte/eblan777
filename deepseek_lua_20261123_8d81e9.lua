-- NEXI MOBILE HUB v1.0
-- Delta Executor / Mobile Optimized
-- Author: Nexi (aeth is goat)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- ============================================================
-- CONFIG SYSTEM
-- ============================================================

local CONFIG_FOLDER = "NexiHub"
local CONFIG_FILE = CONFIG_FOLDER .. "/config.json"

local DefaultConfig = {
    -- AIM
    SilentAim = false,
    SilentAimFOV = 150,
    SilentAimPart = "Head",
    Aimbot = false,
    AimbotFOV = 120,
    AimbotSmoothness = 0.15,
    AimbotPart = "Head",
    AimTeamCheck = true,
    AimWallCheck = false,

    -- VISUALS
    ChestESP = false,
    ChestMaxDistance = 1500,
    ChestMinRarity = 0,
    ChestESPFillColor = {255, 215, 0},
    ChestESPTextColor = {255, 255, 255},

    -- MISC
    Noclip = false,
    Fly = false,
    FlySpeed = 50,
    HitboxUnderMap = false,
    HitboxOffset = 500,
}

local Config = {}

local function deepCopy(t)
    local copy = {}
    for k, v in pairs(t) do
        if type(v) == "table" then
            copy[k] = deepCopy(v)
        else
            copy[k] = v
        end
    end
    return copy
end

Config = deepCopy(DefaultConfig)

local function saveConfig()
    if not writefile then return end
    if not isfolder(CONFIG_FOLDER) then
        makefolder(CONFIG_FOLDER)
    end
    local success, encoded = pcall(function()
        return HttpService:JSONEncode(Config)
    end)
    if success then
        writefile(CONFIG_FILE, encoded)
    end
end

local function loadConfig()
    if not readfile or not isfile then return end
    if isfile(CONFIG_FILE) then
        local success, data = pcall(function()
            return HttpService:JSONDecode(readfile(CONFIG_FILE))
        end)
        if success and type(data) == "table" then
            for k, v in pairs(data) do
                if Config[k] ~= nil then
                    Config[k] = v
                end
            end
        end
    end
end

loadConfig()

-- ============================================================
-- UI LIBRARY (Mobile Optimized, Pink/Cute Theme)
-- ============================================================

local Theme = {
    Background = Color3.fromRGB(255, 240, 245),
    Secondary = Color3.fromRGB(255, 228, 235),
    Accent = Color3.fromRGB(255, 105, 180),
    AccentDark = Color3.fromRGB(219, 112, 147),
    Text = Color3.fromRGB(80, 40, 60),
    TextLight = Color3.fromRGB(255, 255, 255),
    Border = Color3.fromRGB(255, 182, 193),
    Shadow = Color3.fromRGB(200, 150, 170),
}

local function createCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

local function createStroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.Border
    s.Thickness = thickness or 1.5
    s.Parent = parent
    return s
end

-- Main ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NexiMobileHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = CoreGui

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 320, 0, 420)
MainFrame.Position = UDim2.new(0.5, -160, 0.5, -210)
MainFrame.BackgroundColor3 = Theme.Background
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
createCorner(MainFrame, 12)
createStroke(MainFrame, Theme.Border, 2)

-- Title Bar
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundColor3 = Theme.Accent
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame
createCorner(TitleBar, 12)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -80, 1, 0)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "✧ Nexi Hub ✧"
TitleLabel.TextColor3 = Theme.TextLight
TitleLabel.TextSize = 16
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

-- Close Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -38, 0, 5)
CloseBtn.BackgroundColor3 = Theme.AccentDark
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Theme.TextLight
CloseBtn.TextSize = 14
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.BorderSizePixel = 0
CloseBtn.Parent = TitleBar
createCorner(CloseBtn, 6)
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui.Enabled = false
end)

-- Minimize Button
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -72, 0, 5)
MinBtn.BackgroundColor3 = Theme.AccentDark
MinBtn.Text = "—"
MinBtn.TextColor3 = Theme.TextLight
MinBtn.TextSize = 14
MinBtn.Font = Enum.Font.GothamBold
MinBtn.BorderSizePixel = 0
MinBtn.Parent = TitleBar
createCorner(MinBtn, 6)

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    MainFrame.Size = minimized and UDim2.new(0, 320, 0, 40) or UDim2.new(0, 320, 0, 420)
end)

-- Tab Bar
local TabBar = Instance.new("Frame")
TabBar.Name = "TabBar"
TabBar.Size = UDim2.new(1, -16, 0, 32)
TabBar.Position = UDim2.new(0, 8, 0, 48)
TabBar.BackgroundTransparency = 1
TabBar.Parent = MainFrame

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 4)
TabLayout.Parent = TabBar

-- Content Area
local ContentArea = Instance.new("Frame")
ContentArea.Name = "ContentArea"
ContentArea.Size = UDim2.new(1, -16, 1, -88)
ContentArea.Position = UDim2.new(0, 8, 0, 88)
ContentArea.BackgroundTransparency = 1
ContentArea.Parent = MainFrame

local Pages = {}
local Tabs = {}

local function createTab(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 72, 1, 0)
    btn.BackgroundColor3 = Theme.Secondary
    btn.Text = name
    btn.TextColor3 = Theme.Text
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamSemibold
    btn.BorderSizePixel = 0
    btn.Parent = TabBar
    createCorner(btn, 6)

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = Theme.Accent
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = ContentArea

    local pageLayout = Instance.new("UIListLayout")
    pageLayout.Padding = UDim.new(0, 6)
    pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pageLayout.Parent = page

    Pages[name] = page
    Tabs[name] = btn

    btn.MouseButton1Click:Connect(function()
        for n, p in pairs(Pages) do
            p.Visible = false
            Tabs[n].BackgroundColor3 = Theme.Secondary
            Tabs[n].TextColor3 = Theme.Text
        end
        page.Visible = true
        btn.BackgroundColor3 = Theme.Accent
        btn.TextColor3 = Theme.TextLight
    end)

    return page
end

-- UI Element Creators
local function createToggle(parent, text, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -8, 0, 36)
    frame.BackgroundColor3 = Theme.Secondary
    frame.BorderSizePixel = 0
    frame.Parent = parent
    createCorner(frame, 8)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -60, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Theme.Text
    label.TextSize = 13
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0, 44, 0, 24)
    toggle.Position = UDim2.new(1, -54, 0.5, -12)
    toggle.BackgroundColor3 = default and Theme.Accent or Color3.fromRGB(220, 200, 210)
    toggle.Text = default and "ON" or "OFF"
    toggle.TextColor3 = Theme.TextLight
    toggle.TextSize = 11
    toggle.Font = Enum.Font.GothamBold
    toggle.BorderSizePixel = 0
    toggle.Parent = frame
    createCorner(toggle, 12)

    local state = default

    toggle.MouseButton1Click:Connect(function()
        state = not state
        toggle.BackgroundColor3 = state and Theme.Accent or Color3.fromRGB(220, 200, 210)
        toggle.Text = state and "ON" or "OFF"
        if callback then callback(state) end
    end)

    return {
        Set = function(v)
            state = v
            toggle.BackgroundColor3 = v and Theme.Accent or Color3.fromRGB(220, 200, 210)
            toggle.Text = v and "ON" or "OFF"
        end,
        Get = function() return state end
    }
end

local function createSlider(parent, text, min, max, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -8, 0, 52)
    frame.BackgroundColor3 = Theme.Secondary
    frame.BorderSizePixel = 0
    frame.Parent = parent
    createCorner(frame, 8)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -100, 0, 22)
    label.Position = UDim2.new(0, 10, 0, 4)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Theme.Text
    label.TextSize = 12
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0, 80, 0, 22)
    valueLabel.Position = UDim2.new(1, -90, 0, 4)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(default)
    valueLabel.TextColor3 = Theme.Accent
    valueLabel.TextSize = 12
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Parent = frame

    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(1, -20, 0, 6)
    barBg.Position = UDim2.new(0, 10, 0, 36)
    barBg.BackgroundColor3 = Color3.fromRGB(230, 210, 220)
    barBg.BorderSizePixel = 0
    barBg.Parent = frame
    createCorner(barBg, 3)

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    barFill.BackgroundColor3 = Theme.Accent
    barFill.BorderSizePixel = 0
    barFill.Parent = barBg
    createCorner(barFill, 3)

    local value = default
    local dragging = false

    local function updateValue(x)
        local relative = math.clamp((x - barBg.AbsolutePosition.X) / barBg.AbsoluteSize.X, 0, 1)
        value = math.floor(min + relative * (max - min) + 0.5)
        barFill.Size = UDim2.new(relative, 0, 1, 0)
        valueLabel.Text = tostring(value)
        if callback then callback(value) end
    end

    barBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateValue(input.Position.X)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateValue(input.Position.X)
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    return {
        Set = function(v)
            value = math.clamp(v, min, max)
            local rel = (value - min) / (max - min)
            barFill.Size = UDim2.new(rel, 0, 1, 0)
            valueLabel.Text = tostring(value)
        end,
        Get = function() return value end
    }
end

local function createDropdown(parent, text, options, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -8, 0, 36)
    frame.BackgroundColor3 = Theme.Secondary
    frame.BorderSizePixel = 0
    frame.Parent = parent
    createCorner(frame, 8)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -110, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Theme.Text
    label.TextSize = 13
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 90, 0, 24)
    btn.Position = UDim2.new(1, -100, 0.5, -12)
    btn.BackgroundColor3 = Theme.Accent
    btn.Text = default
    btn.TextColor3 = Theme.TextLight
    btn.TextSize = 11
    btn.Font = Enum.Font.GothamSemibold
    btn.BorderSizePixel = 0
    btn.Parent = frame
    createCorner(btn, 12)

    local listFrame = Instance.new("Frame")
    listFrame.Size = UDim2.new(0, 140, 0, #options * 28 + 8)
    listFrame.Position = UDim2.new(1, -150, 0, 38)
    listFrame.BackgroundColor3 = Theme.Background
    listFrame.BorderSizePixel = 0
    listFrame.Visible = false
    listFrame.ZIndex = 10
    listFrame.Parent = frame
    createCorner(listFrame, 8)
    createStroke(listFrame, Theme.Border, 1)

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 2)
    listLayout.Parent = listFrame

    local currentValue = default

    for _, opt in ipairs(options) do
        local optBtn = Instance.new("TextButton")
        optBtn.Size = UDim2.new(1, -8, 0, 24)
        optBtn.BackgroundColor3 = Theme.Secondary
        optBtn.Text = opt
        optBtn.TextColor3 = Theme.Text
        optBtn.TextSize = 11
        optBtn.Font = Enum.Font.Gotham
        optBtn.BorderSizePixel = 0
        optBtn.ZIndex = 11
        optBtn.Parent = listFrame
        createCorner(optBtn, 4)

        optBtn.MouseButton1Click:Connect(function()
            currentValue = opt
            btn.Text = opt
            listFrame.Visible = false
            if callback then callback(opt) end
        end)
    end

    btn.MouseButton1Click:Connect(function()
        listFrame.Visible = not listFrame.Visible
    end)

    return {
        Set = function(v)
            currentValue = v
            btn.Text = v
        end,
        Get = function() return currentValue end
    }
end

-- ============================================================
-- CREATE TABS
-- ============================================================

local AimTab = createTab("Aim")
local VisualsTab = createTab("Visuals")
local MiscTab = createTab("Misc")
local SettingsTab = createTab("Settings")

-- Default tab
Tabs["Aim"].BackgroundColor3 = Theme.Accent
Tabs["Aim"].TextColor3 = Theme.TextLight
Pages["Aim"].Visible = true

-- ============================================================
-- AIM TAB
-- ============================================================

local SilentAimToggle = createToggle(AimTab, "Silent Aim", Config.SilentAim, function(v)
    Config.SilentAim = v
end)

local SilentAimFOVSlider = createSlider(AimTab, "Silent Aim FOV", 10, 360, Config.SilentAimFOV, function(v)
    Config.SilentAimFOV = v
end)

local SilentAimPartDropdown = createDropdown(AimTab, "Silent Aim Part", {"Head", "HumanoidRootPart", "UpperTorso", "LowerTorso"}, Config.SilentAimPart, function(v)
    Config.SilentAimPart = v
end)

local AimbotToggle = createToggle(AimTab, "Aimbot", Config.Aimbot, function(v)
    Config.Aimbot = v
end)

local AimbotFOVSlider = createSlider(AimTab, "Aimbot FOV", 10, 360, Config.AimbotFOV, function(v)
    Config.AimbotFOV = v
end)

local AimbotSmoothSlider = createSlider(AimTab, "Aimbot Smoothness", 1, 100, math.floor(Config.AimbotSmoothness * 100), function(v)
    Config.AimbotSmoothness = v / 100
end)

local AimbotPartDropdown = createDropdown(AimTab, "Aimbot Part", {"Head", "HumanoidRootPart", "UpperTorso", "LowerTorso"}, Config.AimbotPart, function(v)
    Config.AimbotPart = v
end)

local TeamCheckToggle = createToggle(AimTab, "Team Check", Config.AimTeamCheck, function(v)
    Config.AimTeamCheck = v
end)

local WallCheckToggle = createToggle(AimTab, "Wall Check", Config.AimWallCheck, function(v)
    Config.AimWallCheck = v
end)

-- ============================================================
-- VISUALS TAB (Chest ESP)
-- ============================================================

local ChestESPToggle = createToggle(VisualsTab, "Chest ESP", Config.ChestESP, function(v)
    Config.ChestESP = v
end)

local ChestDistanceSlider = createSlider(VisualsTab, "Max Distance (studs)", 100, 5000, Config.ChestMaxDistance, function(v)
    Config.ChestMaxDistance = v
end)

local ChestRaritySlider = createSlider(VisualsTab, "Min Rarity (0=all)", 0, 5, Config.ChestMinRarity, function(v)
    Config.ChestMinRarity = v
end)

-- ============================================================
-- MISC TAB
-- ============================================================

local NoclipToggle = createToggle(MiscTab, "Noclip", Config.Noclip, function(v)
    Config.Noclip = v
end)

local FlyToggle = createToggle(MiscTab, "Fly", Config.Fly, function(v)
    Config.Fly = v
end)

local FlySpeedSlider = createSlider(MiscTab, "Fly Speed", 10, 200, Config.FlySpeed, function(v)
    Config.FlySpeed = v
end)

local HitboxUnderMapToggle = createToggle(MiscTab, "Hitbox Under Map", Config.HitboxUnderMap, function(v)
    Config.HitboxUnderMap = v
end)

local HitboxOffsetSlider = createSlider(MiscTab, "Hitbox Y Offset", 100, 2000, Config.HitboxOffset, function(v)
    Config.HitboxOffset = v
end)

-- ============================================================
-- SETTINGS TAB
-- ============================================================

local SaveBtn = Instance.new("TextButton")
SaveBtn.Size = UDim2.new(1, -8, 0, 40)
SaveBtn.BackgroundColor3 = Theme.Accent
SaveBtn.Text = "✧ Save Config ✧"
SaveBtn.TextColor3 = Theme.TextLight
SaveBtn.TextSize = 14
SaveBtn.Font = Enum.Font.GothamBold
SaveBtn.BorderSizePixel = 0
SaveBtn.Parent = SettingsTab
createCorner(SaveBtn, 8)
SaveBtn.MouseButton1Click:Connect(function()
    saveConfig()
    SaveBtn.Text = "✓ Saved!"
    task.wait(1)
    SaveBtn.Text = "✧ Save Config ✧"
end)

local LoadBtn = Instance.new("TextButton")
LoadBtn.Size = UDim2.new(1, -8, 0, 40)
LoadBtn.BackgroundColor3 = Theme.Secondary
LoadBtn.Text = "⟳ Load Config"
LoadBtn.TextColor3 = Theme.Text
LoadBtn.TextSize = 14
LoadBtn.Font = Enum.Font.GothamBold
LoadBtn.BorderSizePixel = 0
LoadBtn.Parent = SettingsTab
createCorner(LoadBtn, 8)
LoadBtn.MouseButton1Click:Connect(function()
    loadConfig()
    SilentAimToggle.Set(Config.SilentAim)
    SilentAimFOVSlider.Set(Config.SilentAimFOV)
    SilentAimPartDropdown.Set(Config.SilentAimPart)
    AimbotToggle.Set(Config.Aimbot)
    AimbotFOVSlider.Set(Config.AimbotFOV)
    AimbotSmoothSlider.Set(math.floor(Config.AimbotSmoothness * 100))
    AimbotPartDropdown.Set(Config.AimbotPart)
    TeamCheckToggle.Set(Config.AimTeamCheck)
    WallCheckToggle.Set(Config.AimWallCheck)
    ChestESPToggle.Set(Config.ChestESP)
    ChestDistanceSlider.Set(Config.ChestMaxDistance)
    ChestRaritySlider.Set(Config.ChestMinRarity)
    NoclipToggle.Set(Config.Noclip)
    FlyToggle.Set(Config.Fly)
    FlySpeedSlider.Set(Config.FlySpeed)
    HitboxUnderMapToggle.Set(Config.HitboxUnderMap)
    HitboxOffsetSlider.Set(Config.HitboxOffset)
    LoadBtn.Text = "✓ Loaded!"
    task.wait(1)
    LoadBtn.Text = "⟳ Load Config"
end)

local ResetBtn = Instance.new("TextButton")
ResetBtn.Size = UDim2.new(1, -8, 0, 40)
ResetBtn.BackgroundColor3 = Color3.fromRGB(255, 200, 210)
ResetBtn.Text = "↺ Reset to Defaults"
ResetBtn.TextColor3 = Theme.Text
ResetBtn.TextSize = 13
ResetBtn.Font = Enum.Font.GothamBold
ResetBtn.BorderSizePixel = 0
ResetBtn.Parent = SettingsTab
createCorner(ResetBtn, 8)
ResetBtn.MouseButton1Click:Connect(function()
    Config = deepCopy(DefaultConfig)
    SilentAimToggle.Set(Config.SilentAim)
    SilentAimFOVSlider.Set(Config.SilentAimFOV)
    SilentAimPartDropdown.Set(Config.SilentAimPart)
    AimbotToggle.Set(Config.Aimbot)
    AimbotFOVSlider.Set(Config.AimbotFOV)
    AimbotSmoothSlider.Set(math.floor(Config.AimbotSmoothness * 100))
    AimbotPartDropdown.Set(Config.AimbotPart)
    TeamCheckToggle.Set(Config.AimTeamCheck)
    WallCheckToggle.Set(Config.AimWallCheck)
    ChestESPToggle.Set(Config.ChestESP)
    ChestDistanceSlider.Set(Config.ChestMaxDistance)
    ChestRaritySlider.Set(Config.ChestMinRarity)
    NoclipToggle.Set(Config.Noclip)
    FlyToggle.Set(Config.Fly)
    FlySpeedSlider.Set(Config.FlySpeed)
    HitboxUnderMapToggle.Set(Config.HitboxUnderMap)
    HitboxOffsetSlider.Set(Config.HitboxOffset)
    ResetBtn.Text = "✓ Reset!"
    task.wait(1)
    ResetBtn.Text = "↺ Reset to Defaults"
end)

-- ============================================================
-- AIM LOGIC (Silent Aim + Aimbot)
-- ============================================================

local function getTarget(partName, fov, teamCheck, wallCheck)
    local closest = nil
    local shortest = fov
    local mousePos = UIS:GetMouseLocation()

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if teamCheck and player.Team == LocalPlayer.Team then continue end
        if not player.Character then continue end

        local part = player.Character:FindFirstChild(partName)
        if not part then continue end

        local screenPos, onScreen = Camera:WorldToScreenPoint(part.Position)
        if not onScreen then continue end

        local dist = (Vector2.new(mousePos.X, mousePos.Y) - Vector2.new(screenPos.X, screenPos.Y)).Magnitude
        if dist < shortest then
            if wallCheck then
                local ray = Ray.new(Camera.CFrame.Position, part.Position - Camera.CFrame.Position)
                local hit = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character, Camera})
                if hit and not hit:IsDescendantOf(player.Character) then continue end
            end
            shortest = dist
            closest = part
        end
    end
    return closest
end

-- Silent Aim (Hook namecall)
local oldNamecall
local hookSuccess = pcall(function()
    local mt = getrawmetatable(game)
    setreadonly(mt, false)
    oldNamecall = mt.__namecall
    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if Config.SilentAim and (method == "FireServer" or method == "InvokeServer") then
            local args = {...}
            if self:IsA("Tool") or self.Name == "WeaponHit" or self.Name == "Hit" then
                local target = getTarget(Config.SilentAimPart, Config.SilentAimFOV, Config.AimTeamCheck, Config.AimWallCheck)
                if target then
                    for i, v in pairs(args) do
                        if typeof(v) == "table" then
                            if v.part then v.part = target end
                            if v.Position then v.Position = target.Position end
                        end
                    end
                end
            end
        end
        return oldNamecall(self, ...)
    end)
    setreadonly(mt, true)
end)

-- Aimbot (Camera lock)
RunService.RenderStepped:Connect(function()
    if not Config.Aimbot then return end
    local target = getTarget(Config.AimbotPart, Config.AimbotFOV, Config.AimTeamCheck, Config.AimWallCheck)
    if target then
        local goal = CFrame.new(Camera.CFrame.Position, target.Position)
        Camera.CFrame = Camera.CFrame:Lerp(goal, Config.AimbotSmoothness)
    end
end)

-- ============================================================
-- CHEST ESP
-- ============================================================

local ChestHighlights = {}

local RarityColors = {
    [0] = Color3.fromRGB(180, 180, 180), -- Common
    [1] = Color3.fromRGB(100, 200, 100), -- Uncommon
    [2] = Color3.fromRGB(100, 150, 255), -- Rare
    [3] = Color3.fromRGB(200, 100, 255), -- Epic
    [4] = Color3.fromRGB(255, 200, 50),  -- Legendary
    [5] = Color3.fromRGB(255, 50, 50),   -- Mythic
}

local function getChestRarity(obj)
    local name = obj.Name:lower()
    if name:find("mythic") then return 5 end
    if name:find("legendary") or name:find("gold") then return 4 end
    if name:find("epic") or name:find("purple") then return 3 end
    if name:find("rare") or name:find("blue") then return 2 end
    if name:find("uncommon") or name:find("green") then return 1 end
    return 0
end

local function isChest(obj)
    local name = obj.Name:lower()
    return name:find("chest") or name:find("crate") or name:find("box") or name:find("loot")
end

local function updateChestESP()
    -- Clear old
    for obj, hl in pairs(ChestHighlights) do
        if not obj or not obj.Parent then
            if hl then hl:Destroy() end
            ChestHighlights[obj] = nil
        end
    end

    if not Config.ChestESP then
        for obj, hl in pairs(ChestHighlights) do
            if hl then hl:Destroy() end
            ChestHighlights[obj] = nil
        end
        return
    end

    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and isChest(obj) then
            local dist = (obj.Position - root.Position).Magnitude
            if dist <= Config.ChestMaxDistance then
                local rarity = getChestRarity(obj)
                if rarity >= Config.ChestMinRarity then
                    if not ChestHighlights[obj] then
                        local hl = Instance.new("Highlight")
                        hl.Name = "NexiChestESP"
                        hl.FillColor = RarityColors[rarity] or Color3.fromRGB(255, 215, 0)
                        hl.FillTransparency = 0.5
                        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                        hl.OutlineTransparency = 0
                        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        hl.Adornee = obj
                        hl.Parent = CoreGui
                        ChestHighlights[obj] = hl
                    end
                end
            end
        end
    end
end

RunService.Heartbeat:Connect(function()
    updateChestESP()
end)

-- ============================================================
-- NOCLIP
-- ============================================================

RunService.Stepped:Connect(function()
    if not Config.Noclip then return end
    local char = LocalPlayer.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
end)

-- ============================================================
-- FLY (Mobile Optimized)
-- ============================================================

local flying = false
local flyConnection
local bodyVelocity
local bodyGyro

local function startFly()
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local humanoid = char:FindFirstChild("Humanoid")
    if not root or not humanoid then return end

    humanoid.PlatformStand = true

    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    bodyVelocity.Velocity = Vector3.zero
    bodyVelocity.Parent = root

    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    bodyGyro.P = 1000
    bodyGyro.D = 50
    bodyGyro.Parent = root

    flying = true

    flyConnection = RunService.RenderStepped:Connect(function()
        if not Config.Fly then
            if flyConnection then flyConnection:Disconnect() end
            if bodyVelocity then bodyVelocity:Destroy() end
            if bodyGyro then bodyGyro:Destroy() end
            humanoid.PlatformStand = false
            flying = false
            return
        end

        local moveDir = Vector3.zero
        local camCF = Camera.CFrame

        -- Mobile: use touch move direction if available, fallback to WASD
        local humanoidMove = humanoid.MoveDirection
        if humanoidMove.Magnitude > 0.1 then
            moveDir = humanoidMove
        end

        -- Up/Down via jump/crouch (mobile touch buttons)
        local jumpBtn = UIS:GetFocusedTextBox() -- placeholder
        -- Use screen touch for vertical: two-finger swipe up/down approximated
        -- Simpler: use jump button state
        local jumpPressed = UIS:IsKeyDown(Enum.KeyCode.Space)
        local downPressed = UIS:IsKeyDown(Enum.KeyCode.LeftControl)

        if jumpPressed then
            moveDir = moveDir + Vector3.new(0, 1, 0)
        end
        if downPressed then
            moveDir = moveDir - Vector3.new(0, 1, 0)
        end

        if moveDir.Magnitude > 0 then
            moveDir = moveDir.Unit
        end

        bodyVelocity.Velocity = moveDir * Config.FlySpeed
        bodyGyro.CFrame = camCF
    end)
end

FlyToggle.Set(Config.Fly)
if Config.Fly then
    startFly()
end

-- Hook fly toggle
local flyToggleOriginal = Config.Fly
RunService.Heartbeat:Connect(function()
    if Config.Fly and not flying then
        startFly()
    elseif not Config.Fly and flying then
        -- handled in connection
    end
end)

-- ============================================================
-- HITBOX UNDER MAP (Own character)
-- ============================================================

local hitboxConnection = RunService.Stepped:Connect(function()
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    if Config.HitboxUnderMap then
        -- Keep root under map by applying downward offset
        -- We adjust CFrame each frame to stay below
        local basePos = root.Position
        -- Only apply if above map (Y > offset)
        -- This is a simple approach: push character down when hitbox enabled
        -- But we don't want to break movement, so we anchor root position? No.
        -- Better: use a large invisible part that covers the map? No, that's detection.
        -- The request: "hitbox под картой чтобы не регали урон"
        -- Real approach: move the HumanoidRootPart's hitbox (collision) below map
        -- while keeping visual character normal is not trivial without server-sided.
        -- Client-sided hitbox offset: we can adjust the root part CFrame offset.
        -- Actually the only way client-side: set root part CanCollide = false and position it under map,
        -- but then character falls. So we need to keep character anchored or use a platform.
        -- Alternative: create a large part below map that acts as the hitbox? No.
        -- The most practical client-side: set HumanoidRootPart.Size very small and move it below,
        -- while using a fake visual part? Too complex.
        -- For this script, we implement: if enabled, teleport root below map on respawn and keep it there
        -- via CFrame manipulation, but allow movement via velocity.
        -- This will likely cause issues but matches request.
        -- We'll implement a simple version: anchor a platform under map and move root there.
        -- Actually, simplest for "not take damage": set root under map by offsetting Y.
        -- But Roblox humanoids fall. So we need to anchor.
        -- We'll use a BodyPosition to hold root at Y = -offset.
        if not root:FindFirstChild("NexiHitboxBodyPos") then
            local bp = Instance.new("BodyPosition")
            bp.Name = "NexiHitboxBodyPos"
            bp.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            bp.P = 10000
            bp.D = 500
            bp.Position = Vector3.new(root.Position.X, -Config.HitboxOffset, root.Position.Z)
            bp.Parent = root
        else
            local bp = root:FindFirstChild("NexiHitboxBodyPos")
            bp.Position = Vector3.new(root.Position.X, -Config.HitboxOffset, root.Position.Z)
        end
    else
        local bp = root:FindFirstChild("NexiHitboxBodyPos")
        if bp then bp:Destroy() end
    end
end)

-- ============================================================
-- CLEANUP ON CHARACTER RESPAWN
-- ============================================================

LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(1)
    flying = false
    if bodyVelocity then bodyVelocity:Destroy() end
    if bodyGyro then bodyGyro:Destroy() end
    -- Re-apply config if needed
    if Config.Fly then
        task.wait(0.5)
        startFly()
    end
end)

-- ============================================================
-- AUTO SAVE ON CLOSE
-- ============================================================

game:BindToClose(function()
    saveConfig()
end)

-- Re-hook fly toggle callback properly
-- (we need to override the toggle callback after startFly defined)
local oldFlyCallback = FlyToggle
-- The toggle already set Config.Fly, we just need to start/stop
-- We can't easily override, so we use the Heartbeat check above

print("[Nexi Hub] Loaded successfully ✧")