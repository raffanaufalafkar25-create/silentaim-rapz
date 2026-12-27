-- silentaim.lua
-- south bronx silent aim v4 — loadstring + game:HttpGet ready
-- executor: any level-8 (Synapse, Krnl, Fluxus, Delta, Solara)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Config = {
    Enabled = false,
    FOVRadius = 150,
    TargetPart = "Head",
    ShowCircle = true,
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
}

local PART_OPTIONS = {"Head", "Torso", "UpperTorso", "LowerTorso", "HumanoidRootPart"}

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

local gui = Instance.new("ScreenGui")
gui.Name = "SilentGui"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 230, 0, 340)
frame.Position = UDim2.new(0, 20, 0, 20)
frame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
frame.BackgroundTransparency = 0.08
frame.BorderSizePixel = 0
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -12, 0, 22)
title.Position = UDim2.new(0, 6, 0, 4)
title.BackgroundTransparency = 1
title.Text = "silent aim"
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextColor3 = Color3.fromRGB(235, 235, 235)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local function makeButton(parent, y, text)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -12, 0, 26)
    btn.Position = UDim2.new(0, 6, 0, y)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Parent = parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 5)
    c.Parent = btn
    return btn
end

local function makeLabel(parent, y, text, size)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 100, 0, 18)
    lbl.Position = UDim2.new(0, 6, 0, y)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = size or 11
    lbl.TextColor3 = Color3.fromRGB(150, 150, 150)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = parent
    return lbl
end

local toggleBtn = makeButton(frame, 28, "OFF")
toggleBtn.MouseButton1Click:Connect(function()
    Config.Enabled = not Config.Enabled
    toggleBtn.Text = Config.Enabled and "ON" or "OFF"
    toggleBtn.BackgroundColor3 = Config.Enabled and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(50, 50, 60)
end)

local fovLabel = makeLabel(frame, 60, "FOV: 150", 12)
local slider = Instance.new("TextButton")
slider.Size = UDim2.new(1, -12, 0, 16)
slider.Position = UDim2.new(0, 6, 0, 82)
slider.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
slider.BorderSizePixel = 0
slider.Text = ""
slider.AutoButtonColor = false
slider.Parent = frame
local sCorner = Instance.new("UICorner")
sCorner.CornerRadius = UDim.new(0, 4)
sCorner.Parent = slider
local fill = Instance.new("Frame")
fill.Size = UDim2.new(0.5, 0, 1, 0)
fill.BackgroundColor3 = Color3.fromRGB(90, 160, 110)
fill.BorderSizePixel = 0
fill.Parent = slider
local fCorner = Instance.new("UICorner")
fCorner.CornerRadius = UDim.new(0, 4)
fCorner.Parent = fill

local dragging = false
slider.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local rel = (input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X
        rel = math.clamp(rel, 0, 1)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        Config.FOVRadius = math.floor(50 + rel * 250)
        fovLabel.Text = "FOV: " .. Config.FOVRadius
        FOVCircle.Radius = Config.FOVRadius
    end
end)

makeLabel(frame, 104, "TARGET")
local partBtn = makeButton(frame, 122, "Head")
local partIndex = 1
partBtn.MouseButton1Click:Connect(function()
    partIndex = partIndex % #PART_OPTIONS + 1
    Config.TargetPart = PART_OPTIONS[partIndex]
    partBtn.Text = Config.TargetPart
end)

makeLabel(frame, 154, "SNAPLINE")
local snapBtn = makeButton(frame, 172, "ON")
snapBtn.BackgroundColor3 = Color3.fromRGB(60, 140, 80)
snapBtn.MouseButton1Click:Connect(function()
    Config.ShowSnapline = not Config.ShowSnapline
    snapBtn.Text = Config.ShowSnapline and "ON" or "OFF"
    snapBtn.BackgroundColor3 = Config.ShowSnapline and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(50, 50, 60)
end)

makeLabel(frame, 204, "TEAM CHECK")
local teamBtn = makeButton(frame, 222, "ON")
teamBtn.BackgroundColor3 = Color3.fromRGB(60, 140, 80)
teamBtn.MouseButton1Click:Connect(function()
    Config.TeamCheck = not Config.TeamCheck
    teamBtn.Text = Config.TeamCheck and "ON" or "OFF"
    teamBtn.BackgroundColor3 = Config.TeamCheck and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(50, 50, 60)
end)

makeLabel(frame, 254, "HITBOX EXPAND")
local hbBtn = makeButton(frame, 272, "OFF")
hbBtn.MouseButton1Click:Connect(function()
    Config.HitboxExpand = not Config.HitboxExpand
    hbBtn.Text = Config.HitboxExpand and "ON" or "OFF"
    hbBtn.BackgroundColor3 = Config.HitboxExpand and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(50, 50, 60)
end)

makeLabel(frame, 304, "STEALTH")
local stealthBtn = makeButton(frame, 322, "ON")
stealthBtn.BackgroundColor3 = Color3.fromRGB(60, 140, 80)
stealthBtn.MouseButton1Click:Connect(function()
    Config.StealthMode = not Config.StealthMode
    stealthBtn.Text = Config.StealthMode and "ON" or "OFF"
    stealthBtn.BackgroundColor3 = Config.StealthMode and Color3.fromRGB(60, 140, 80) or Color3.fromRGB(50, 50, 60)
end)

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
                if not OrigSize[part] then
                    OrigSize[part] = part.Size
                end
                part.Size = OrigSize[part] * Config.HitboxScale
            end
        end
    end
end

local function restoreHitbox()
    for part, size in pairs(OrigSize) do
        if part and part.Parent then
            part.Size = size
        end
    end
    OrigSize = {}
end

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
    local mousePos = UserInputService:GetMouseLocation()
    FOVCircle.Position = mousePos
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
            local fromPos = Config.SnaplineFromBottom
                and Vector2.new(vp.X / 2, vp.Y)
                or mousePos
            Snapline.From = fromPos
            Snapline.To = Vector2.new(sp.X, sp.Y)
            Snapline.Visible = true
        else
            Snapline.Visible = false
        end
    else
        Snapline.Visible = false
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
