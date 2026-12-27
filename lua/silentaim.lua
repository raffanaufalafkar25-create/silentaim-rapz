-- rapz store — unified gui / silent aim + esp
-- executor: any level-8

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Config = {
    Enabled = false,
    FOVRadius = 150,
    TargetPart = "Head",
    CircleCenter = true,
    ShowSnapline = true,
    SnaplineFromBottom = true,
    HitChance = 100,
    TeamCheck = true,
    HitboxExpand = false,
    HitboxScale = 2.0,
    HitboxParts = {"Head", "Torso", "UpperTorso", "LowerTorso", "HumanoidRootPart"},
    StealthMode = true,
    MaxRewritesPerSec = 30,
    JitterDegrees = 0.15,
    ESP = true,
    ESPBox = true,
    ESPName = true,
    ESPHealth = true,
    ESPDistance = true,
    ESPTracer = true,
    ESPColor = Color3.fromRGB(255, 80, 80),
}

local PART_OPTIONS = {"Head", "Torso", "UpperTorso", "LowerTorso", "HumanoidRootPart"}
local ESP_CACHE = {}

local FOVCircle = Drawing.new("Circle")
FOVCircle.Color = Color3.fromRGB(255, 60, 60)
FOVCircle.Thickness = 1.5
FOVCircle.Filled = false
FOVCircle.Transparency = 1
FOVCircle.Radius = Config.FOVRadius
FOVCircle.Visible = false

local Snapline = Drawing.new("Line")
Snapline.Color = Color3.fromRGB(255, 60, 60)
Snapline.Thickness = 1.5
Snapline.Transparency = 1
Snapline.Visible = false

-- ========== GUI ==========
local gui = Instance.new("ScreenGui")
gui.Name = "RapzStoreGui"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 260, 0, 420)
main.Position = UDim2.new(0, 20, 0, 20)
main.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
main.BackgroundTransparency = 0.05
main.BorderSizePixel = 0
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(255, 60, 60)
mainStroke.Thickness = 1.5
mainStroke.Transparency = 0.3
mainStroke.Parent = main

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 38)
header.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
header.BorderSizePixel = 0
header.Parent = main
local hCorner = Instance.new("UICorner")
hCorner.CornerRadius = UDim.new(0, 10)
hCorner.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "RAPZ STORE"
title.Font = Enum.Font.GothamBlack
title.TextSize = 15
title.TextColor3 = Color3.fromRGB(255, 70, 70)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 26, 0, 26)
minBtn.Position = UDim2.new(1, -32, 0, 6)
minBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
minBtn.BorderSizePixel = 0
minBtn.Text = "-"
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 16
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Parent = header
local mCorner = Instance.new("UICorner")
mCorner.CornerRadius = UDim.new(0, 6)
mCorner.Parent = minBtn

-- tab bar
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -16, 0, 30)
tabBar.Position = UDim2.new(0, 8, 0, 44)
tabBar.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
tabBar.BorderSizePixel = 0
tabBar.Parent = main
local tbCorner = Instance.new("UICorner")
tbCorner.CornerRadius = UDim.new(0, 6)
tbCorner.Parent = tabBar

local function makeTab(text, x)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.5, -4, 1, -4)
    btn.Position = UDim2.new(x, 2, 0, 2)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.TextColor3 = Color3.fromRGB(200, 200, 210)
    btn.Parent = tabBar
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 5)
    c.Parent = btn
    return btn
end

local aimTab = makeTab("SILENT AIM", 0)
local espTab = makeTab("ESP", 0.5)

-- pages container
local pages = Instance.new("Frame")
pages.Size = UDim2.new(1, -16, 1, -86)
pages.Position = UDim2.new(0, 8, 0, 80)
pages.BackgroundTransparency = 1
pages.Parent = main

local aimPage = Instance.new("Frame")
aimPage.Size = UDim2.new(1, 0, 1, 0)
aimPage.BackgroundTransparency = 1
aimPage.Parent = pages

local espPage = Instance.new("Frame")
espPage.Size = UDim2.new(1, 0, 1, 0)
espPage.BackgroundTransparency = 1
espPage.Visible = false
espPage.Parent = pages

local function switchTab(tab)
    if tab == "aim" then
        aimPage.Visible = true
        espPage.Visible = false
        aimTab.BackgroundColor3 = Color3.fromRGB(220, 55, 55)
        aimTab.TextColor3 = Color3.fromRGB(255, 255, 255)
        espTab.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
        espTab.TextColor3 = Color3.fromRGB(200, 200, 210)
    else
        aimPage.Visible = false
        espPage.Visible = true
        espTab.BackgroundColor3 = Color3.fromRGB(220, 55, 55)
        espTab.TextColor3 = Color3.fromRGB(255, 255, 255)
        aimTab.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
        aimTab.TextColor3 = Color3.fromRGB(200, 200, 210)
    end
end

aimTab.MouseButton1Click:Connect(function() switchTab("aim") end)
espTab.MouseButton1Click:Connect(function() switchTab("esp") end)
switchTab("aim")

local function makeButton(parent, y, text)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 26)
    btn.Position = UDim2.new(0, 0, 0, y)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Parent = parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 5)
    c.Parent = btn
    return btn
end

local function makeLabel(parent, y, text)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 16)
    lbl.Position = UDim2.new(0, 0, 0, y)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 11
    lbl.TextColor3 = Color3.fromRGB(160, 160, 170)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = parent
    return lbl
end

local function makeSlider(parent, y, labelText, min, max, default, callback)
    local lbl = makeLabel(parent, y, labelText)
    local sl = Instance.new("TextButton")
    sl.Size = UDim2.new(1, 0, 0, 14)
    sl.Position = UDim2.new(0, 0, 0, y + 18)
    sl.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
    sl.BorderSizePixel = 0
    sl.Text = ""
    sl.AutoButtonColor = false
    sl.Parent = parent
    local sc = Instance.new("UICorner")
    sc.CornerRadius = UDim.new(0, 4)
    sc.Parent = sl
    local fl = Instance.new("Frame")
    fl.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fl.BackgroundColor3 = Color3.fromRGB(220, 55, 55)
    fl.BorderSizePixel = 0
    fl.Parent = sl
    local fc = Instance.new("UICorner")
    fc.CornerRadius = UDim.new(0, 4)
    fc.Parent = fl

    local drag = false
    sl.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then drag = true end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if drag and input.UserInputType == Enum.UserInputType.MouseMovement then
            local rel = (input.Position.X - sl.AbsolutePosition.X) / sl.AbsoluteSize.X
            rel = math.clamp(rel, 0, 1)
            fl.Size = UDim2.new(rel, 0, 1, 0)
            local val = min + rel * (max - min)
            lbl.Text = string.format("%s: %.0f", labelText, val)
            callback(val)
        end
    end)
    return sl
end

-- window drag
local winDrag, winStart, winPos = false, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        winDrag = true
        winStart = input.Position
        winPos = main.Position
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then winDrag = false end
end)
UserInputService.InputChanged:Connect(function(input)
    if winDrag and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - winStart
        main.Position = UDim2.new(winPos.X.Scale, winPos.X.Offset + delta.X, winPos.Y.Scale, winPos.Y.Offset + delta.Y)
    end
end)

-- minimize
local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    main.Size = minimized and UDim2.new(0, 260, 0, 38) or UDim2.new(0, 260, 0, 420)
    tabBar.Visible = not minimized
    pages.Visible = not minimized
    minBtn.Text = minimized and "+" or "-"
end)

-- ========== AIM PAGE ==========
local masterBtn = makeButton(aimPage, 0, "MASTER: OFF")
masterBtn.MouseButton1Click:Connect(function()
    Config.Enabled = not Config.Enabled
    masterBtn.Text = Config.Enabled and "MASTER: ON" or "MASTER: OFF"
    masterBtn.BackgroundColor3 = Config.Enabled and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(45, 45, 55)
end)

makeSlider(aimPage, 34, "FOV RADIUS", 20, 400, 150, function(v)
    Config.FOVRadius = v
    FOVCircle.Radius = v
end)

local centerBtn = makeButton(aimPage, 76, "CIRCLE: CENTER")
centerBtn.BackgroundColor3 = Color3.fromRGB(60, 140, 80)
centerBtn.MouseButton1Click:Connect(function()
    Config.CircleCenter = not Config.CircleCenter
    centerBtn.Text = Config.CircleCenter and "CIRCLE: CENTER" or "CIRCLE: MOUSE"
    centerBtn.BackgroundColor3 = Config.CircleCenter and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(45, 45, 55)
end)

local partBtn = makeButton(aimPage, 106, "TARGET: HEAD")
local partIndex = 1
partBtn.MouseButton1Click:Connect(function()
    partIndex = partIndex % #PART_OPTIONS + 1
    Config.TargetPart = PART_OPTIONS[partIndex]
    partBtn.Text = "TARGET: " .. string.upper(Config.TargetPart)
end)

local snapBtn = makeButton(aimPage, 136, "SNAPLINE: ON")
snapBtn.BackgroundColor3 = Color3.fromRGB(60, 140, 80)
snapBtn.MouseButton1Click:Connect(function()
    Config.ShowSnapline = not Config.ShowSnapline
    snapBtn.Text = Config.ShowSnapline and "SNAPLINE: ON" or "SNAPLINE: OFF"
    snapBtn.BackgroundColor3 = Config.ShowSnapline and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(45, 45, 55)
end)

local teamBtn = makeButton(aimPage, 166, "TEAM CHECK: ON")
teamBtn.BackgroundColor3 = Color3.fromRGB(60, 140, 80)
teamBtn.MouseButton1Click:Connect(function()
    Config.TeamCheck = not Config.TeamCheck
    teamBtn.Text = Config.TeamCheck and "TEAM CHECK: ON" or "TEAM CHECK: OFF"
    teamBtn.BackgroundColor3 = Config.TeamCheck and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(45, 45, 55)
end)

local hbBtn = makeButton(aimPage, 196, "HITBOX: OFF")
hbBtn.MouseButton1Click:Connect(function()
    Config.HitboxExpand = not Config.HitboxExpand
    hbBtn.Text = Config.HitboxExpand and "HITBOX: ON" or "HITBOX: OFF"
    hbBtn.BackgroundColor3 = Config.HitboxExpand and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(45, 45, 55)
end)

makeSlider(aimPage, 228, "HITBOX SCALE", 1, 4, 2, function(v)
    Config.HitboxScale = v
end)

local stealthBtn = makeButton(aimPage, 270, "STEALTH: ON")
stealthBtn.BackgroundColor3 = Color3.fromRGB(60, 140, 80)
stealthBtn.MouseButton1Click:Connect(function()
    Config.StealthMode = not Config.StealthMode
    stealthBtn.Text = Config.StealthMode and "STEALTH: ON" or "STEALTH: OFF"
    stealthBtn.BackgroundColor3 = Config.StealthMode and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(45, 45, 55)
end)

-- ========== ESP PAGE ==========
local espBtn = makeButton(espPage, 0, "ESP: ON")
espBtn.BackgroundColor3 = Color3.fromRGB(60, 140, 80)
espBtn.MouseButton1Click:Connect(function()
    Config.ESP = not Config.ESP
    espBtn.Text = Config.ESP and "ESP: ON" or "ESP: OFF"
    espBtn.BackgroundColor3 = Config.ESP and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(45, 45, 55)
end)

local espBoxBtn = makeButton(espPage, 32, "ESP BOX: ON")
espBoxBtn.BackgroundColor3 = Color3.fromRGB(60, 140, 80)
espBoxBtn.MouseButton1Click:Connect(function()
    Config.ESPBox = not Config.ESPBox
    espBoxBtn.Text = Config.ESPBox and "ESP BOX: ON" or "ESP BOX: OFF"
    espBoxBtn.BackgroundColor3 = Config.ESPBox and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(45, 45, 55)
end)

local espNameBtn = makeButton(espPage, 64, "ESP NAME: ON")
espNameBtn.BackgroundColor3 = Color3.fromRGB(60, 140, 80)
espNameBtn.MouseButton1Click:Connect(function()
    Config.ESPName = not Config.ESPName
    espNameBtn.Text = Config.ESPName and "ESP NAME: ON" or "ESP NAME: OFF"
    espNameBtn.BackgroundColor3 = Config.ESPName and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(45, 45, 55)
end)

local espHealthBtn = makeButton(espPage, 96, "ESP HEALTH: ON")
espHealthBtn.BackgroundColor3 = Color3.fromRGB(60, 140, 80)
espHealthBtn.MouseButton1Click:Connect(function()
    Config.ESPHealth = not Config.ESPHealth
    espHealthBtn.Text = Config.ESPHealth and "ESP HEALTH: ON" or "ESP HEALTH: OFF"
    espHealthBtn.BackgroundColor3 = Config.ESPHealth and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(45, 45, 55)
end)

local espDistBtn = makeButton(espPage, 128, "ESP DISTANCE: ON")
espDistBtn.BackgroundColor3 = Color3.fromRGB(60, 140, 80)
espDistBtn.MouseButton1Click:Connect(function()
    Config.ESPDistance = not Config.ESPDistance
    espDistBtn.Text = Config.ESPDistance and "ESP DISTANCE: ON" or "ESP DISTANCE: OFF"
    espDistBtn.BackgroundColor3 = Config.ESPDistance and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(45, 45, 55)
end)

local espTracerBtn = makeButton(espPage, 160, "TRACER: ON")
espTracerBtn.BackgroundColor3 = Color3.fromRGB(60, 140, 80)
espTracerBtn.MouseButton1Click:Connect(function()
    Config.ESPTracer = not Config.ESPTracer
    espTracerBtn.Text = Config.ESPTracer and "TRACER: ON" or "TRACER: OFF"
    espTracerBtn.BackgroundColor3 = Config.ESPTracer and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(45, 45, 55)
end)

-- ========== STEALTH ==========
local RewriteTimes = {}
local function canRewrite()
    if not Config.StealthMode then return true end
    local now = os.clock()
    local count = 0
    for i = #RewriteTimes, 1, -1 do
        if now - RewriteTimes[i] < 1 then
            count = count + 1
        else
            table.remove(RewriteTimes, i)
        end
    end
    if count >= Config.MaxRewritesPerSec then return false end
    table.insert(RewriteTimes, now)
    return true
end

local function jitterDir(dir)
    if not Config.StealthMode or Config.JitterDegrees <= 0 then return dir end
    local jitter = math.rad(Config.JitterDegrees)
    local offset = Vector3.new(
        (math.random() - 0.5) * jitter,
        (math.random() - 0.5) * jitter,
        (math.random() - 0.5) * jitter
    )
    return (dir + offset).Unit
end

-- ========== HITBOX ==========
local OrigSize = {}
local function applyHitbox()
    if not Config.HitboxExpand then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LocalPlayer then continue end
        if Config.TeamCheck and p.Team == LocalPlayer.Team then continue end
        local char = p.Character
        if not char then continue end
        for _, partName in ipairs(Config.HitboxParts) do
            local part = char:FindFirstChild(partName)
            if part and part:IsA("BasePart") then
                if not OrigSize[part] then OrigSize[part] = part.Size end
                part.Size = OrigSize[part] * Config.HitboxScale
            end
        end
    end
end

local function restoreHitbox()
    for part, size in pairs(OrigSize) do
        if part and part.Parent then part.Size = size end
    end
    OrigSize = {}
end

-- ========== TARGET ==========
local function getCircleCenter()
    if Config.CircleCenter then
        local vp = Camera.ViewportSize
        return Vector2.new(vp.X / 2, vp.Y / 2)
    else
        return UserInputService:GetMouseLocation()
    end
end

local function getClosest()
    local best, bestDist = nil, math.huge
    local center = getCircleCenter()
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LocalPlayer then continue end
        if Config.TeamCheck and p.Team == LocalPlayer.Team then continue end
        local char = p.Character
        if not char then continue end
        local part = char:FindFirstChild(Config.TargetPart)
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not part or not hum or hum.Health <= 0 then continue end
        local sp, onScreen = Camera:WorldToViewportPoint(part.Position)
        if not onScreen then continue end
        local dist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
        if dist <= Config.FOVRadius and dist < bestDist then
            best = part
            bestDist = dist
        end
    end
    return best
end

-- ========== ESP ==========
local function getESPData(player)
    local data = ESP_CACHE[player]
    if not data then
        data = {
            Box = Drawing.new("Square"),
            Name = Drawing.new("Text"),
            HealthBar = Drawing.new("Line"),
            HealthBarBg = Drawing.new("Line"),
            Distance = Drawing.new("Text"),
            Tracer = Drawing.new("Line"),
        }
        data.Box.Thickness = 1
        data.Box.Filled = false
        data.Box.Transparency = 1
        data.Name.Size = 13
        data.Name.Center = true
        data.Name.Outline = true
        data.Name.OutlineColor = Color3.fromRGB(0, 0, 0)
        data.HealthBar.Thickness = 2
        data.HealthBarBg.Thickness = 2
        data.HealthBarBg.Color = Color3.fromRGB(30, 30, 30)
        data.Distance.Size = 12
        data.Distance.Center = true
        data.Distance.Outline = true
        data.Distance.OutlineColor = Color3.fromRGB(0, 0, 0)
        data.Tracer.Thickness = 1
        ESP_CACHE[player] = data
    end
    return data
end

local function updateESP()
    for player, data in pairs(ESP_CACHE) do
        if not Config.ESP or player == LocalPlayer or not player.Character then
            data.Box.Visible = false
            data.Name.Visible = false
            data.HealthBar.Visible = false
            data.HealthBarBg.Visible = false
            data.Distance.Visible = false
            data.Tracer.Visible = false
            continue
        end

        local char = player.Character
        local head = char:FindFirstChild("Head")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not head or not hrp or not hum or hum.Health <= 0 then
            data.Box.Visible = false
            data.Name.Visible = false
            data.HealthBar.Visible = false
            data.HealthBarBg.Visible = false
            data.Distance.Visible = false
            data.Tracer.Visible = false
            continue
        end

        local headPos, headOn = Camera:WorldToViewportPoint(head.Position)
        local rootPos = hrp.Position
        local top = Camera:WorldToViewportPoint(rootPos + Vector3.new(0, 3.5, 0))
        local bottom = Camera:WorldToViewportPoint(rootPos - Vector3.new(0, 3.5, 0))

        if not headOn or not top or not bottom then
            data.Box.Visible = false
            data.Name.Visible = false
            data.HealthBar.Visible = false
            data.HealthBarBg.Visible = false
            data.Distance.Visible = false
            data.Tracer.Visible = false
            continue
        end

        local height = math.abs(bottom.Y - top.Y)
        local width = height / 2
        local x = top.X - width / 2
        local y = top.Y

        if Config.ESPBox then
            data.Box.Visible = true
            data.Box.Size = Vector2.new(width, height)
            data.Box.Position = Vector2.new(x, y)
            data.Box.Color = Config.ESPColor
        else
            data.Box.Visible = false
        end

        if Config.ESPName then
            data.Name.Visible = true
            data.Name.Text = player.Name
            data.Name.Color = Color3.fromRGB(255, 255, 255)
            data.Name.Position = Vector2.new(x + width / 2, y - 16)
        else
            data.Name.Visible = false
        end

        if Config.ESPHealth then
            local hp = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
            data.HealthBarBg.Visible = true
            data.HealthBarBg.From = Vector2.new(x - 4, y)
            data.HealthBarBg.To = Vector2.new(x - 4, y + height)
            data.HealthBar.Visible = true
            data.HealthBar.From = Vector2.new(x - 4, y + height * (1 - hp))
            data.HealthBar.To = Vector2.new(x - 4, y + height)
            data.HealthBar.Color = Color3.fromRGB(80, 220, 100)
        else
            data.HealthBar.Visible = false
            data.HealthBarBg.Visible = false
        end

        if Config.ESPDistance then
            local localRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local dist = localRoot and (rootPos - localRoot.Position).Magnitude or 0
            data.Distance.Visible = true
            data.Distance.Text = string.format("[%d]", math.floor(dist))
            data.Distance.Color = Color3.fromRGB(255, 255, 255)
            data.Distance.Position = Vector2.new(x + width / 2, y + height + 2)
        else
            data.Distance.Visible = false
        end

        if Config.ESPTracer then
            local vp = Camera.ViewportSize
            data.Tracer.Visible = true
            data.Tracer.From = Vector2.new(vp.X / 2, vp.Y)
            data.Tracer.To = Vector2.new(headPos.X, headPos.Y)
            data.Tracer.Color = Config.ESPColor
        else
            data.Tracer.Visible = false
        end
    end
end

-- ========== HOOK ==========
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    local args = {...}
    if not checkcaller() and Config.Enabled then
        local caller = getcallingscript()
        if caller and caller.Name == "RealismClient" then
            return oldNamecall(self, ...)
        end
        if method == "Raycast" or method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" then
            if math.random(1, 100) <= Config.HitChance and canRewrite() then
                local target = getClosest()
                if target then
                    local origin = Camera.CFrame.Position
                    local rawDir = (target.Position - origin).Unit * 1000
                    local dir = jitterDir(rawDir)
                    if method == "Raycast" then
                        args[1] = Ray.new(origin, dir)
                    else
                        args[1] = origin
                        args[2] = dir
                    end
                end
            end
        end
    end
    return oldNamecall(self, unpack(args))
end)

RunService.RenderStepped:Connect(function()
    local center = getCircleCenter()
    FOVCircle.Position = center
    FOVCircle.Radius = Config.FOVRadius
    FOVCircle.Visible = Config.Enabled and Config.ShowCircle

    if Config.HitboxExpand then
        applyHitbox()
    else
        restoreHitbox()
    end

    local target = getClosest()
    if Config.Enabled and Config.ShowSnapline and target then
        local sp, onScreen = Camera:WorldToViewportPoint(target.Position)
        if onScreen then
            local vp = Camera.ViewportSize
            local fromPos = Config.SnaplineFromBottom and Vector2.new(vp.X / 2, vp.Y) or center
            Snapline.From = fromPos
            Snapline.To = Vector2.new(sp.X, sp.Y)
            Snapline.Visible = true
        else
            Snapline.Visible = false
        end
    else
        Snapline.Visible = false
    end

    updateESP()
end)

Players.PlayerRemoving:Connect(function(player)
    local data = ESP_CACHE[player]
    if data then
        for _, d in pairs(data) do
            pcall(function() d:Remove() end)
        end
        ESP_CACHE[player] = nil
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    if Config.Enabled then
        FOVCircle.Visible = true
    end
end)

LocalPlayer.AncestryChanged:Connect(function()
    restoreHitbox()
end)
