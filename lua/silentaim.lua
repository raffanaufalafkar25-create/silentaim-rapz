-- rapz aimbot + esp — galaxy gui + tombol R
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local Cam = workspace.CurrentCamera

if _G.RG then pcall(function() _G.RG:Destroy() end) end

local sg = Instance.new("ScreenGui")
sg.Name = "RapzGalaxyAim"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 999
sg.Parent = LP:WaitForChild("PlayerGui")
_G.RG = sg

local cfg = {
    aim = true,
    esp = true,
    silent = true,
    teamCheck = false,
    fov = 150,
    smooth = 0.35,
    col = Color3.fromRGB(255, 80, 80),
}

local saved = {}
local espStore = {}

-- ===== FOV CIRCLE (Drawing) =====
local fovCircle = Drawing.new("Circle")
fovCircle.Radius = cfg.fov
fovCircle.Color = cfg.col
fovCircle.Thickness = 2
fovCircle.Filled = false
fovCircle.Transparency = 1
fovCircle.Visible = true

-- ===== FLOATING BUTTON R =====
local fab = Instance.new("TextButton")
fab.Size = UDim2.new(0, 46, 0, 46)
fab.Position = UDim2.new(0.92, 0, 0.55, 0)
fab.BackgroundColor3 = Color3.fromRGB(12, 8, 24)
fab.BorderSizePixel = 0
fab.Text = "R"
fab.Font = Enum.Font.GothamBlack
fab.TextSize = 22
fab.TextColor3 = Color3.fromRGB(200, 100, 255)
fab.Active = true
fab.Parent = sg
Instance.new("UICorner", fab).CornerRadius = UDim.new(1, 0)
local fabGrad = Instance.new("UIGradient")
fabGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 10, 60)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(12, 8, 24)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 10, 50)),
})
fabGrad.Parent = fab
local fabStroke = Instance.new("UIStroke")
fabStroke.Color = Color3.fromRGB(160, 60, 255)
fabStroke.Thickness = 2
fabStroke.Parent = fab

-- ===== MAIN PANEL GALAXY =====
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 340, 0, 270)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.new(0.5, 0, 0.5, 0)
panel.BackgroundColor3 = Color3.fromRGB(10, 8, 20)
panel.BorderSizePixel = 0
panel.Visible = false
panel.Active = true
panel.Parent = sg
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)
local pGrad = Instance.new("UIGradient")
pGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 10, 45)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 5, 25)),
})
pGrad.Rotation = 45
pGrad.Parent = panel
local pStroke = Instance.new("UIStroke")
pStroke.Color = Color3.fromRGB(180, 60, 255)
pStroke.Thickness = 2
pStroke.Transparency = 0.2
pStroke.Parent = panel

local hdr = Instance.new("Frame")
hdr.Size = UDim2.new(1, -20, 0, 46)
hdr.Position = UDim2.new(0, 10, 0, 8)
hdr.BackgroundTransparency = 1
hdr.Active = true
hdr.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -80, 0, 24)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Rapz Aimbot"
title.Font = Enum.Font.GothamBlack
title.TextSize = 18
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = hdr
local titleGrad = Instance.new("UIGradient")
titleGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(220, 120, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 180, 255)),
})
titleGrad.Parent = title

local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(0, 100, 0, 14)
sub.Position = UDim2.new(0, 0, 0, 24)
sub.BackgroundColor3 = Color3.fromRGB(30, 15, 60)
sub.BorderSizePixel = 0
sub.Text = "GALAXY EDITION"
sub.Font = Enum.Font.GothamBold
sub.TextSize = 8
sub.TextColor3 = Color3.fromRGB(180, 130, 255)
sub.Parent = hdr
Instance.new("UICorner", sub).CornerRadius = UDim.new(0, 4)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 26, 0, 26)
closeBtn.Position = UDim2.new(1, -30, 0, 0)
closeBtn.BackgroundColor3 = Color3.fromRGB(30, 15, 55)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "X"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.TextColor3 = Color3.fromRGB(255, 100, 150)
closeBtn.Active = true
closeBtn.Parent = hdr
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

local drag, start, startPos = false, nil, nil
hdr.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        drag = true
        start = i.Position
        startPos = panel.Position
        panel.AnchorPoint = Vector2.new(0, 0)
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
end)
UIS.InputChanged:Connect(function(i)
    if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - start
        panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)

local secLbl = Instance.new("TextLabel")
secLbl.Size = UDim2.new(1, -24, 0, 18)
secLbl.Position = UDim2.new(0, 12, 0, 62)
secLbl.BackgroundTransparency = 1
secLbl.Text = "CONTROL PANEL"
secLbl.Font = Enum.Font.GothamBold
secLbl.TextSize = 10
secLbl.TextColor3 = Color3.fromRGB(200, 100, 255)
secLbl.TextXAlignment = Enum.TextXAlignment.Left
secLbl.Parent = panel

local function mkRow(y, name, desc, key)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -24, 0, 40)
    row.Position = UDim2.new(0, 12, 0, y)
    row.BackgroundColor3 = Color3.fromRGB(18, 12, 35)
    row.BorderSizePixel = 0
    row.Parent = panel
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
    local rowStroke = Instance.new("UIStroke")
    rowStroke.Color = Color3.fromRGB(80, 40, 140)
    rowStroke.Thickness = 1
    rowStroke.Transparency = 0.5
    rowStroke.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.7, 0, 0, 18)
    lbl.Position = UDim2.new(0, 10, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.TextColor3 = Color3.fromRGB(240, 240, 255)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local descLbl = Instance.new("TextLabel")
    descLbl.Size = UDim2.new(0.7, 0, 0, 14)
    descLbl.Position = UDim2.new(0, 10, 0, 22)
    descLbl.BackgroundTransparency = 1
    descLbl.Text = desc
    descLbl.Font = Enum.Font.Gotham
    descLbl.TextSize = 9
    descLbl.TextColor3 = Color3.fromRGB(140, 120, 180)
    descLbl.TextXAlignment = Enum.TextXAlignment.Left
    descLbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 58, 0, 24)
    btn.Position = UDim2.new(1, -68, 0.5, -12)
    btn.BackgroundColor3 = cfg[key] and Color3.fromRGB(120, 40, 200) or Color3.fromRGB(30, 20, 55)
    btn.BorderSizePixel = 0
    btn.Text = cfg[key] and "ON" or "OFF"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 9
    btn.TextColor3 = cfg[key] and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 180, 220)
    btn.Active = true
    btn.Parent = row
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)

    btn.MouseButton1Click:Connect(function()
        cfg[key] = not cfg[key]
        btn.Text = cfg[key] and "ON" or "OFF"
        btn.BackgroundColor3 = cfg[key] and Color3.fromRGB(120, 40, 200) or Color3.fromRGB(30, 20, 55)
        btn.TextColor3 = cfg[key] and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 180, 220)
    end)
end

mkRow(84, "Aimbot", "Status: camera lock on target", "aim")
mkRow(130, "ESP", "Status: box, name, health, dist", "esp")
mkRow(176, "Silent Aim", "Status: raycast redirect", "silent")
mkRow(222, "Team Check", "Status: skip same team", "teamCheck")

local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, -24, 0, 16)
footer.Position = UDim2.new(0, 12, 0, 250)
footer.BackgroundTransparency = 1
footer.Text = "RAPZ AIMBOT — GALAXY EDITION"
footer.Font = Enum.Font.GothamBold
footer.TextSize = 8
footer.TextColor3 = Color3.fromRGB(180, 60, 220)
footer.TextXAlignment = Enum.TextXAlignment.Left
footer.Parent = panel

fab.MouseButton1Click:Connect(function()
    panel.Visible = not panel.Visible
end)
closeBtn.MouseButton1Click:Connect(function()
    panel.Visible = false
end)

-- ===== ESP STORE (Drawing) =====
local function getStore(plr)
    if espStore[plr] then return espStore[plr] end
    local ok, s = pcall(function()
        local t = {}
        t.box = Drawing.new("Square")
        t.box.Thickness = 1.5
        t.box.Filled = false
        t.box.Transparency = 1
        t.box.Color = cfg.col
        t.name = Drawing.new("Text")
        t.name.Size = 13
        t.name.Center = true
        t.name.Outline = true
        t.name.OutlineColor = Color3.fromRGB(0, 0, 0)
        t.name.Color = Color3.fromRGB(255, 255, 255)
        t.hpBg = Drawing.new("Line")
        t.hpBg.Thickness = 3
        t.hpBg.Color = Color3.fromRGB(15, 15, 15)
        t.hp = Drawing.new("Line")
        t.hp.Thickness = 2
        t.hp.Color = Color3.fromRGB(80, 220, 100)
        t.dist = Drawing.new("Text")
        t.dist.Size = 11
        t.dist.Center = true
        t.dist.Outline = true
        t.dist.OutlineColor = Color3.fromRGB(0, 0, 0)
        t.dist.Color = Color3.fromRGB(240, 240, 240)
        t.tracer = Drawing.new("Line")
        t.tracer.Thickness = 1
        t.tracer.Color = cfg.col
        return t
    end)
    if not ok or not s then return nil end
    espStore[plr] = s
    return s
end

local function hide(s)
    if not s then return end
    for _, k in ipairs({"box","name","hpBg","hp","dist","tracer"}) do
        if s[k] then s[k].Visible = false end
    end
end

local function updateESP()
    if not cfg.esp then
        for _, s in pairs(espStore) do hide(s) end
        return
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then getStore(plr) end
    end
    local vp = Cam.ViewportSize
    local bc = Vector2.new(vp.X / 2, vp.Y)
    for plr, s in pairs(espStore) do
        local ch = plr.Character
        local lroot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if plr == LP or not ch or not lroot then hide(s) continue end
        local hum = ch:FindFirstChildOfClass("Humanoid")
        local hrp = ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso") or ch:FindFirstChild("UpperTorso")
        local head = ch:FindFirstChild("Head")
        if not hum or not hrp or not head or hum.Health <= 0 then hide(s) continue end
        local hpos, hon = Cam:WorldToViewportPoint(head.Position)
        local top, ton = Cam:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3, 0))
        local bot, bon = Cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
        if not hon or not ton or not bon then hide(s) continue end
        local h = math.max(math.abs(bot.Y - top.Y), 24)
        local w = math.max(h / 2, 16)
        local x = top.X - w / 2
        local y = top.Y

        s.box.Visible = true
        s.box.Position = Vector2.new(x, y)
        s.box.Size = Vector2.new(w, h)

        s.name.Visible = true
        s.name.Text = plr.Name
        s.name.Position = Vector2.new(x + w / 2, y - 16)

        local hpR = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
        s.hpBg.Visible = true
        s.hpBg.From = Vector2.new(x - 6, y)
        s.hpBg.To = Vector2.new(x - 6, y + h)
        s.hp.Visible = true
        s.hp.From = Vector2.new(x - 6, y + h * (1 - hpR))
        s.hp.To = Vector2.new(x - 6, y + h)

        local dist = (hrp.Position - lroot.Position).Magnitude
        s.dist.Visible = true
        s.dist.Text = string.format("[%d]", math.floor(dist))
        s.dist.Position = Vector2.new(x + w / 2, y + h + 2)

        s.tracer.Visible = true
        s.tracer.From = bc
        s.tracer.To = Vector2.new(hpos.X, hpos.Y)
    end
end

-- TARGET
local function getTarget()
    local mp = UIS:GetMouseLocation()
    local best, bd = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LP then continue end
        if cfg.teamCheck and plr.Team == LP.Team then continue end
        local ch = plr.Character
        if not ch then continue end
        local hum = ch:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then continue end
        local part = ch:FindFirstChild("Head") or ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso")
        if not part then continue end
        local sp, on = Cam:WorldToViewportPoint(part.Position)
        if not on then continue end
        local d = (Vector2.new(sp.X, sp.Y) - mp).Magnitude
        if d <= cfg.fov and d < bd then
            best = part
            bd = d
        end
    end
    return best
end

-- SILENT AIM HOOK
if hookmetamethod then
    local oldNC
    oldNC = hookmetamethod(game, "__namecall", function(self, ...)
        local m = getnamecallmethod()
        local a = {...}
        if not checkcaller() and cfg.aim and cfg.silent then
            local ok, cs = pcall(getcallingscript)
            if ok and cs and cs.Name == "RealismClient" then
                return oldNC(self, ...)
            end
            if m == "Raycast" or m == "FindPartOnRay" or m == "FindPartOnRayWithIgnoreList" then
                local t = getTarget()
                if t then
                    local o = Cam.CFrame.Position
                    local dir = (t.Position - o).Unit * 1000
                    if m == "Raycast" then
                        a[1] = Ray.new(o, dir)
                    else
                        a[1] = o
                        a[2] = dir
                    end
                end
            end
        end
        return oldNC(self, unpack(a))
    end)
end

-- LOOP
RunService.RenderStepped:Connect(function()
    local mp = UIS:GetMouseLocation()
    fovCircle.Position = mp
    fovCircle.Radius = cfg.fov
    fovCircle.Visible = cfg.aim

    if cfg.aim and not cfg.silent then
        local target = getTarget()
        if target then
            local camPos = Cam.CFrame.Position
            local desired = CFrame.lookAt(camPos, target.Position)
            Cam.CFrame = Cam.CFrame:Lerp(desired, math.clamp(cfg.smooth, 0.05, 1))
        end
    end
    updateESP()
end)

Players.PlayerRemoving:Connect(function(plr)
    local s = espStore[plr]
    if s then
        for _, o in pairs(s) do pcall(function() o:Remove() end) end
        espStore[plr] = nil
    end
end)

print("[RAPZ AIMBOT + ESP] loaded — galaxy gui")
