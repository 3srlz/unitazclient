local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local origLighting = {
    ClockTime = Lighting.ClockTime,
    Brightness = Lighting.Brightness,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    FogEnd = Lighting.FogEnd
}

local origAtmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
local origAtmoDensity = origAtmosphere and origAtmosphere.Density or 0.3
local origAtmoHaze = origAtmosphere and origAtmosphere.Haze or 0

local Localization = {
    EN = {
        Visuals = "VISUALS",
        ESP = "ESP",
        Navigate = "NAVIGATE",
        FOVCircle = "FOV CIRCLE",
        Crosshairs = "CROSSHAIRS",
        Skyboxes = "SKYBOXES",
        Filters = "FILTERS",
        JumpRings = "JUMP RINGS",
        Settings = "SETTINGS",
        
        InfiniteStars = "Infinite Gemini Stars",
        StarsDensity = "Stars Quantity",
        StarsRadius = "Stars Spawn Radius",
        NightMode = "Night Mode",
        NoFog = "No Fog",
        FullBright = "FullBright",
        CamFOV = "Field of View",
        Zoom1x = "Zoom: 1x (Default)",
        Zoom10x = "Zoom: 10x Scope",
        Zoom100x = "Zoom: 100x Telescopic",
        Zoom1000x = "Zoom: 1000x Extreme",
        
        EnableESP = "Enable ESP Master",
        ESPRadius = "ESP Render Radius",
        ShowTeamTags = "Show Team Tags",
        TeamColorChams = "Team Color Chams",
        ChamsHighlight = "Chams Highlight",
        HoverInfo = "Hover Info (HP & Dist)",
        
        EnableTracer = "Enable Line Tracer",
        TracerThickness = "Tracer Thickness",
        RefreshList = "Refresh Player List",
        
        EnableFOVCircle = "Enable FOV Circle",
        FollowMouse = "Follow Mouse Cursor",
        CircleRadius = "Circle Radius",
        StrokeThickness = "Stroke Thickness",
        
        EnableJumpRings = "Enable Jump Rings",
        RingSize = "Ring Expand Size",
        RingFade = "Ring Fade Time",
        
        MenuToggleKey = "Menu Toggle Key",
        Language = "Language / Язык",
        EnableADS = "ADS Marquee Banner",
        DiscordBtn = "Discord Server (Copy Link)",
        TelegramBtn = "Telegram Channel (Copy Link)",
        LinkCopied = "Link Copied to Clipboard!",
        MinimizedTitle = "TYLELEVO VISUALS HIDDEN",
        MinimizedDesc = "Press [ %s ] to expand",
        EasterEgg = "Forsashka was here"
    },
    RU = {
        Visuals = "ВИЗУАЛЫ",
        ESP = "ЕСП",
        Navigate = "НАВИГАЦИЯ",
        FOVCircle = "ФОВ КРУГ",
        Crosshairs = "ПРИЦЕЛЫ",
        Skyboxes = "СКАЙБОКСЫ",
        Filters = "ФИЛЬТРЫ",
        JumpRings = "ПРЫЖКИ-КОЛЬЦА",
        Settings = "НАСТРОЙКИ",
        
        InfiniteStars = "Бесконечные Звезды Gemini",
        StarsDensity = "Количество Звезд",
        StarsRadius = "Радиус Спавна Звезд",
        NightMode = "Ночной Режим",
        NoFog = "Без Тумана",
        FullBright = "ФуллБрайт (Освещение)",
        CamFOV = "Угол Обзора (FOV)",
        Zoom1x = "Зум: 1x (Стандарт)",
        Zoom10x = "Зум: 10x Прицел",
        Zoom100x = "Зум: 100x Телескоп",
        Zoom1000x = "Зум: 1000x Экстрим",
        
        EnableESP = "Включить Главный ESP",
        ESPRadius = "Дистанция Рендера ESP",
        ShowTeamTags = "Теги Команды (Над головой)",
        TeamColorChams = "Цвет Чамсов по Команде",
        ChamsHighlight = "Чамсы / Подсветка",
        HoverInfo = "Инфо при Наводке (ХП и Дист)",
        
        EnableTracer = "Линия-Трассер к Игроку",
        TracerThickness = "Толщина Трассера",
        RefreshList = "Обновить Список Игроков",
        
        EnableFOVCircle = "Включить Круг FOV",
        FollowMouse = "Следовать за Курсором",
        CircleRadius = "Радиус Круга",
        StrokeThickness = "Толщина Линии",
        
        EnableJumpRings = "Кольца при Прыжке",
        RingSize = "Размер Расширения Кольца",
        RingFade = "Время Затухания Кольца",
        
        MenuToggleKey = "Клавиша Открытия Меню",
        Language = "Язык / Language",
        EnableADS = "Бегущая Строка (ADS)",
        DiscordBtn = "Дискорд Сервер (Скопировать)",
        TelegramBtn = "Телеграм Канал (Скопировать)",
        LinkCopied = "Ссылка скопирована в буфер!",
        MinimizedTitle = "TYLELEVO VISUALS СКРЫТО",
        MinimizedDesc = "Нажмите [ %s ] чтобы открыть",
        EasterEgg = "форсашка был здесь"
    }
}

local currentLang = "RU"
local registeredLocals = {}

local function registerText(label, key, customFormatter)
    table.insert(registeredLocals, {
        Label = label,
        Key = key,
        Formatter = customFormatter
    })
    local text = Localization[currentLang][key] or key
    if customFormatter then
        label.Text = customFormatter(text)
    else
        label.Text = text
    end
end

local function setLanguage(lang)
    currentLang = lang
    for _, item in ipairs(registeredLocals) do
        if item.Label and item.Label.Parent then
            local text = Localization[currentLang][item.Key] or item.Key
            if item.Formatter then
                item.Label.Text = item.Formatter(text)
            else
                item.Label.Text = text
            end
        end
    end
end

local State = {
    Visuals = {
        GeminiStars = false,
        StarDensity = 50,
        StarSpawnRadius = 60,
        FOVCircle = true,
        FOVCircleRadius = 140,
        FOVCircleColor = Color3.fromRGB(120, 170, 255),
        FOVCircleThickness = 1.5,
        FOVCircleFollowMouse = true,
        NightMode = false,
        NoFog = false,
        CamFOV = 70,
        FullBright = false,
        CrosshairType = "Off",
        ZoomMode = "1x",
        Skybox = "Default",
        AtmosphereFilter = "Default",
        JumpRings = true,
        JumpRingColor = Color3.fromRGB(110, 160, 255),
        JumpRingSize = 10,
        JumpRingDuration = 0.8
    },
    ESP = {
        Enabled = true,
        Radius = 500,
        Chams = true,
        ChamsColor = Color3.fromRGB(100, 150, 255),
        ChamsOutline = Color3.fromRGB(255, 255, 255),
        TeamColorChams = true,
        ShowTeamTags = true,
        HoverHUD = true
    },
    Navigate = {
        Active = false,
        TargetPlayer = nil,
        TracerColor = Color3.fromRGB(0, 255, 170),
        TracerThickness = 2,
        TracerTransparency = 0.2
    },
    Settings = {
        ADS = false,
        ToggleKey = Enum.KeyCode.RightShift
    }
}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TYLELEVO_VISUALS"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local ADSBar = Instance.new("Frame", ScreenGui)
ADSBar.Name = "ADS_MarqueeBar"
ADSBar.Size = UDim2.new(1, 0, 0, 36)
ADSBar.Position = UDim2.new(0, 0, 0, 0)
ADSBar.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
ADSBar.BorderSizePixel = 0
ADSBar.ClipsDescendants = true
ADSBar.Visible = State.Settings.ADS
ADSBar.ZIndex = 8

local ADSStroke = Instance.new("UIStroke", ADSBar)
ADSStroke.Thickness = 1.5
ADSStroke.Color = Color3.fromRGB(35, 35, 50)
ADSStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local ADSText = Instance.new("TextLabel", ADSBar)
ADSText.Name = "ADSText"
ADSText.Size = UDim2.new(0, 1400, 1, 0)
ADSText.Position = UDim2.new(1, 0, 0, 0)
ADSText.BackgroundTransparency = 1
ADSText.Text = "★  https://t.me/TyleveloScript  •  JOIN US TYLELEVO  ★  https://discord.gg/s5eRHSYYj  ★"
ADSText.TextColor3 = Color3.fromRGB(255, 255, 255)
ADSText.Font = Enum.Font.GothamBlack
ADSText.TextSize = 16
ADSText.TextXAlignment = Enum.TextXAlignment.Left
ADSText.ZIndex = 9

local ADSGradient = Instance.new("UIGradient", ADSText)
ADSGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 75, 75)),
    ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 185, 50)),
    ColorSequenceKeypoint.new(0.40, Color3.fromRGB(75, 255, 125)),
    ColorSequenceKeypoint.new(0.60, Color3.fromRGB(50, 210, 255)),
    ColorSequenceKeypoint.new(0.80, Color3.fromRGB(190, 95, 255)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 75, 75))
})

local starFolder = Instance.new("Folder", workspace)
starFolder.Name = "TYLELEVO_InfiniteStars"
local activeStars = {}

local ringFolder = Instance.new("Folder", workspace)
ringFolder.Name = "TYLELEVO_JumpRings"

local colorCorrection = Lighting:FindFirstChild("TYLELEVO_CC") or Instance.new("ColorCorrectionEffect")
colorCorrection.Name = "TYLELEVO_CC"
colorCorrection.Parent = Lighting

local bloom = Lighting:FindFirstChild("TYLELEVO_Bloom") or Instance.new("BloomEffect")
bloom.Name = "TYLELEVO_Bloom"
bloom.Parent = Lighting

local connections = {}

local function getPlayerTeam(player)
    if player.Team then
        return player.Team.Name, player.TeamColor.Color
    end
    return "No Team", Color3.fromRGB(180, 180, 180)
end

local function clearAllInfiniteStars()
    for _, star in ipairs(activeStars) do
        if star.P1 then star.P1:Destroy() end
        if star.P2 then star.P2:Destroy() end
    end
    table.clear(activeStars)
end

local function restoreLighting()
    Lighting.ClockTime = origLighting.ClockTime
    Lighting.Brightness = origLighting.Brightness
    Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
    Lighting.FogEnd = origLighting.FogEnd
    Lighting.GlobalShadows = true

    for _, oldSky in ipairs(Lighting:GetChildren()) do
        if oldSky:IsA("Sky") and oldSky.Name == "TYLELEVO_Sky" then
            oldSky:Destroy()
        end
    end

    local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
    if atmo then
        atmo.Density = origAtmoDensity
        atmo.Haze = origAtmoHaze
    end

    if colorCorrection then colorCorrection:Destroy() end
    if bloom then bloom:Destroy() end
end

local function cleanupAndClose()
    State.Visuals.GeminiStars = false
    State.Navigate.Active = false
    clearAllInfiniteStars()

    if starFolder then starFolder:Destroy() end
    if ringFolder then ringFolder:Destroy() end

    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then
            if p.Character:FindFirstChild("TYLELEVO_Highlight") then
                p.Character.TYLELEVO_Highlight:Destroy()
            end
            local head = p.Character:FindFirstChild("Head")
            if head and head:FindFirstChild("TYLELEVO_TeamTag") then
                head.TYLELEVO_TeamTag:Destroy()
            end
        end
    end

    restoreLighting()

    for _, conn in ipairs(connections) do
        if conn and conn.Connected then
            conn:Disconnect()
        end
    end
    table.clear(connections)

    if ScreenGui then
        ScreenGui:Destroy()
    end
end

local function setupESPComponents(player)
    if player == LocalPlayer then return end

    local function setup(char)
        task.wait(0.2)
        if not char then return end

        local hl = char:FindFirstChild("TYLELEVO_Highlight") or Instance.new("Highlight")
        hl.Name = "TYLELEVO_Highlight"
        hl.FillTransparency = 0.45
        hl.OutlineTransparency = 0.1
        hl.Enabled = false
        hl.Parent = char

        local head = char:WaitForChild("Head", 3)
        if head and not head:FindFirstChild("TYLELEVO_TeamTag") then
            local bill = Instance.new("BillboardGui")
            bill.Name = "TYLELEVO_TeamTag"
            bill.Size = UDim2.new(0, 140, 0, 30)
            bill.StudsOffset = Vector3.new(0, 2.2, 0)
            bill.AlwaysOnTop = true
            bill.Enabled = false
            bill.Parent = head

            local tagLbl = Instance.new("TextLabel", bill)
            tagLbl.Name = "TagLabel"
            tagLbl.Size = UDim2.new(1, 0, 1, 0)
            tagLbl.BackgroundTransparency = 1
            tagLbl.Font = Enum.Font.GothamBold
            tagLbl.TextSize = 11
            tagLbl.TextStrokeTransparency = 0.2
        end
    end

    if player.Character then setup(player.Character) end
    table.insert(connections, player.CharacterAdded:Connect(setup))
end

for _, p in ipairs(Players:GetPlayers()) do setupESPComponents(p) end
table.insert(connections, Players.PlayerAdded:Connect(setupESPComponents))

table.insert(connections, RunService.RenderStepped:Connect(function()
    local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local hl = p.Character:FindFirstChild("TYLELEVO_Highlight")
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local head = p.Character:FindFirstChild("Head")
            local teamTag = head and head:FindFirstChild("TYLELEVO_TeamTag")

            if hrp and myHrp then
                local dist = (hrp.Position - myHrp.Position).Magnitude
                local inRange = State.ESP.Enabled and (dist <= State.ESP.Radius)
                local teamName, teamCol = getPlayerTeam(p)

                if hl then
                    if inRange and State.ESP.Chams then
                        hl.Enabled = true
                        hl.FillColor = State.ESP.TeamColorChams and teamCol or State.ESP.ChamsColor
                        hl.OutlineColor = State.ESP.ChamsOutline
                    else
                        hl.Enabled = false
                    end
                end

                if teamTag then
                    if inRange and State.ESP.ShowTeamTags then
                        teamTag.Enabled = true
                        local lbl = teamTag:FindFirstChild("TagLabel")
                        if lbl then
                            lbl.Text = string.format("%s\n[%s]", p.DisplayName, teamName)
                            lbl.TextColor3 = teamCol
                        end
                    else
                        teamTag.Enabled = false
                    end
                end
            else
                if hl then hl.Enabled = false end
                if teamTag then teamTag.Enabled = false end
            end
        end
    end
end))

local HoverHUD = Instance.new("Frame", ScreenGui)
HoverHUD.Name = "HoverHUD"
HoverHUD.Size = UDim2.new(0, 200, 0, 84)
HoverHUD.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
HoverHUD.BorderSizePixel = 0
HoverHUD.Visible = false
HoverHUD.ZIndex = 10
Instance.new("UICorner", HoverHUD).CornerRadius = UDim.new(0, 8)

local HUDStroke = Instance.new("UIStroke", HoverHUD)
HUDStroke.Thickness = 1.2
HUDStroke.Color = Color3.fromRGB(90, 120, 255)

local HUDName = Instance.new("TextLabel", HoverHUD)
HUDName.Size = UDim2.new(1, -16, 0, 16)
HUDName.Position = UDim2.new(0, 10, 0, 6)
HUDName.BackgroundTransparency = 1
HUDName.Text = "Player"
HUDName.TextColor3 = Color3.fromRGB(240, 240, 255)
HUDName.Font = Enum.Font.GothamBold
HUDName.TextSize = 11
HUDName.TextXAlignment = Enum.TextXAlignment.Left

local HUDTeam = Instance.new("TextLabel", HoverHUD)
HUDTeam.Size = UDim2.new(1, -16, 0, 14)
HUDTeam.Position = UDim2.new(0, 10, 0, 22)
HUDTeam.BackgroundTransparency = 1
HUDTeam.Text = "Team: Neutral"
HUDTeam.TextColor3 = Color3.fromRGB(120, 180, 255)
HUDTeam.Font = Enum.Font.GothamBold
HUDTeam.TextSize = 10
HUDTeam.TextXAlignment = Enum.TextXAlignment.Left

local HUDDist = Instance.new("TextLabel", HoverHUD)
HUDDist.Size = UDim2.new(1, -16, 0, 14)
HUDDist.Position = UDim2.new(0, 10, 0, 38)
HUDDist.BackgroundTransparency = 1
HUDDist.Text = "Distance: 0 studs"
HUDDist.TextColor3 = Color3.fromRGB(160, 160, 180)
HUDDist.Font = Enum.Font.Gotham
HUDDist.TextSize = 10
HUDDist.TextXAlignment = Enum.TextXAlignment.Left

local HPBarBg = Instance.new("Frame", HoverHUD)
HPBarBg.Size = UDim2.new(1, -20, 0, 6)
HPBarBg.Position = UDim2.new(0, 10, 0, 64)
HPBarBg.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
HPBarBg.BorderSizePixel = 0
Instance.new("UICorner", HPBarBg).CornerRadius = UDim.new(1, 0)

local HPBarFill = Instance.new("Frame", HPBarBg)
HPBarFill.Size = UDim2.new(1, 0, 1, 0)
HPBarFill.BackgroundColor3 = Color3.fromRGB(0, 230, 120)
HPBarFill.BorderSizePixel = 0
Instance.new("UICorner", HPBarFill).CornerRadius = UDim.new(1, 0)

local function getHoveredPlayer()
    local mousePos = UserInputService:GetMouseLocation()
    local bestTarget = nil
    local minDistance = 45

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local pos, onScreen = Camera:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)
            if onScreen then
                local dist = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude
                if dist < minDistance then
                    minDistance = dist
                    bestTarget = p
                end
            end
        end
    end

    return bestTarget
end

local targetHUDPos = Vector2.new(0, 0)
table.insert(connections, RunService.RenderStepped:Connect(function(dt)
    if State.ESP.Enabled and State.ESP.HoverHUD then
        local targetPlayer = getHoveredPlayer()
        local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

        if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("Humanoid") and targetPlayer.Character:FindFirstChild("HumanoidRootPart") and myHrp then
            local hum = targetPlayer.Character.Humanoid
            local hrp = targetPlayer.Character.HumanoidRootPart
            local distance = (hrp.Position - myHrp.Position).Magnitude

            if distance <= State.ESP.Radius then
                local mousePos = UserInputService:GetMouseLocation()
                targetHUDPos = mousePos + Vector2.new(18, 18)

                local curPos = Vector2.new(HoverHUD.Position.X.Offset, HoverHUD.Position.Y.Offset)
                local smoothPos = curPos:Lerp(targetHUDPos, math.clamp(dt * 18, 0, 1))

                HoverHUD.Position = UDim2.new(0, smoothPos.X, 0, smoothPos.Y)
                HUDName.Text = targetPlayer.DisplayName .. " (@" .. targetPlayer.Name .. ")"

                local tName, tCol = getPlayerTeam(targetPlayer)
                HUDTeam.Text = "Team: " .. tName
                HUDTeam.TextColor3 = tCol
                HUDStroke.Color = tCol

                HUDDist.Text = "Distance: " .. tostring(math.floor(distance)) .. " studs"

                local hpRatio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                HPBarFill.Size = UDim2.new(hpRatio, 0, 1, 0)
                HPBarFill.BackgroundColor3 = Color3.fromRGB(255 * (1 - hpRatio), 255 * hpRatio, 60)

                HoverHUD.Visible = true
            else
                HoverHUD.Visible = false
            end
        else
            HoverHUD.Visible = false
        end
    else
        HoverHUD.Visible = false
    end
end))

local TracerLine = Instance.new("Frame", ScreenGui)
TracerLine.Name = "NavTracerLine"
TracerLine.BorderSizePixel = 0
TracerLine.AnchorPoint = Vector2.new(0.5, 0.5)
TracerLine.ZIndex = 4
TracerLine.Visible = false

local TargetMarker = Instance.new("Frame", ScreenGui)
TargetMarker.Name = "NavTargetMarker"
TargetMarker.Size = UDim2.new(0, 12, 0, 12)
TargetMarker.AnchorPoint = Vector2.new(0.5, 0.5)
TargetMarker.BackgroundTransparency = 1
TargetMarker.BorderSizePixel = 0
TargetMarker.ZIndex = 5
TargetMarker.Visible = false
Instance.new("UICorner", TargetMarker).CornerRadius = UDim.new(1, 0)

local MarkerStroke = Instance.new("UIStroke", TargetMarker)
MarkerStroke.Thickness = 2
MarkerStroke.Color = State.Navigate.TracerColor

local MarkerDot = Instance.new("Frame", TargetMarker)
MarkerDot.Size = UDim2.new(0, 4, 0, 4)
MarkerDot.Position = UDim2.new(0.5, -2, 0.5, -2)
MarkerDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
MarkerDot.BorderSizePixel = 0
Instance.new("UICorner", MarkerDot).CornerRadius = UDim.new(1, 0)

table.insert(connections, RunService.RenderStepped:Connect(function()
    if State.Navigate.Active and State.Navigate.TargetPlayer and State.Navigate.TargetPlayer.Character and State.Navigate.TargetPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local targetHrp = State.Navigate.TargetPlayer.Character.HumanoidRootPart
        local screenPos, onScreen = Camera:WorldToViewportPoint(targetHrp.Position)

        if onScreen then
            local origin = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
            local target = Vector2.new(screenPos.X, screenPos.Y)
            local dist = (target - origin).Magnitude
            local center = (origin + target) / 2
            local angle = math.deg(math.atan2(target.Y - origin.Y, target.X - origin.X))

            TracerLine.Size = UDim2.new(0, dist, 0, State.Navigate.TracerThickness)
            TracerLine.Position = UDim2.new(0, center.X, 0, center.Y)
            TracerLine.Rotation = angle
            TracerLine.BackgroundColor3 = State.Navigate.TracerColor
            TracerLine.BackgroundTransparency = State.Navigate.TracerTransparency
            TracerLine.Visible = true

            TargetMarker.Position = UDim2.new(0, target.X, 0, target.Y)
            MarkerStroke.Color = State.Navigate.TracerColor
            TargetMarker.Visible = true
        else
            TracerLine.Visible = false
            TargetMarker.Visible = false
        end
    else
        TracerLine.Visible = false
        TargetMarker.Visible = false
    end
end))

local function createSingleGeminiStar(position)
    local p1 = Instance.new("Part", starFolder)
    p1.Size = Vector3.new(2.4, 0.45, 0.45)
    p1.Material = Enum.Material.Neon
    p1.Color = Color3.fromRGB(120, 170, 255)
    p1.Anchored = true
    p1.CanCollide = false
    p1.CastShadow = false

    local p2 = Instance.new("Part", starFolder)
    p2.Size = Vector3.new(0.45, 2.4, 0.45)
    p2.Material = Enum.Material.Neon
    p2.Color = Color3.fromRGB(180, 130, 255)
    p2.Anchored = true
    p2.CanCollide = false
    p2.CastShadow = false

    p1.CFrame = CFrame.new(position)
    p2.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))

    return {
        P1 = p1,
        P2 = p2,
        BasePos = position,
        BobSpeed = math.random(15, 35) / 10,
        Phase = math.random() * math.pi * 2,
        CreatedAt = tick(),
        LifeTime = math.random(6, 12)
    }
end

local function getRandomOffsetAroundPlayer()
    local r = math.random(10, State.Visuals.StarSpawnRadius)
    local theta = math.random() * math.pi * 2
    local x = math.cos(theta) * r
    local z = math.sin(theta) * r
    local y = math.random(-4, 25)
    return Vector3.new(x, y, z)
end

table.insert(connections, RunService.RenderStepped:Connect(function(dt)
    if State.Visuals.GeminiStars then
        local centerPos = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")) and LocalPlayer.Character.HumanoidRootPart.Position or Camera.CFrame.Position

        if #activeStars < State.Visuals.StarDensity then
            local spawnPos = centerPos + getRandomOffsetAroundPlayer()
            table.insert(activeStars, createSingleGeminiStar(spawnPos))
        end

        for i = #activeStars, 1, -1 do
            local star = activeStars[i]
            local dist = (star.BasePos - centerPos).Magnitude
            local isExpired = (tick() - star.CreatedAt) > star.LifeTime
            local isOutOfRange = dist > (State.Visuals.StarSpawnRadius + 20)

            if isExpired or isOutOfRange or not star.P1.Parent or not star.P2.Parent then
                if star.P1 then star.P1:Destroy() end
                if star.P2 then star.P2:Destroy() end
                table.remove(activeStars, i)
            else
                star.Phase = star.Phase + dt * star.BobSpeed
                local rotCF = CFrame.new(star.BasePos + Vector3.new(0, math.sin(star.Phase) * 1.5, 0)) * CFrame.Angles(0, star.Phase * 0.5, star.Phase * 0.7)
                star.P1.CFrame = rotCF
                star.P2.CFrame = rotCF * CFrame.Angles(0, 0, math.rad(90))
            end
        end
    else
        if #activeStars > 0 then
            clearAllInfiniteStars()
        end
    end
end))

local marqueeOffset = 1
local marqueeSpeed = 0.15
local textOffset = 0
table.insert(connections, RunService.RenderStepped:Connect(function(dt)
    if State.Settings.ADS and ADSBar.Visible then
        marqueeOffset = marqueeOffset - (marqueeSpeed * dt)
        if marqueeOffset < -1.1 then
            marqueeOffset = 1
        end
        ADSText.Position = UDim2.new(marqueeOffset, 0, 0, 0)
        
        textOffset = (textOffset + dt * 0.3) % 1
        ADSGradient.Offset = Vector2.new(textOffset, 0)
    end
end))

local FOVFrame = Instance.new("Frame", ScreenGui)
FOVFrame.Name = "FOVCircle"
FOVFrame.AnchorPoint = Vector2.new(0.5, 0.5)
FOVFrame.BackgroundTransparency = 1
FOVFrame.BorderSizePixel = 0
FOVFrame.Visible = State.Visuals.FOVCircle
Instance.new("UICorner", FOVFrame).CornerRadius = UDim.new(1, 0)

local FOVStroke = Instance.new("UIStroke", FOVFrame)
FOVStroke.Thickness = State.Visuals.FOVCircleThickness
FOVStroke.Color = State.Visuals.FOVCircleColor
FOVStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

table.insert(connections, RunService.RenderStepped:Connect(function()
    if State.Visuals.FOVCircle then
        FOVFrame.Visible = true
        local diameter = State.Visuals.FOVCircleRadius * 2
        FOVFrame.Size = UDim2.new(0, diameter, 0, diameter)
        FOVStroke.Thickness = State.Visuals.FOVCircleThickness
        FOVStroke.Color = State.Visuals.FOVCircleColor

        if State.Visuals.FOVCircleFollowMouse then
            local mousePos = UserInputService:GetMouseLocation()
            FOVFrame.Position = UDim2.new(0, mousePos.X, 0, mousePos.Y)
        else
            FOVFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
        end
    else
        FOVFrame.Visible = false
    end
end))

local CrosshairContainer = Instance.new("Frame", ScreenGui)
CrosshairContainer.Name = "CrosshairContainer"
CrosshairContainer.Size = UDim2.new(1, 0, 1, 0)
CrosshairContainer.BackgroundTransparency = 1
CrosshairContainer.Visible = false

local function updateCrosshair()
    CrosshairContainer:ClearAllChildren()
    if State.Visuals.CrosshairType == "Off" then
        CrosshairContainer.Visible = false
        return
    end

    CrosshairContainer.Visible = true

    if State.Visuals.CrosshairType == "Dot" then
        local dot = Instance.new("Frame", CrosshairContainer)
        dot.Size = UDim2.new(0, 4, 0, 4)
        dot.Position = UDim2.new(0.5, -2, 0.5, -2)
        dot.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
        dot.BorderSizePixel = 0
        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
    elseif State.Visuals.CrosshairType == "Classic Cross" then
        local h = Instance.new("Frame", CrosshairContainer)
        h.Size = UDim2.new(0, 14, 0, 2)
        h.Position = UDim2.new(0.5, -7, 0.5, -1)
        h.BackgroundColor3 = Color3.fromRGB(0, 255, 140)
        h.BorderSizePixel = 0

        local v = Instance.new("Frame", CrosshairContainer)
        v.Size = UDim2.new(0, 2, 0, 14)
        v.Position = UDim2.new(0.5, -1, 0.5, -7)
        v.BackgroundColor3 = Color3.fromRGB(0, 255, 140)
        v.BorderSizePixel = 0
    elseif State.Visuals.CrosshairType == "Circle Scope" then
        local c = Instance.new("Frame", CrosshairContainer)
        c.Size = UDim2.new(0, 26, 0, 26)
        c.Position = UDim2.new(0.5, -13, 0.5, -13)
        c.BackgroundTransparency = 1
        Instance.new("UICorner", c).CornerRadius = UDim.new(1, 0)
        local stroke = Instance.new("UIStroke", c)
        stroke.Thickness = 1.5
        stroke.Color = Color3.fromRGB(120, 180, 255)

        local dot = Instance.new("Frame", CrosshairContainer)
        dot.Size = UDim2.new(0, 2, 0, 2)
        dot.Position = UDim2.new(0.5, -1, 0.5, -1)
        dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        dot.BorderSizePixel = 0
    elseif State.Visuals.CrosshairType == "Sniper T-Shape" then
        local h = Instance.new("Frame", CrosshairContainer)
        h.Size = UDim2.new(0, 20, 0, 1.5)
        h.Position = UDim2.new(0.5, -10, 0.5, 0)
        h.BackgroundColor3 = Color3.fromRGB(255, 20, 20)
        h.BorderSizePixel = 0

        local v = Instance.new("Frame", CrosshairContainer)
        v.Size = UDim2.new(0, 1.5, 0, 12)
        v.Position = UDim2.new(0.5, 0, 0.5, 0)
        v.BackgroundColor3 = Color3.fromRGB(255, 20, 20)
        v.BorderSizePixel = 0
    end
end

local function applyZoom(mode)
    State.Visuals.ZoomMode = mode
    if mode == "1x" then
        Camera.FieldOfView = State.Visuals.CamFOV
    elseif mode == "10x" then
        Camera.FieldOfView = math.clamp(State.Visuals.CamFOV / 10, 1, 120)
    elseif mode == "100x" then
        Camera.FieldOfView = math.clamp(State.Visuals.CamFOV / 100, 0.1, 120)
    elseif mode == "1000x" then
        Camera.FieldOfView = math.clamp(State.Visuals.CamFOV / 1000, 0.01, 120)
    end
end

local skyboxes = {
    ["Space Galaxy"] = {
        Bk = "rbxassetid://159454299", Dn = "rbxassetid://159454296",
        Ft = "rbxassetid://159454293", Lf = "rbxassetid://159454286",
        Rt = "rbxassetid://159454300", Up = "rbxassetid://159454288"
    },
    ["Purple Neon"] = {
        Bk = "rbxassetid://570557514", Dn = "rbxassetid://570557775",
        Ft = "rbxassetid://570557559", Lf = "rbxassetid://570557620",
        Rt = "rbxassetid://570557672", Up = "rbxassetid://570557727"
    },
    ["Red Sunset"] = {
        Bk = "rbxassetid://492025700", Dn = "rbxassetid://492025746",
        Ft = "rbxassetid://492025806", Lf = "rbxassetid://492025856",
        Rt = "rbxassetid://492025918", Up = "rbxassetid://492025968"
    },
    ["Blue Night"] = {
        Bk = "rbxassetid://12064107", Dn = "rbxassetid://12064152",
        Ft = "rbxassetid://12064124", Lf = "rbxassetid://12064115",
        Rt = "rbxassetid://12064131", Up = "rbxassetid://12064143"
    },
    ["Green Cyber"] = {
        Bk = "rbxassetid://444160410", Dn = "rbxassetid://444160472",
        Ft = "rbxassetid://444160533", Lf = "rbxassetid://444160601",
        Rt = "rbxassetid://444160677", Up = "rbxassetid://444160740"
    },
    ["Apocalypse Sky"] = {
        Bk = "rbxassetid://268925565", Dn = "rbxassetid://268925674",
        Ft = "rbxassetid://268925769", Lf = "rbxassetid://268925848",
        Rt = "rbxassetid://268925927", Up = "rbxassetid://268926010"
    },
    ["Dark Void"] = {
        Bk = "rbxassetid://257216654", Dn = "rbxassetid://257216682",
        Ft = "rbxassetid://257216710", Lf = "rbxassetid://257216738",
        Rt = "rbxassetid://257216765", Up = "rbxassetid://257216790"
    },
    ["Morning Clouds"] = {
        Bk = "rbxassetid://152643876", Dn = "rbxassetid://152643884",
        Ft = "rbxassetid://152643890", Lf = "rbxassetid://152643898",
        Rt = "rbxassetid://152643906", Up = "rbxassetid://152643914"
    },
    ["Blood Red"] = {
        Bk = "rbxassetid://261882650", Dn = "rbxassetid://261882697",
        Ft = "rbxassetid://261882740", Lf = "rbxassetid://261882784",
        Rt = "rbxassetid://261882823", Up = "rbxassetid://261882862"
    },
    ["Overcast Grey"] = {
        Bk = "rbxassetid://1013852", Dn = "rbxassetid://1013853",
        Ft = "rbxassetid://1013854", Lf = "rbxassetid://1013855",
        Rt = "rbxassetid://1013856", Up = "rbxassetid://1013857"
    }
}

local function applySkybox(name)
    State.Visuals.Skybox = name

    for _, oldSky in ipairs(Lighting:GetChildren()) do
        if oldSky:IsA("Sky") then
            oldSky:Destroy()
        end
    end

    local atmo = Lighting:FindFirstChildOfClass("Atmosphere")

    if name == "Default" then
        if atmo then
            atmo.Density = origAtmoDensity
            atmo.Haze = origAtmoHaze
        end
        return
    end

    if atmo then
        atmo.Density = 0
        atmo.Haze = 0
    end

    local currentSky = Instance.new("Sky")
    currentSky.Name = "TYLELEVO_Sky"
    currentSky.CelestialBodiesShown = false

    local data = skyboxes[name]
    if data then
        currentSky.SkyboxBk = data.Bk
        currentSky.SkyboxDn = data.Dn
        currentSky.SkyboxFt = data.Ft
        currentSky.SkyboxLf = data.Lf
        currentSky.SkyboxRt = data.Rt
        currentSky.SkyboxUp = data.Up
    end

    currentSky.Parent = Lighting
end

local function applyAtmosphereFilter(name)
    State.Visuals.AtmosphereFilter = name
    colorCorrection.Enabled = true
    bloom.Enabled = true

    if name == "Default" then
        colorCorrection.Brightness = 0
        colorCorrection.Contrast = 0
        colorCorrection.Saturation = 0
        colorCorrection.TintColor = Color3.fromRGB(255, 255, 255)
        bloom.Intensity = 0.5
        bloom.Size = 24
    elseif name == "Cyberpunk Neon" then
        colorCorrection.Brightness = 0.05
        colorCorrection.Contrast = 0.25
        colorCorrection.Saturation = 0.8
        colorCorrection.TintColor = Color3.fromRGB(220, 180, 255)
        bloom.Intensity = 1.6
        bloom.Size = 40
    elseif name == "Blood Moon" then
        colorCorrection.Brightness = -0.05
        colorCorrection.Contrast = 0.4
        colorCorrection.Saturation = 0.4
        colorCorrection.TintColor = Color3.fromRGB(255, 120, 120)
        bloom.Intensity = 1.2
        bloom.Size = 30
    elseif name == "Matrix Green" then
        colorCorrection.Brightness = 0
        colorCorrection.Contrast = 0.3
        colorCorrection.Saturation = 0.5
        colorCorrection.TintColor = Color3.fromRGB(150, 255, 160)
        bloom.Intensity = 1.4
        bloom.Size = 35
    elseif name == "Noir Film (Ч/Б)" then
        colorCorrection.Brightness = 0.02
        colorCorrection.Contrast = 0.5
        colorCorrection.Saturation = -1
        colorCorrection.TintColor = Color3.fromRGB(240, 240, 240)
        bloom.Intensity = 0.3
        bloom.Size = 15
    elseif name == "Deep Dream" then
        colorCorrection.Brightness = 0.1
        colorCorrection.Contrast = -0.1
        colorCorrection.Saturation = 1.2
        colorCorrection.TintColor = Color3.fromRGB(160, 220, 255)
        bloom.Intensity = 2.0
        bloom.Size = 56
    elseif name == "Warm Sunset" then
        colorCorrection.Brightness = 0.04
        colorCorrection.Contrast = 0.2
        colorCorrection.Saturation = 0.6
        colorCorrection.TintColor = Color3.fromRGB(255, 210, 170)
        bloom.Intensity = 0.9
        bloom.Size = 28
    elseif name == "Cold Arctic" then
        colorCorrection.Brightness = 0.06
        colorCorrection.Contrast = 0.15
        colorCorrection.Saturation = -0.2
        colorCorrection.TintColor = Color3.fromRGB(180, 225, 255)
        bloom.Intensity = 0.8
        bloom.Size = 25
    end
end

local function spawnJumpRing(position)
    if not State.Visuals.JumpRings or not ringFolder.Parent then return end

    local ring = Instance.new("Part")
    ring.Shape = Enum.PartType.Cylinder
    ring.Size = Vector3.new(0.2, 1, 1)
    ring.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
    ring.Material = Enum.Material.Neon
    ring.Color = State.Visuals.JumpRingColor
    ring.Anchored = true
    ring.CanCollide = false
    ring.CastShadow = false
    ring.Parent = ringFolder

    local targetSize = Vector3.new(0.05, State.Visuals.JumpRingSize, State.Visuals.JumpRingSize)
    local tweenInfo = TweenInfo.new(State.Visuals.JumpRingDuration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    local tween = TweenService:Create(ring, tweenInfo, {
        Size = targetSize,
        Transparency = 1
    })

    tween:Play()
    tween.Completed:Connect(function()
        ring:Destroy()
    end)
end

local function hookJump(character)
    local humanoid = character:WaitForChild("Humanoid", 4)
    local rootPart = character:WaitForChild("HumanoidRootPart", 4)

    if humanoid and rootPart then
        table.insert(connections, humanoid.StateChanged:Connect(function(oldState, newState)
            if newState == Enum.HumanoidStateType.Jumping then
                spawnJumpRing(rootPart.Position - Vector3.new(0, 2.5, 0))
            end
        end))
    end
end

for _, p in ipairs(Players:GetPlayers()) do
    if p.Character then hookJump(p.Character) end
    table.insert(connections, p.CharacterAdded:Connect(hookJump))
end

table.insert(connections, Players.PlayerAdded:Connect(function(p)
    table.insert(connections, p.CharacterAdded:Connect(hookJump))
end))

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 580, 0, 400)
MainFrame.Position = UDim2.new(0.5, -290, 0.5, -200)
MainFrame.BackgroundColor3 = Color3.fromRGB(14, 14, 16)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Thickness = 1.5
MainStroke.Color = Color3.fromRGB(45, 45, 55)
MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local TopControls = Instance.new("Frame", MainFrame)
TopControls.Size = UDim2.new(0, 110, 0, 26)
TopControls.Position = UDim2.new(1, -114, 0, 6)
TopControls.BackgroundTransparency = 1

local TopList = Instance.new("UIListLayout", TopControls)
TopList.FillDirection = Enum.FillDirection.Horizontal
TopList.HorizontalAlignment = Enum.HorizontalAlignment.Right
TopList.Padding = UDim.new(0, 4)

local function createTopBtn(text, cb, hover)
    local btn = Instance.new("TextButton", TopControls)
    btn.Size = UDim2.new(0, 28, 0, 22)
    btn.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 12
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

    local stroke = Instance.new("UIStroke", btn)
    stroke.Thickness = 1
    stroke.Color = Color3.fromRGB(40, 40, 50)

    btn.MouseEnter:Connect(function() btn.BackgroundColor3 = hover or Color3.fromRGB(35, 35, 42) end)
    btn.MouseLeave:Connect(function() btn.BackgroundColor3 = Color3.fromRGB(22, 22, 26) end)
    btn.MouseButton1Click:Connect(cb)
end

local MiniSquare = Instance.new("Frame", ScreenGui)
MiniSquare.Name = "MiniVisualSquare"
MiniSquare.Size = UDim2.new(0, 46, 0, 46)
MiniSquare.Position = UDim2.new(1, 60, 1, -60)
MiniSquare.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
MiniSquare.BorderSizePixel = 0
MiniSquare.Active = true
Instance.new("UICorner", MiniSquare).CornerRadius = UDim.new(0, 8)

local MiniStroke = Instance.new("UIStroke", MiniSquare)
MiniStroke.Thickness = 1.5
MiniStroke.Color = Color3.fromRGB(90, 120, 255)

local MiniIconH = Instance.new("Frame", MiniSquare)
MiniIconH.Size = UDim2.new(0, 20, 0, 4)
MiniIconH.Position = UDim2.new(0.5, -10, 0.5, -2)
MiniIconH.BackgroundColor3 = Color3.fromRGB(120, 170, 255)
MiniIconH.BorderSizePixel = 0
Instance.new("UICorner", MiniIconH).CornerRadius = UDim.new(1, 0)

local MiniIconV = Instance.new("Frame", MiniSquare)
MiniIconV.Size = UDim2.new(0, 4, 0, 20)
MiniIconV.Position = UDim2.new(0.5, -2, 0.5, -10)
MiniIconV.BackgroundColor3 = Color3.fromRGB(180, 130, 255)
MiniIconV.BorderSizePixel = 0
Instance.new("UICorner", MiniIconV).CornerRadius = UDim.new(1, 0)

local function toggleMenu()
    MainFrame.Visible = not MainFrame.Visible
    local pos = MainFrame.Visible and UDim2.new(1, 60, 1, -60) or UDim2.new(1, -60, 1, -60)
    TweenService:Create(MiniSquare, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = pos}):Play()
end

MiniSquare.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        toggleMenu()
    end
end)

createTopBtn("—", toggleMenu)
createTopBtn("🗗", function()
    MainFrame.Size = UDim2.new(0, 580, 0, 400)
    MainFrame.Position = UDim2.new(0.5, -290, 0.5, -200)
end)
createTopBtn("✕", cleanupAndClose, Color3.fromRGB(160, 45, 45))

local Sidebar = Instance.new("Frame", MainFrame)
Sidebar.Size = UDim2.new(0, 145, 1, 0)
Sidebar.BackgroundColor3 = Color3.fromRGB(11, 11, 13)
Sidebar.BorderSizePixel = 0
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel", Sidebar)
Title.Size = UDim2.new(1, 0, 0, 42)
Title.BackgroundTransparency = 1
Title.Text = "TYLELEVO VISUALS"
Title.TextColor3 = Color3.fromRGB(90, 120, 255)
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 12

local TabContainer = Instance.new("ScrollingFrame", Sidebar)
TabContainer.Size = UDim2.new(1, -12, 1, -100)
TabContainer.Position = UDim2.new(0, 6, 0, 44)
TabContainer.BackgroundTransparency = 1
TabContainer.BorderSizePixel = 0
TabContainer.ScrollBarThickness = 0
Instance.new("UIListLayout", TabContainer).Padding = UDim.new(0, 5)

local UserProfile = Instance.new("Frame", Sidebar)
UserProfile.Size = UDim2.new(1, -12, 0, 46)
UserProfile.Position = UDim2.new(0, 6, 1, -52)
UserProfile.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
UserProfile.BorderSizePixel = 0
Instance.new("UICorner", UserProfile).CornerRadius = UDim.new(0, 6)

local ProfileStroke = Instance.new("UIStroke", UserProfile)
ProfileStroke.Thickness = 1
ProfileStroke.Color = Color3.fromRGB(38, 38, 48)

local Avatar = Instance.new("ImageLabel", UserProfile)
Avatar.Size = UDim2.new(0, 32, 0, 32)
Avatar.Position = UDim2.new(0, 6, 0.5, -16)
Avatar.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
Avatar.BorderSizePixel = 0
Avatar.Image = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
Instance.new("UICorner", Avatar).CornerRadius = UDim.new(1, 0)

local NameLabel = Instance.new("TextLabel", UserProfile)
NameLabel.Size = UDim2.new(1, -44, 0, 16)
NameLabel.Position = UDim2.new(0, 42, 0, 6)
NameLabel.BackgroundTransparency = 1
NameLabel.Text = LocalPlayer.DisplayName
NameLabel.TextColor3 = Color3.fromRGB(220, 220, 230)
NameLabel.Font = Enum.Font.GothamBold
NameLabel.TextSize = 11
NameLabel.TextXAlignment = Enum.TextXAlignment.Left
NameLabel.TextTruncate = Enum.TextTruncate.AtEnd

local IdLabel = Instance.new("TextLabel", UserProfile)
IdLabel.Size = UDim2.new(1, -44, 0, 14)
IdLabel.Position = UDim2.new(0, 42, 0, 22)
IdLabel.BackgroundTransparency = 1
IdLabel.Text = "ID: " .. tostring(LocalPlayer.UserId)
IdLabel.TextColor3 = Color3.fromRGB(120, 120, 130)
IdLabel.Font = Enum.Font.Gotham
IdLabel.TextSize = 9
IdLabel.TextXAlignment = Enum.TextXAlignment.Left

local Container = Instance.new("Frame", MainFrame)
Container.Size = UDim2.new(1, -155, 1, -40)
Container.Position = UDim2.new(0, 150, 0, 34)
Container.BackgroundTransparency = 1

local pages = {}
local tabButtons = {}

local function switchTab(name)
    for tabName, page in pairs(pages) do page.Visible = (tabName == name) end
    for tabName, btn in pairs(tabButtons) do
        local isCurrent = (tabName == name)
        btn.BackgroundColor3 = isCurrent and Color3.fromRGB(26, 26, 32) or Color3.fromRGB(16, 16, 20)
        btn.TextColor3 = isCurrent and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(140, 140, 150)
    end
end

local function createTab(tabName, locKey)
    local page = Instance.new("ScrollingFrame", Container)
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 2
    page.ScrollBarImageColor3 = Color3.fromRGB(60, 60, 70)
    page.Visible = false

    local list = Instance.new("UIListLayout", page)
    list.Padding = UDim.new(0, 6)
    Instance.new("UIPadding", page).PaddingRight = UDim.new(0, 6)

    local btn = Instance.new("TextButton", TabContainer)
    btn.Size = UDim2.new(1, 0, 0, 28)
    btn.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
    btn.BorderSizePixel = 0
    btn.TextColor3 = Color3.fromRGB(140, 140, 150)
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 11
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    registerText(btn, locKey or tabName)

    local btnStroke = Instance.new("UIStroke", btn)
    btnStroke.Thickness = 1
    btnStroke.Color = Color3.fromRGB(35, 35, 45)

    btn.MouseButton1Click:Connect(function() switchTab(tabName) end)
    pages[tabName] = page
    tabButtons[tabName] = btn
    return page
end

local function addToggle(page, locKey, default, callback)
    local state = default or false
    local row = Instance.new("Frame", page)
    row.Size = UDim2.new(1, 0, 0, 34)
    row.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local rowStroke = Instance.new("UIStroke", row)
    rowStroke.Thickness = 1
    rowStroke.Color = Color3.fromRGB(38, 38, 48)

    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(1, -110, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(220, 220, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left

    registerText(label, locKey)

    local toggleTrack = Instance.new("TextButton", row)
    toggleTrack.Size = UDim2.new(0, 38, 0, 20)
    toggleTrack.Position = UDim2.new(1, -46, 0.5, -10)
    toggleTrack.BackgroundColor3 = state and Color3.fromRGB(85, 110, 255) or Color3.fromRGB(35, 35, 42)
    toggleTrack.Text = ""
    toggleTrack.AutoButtonColor = false
    Instance.new("UICorner", toggleTrack).CornerRadius = UDim.new(1, 0)

    local trackStroke = Instance.new("UIStroke", toggleTrack)
    trackStroke.Thickness = 1
    trackStroke.Color = state and Color3.fromRGB(110, 135, 255) or Color3.fromRGB(48, 48, 58)

    local toggleThumb = Instance.new("Frame", toggleTrack)
    toggleThumb.Size = UDim2.new(0, 14, 0, 14)
    toggleThumb.Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
    toggleThumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    toggleThumb.BorderSizePixel = 0
    Instance.new("UICorner", toggleThumb).CornerRadius = UDim.new(1, 0)

    local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

    local function setToggle(val)
        state = val
        local targetTrackColor = state and Color3.fromRGB(85, 110, 255) or Color3.fromRGB(35, 35, 42)
        local targetStrokeColor = state and Color3.fromRGB(110, 135, 255) or Color3.fromRGB(48, 48, 58)
        local targetThumbPos = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)

        TweenService:Create(toggleTrack, tweenInfo, {BackgroundColor3 = targetTrackColor}):Play()
        TweenService:Create(trackStroke, tweenInfo, {Color = targetStrokeColor}):Play()
        TweenService:Create(toggleThumb, tweenInfo, {Position = targetThumbPos}):Play()

        callback(state)
    end

    toggleTrack.MouseButton1Click:Connect(function()
        setToggle(not state)
    end)

    local bindBtn = Instance.new("TextButton", row)
    bindBtn.Size = UDim2.new(0, 48, 0, 20)
    bindBtn.Position = UDim2.new(1, -98, 0.5, -10)
    bindBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
    bindBtn.Text = "[-]"
    bindBtn.TextColor3 = Color3.fromRGB(160, 160, 180)
    bindBtn.Font = Enum.Font.Gotham
    bindBtn.TextSize = 10
    Instance.new("UICorner", bindBtn).CornerRadius = UDim.new(0, 4)

    local bStroke = Instance.new("UIStroke", bindBtn)
    bStroke.Thickness = 1
    bStroke.Color = Color3.fromRGB(45, 45, 60)

    local listening = false
    local currentBind = nil

    bindBtn.MouseButton1Click:Connect(function()
        listening = true
        bindBtn.Text = "..."
    end)

    table.insert(connections, UserInputService.InputBegan:Connect(function(inp, proc)
        if listening and inp.UserInputType == Enum.UserInputType.Keyboard then
            if inp.KeyCode == Enum.KeyCode.Backspace or inp.KeyCode == Enum.KeyCode.Escape then
                currentBind = nil
                bindBtn.Text = "[-]"
            else
                currentBind = inp.KeyCode
                bindBtn.Text = "[" .. inp.KeyCode.Name .. "]"
            end
            listening = false
        elseif not proc and not listening and currentBind and inp.KeyCode == currentBind then
            setToggle(not state)
        end
    end))
end

local function addButton(page, locKey, callback)
    local row = Instance.new("Frame", page)
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local rowStroke = Instance.new("UIStroke", row)
    rowStroke.Thickness = 1
    rowStroke.Color = Color3.fromRGB(38, 38, 48)

    local btn = Instance.new("TextButton", row)
    btn.Size = UDim2.new(1, -60, 1, 0)
    btn.Position = UDim2.new(0, 0, 0, 0)
    btn.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    btn.TextColor3 = Color3.fromRGB(220, 220, 230)
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 11
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    registerText(btn, locKey)

    local bStroke = Instance.new("UIStroke", btn)
    bStroke.Thickness = 1
    bStroke.Color = Color3.fromRGB(40, 40, 52)

    btn.MouseButton1Click:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(45, 45, 55)}):Play()
        task.wait(0.1)
        TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(22, 22, 28)}):Play()
        callback()
    end)

    local bindBtn = Instance.new("TextButton", row)
    bindBtn.Size = UDim2.new(0, 52, 0, 22)
    bindBtn.Position = UDim2.new(1, -56, 0.5, -11)
    bindBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
    bindBtn.Text = "[-]"
    bindBtn.TextColor3 = Color3.fromRGB(160, 160, 180)
    bindBtn.Font = Enum.Font.Gotham
    bindBtn.TextSize = 10
    Instance.new("UICorner", bindBtn).CornerRadius = UDim.new(0, 4)

    local bindStroke = Instance.new("UIStroke", bindBtn)
    bindStroke.Thickness = 1
    bindStroke.Color = Color3.fromRGB(45, 45, 60)

    local listening = false
    local currentBind = nil

    bindBtn.MouseButton1Click:Connect(function()
        listening = true
        bindBtn.Text = "..."
    end)

    table.insert(connections, UserInputService.InputBegan:Connect(function(inp, proc)
        if listening and inp.UserInputType == Enum.UserInputType.Keyboard then
            if inp.KeyCode == Enum.KeyCode.Backspace or inp.KeyCode == Enum.KeyCode.Escape then
                currentBind = nil
                bindBtn.Text = "[-]"
            else
                currentBind = inp.KeyCode
                bindBtn.Text = "[" .. inp.KeyCode.Name .. "]"
            end
            listening = false
        elseif not proc and not listening and currentBind and inp.KeyCode == currentBind then
            TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(45, 45, 55)}):Play()
            task.wait(0.1)
            TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(22, 22, 28)}):Play()
            callback()
        end
    end))
end

local function addSlider(page, locKey, min, max, default, callback)
    local val = default or min
    local row = Instance.new("Frame", page)
    row.Size = UDim2.new(1, 0, 0, 42)
    row.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local sStroke = Instance.new("UIStroke", row)
    sStroke.Thickness = 1
    sStroke.Color = Color3.fromRGB(38, 38, 48)

    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(1, -60, 0, 16)
    label.Position = UDim2.new(0, 10, 0, 4)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(220, 220, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left

    registerText(label, locKey)

    local valLbl = Instance.new("TextLabel", row)
    valLbl.Size = UDim2.new(0, 50, 0, 16)
    valLbl.Position = UDim2.new(1, -60, 0, 4)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = tostring(val)
    valLbl.TextColor3 = Color3.fromRGB(150, 150, 160)
    valLbl.Font = Enum.Font.Gotham
    label.TextSize = 10
    valLbl.TextXAlignment = Enum.TextXAlignment.Right

    local bar = Instance.new("Frame", row)
    bar.Size = UDim2.new(1, -20, 0, 4)
    bar.Position = UDim2.new(0, 10, 0, 28)
    bar.BackgroundColor3 = Color3.fromRGB(38, 38, 48)
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame", bar)
    fill.Size = UDim2.new((val - min)/(max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(85, 110, 255)
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local dragging = false
    local function update(input)
        local pos = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        val = math.floor(min + (max - min) * pos)
        fill.Size = UDim2.new(pos, 0, 1, 0)
        valLbl.Text = tostring(val)
        callback(val)
    end

    bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true update(i) end end)
    table.insert(connections, UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end))
    table.insert(connections, UserInputService.InputChanged:Connect(function(i) if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then update(i) end end))
end

local function addKeybind(page, locKey, defaultKey, callback)
    local currentKey = defaultKey or Enum.KeyCode.E
    local listening = false

    local row = Instance.new("Frame", page)
    row.Size = UDim2.new(1, 0, 0, 34)
    row.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local kStroke = Instance.new("UIStroke", row)
    kStroke.Thickness = 1
    kStroke.Color = Color3.fromRGB(38, 38, 48)

    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(1, -90, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(220, 220, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left

    registerText(label, locKey)

    local bindBtn = Instance.new("TextButton", row)
    bindBtn.Size = UDim2.new(0, 65, 0, 18)
    bindBtn.Position = UDim2.new(1, -75, 0.5, -9)
    bindBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    bindBtn.Text = currentKey.Name
    bindBtn.TextColor3 = Color3.fromRGB(180, 180, 190)
    bindBtn.Font = Enum.Font.Gotham
    bindBtn.TextSize = 10
    Instance.new("UICorner", bindBtn).CornerRadius = UDim.new(0, 4)

    bindBtn.MouseButton1Click:Connect(function() listening = true bindBtn.Text = "..." end)
    table.insert(connections, UserInputService.InputBegan:Connect(function(inp, proc)
        if listening and inp.UserInputType == Enum.UserInputType.Keyboard then
            currentKey = inp.KeyCode
            bindBtn.Text = currentKey.Name
            listening = false
            callback(currentKey)
        end
    end))
end

local visualsTab = createTab("visuals", "Visuals")
local espTab = createTab("esp", "ESP")
local navTab = createTab("navigate", "Navigate")
local fovTab = createTab("fov circle", "FOVCircle")
local crosshairsTab = createTab("crosshairs", "Crosshairs")
local skyboxesTab = createTab("skyboxes", "Skyboxes")
local filtersTab = createTab("filters", "Filters")
local ringsTab = createTab("jump rings", "JumpRings")
local settingsTab = createTab("settings", "Settings")

addToggle(visualsTab, "InfiniteStars", false, function(v)
    State.Visuals.GeminiStars = v
    if not v then
        clearAllInfiniteStars()
    end
end)

addSlider(visualsTab, "StarsDensity", 10, 150, 50, function(v)
    State.Visuals.StarDensity = v
end)

addSlider(visualsTab, "StarsRadius", 20, 150, 60, function(v)
    State.Visuals.StarSpawnRadius = v
end)

addToggle(visualsTab, "NightMode", false, function(v)
    State.Visuals.NightMode = v
    Lighting.ClockTime = v and 0 or origLighting.ClockTime
end)

addToggle(visualsTab, "NoFog", false, function(v)
    State.Visuals.NoFog = v
    Lighting.FogEnd = v and 100000 or origLighting.FogEnd
end)

addToggle(visualsTab, "FullBright", false, function(v)
    State.Visuals.FullBright = v
    if v then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.GlobalShadows = false
        Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
    else
        Lighting.Brightness = origLighting.Brightness
        Lighting.ClockTime = origLighting.ClockTime
        Lighting.GlobalShadows = true
        Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
    end
end)

addSlider(visualsTab, "CamFOV", 70, 120, 70, function(v)
    State.Visuals.CamFOV = v
    if State.Visuals.ZoomMode == "1x" then
        Camera.FieldOfView = v
    end
end)

addButton(visualsTab, "Zoom1x", function() applyZoom("1x") end)
addButton(visualsTab, "Zoom10x", function() applyZoom("10x") end)
addButton(visualsTab, "Zoom100x", function() applyZoom("100x") end)
addButton(visualsTab, "Zoom1000x", function() applyZoom("1000x") end)

addToggle(espTab, "EnableESP", true, function(v)
    State.ESP.Enabled = v
end)

addSlider(espTab, "ESPRadius", 50, 2000, 500, function(v)
    State.ESP.Radius = v
end)

addToggle(espTab, "ShowTeamTags", true, function(v)
    State.ESP.ShowTeamTags = v
end)

addToggle(espTab, "TeamColorChams", true, function(v)
    State.ESP.TeamColorChams = v
end)

addToggle(espTab, "ChamsHighlight", true, function(v)
    State.ESP.Chams = v
end)

addToggle(espTab, "HoverInfo", true, function(v)
    State.ESP.HoverHUD = v
end)

addButton(espTab, "Chams: Neon Blue", function()
    State.ESP.TeamColorChams = false
    State.ESP.ChamsColor = Color3.fromRGB(100, 150, 255)
end)

addButton(espTab, "Chams: Neon Red", function()
    State.ESP.TeamColorChams = false
    State.ESP.ChamsColor = Color3.fromRGB(255, 75, 75)
end)

addButton(espTab, "Chams: Neon Green", function()
    State.ESP.TeamColorChams = false
    State.ESP.ChamsColor = Color3.fromRGB(75, 255, 125)
end)

addToggle(navTab, "EnableTracer", false, function(v)
    State.Navigate.Active = v
end)

addSlider(navTab, "TracerThickness", 1, 6, 2, function(v)
    State.Navigate.TracerThickness = v
end)

addButton(navTab, "Tracer: Neon Cyan", function() State.Navigate.TracerColor = Color3.fromRGB(0, 255, 170) end)
addButton(navTab, "Tracer: Neon Purple", function() State.Navigate.TracerColor = Color3.fromRGB(200, 90, 255) end)
addButton(navTab, "Tracer: Neon Yellow", function() State.Navigate.TracerColor = Color3.fromRGB(255, 230, 60) end)
addButton(navTab, "Tracer: Neon Red", function() State.Navigate.TracerColor = Color3.fromRGB(255, 60, 60) end)

local navPlayerContainer = Instance.new("Frame", navTab)
navPlayerContainer.Size = UDim2.new(1, 0, 0, 0)
navPlayerContainer.BackgroundTransparency = 1
local navPlayerList = Instance.new("UIListLayout", navPlayerContainer)
navPlayerList.Padding = UDim.new(0, 4)

local function refreshNavPlayerList()
    navPlayerContainer:ClearAllChildren()
    Instance.new("UIListLayout", navPlayerContainer).Padding = UDim.new(0, 4)

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local isSelected = (State.Navigate.TargetPlayer == p)
            local tName, tCol = getPlayerTeam(p)
            local pBtn = Instance.new("TextButton", navPlayerContainer)
            pBtn.Size = UDim2.new(1, 0, 0, 28)
            pBtn.BackgroundColor3 = isSelected and Color3.fromRGB(40, 55, 95) or Color3.fromRGB(22, 22, 28)
            pBtn.Text = string.format("%s [%s]", p.DisplayName, tName)
            pBtn.TextColor3 = isSelected and Color3.fromRGB(140, 190, 255) or tCol
            pBtn.Font = Enum.Font.GothamMedium
            pBtn.TextSize = 11
            Instance.new("UICorner", pBtn).CornerRadius = UDim.new(0, 6)

            local stroke = Instance.new("UIStroke", pBtn)
            stroke.Thickness = 1
            stroke.Color = isSelected and Color3.fromRGB(80, 130, 255) or Color3.fromRGB(38, 38, 48)

            pBtn.MouseButton1Click:Connect(function()
                State.Navigate.TargetPlayer = p
                State.Navigate.Active = true
                refreshNavPlayerList()
            end)
        end
    end
    navPlayerContainer.Size = UDim2.new(1, 0, 0, #navPlayerContainer:GetChildren() * 32)
end

addButton(navTab, "RefreshList", refreshNavPlayerList)
refreshNavPlayerList()
table.insert(connections, Players.PlayerAdded:Connect(refreshNavPlayerList))
table.insert(connections, Players.PlayerRemoving:Connect(refreshNavPlayerList))

addToggle(fovTab, "EnableFOVCircle", true, function(v)
    State.Visuals.FOVCircle = v
end)

addToggle(fovTab, "FollowMouse", true, function(v)
    State.Visuals.FOVCircleFollowMouse = v
end)

addSlider(fovTab, "CircleRadius", 30, 400, 140, function(v)
    State.Visuals.FOVCircleRadius = v
end)

addSlider(fovTab, "StrokeThickness", 1, 6, 2, function(v)
    State.Visuals.FOVCircleThickness = v
end)

addButton(fovTab, "Color: Neon Blue", function() State.Visuals.FOVCircleColor = Color3.fromRGB(110, 170, 255) end)
addButton(fovTab, "Color: Neon Purple", function() State.Visuals.FOVCircleColor = Color3.fromRGB(180, 110, 255) end)
addButton(fovTab, "Color: Neon Red", function() State.Visuals.FOVCircleColor = Color3.fromRGB(255, 60, 60) end)
addButton(fovTab, "Color: Neon Lime", function() State.Visuals.FOVCircleColor = Color3.fromRGB(80, 255, 120) end)
addButton(fovTab, "Color: Pure White", function() State.Visuals.FOVCircleColor = Color3.fromRGB(255, 255, 255) end)

addButton(crosshairsTab, "Crosshair: Off", function()
    State.Visuals.CrosshairType = "Off"
    updateCrosshair()
end)
addButton(crosshairsTab, "Crosshair: Dot (Red)", function()
    State.Visuals.CrosshairType = "Dot"
    updateCrosshair()
end)
addButton(crosshairsTab, "Crosshair: Classic Cross", function()
    State.Visuals.CrosshairType = "Classic Cross"
    updateCrosshair()
end)
addButton(crosshairsTab, "Crosshair: Circle Scope", function()
    State.Visuals.CrosshairType = "Circle Scope"
    updateCrosshair()
end)
addButton(crosshairsTab, "Crosshair: Sniper T-Shape", function()
    State.Visuals.CrosshairType = "Sniper T-Shape"
    updateCrosshair()
end)

addButton(skyboxesTab, "Sky: Default", function() applySkybox("Default") end)
addButton(skyboxesTab, "Sky: Space Galaxy", function() applySkybox("Space Galaxy") end)
addButton(skyboxesTab, "Sky: Purple Neon", function() applySkybox("Purple Neon") end)
addButton(skyboxesTab, "Sky: Red Sunset", function() applySkybox("RedSunset") end)
addButton(skyboxesTab, "Sky: Blue Night", function() applySkybox("Blue Night") end)
addButton(skyboxesTab, "Sky: Green Cyber", function() applySkybox("Green Cyber") end)
addButton(skyboxesTab, "Sky: Apocalypse Sky", function() applySkybox("Apocalypse Sky") end)
addButton(skyboxesTab, "Sky: Dark Void", function() applySkybox("Dark Void") end)
addButton(skyboxesTab, "Sky: Morning Clouds", function() applySkybox("Morning Clouds") end)
addButton(skyboxesTab, "Sky: Blood Red", function() applySkybox("Blood Red") end)
addButton(skyboxesTab, "Sky: Overcast Grey", function() applySkybox("Overcast Grey") end)

addButton(filtersTab, "Filter: Default", function() applyAtmosphereFilter("Default") end)
addButton(filtersTab, "Filter: Cyberpunk Neon", function() applyAtmosphereFilter("Cyberpunk Neon") end)
addButton(filtersTab, "Filter: Blood Moon", function() applyAtmosphereFilter("Blood Moon") end)
addButton(filtersTab, "Filter: Matrix Green", function() applyAtmosphereFilter("Matrix Green") end)
addButton(filtersTab, "Filter: Noir Film", function() applyAtmosphereFilter("Noir Film (Ч/Б)") end)
addButton(filtersTab, "Filter: Deep Dream", function() applyAtmosphereFilter("Deep Dream") end)
addButton(filtersTab, "Filter: Warm Sunset", function() applyAtmosphereFilter("Warm Sunset") end)
addButton(filtersTab, "Filter: Cold Arctic", function() applyAtmosphereFilter("Cold Arctic") end)

addToggle(ringsTab, "EnableJumpRings", true, function(v) State.Visuals.JumpRings = v end)
addSlider(ringsTab, "RingSize", 4, 30, 10, function(v) State.Visuals.JumpRingSize = v end)
addSlider(ringsTab, "RingFade", 3, 20, 8, function(v) State.Visuals.JumpRingDuration = v / 10 end)

addButton(ringsTab, "Color: Neon Cyan", function() State.Visuals.JumpRingColor = Color3.fromRGB(80, 220, 255) end)
addButton(ringsTab, "Color: Neon Purple", function() State.Visuals.JumpRingColor = Color3.fromRGB(180, 80, 255) end)
addButton(ringsTab, "Color: Neon Red", function() State.Visuals.JumpRingColor = Color3.fromRGB(255, 60, 60) end)
addButton(ringsTab, "Color: Neon Lime", function() State.Visuals.JumpRingColor = Color3.fromRGB(80, 255, 120) end)
addButton(ringsTab, "Color: Pure White", function() State.Visuals.JumpRingColor = Color3.fromRGB(255, 255, 255) end)

addKeybind(settingsTab, "MenuToggleKey", Enum.KeyCode.RightShift, function(k)
    State.Settings.ToggleKey = k
end)

addToggle(settingsTab, "EnableADS", false, function(v)
    State.Settings.ADS = v
    ADSBar.Visible = v
end)

local langRow = Instance.new("Frame", settingsTab)
langRow.Size = UDim2.new(1, 0, 0, 36)
langRow.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
Instance.new("UICorner", langRow).CornerRadius = UDim.new(0, 6)

local langRowStroke = Instance.new("UIStroke", langRow)
langRowStroke.Thickness = 1
langRowStroke.Color = Color3.fromRGB(38, 38, 48)

local langLabel = Instance.new("TextLabel", langRow)
langLabel.Size = UDim2.new(1, -120, 1, 0)
langLabel.Position = UDim2.new(0, 10, 0, 0)
langLabel.BackgroundTransparency = 1
langLabel.TextColor3 = Color3.fromRGB(220, 220, 230)
langLabel.Font = Enum.Font.Gotham
langLabel.TextSize = 11
langLabel.TextXAlignment = Enum.TextXAlignment.Left
registerText(langLabel, "Language")

local ruBtn = Instance.new("TextButton", langRow)
ruBtn.Size = UDim2.new(0, 45, 0, 22)
ruBtn.Position = UDim2.new(1, -100, 0.5, -11)
ruBtn.BackgroundColor3 = currentLang == "RU" and Color3.fromRGB(85, 110, 255) or Color3.fromRGB(28, 28, 35)
ruBtn.Text = "RU"
ruBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ruBtn.Font = Enum.Font.GothamBold
ruBtn.TextSize = 10
Instance.new("UICorner", ruBtn).CornerRadius = UDim.new(0, 4)

local enBtn = Instance.new("TextButton", langRow)
enBtn.Size = UDim2.new(0, 45, 0, 22)
enBtn.Position = UDim2.new(1, -50, 0.5, -11)
enBtn.BackgroundColor3 = currentLang == "EN" and Color3.fromRGB(85, 110, 255) or Color3.fromRGB(28, 28, 35)
enBtn.Text = "EN"
enBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
enBtn.Font = Enum.Font.GothamBold
enBtn.TextSize = 10
Instance.new("UICorner", enBtn).CornerRadius = UDim.new(0, 4)

ruBtn.MouseButton1Click:Connect(function()
    setLanguage("RU")
    ruBtn.BackgroundColor3 = Color3.fromRGB(85, 110, 255)
    enBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
end)

enBtn.MouseButton1Click:Connect(function()
    setLanguage("EN")
    enBtn.BackgroundColor3 = Color3.fromRGB(85, 110, 255)
    ruBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
end)

local linkSection = Instance.new("Frame", settingsTab)
linkSection.Size = UDim2.new(1, 0, 0, 72)
linkSection.BackgroundTransparency = 1
local linkList = Instance.new("UIListLayout", linkSection)
linkList.Padding = UDim.new(0, 6)

local discordBtn = Instance.new("TextButton", linkSection)
discordBtn.Size = UDim2.new(1, 0, 0, 32)
discordBtn.BackgroundColor3 = Color3.fromRGB(35, 45, 80)
discordBtn.TextColor3 = Color3.fromRGB(180, 200, 255)
discordBtn.Font = Enum.Font.GothamBold
discordBtn.TextSize = 11
Instance.new("UICorner", discordBtn).CornerRadius = UDim.new(0, 6)

local dStroke = Instance.new("UIStroke", discordBtn)
dStroke.Thickness = 1
dStroke.Color = Color3.fromRGB(60, 80, 140)

registerText(discordBtn, "DiscordBtn")

discordBtn.MouseButton1Click:Connect(function()
    local link = "https://discord.gg/s5eRHSYYj"
    if setclipboard then
        setclipboard(link)
    end
    local oldText = discordBtn.Text
    discordBtn.Text = Localization[currentLang].LinkCopied or "Link Copied!"
    discordBtn.TextColor3 = Color3.fromRGB(100, 255, 150)
    task.wait(1.5)
    discordBtn.Text = oldText
    discordBtn.TextColor3 = Color3.fromRGB(180, 200, 255)
end)

local tgBtn = Instance.new("TextButton", linkSection)
tgBtn.Size = UDim2.new(1, 0, 0, 32)
tgBtn.BackgroundColor3 = Color3.fromRGB(25, 45, 65)
tgBtn.TextColor3 = Color3.fromRGB(140, 210, 255)
tgBtn.Font = Enum.Font.GothamBold
tgBtn.TextSize = 11
Instance.new("UICorner", tgBtn).CornerRadius = UDim.new(0, 6)

local tgStroke = Instance.new("UIStroke", tgBtn)
tgStroke.Thickness = 1
tgStroke.Color = Color3.fromRGB(45, 90, 130)

registerText(tgBtn, "TelegramBtn")

tgBtn.MouseButton1Click:Connect(function()
    local link = "https://t.me/TyleveloScript"
    if setclipboard then
        setclipboard(link)
    end
    local oldText = tgBtn.Text
    tgBtn.Text = Localization[currentLang].LinkCopied or "Link Copied!"
    tgBtn.TextColor3 = Color3.fromRGB(100, 255, 150)
    task.wait(1.5)
    tgBtn.Text = oldText
    tgBtn.TextColor3 = Color3.fromRGB(140, 210, 255)
end)

local easterEggRow = Instance.new("Frame", settingsTab)
easterEggRow.Size = UDim2.new(1, 0, 0, 22)
easterEggRow.BackgroundTransparency = 1

local easterEggLabel = Instance.new("TextLabel", easterEggRow)
easterEggLabel.Size = UDim2.new(1, -6, 1, 0)
easterEggLabel.Position = UDim2.new(0, 0, 0, 0)
easterEggLabel.BackgroundTransparency = 1
easterEggLabel.TextColor3 = Color3.fromRGB(75, 85, 115)
easterEggLabel.Font = Enum.Font.GothamMedium
easterEggLabel.TextSize = 10
easterEggLabel.TextXAlignment = Enum.TextXAlignment.Right
registerText(easterEggLabel, "EasterEgg")

table.insert(connections, UserInputService.InputBegan:Connect(function(inp, proc)
    if not proc and inp.KeyCode == State.Settings.ToggleKey then
        toggleMenu()
    end
end))

switchTab("visuals")
