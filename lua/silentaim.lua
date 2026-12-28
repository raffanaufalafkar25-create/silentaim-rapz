-- rapz galaxy gui — draggable FAB R + smooth panel animation
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LP = Players.LocalPlayer

if _G.RG then pcall(function() _G.RG:Destroy() end) end

local sg = Instance.new("ScreenGui")
sg.Name = "RapzGalaxy"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 999
sg.Parent = LP:WaitForChild("PlayerGui")
_G.RG = sg

local cfg = { force = false, nospread = false, noreload = false }

-- ===== FLOATING BUTTON R (draggable + smooth) =====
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
fab.AutoButtonColor = false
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

-- FAB drag vs click detection
local fabDragging = false
local fabStartPos, fabStartInput = nil, nil
local fabMoved = false
local DRAG_THRESHOLD = 6

fab.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        fabDragging = true
        fabMoved = false
        fabStartPos = fab.Position
        fabStartInput = i.Position
        -- visual feedback
        TweenService:Create(fab, TweenInfo.new(0.1), {Size = UDim2.new(0, 50, 0, 50)}):Play()
    end
end)

UIS.InputEnded:Connect(function(i)
    if fabDragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
        fabDragging = false
        TweenService:Create(fab, TweenInfo.new(0.15), {Size = UDim2.new(0, 46, 0, 46)}):Play()
    end
end)

UIS.InputChanged:Connect(function(i)
    if fabDragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - fabStartInput
        if math.abs(d.X) > DRAG_THRESHOLD or math.abs(d.Y) > DRAG_THRESHOLD then
            fabMoved = true
        end
        if fabMoved then
            local vp = workspace.CurrentCamera.ViewportSize
            local newX = math.clamp(fabStartPos.X.Offset + d.X, 0, vp.X - 46)
            local newY = math.clamp(fabStartPos.Y.Offset + d.Y, 0, vp.Y - 46)
            fab.Position = UDim2.new(0, newX, 0, newY)
        end
    end
end)

-- ===== MAIN PANEL =====
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 340, 0, 230)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.new(0.5, 0, 0.5, 0)
panel.BackgroundColor3 = Color3.fromRGB(10, 8, 20)
panel.BorderSizePixel = 0
panel.Visible = false
panel.Active = true
panel.ClipsDescendants = true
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

-- header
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
title.Text = "Rapz Script"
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

-- panel drag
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
    btn.BackgroundColor3 = Color3.fromRGB(30, 20, 55)
    btn.BorderSizePixel = 0
    btn.Text = "OFF"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 9
    btn.TextColor3 = Color3.fromRGB(180, 180, 220)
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

mkRow(84, "Force Auto", "Status: demo - no game input", "force")
mkRow(130, "No Reload", "Status: demo - visual only", "noreload")
mkRow(176, "No Spread", "Status: demo - visual only", "nospread")

local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, -24, 0, 16)
footer.Position = UDim2.new(0, 12, 0, 208)
footer.BackgroundTransparency = 1
footer.Text = "RAPZ SCRIPT — GALAXY EDITION"
footer.Font = Enum.Font.GothamBold
footer.TextSize = 8
footer.TextColor3 = Color3.fromRGB(180, 60, 220)
footer.TextXAlignment = Enum.TextXAlignment.Left
footer.Parent = panel

-- ===== SMOOTH PANEL TOGGLE =====
local panelOpen = false

local function openPanel()
    if panelOpen then return end
    panelOpen = true
    panel.Visible = true
    panel.Size = UDim2.new(0, 0, 0, 0)
    panel.BackgroundTransparency = 1
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.Position = UDim2.new(0.5, 0, 0.5, 0)

    local t1 = TweenService:Create(panel, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 340, 0, 230),
    })
    local t2 = TweenService:Create(panel, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        BackgroundTransparency = 0,
    })
    t1:Play()
    t2:Play()
end

local function closePanel()
    if not panelOpen then return end
    panelOpen = false
    local t1 = TweenService:Create(panel, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
        Size = UDim2.new(0, 0, 0, 0),
    })
    local t2 = TweenService:Create(panel, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        BackgroundTransparency = 1,
    })
    t1:Play()
    t2:Play()
    task.delay(0.26, function()
        panel.Visible = false
        panel.Size = UDim2.new(0, 340, 0, 230)
        panel.BackgroundTransparency = 0
    end)
end

-- FAB click (only if not dragged)
fab.MouseButton1Click:Connect(function()
    if not fabMoved then
        if panelOpen then closePanel() else openPanel() end
    end
    fabMoved = false
end)

closeBtn.MouseButton1Click:Connect(closePanel)

print("[RAPZ GALAXY] loaded — FAB draggable + smooth panel")
