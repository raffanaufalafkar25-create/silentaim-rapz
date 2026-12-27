-- rapz store v8 — screen-space esp + aim force fix
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Config = {
    Enabled = false,
    FOVRadius = 150,
    TargetPart = "Head",
    TeamCheck = true,
    HitboxExpand = false,
    HitboxScale = 2.0,
    HitboxParts = {"Head", "Torso", "UpperTorso", "LowerTorso", "HumanoidRootPart"},
    ESP = true,
    ESPBox = true,
    ESPName = true,
    ESPHealth = true,
    ESPDistance = true,
    ESPColor = Color3.fromRGB(255, 80, 80),
}

local PART_OPTIONS = {"Head", "Torso", "UpperTorso", "LowerTorso", "HumanoidRootPart"}
local ESP_CACHE = {}

-- ========== GUI ==========
if _G.RapzGui and _G.RapzGui.Parent then _G.RapzGui:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "RapzStoreGui"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
_G.RapzGui = gui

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

local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    main.Size = minimized and UDim2.new(0, 260, 0, 38) or UDim2.new(0, 260, 0, 420)
    tabBar.Visible = not minimized
    pages.Visible = not minimized
    minBtn.Text = minimized and "+" or "-"
end)

-- ========== FOV CIRCLE (CURSOR) ==========
local fovFrame = Instance.new("Frame")
fovFrame.Size = UDim2.new(0, Config.FOVRadius * 2, 0, Config.FOVRadius * 2)
fovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
fovFrame.BackgroundTransparency = 1
fovFrame.BorderSizePixel = 0
fovFrame.Visible = false
fovFrame.ZIndex = 2
fovFrame.Parent = gui
local fovCorner = Instance.new("UICorner")
fovCorner.CornerRadius = UDim.new(1, 0)
fovCorner.Parent = fovFrame
local fovStroke = Instance.new("UIStroke")
fovStroke.Color = Color3.fromRGB(255, 60, 60)
fovStroke.Thickness = 1.5
fovStroke.Parent = fovFrame

-- ========== AIM PAGE ==========
local masterBtn = makeButton(aimPage, 0, "MASTER: OFF")
masterBtn.MouseButton1Click:Connect(function()
    Config.Enabled = not Config.Enabled
    masterBtn.Text = Config.Enabled and "MASTER: ON" or "MASTER: OFF"
    masterBtn.BackgroundColor3 = Config.Enabled and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(45, 45, 55)
end)

makeSlider(aimPage, 34, "FOV RADIUS", 20, 400, 150, function(v)
    Config.FOVRadius = v
    fovFrame.Size = UDim2.new(0, v * 2, 0, v * 2)
end)

local partBtn = makeButton(aimPage, 76, "TARGET: HEAD")
local partIndex = 1
partBtn.MouseButton1Click:Connect(function()
    partIndex = partIndex % #PART_OPTIONS + 1
    Config.TargetPart = PART_OPTIONS[partIndex]
    partBtn.Text = "TARGET: " .. string.upper(Config.TargetPart)
end)

local teamBtn = makeButton(aimPage, 106, "TEAM CHECK: ON")
teamBtn.BackgroundColor3 = Color3.fromRGB(60, 140, 80)
teamBtn.MouseButton1Click:Connect(function()
    Config.TeamCheck = not Config.TeamCheck
    teamBtn.Text = Config.TeamCheck and "TEAM CHECK: ON" or "TEAM CHECK: OFF"
    teamBtn.BackgroundColor3 = Config.TeamCheck and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(45, 45, 55)
end)

local hbBtn = makeButton(aimPage, 136, "HITBOX: OFF")
hbBtn.MouseButton1Click:Connect(function()
    Config.HitboxExpand = not Config.HitboxExpand
    hbBtn.Text = Config.HitboxExpand and "HITBOX: ON" or "HITBOX: OFF"
    hbBtn.BackgroundColor3 = Config.HitboxExpand and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(45, 45, 55)
end)

makeSlider(aimPage, 166, "HITBOX SCALE", 1, 4, 2, function(v)
    Config.HitboxScale = v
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

-- ========== ESP SCREEN-SPACE (FORCE RENDER) ==========
local espGui = Instance.new("ScreenGui")
espGui.Name = "RapzEspGui"
espGui.ResetOnSpawn = false
espGui.IgnoreGuiInset = true
espGui.DisplayOrder = 998
espGui.Parent = gui

local function createESP(player)
    if ESP_CACHE[player] then return ESP_CACHE[player] end
    local d = {}
    d.Box = Instance.new("Frame")
    d.Box.BackgroundTransparency = 1
    d.Box.BorderSizePixel = 0
    d.Box.Visible = false
    d.Box.Parent = espGui
    local bs = Instance.new("UIStroke")
    bs.Color = Config.ESPColor
    bs.Thickness = 1.5
    bs.Parent = d.Box

    d.Name = Instance.new("TextLabel")
    d.Name.BackgroundTransparency = 1
    d.Name.Text = player.Name
    d.Name.TextColor3 = Color3.fromRGB(255, 255, 255)
    d.Name.TextStrokeTransparency = 0
    d.Name.Font = Enum.Font.GothamBold
    d.Name.TextSize = 12
    d.Name.Visible = false
    d.Name.Parent = espGui

    d.HpBg = Instance.new("Frame")
    d.HpBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    d.HpBg.BorderSizePixel = 0
    d.HpBg.Visible = false
    d.HpBg.Parent = espGui

    d.HpFill = Instance.new("Frame")
    d.HpFill.BackgroundColor3 = Color3.fromRGB(80, 220, 100)
    d.HpFill.BorderSizePixel = 0
    d.HpFill.Size = UDim2.new(1, 0, 1, 0)
    d.HpFill.Parent = d.HpBg

    d.Dist = Instance.new("TextLabel")
    d.Dist.BackgroundTransparency = 1
    d.Dist.TextColor3 = Color3.fromRGB(230, 230, 230)
    d.Dist.TextStrokeTransparency = 0
    d.Dist.Font = Enum.Font.Gotham
    d.Dist.TextSize = 11
    d.Dist.Visible = false
    d.Dist.Parent = espGui

    ESP_CACHE[player] = d
    return d
end

local function hideESP(d)
    d.Box.Visible = false
    d.Name.Visible = false
    d.HpBg.Visible = false
    d.Dist.Visible = false
end

local function updateESP()
    if not Config.ESP then
        for _, d in pairs(ESP_CACHE) do hideESP(d) end
        return
    end

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then createESP(p) end
    end

    for player, d in pairs(ESP_CACHE) do
        if player == LocalPlayer or not player.Character then
            hideESP(d)
            continue
        end
        local char = player.Character
        local head = char:FindFirstChild("Head")
        local hrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not head or not hrp or not hum or hum.Health <= 0 then
            hideESP(d)
            continue
        end

        local headPos, headOn = Camera:WorldToViewportPoint(head.Position)
        local rootPos = hrp.Position
        local top, topOn = Camera:WorldToViewportPoint(rootPos + Vector3.new(0, 3.0, 0))
        local bottom, botOn = Camera:WorldToViewportPoint(rootPos - Vector3.new(0, 3.0, 0))
        if not headOn or not topOn or not botOn then
            hideESP(d)
            continue
        end

        local height = math.abs(bottom.Y - top.Y)
        local width = height / 2
        local x = top.X - width / 2
        local y = top.Y

        if Config.ESPBox then
            d.Box.Visible = true
            d.Box.Position = UDim2.new(0, x, 0, y)
            d.Box.Size = UDim2.new(0, width, 0, height)
        else
            d.Box.Visible = false
        end

        if Config.ESPName then
            d.Name.Visible = true
            d.Name.Text = player.Name
            d.Name.Position = UDim2.new(0, x - 20, 0, y - 18)
            d.Name.Size = UDim2.new(0, width + 40, 0, 16)
            d.Name.TextXAlignment = Enum.TextXAlignment.Center
        else
            d.Name.Visible = false
        end

        if Config.ESPHealth then
            local hp = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
            d.HpBg.Visible = true
            d.HpBg.Position = UDim2.new(0, x - 6, 0, y)
            d.HpBg.Size = UDim2.new(0, 3, 0, height)
            d.HpFill.Size = UDim2.new(1, 0, hp, 0)
            d.HpFill.Position = UDim2.new(0, 0, 1 - hp, 0)
        else
            d.HpBg.Visible = false
        end

        if Config.ESPDistance then
            local localRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local dist = localRoot and (rootPos - localRoot.Position).Magnitude or 0
            d.Dist.Visible = true
            d.Dist.Text = string.format("[%d]", math.floor(dist))
            d.Dist.Position = UDim2.new(0, x - 20, 0, y + height + 1)
            d.Dist.Size = UDim2.new(0, width + 40, 0, 14)
            d.Dist.TextXAlignment = Enum.TextXAlignment.Center
        else
            d.Dist.Visible = false
        end
    end
end

-- ========== TARGET & AIM ==========
local function getClosest()
    local best, bestDist = nil, math.huge
    local mousePos = UserInputService:GetMouseLocation()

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
        local dist = (Vector2.new(sp.X, sp.Y) - mousePos).Magnitude
        if dist <= Config.FOVRadius and dist < bestDist then
            best = part
            bestDist = dist
        end
    end
    return best
end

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
            local target = getClosest()
            if target then
                local origin = Camera.CFrame.Position
                local dir = (target.Position - origin).Unit * 1000
                if method == "Raycast" then
                    args[1] = Ray.new(origin, dir)
                else
                    args[1] = origin
                    args[2] = dir
                end
            end
        end
    end
    return oldNamecall(self, unpack(args))
end)

-- ========== LOOP ==========
RunService.RenderStepped:Connect(function()
    local mousePos = UserInputService:GetMouseLocation()
    fovFrame.Position = UDim2.new(0, mousePos.X, 0, mousePos.Y)
    fovFrame.Visible = Config.Enabled

    if Config.HitboxExpand then applyHitbox() else restoreHitbox() end
    updateESP()
end)

Players.PlayerRemoving:Connect(function(player)
    local d = ESP_CACHE[player]
    if d then
        for _, obj in pairs(d) do
            if typeof(obj) == "Instance" then obj:Destroy() end
        end
        ESP_CACHE[player] = nil
    end
end)

-- force initial populate
task.spawn(function()
    task.wait(1)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then createESP(p) end
    end
end)
