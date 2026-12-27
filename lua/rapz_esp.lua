-- rapz_esp.lua — bagian 2/2 (drawing + esp + hook)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Config = _G.RapzConfig

local ESP_CACHE = {}
local hasDrawing = _G.RapzHasDrawing

if hasDrawing then
    if not _G.RapzFOVCircle then
        _G.RapzFOVCircle = Drawing.new("Circle")
    end
    local FOV = _G.RapzFOVCircle
    FOV.Color = Color3.fromRGB(255, 60, 60)
    FOV.Thickness = 1.5
    FOV.Filled = false
    FOV.Transparency = 1
    FOV.Radius = Config.FOVRadius
    FOV.Visible = false

    if not _G.RapzSnapline then
        _G.RapzSnapline = Drawing.new("Line")
    end
    local Snap = _G.RapzSnapline
    Snap.Color = Color3.fromRGB(255, 60, 60)
    Snap.Thickness = 1.5
    Snap.Transparency = 1
    Snap.Visible = false
end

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

local function createESP(player)
    if ESP_CACHE[player] or not hasDrawing then return ESP_CACHE[player] end
    local ok, d = pcall(function()
        local t = {}
        t.Box = Drawing.new("Square")
        t.Box.Thickness = 1
        t.Box.Filled = false
        t.Box.Transparency = 1
        t.Name = Drawing.new("Text")
        t.Name.Size = 13
        t.Name.Center = true
        t.Name.Outline = true
        t.Name.OutlineColor = Color3.fromRGB(0, 0, 0)
        t.HealthBar = Drawing.new("Line")
        t.HealthBar.Thickness = 2
        t.HealthBarBg = Drawing.new("Line")
        t.HealthBarBg.Thickness = 2
        t.HealthBarBg.Color = Color3.fromRGB(30, 30, 30)
        t.Distance = Drawing.new("Text")
        t.Distance.Size = 12
        t.Distance.Center = true
        t.Distance.Outline = true
        t.Distance.OutlineColor = Color3.fromRGB(0, 0, 0)
        t.Tracer = Drawing.new("Line")
        t.Tracer.Thickness = 1
        return t
    end)
    if ok and d then
        ESP_CACHE[player] = d
    end
    return ESP_CACHE[player]
end

local function hideESP(d)
    d.Box.Visible = false
    d.Name.Visible = false
    d.HealthBar.Visible = false
    d.HealthBarBg.Visible = false
    d.Distance.Visible = false
    d.Tracer.Visible = false
end

local function updateESP()
    if not hasDrawing then return end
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
        local top, topOn = Camera:WorldToViewportPoint(rootPos + Vector3.new(0, 3.5, 0))
        local bottom, botOn = Camera:WorldToViewportPoint(rootPos - Vector3.new(0, 3.5, 0))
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
            d.Box.Size = Vector2.new(width, height)
            d.Box.Position = Vector2.new(x, y)
            d.Box.Color = Config.ESPColor
        else
            d.Box.Visible = false
        end

        if Config.ESPName then
            d.Name.Visible = true
            d.Name.Text = player.Name
            d.Name.Color = Color3.fromRGB(255, 255, 255)
            d.Name.Position = Vector2.new(x + width / 2, y - 16)
        else
            d.Name.Visible = false
        end

        if Config.ESPHealth then
            local hp = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
            d.HealthBarBg.Visible = true
            d.HealthBarBg.From = Vector2.new(x - 4, y)
            d.HealthBarBg.To = Vector2.new(x - 4, y + height)
            d.HealthBar.Visible = true
            d.HealthBar.From = Vector2.new(x - 4, y + height * (1 - hp))
            d.HealthBar.To = Vector2.new(x - 4, y + height)
            d.HealthBar.Color = Color3.fromRGB(80, 220, 100)
        else
            d.HealthBar.Visible = false
            d.HealthBarBg.Visible = false
        end

        if Config.ESPDistance then
            local localRoot = LocalPlayer.Character and (LocalPlayer.Character:FindFirstChild("HumanoidRootPart") or LocalPlayer.Character:FindFirstChild("Torso"))
            local dist = localRoot and (rootPos - localRoot.Position).Magnitude or 0
            d.Distance.Visible = true
            d.Distance.Text = string.format("[%d]", math.floor(dist))
            d.Distance.Color = Color3.fromRGB(255, 255, 255)
            d.Distance.Position = Vector2.new(x + width / 2, y + height + 2)
        else
            d.Distance.Visible = false
        end

        if Config.ESPTracer then
            local vp = Camera.ViewportSize
            d.Tracer.Visible = true
            d.Tracer.From = Vector2.new(vp.X / 2, vp.Y)
            d.Tracer.To = Vector2.new(headPos.X, headPos.Y)
            d.Tracer.Color = Config.ESPColor
        else
            d.Tracer.Visible = false
        end
    end
end

local RewriteTimes = {}
local function canRewrite()
    if not Config.StealthMode then return true end
    local now = os.clock()
    local count = 0
    for i = #RewriteTimes, 1, -1 do
        if now - RewriteTimes[i] < 1 then count = count + 1
        else table.remove(RewriteTimes, i) end
    end
    if count >= Config.MaxRewritesPerSec then return false end
    table.insert(RewriteTimes, now)
    return true
end

local function jitterDir(dir)
    if not Config.StealthMode or Config.JitterDegrees <= 0 then return dir end
    local jitter = math.rad(Config.JitterDegrees)
    local offset = Vector3.new((math.random() - 0.5) * jitter, (math.random() - 0.5) * jitter, (math.random() - 0.5) * jitter)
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
            if canRewrite() then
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
    if _G.RapzFOVCircle then
        _G.RapzFOVCircle.Position = center
        _G.RapzFOVCircle.Radius = Config.FOVRadius
        _G.RapzFOVCircle.Visible = Config.Enabled and Config.ShowCircle
    end
    if Config.HitboxExpand then applyHitbox() else restoreHitbox() end

    local target = getClosest()
    if _G.RapzSnapline then
        if Config.Enabled and Config.ShowSnapline and target then
            local sp, onScreen = Camera:WorldToViewportPoint(target.Position)
            if onScreen then
                local vp = Camera.ViewportSize
                local fromPos = Config.SnaplineFromBottom and Vector2.new(vp.X / 2, vp.Y) or center
                _G.RapzSnapline.From = fromPos
                _G.RapzSnapline.To = Vector2.new(sp.X, sp.Y)
                _G.RapzSnapline.Visible = true
            else
                _G.RapzSnapline.Visible = false
            end
        else
            _G.RapzSnapline.Visible = false
        end
    end

    pcall(updateESP)
end)

Players.PlayerRemoving:Connect(function(player)
    local d = ESP_CACHE[player]
    if d then
        for _, obj in pairs(d) do pcall(function() obj:Remove() end) end
        ESP_CACHE[player] = nil
    end
end)
