--==================================================
-- TDUONG HUB V2.1
-- Roblox Studio - LocalScript
-- StarterPlayer > StarterPlayerScripts
--==================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local SoundService = game:GetService("SoundService")
local GuiService = game:GetService("GuiService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("TDUONG_HUB")
if old then old:Destroy() end

local ACCENT = Color3.fromRGB(55, 125, 255)
local DARK = Color3.fromRGB(13, 19, 34)
local PANEL = Color3.fromRGB(24, 34, 54)
local WHITE = Color3.fromRGB(240, 245, 255)

local walkSpeed = 16
local jumpPower = 50
local flySpeed = 55
local flying = false
local noclip = false
local infiniteJump = false
local fullbright = false
local noFogEnabled = false
local boostFPS = false
local antiAFK = false
local fovValue = 70
local oldLighting = {}
local savedFogData = nil
local noFogConnection = nil
local savedBoostData = nil
local music
local flyConnection
local flyAttachment
local flyVelocity
local noclipConnection
local jumpRequestConnection
local fovConnection
local idledConnection
local emoteTrack
local savedConfig = {}

-- FREEZE STATE
local frozenEnabled = false

-- ESP STATE & CUSTOMIZATION
local espEnabled = false
local espShowHighlight = true
local espShowNameTag = true
local espTeamColor = false
local espColorName = "RED"
local espColorPresets = {
    RED = { fill = Color3.fromRGB(255, 85, 85), outline = Color3.fromRGB(255, 220, 80) },
    BLUE = { fill = Color3.fromRGB(65, 155, 255), outline = Color3.fromRGB(165, 225, 255) },
    GREEN = { fill = Color3.fromRGB(70, 225, 120), outline = Color3.fromRGB(190, 255, 205) },
    YELLOW = { fill = Color3.fromRGB(255, 205, 65), outline = Color3.fromRGB(255, 245, 175) },
    WHITE = { fill = Color3.fromRGB(235, 242, 255), outline = Color3.fromRGB(255, 255, 255) }
}
local espFolder
local espLoopConnection
local espPlayerAddedConn
local espPlayerRemovingConn

-- SHARED TARGET NAME & REALTIME PLAYER LIST
local selectedTargetName = ""
local activePlayerListContainer = nil
local refreshPlayerListUI = nil

-- SETTP & WAYPOINTS STATE
local savedSetTP = nil
local savedWaypoints = { nil, nil, nil }
local tpTargetIndex = 1
local clickTPEnabled = false
local clickTool
local clickToolConn

-- PORTAL A <-> B STATE (2 MODES: "FRONT" / "CLICK")
local portalToolEnabled = false
local portalPlacementMode = "FRONT"
local portalColorName = "CYAN"
local portalColorPresets = {
    CYAN = { a = Color3.fromRGB(0, 170, 255), b = Color3.fromRGB(255, 110, 40) },
    PURPLE = { a = Color3.fromRGB(165, 90, 255), b = Color3.fromRGB(75, 225, 160) },
    NEON = { a = Color3.fromRGB(70, 235, 125), b = Color3.fromRGB(255, 80, 130) }
}
local portalTool
local portalToolConn
local portalA
local portalB
local portalAConn
local portalBConn
local portalCooldown = false

-- FUN STATE (HEADSIT / FOLLOW / SPIN / SIT / LAY)
local headsitEnabled = false
local headsitTargetName = ""
local headsitConnection

local followEnabled = false
local followTargetName = ""
local followConnection

local spinEnabled = false
local spinSpeed = 15
local spinConnection

local sittingEnabled = false
local layingEnabled = false
local layConnection
local oldLayAutoRotate

-- SPECTATE STATE
local spectateEnabled = false
local spectateTargetName = ""
local spectateConnection

-- SEARCH STATE
local searchQuery = ""
local currentPage = "HOME"

local emoteLoaderURL = "https://raw.githubusercontent.com/Gazer-Ha/Free-emote/refs/heads/main/Delta%20mad%20stuffs"
local loadingEmote = false

local function character()
    return player.Character or player.CharacterAdded:Wait()
end

local function humanoid()
    local c = player.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function rootPart()
    local c = player.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 9)
    c.Parent = obj
end

local function outline(obj, color)
    local s = Instance.new("UIStroke")
    s.Color = color or ACCENT
    s.Thickness = 1
    s.Transparency = 0.25
    s.Parent = obj
end

local function makeDraggable(obj, handle)
    local dragging = false
    local startPos
    local startInput

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input.Position
            startPos = obj.Position
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local delta = input.Position - startInput
            obj.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

--==================================================
-- SCREEN GUI
--==================================================

local gui = Instance.new("ScreenGui")
gui.Name = "TDUONG_HUB"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(760, 450)
main.Position = UDim2.new(0.5, -380, 0.5, -225)
main.BackgroundColor3 = DARK
main.BackgroundTransparency = 0.06
main.BorderSizePixel = 0
main.Visible = true
main.Parent = gui
corner(main, 16)
outline(main)

-- HEADER
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 55)
header.BackgroundColor3 = Color3.fromRGB(19, 28, 48)
header.BorderSizePixel = 0
header.Parent = main
corner(header, 15)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -150, 1, 0)
title.Position = UDim2.fromOffset(18, 0)
title.BackgroundTransparency = 1
title.Text = "TDUONG HUB  |  V2.1"
title.TextColor3 = WHITE
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local function headerButton(text, x, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(38, 34)
    b.Position = UDim2.new(1, x, 0, 10)
    b.BackgroundColor3 = color
    b.Text = text
    b.TextColor3 = WHITE
    b.Font = Enum.Font.GothamBold
    b.TextSize = 17
    b.Parent = header
    corner(b, 8)
    return b
end

local minimize = headerButton("—", -88, PANEL)
local close = headerButton("×", -45, Color3.fromRGB(190, 55, 70))

makeDraggable(main, header)

-- SIDEBAR
local sidebar = Instance.new("ScrollingFrame")
sidebar.Position = UDim2.fromOffset(12, 67)
sidebar.Size = UDim2.new(0, 155, 1, -80)
sidebar.BackgroundColor3 = Color3.fromRGB(18, 26, 43)
sidebar.BorderSizePixel = 0
sidebar.ScrollBarThickness = 3
sidebar.ScrollBarImageColor3 = ACCENT
sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
sidebar.CanvasSize = UDim2.new()
sidebar.Parent = main
corner(sidebar, 12)

local sidebarLayout = Instance.new("UIListLayout")
sidebarLayout.Padding = UDim.new(0, 6)
sidebarLayout.Parent = sidebar

local sidebarPadding = Instance.new("UIPadding")
sidebarPadding.PaddingTop = UDim.new(0, 8)
sidebarPadding.PaddingLeft = UDim.new(0, 7)
sidebarPadding.PaddingRight = UDim.new(0, 7)
sidebarPadding.PaddingBottom = UDim.new(0, 8)
sidebarPadding.Parent = sidebar

-- PAGE AREA
local pageArea = Instance.new("Frame")
pageArea.Position = UDim2.fromOffset(180, 67)
pageArea.Size = UDim2.new(1, -192, 1, -80)
pageArea.BackgroundTransparency = 1
pageArea.Parent = main

local pageTitle = Instance.new("TextLabel")
pageTitle.Size = UDim2.new(0.45, 0, 0, 35)
pageTitle.BackgroundTransparency = 1
pageTitle.Text = "HOME"
pageTitle.TextColor3 = ACCENT
pageTitle.Font = Enum.Font.GothamBold
pageTitle.TextSize = 19
pageTitle.TextXAlignment = Enum.TextXAlignment.Left
pageTitle.Parent = pageArea

local searchBox = Instance.new("TextBox")
searchBox.Name = "FeatureSearch"
searchBox.Position = UDim2.new(0.47, 0, 0, 2)
searchBox.Size = UDim2.new(0.52, 0, 0, 31)
searchBox.BackgroundColor3 = PANEL
searchBox.PlaceholderText = "Tìm tính năng (esp, fly, freeze, portal...)"
searchBox.Text = searchQuery
searchBox.TextColor3 = WHITE
searchBox.PlaceholderColor3 = Color3.fromRGB(150, 165, 190)
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.ClearTextOnFocus = false
searchBox.Parent = pageArea
corner(searchBox, 8)
outline(searchBox)

local content = Instance.new("ScrollingFrame")
content.Position = UDim2.fromOffset(0, 40)
content.Size = UDim2.new(1, -5, 1, -42)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarThickness = 4
content.ScrollBarImageColor3 = ACCENT
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.CanvasSize = UDim2.new()
content.Parent = pageArea

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 9)
layout.Parent = content

local padding = Instance.new("UIPadding")
padding.PaddingRight = UDim.new(0, 8)
padding.PaddingBottom = UDim.new(0, 10)
padding.Parent = content

--==================================================
-- FLOATING OPEN BUTTON & FLOATING FREEZE BUTTON
--==================================================

local openButton = Instance.new("TextButton")
openButton.Name = "TDUONG_OPEN"
openButton.Size = UDim2.fromOffset(55, 55)
openButton.Position = UDim2.new(0, 18, 0.55, 0)
openButton.BackgroundColor3 = Color3.fromRGB(20, 32, 55)
openButton.Text = "TD"
openButton.TextColor3 = WHITE
openButton.Font = Enum.Font.GothamBlack
openButton.TextSize = 20
openButton.Parent = gui
corner(openButton, 100)
outline(openButton)
makeDraggable(openButton, openButton)

openButton.Activated:Connect(function()
    main.Visible = not main.Visible
end)

minimize.Activated:Connect(function()
    main.Visible = false
end)

local freezeFloatingButton = Instance.new("TextButton")
freezeFloatingButton.Name = "TDUONG_FREEZE_BTN"
freezeFloatingButton.Size = UDim2.fromOffset(56, 40)
freezeFloatingButton.Position = UDim2.new(0, 18, 0.45, 0)
freezeFloatingButton.BackgroundColor3 = PANEL
freezeFloatingButton.Text = "FRZ: OFF"
freezeFloatingButton.TextColor3 = WHITE
freezeFloatingButton.Font = Enum.Font.GothamBold
freezeFloatingButton.TextSize = 11
freezeFloatingButton.Parent = gui
corner(freezeFloatingButton, 10)
outline(freezeFloatingButton)
makeDraggable(freezeFloatingButton, freezeFloatingButton)

local function syncFreezeButtons()
    if frozenEnabled then
        freezeFloatingButton.Text = "FRZ: ON"
        freezeFloatingButton.BackgroundColor3 = Color3.fromRGB(30, 120, 75)
    else
        freezeFloatingButton.Text = "FRZ: OFF"
        freezeFloatingButton.BackgroundColor3 = PANEL
    end
end

local function setFreeze(on)
    frozenEnabled = on
    local root = rootPart()
    if root then
        if on then
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            root.Anchored = true
        else
            root.Anchored = false
        end
    end
    syncFreezeButtons()
end

freezeFloatingButton.Activated:Connect(function()
    setFreeze(not frozenEnabled)
end)

--==================================================
-- FPS / PING OVERLAY
--==================================================

local monitor = Instance.new("Frame")
monitor.Name = "TDUONG_PERFORMANCE"
monitor.Size = UDim2.fromOffset(155, 67)
monitor.Position = UDim2.new(1, -175, 0, 25)
monitor.BackgroundColor3 = DARK
monitor.BackgroundTransparency = 0.08
monitor.Parent = gui
corner(monitor, 10)
outline(monitor)

local monitorTitle = Instance.new("TextLabel")
monitorTitle.Size = UDim2.new(1, -35, 0, 22)
monitorTitle.Position = UDim2.fromOffset(9, 2)
monitorTitle.BackgroundTransparency = 1
monitorTitle.Text = "TDUONG STATUS"
monitorTitle.TextColor3 = ACCENT
monitorTitle.Font = Enum.Font.GothamBold
monitorTitle.TextSize = 10
monitorTitle.TextXAlignment = Enum.TextXAlignment.Left
monitorTitle.Parent = monitor

local hideMonitor = Instance.new("TextButton")
hideMonitor.Size = UDim2.fromOffset(24, 22)
hideMonitor.Position = UDim2.new(1, -27, 0, 2)
hideMonitor.BackgroundTransparency = 1
hideMonitor.Text = "−"
hideMonitor.TextColor3 = WHITE
hideMonitor.Font = Enum.Font.GothamBold
hideMonitor.TextSize = 16
hideMonitor.Parent = monitor

local fpsLabel = Instance.new("TextLabel")
fpsLabel.Position = UDim2.fromOffset(10, 27)
fpsLabel.Size = UDim2.new(0.48, 0, 0, 25)
fpsLabel.BackgroundTransparency = 1
fpsLabel.Text = "FPS: --"
fpsLabel.TextColor3 = WHITE
fpsLabel.Font = Enum.Font.GothamBold
fpsLabel.TextSize = 13
fpsLabel.Parent = monitor

local pingLabel = Instance.new("TextLabel")
pingLabel.Position = UDim2.new(0.5, 0, 0, 27)
pingLabel.Size = UDim2.new(0.48, -5, 0, 25)
pingLabel.BackgroundTransparency = 1
pingLabel.Text = "PING: --"
pingLabel.TextColor3 = WHITE
pingLabel.Font = Enum.Font.GothamBold
pingLabel.TextSize = 13
pingLabel.Parent = monitor

makeDraggable(monitor, monitorTitle)

local monitorToggle = Instance.new("TextButton")
monitorToggle.Size = UDim2.fromOffset(38, 30)
monitorToggle.Position = UDim2.new(1, -48, 0, 100)
monitorToggle.BackgroundColor3 = PANEL
monitorToggle.Text = "FPS"
monitorToggle.TextColor3 = WHITE
monitorToggle.Font = Enum.Font.GothamBold
monitorToggle.TextSize = 11
monitorToggle.Visible = false
monitorToggle.Parent = gui
corner(monitorToggle, 8)

monitorToggle.Activated:Connect(function()
    monitor.Visible = true
    monitorToggle.Visible = false
end)

hideMonitor.Activated:Connect(function()
    monitor.Visible = false
    monitorToggle.Visible = true
end)

local frames = 0
local lastFPS = os.clock()
local currentFPS = 0

RunService.RenderStepped:Connect(function()
    frames += 1
    local now = os.clock()
    if now - lastFPS >= 1 then
        currentFPS = frames
        frames = 0
        lastFPS = now
    end
end)

local function getPing()
    local ok, value = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    if ok then return math.floor(value) end
    return nil
end

task.spawn(function()
    while gui.Parent do
        fpsLabel.Text = "FPS: " .. currentFPS
        local ping = getPing()
        pingLabel.Text = ping and ("PING: " .. ping .. " ms") or "PING: --"
        task.wait(1)
    end
end)

--==================================================
-- MINI FLY GUI
--==================================================

local flyMini = Instance.new("Frame")
flyMini.Name = "TDUONG_MINI_FLY"
flyMini.Size = UDim2.fromOffset(220, 185)
flyMini.Position = UDim2.new(0.5, -110, 0.65, -90)
flyMini.BackgroundColor3 = DARK
flyMini.Visible = false
flyMini.Parent = gui
corner(flyMini, 12)
outline(flyMini)

local flyHeader = Instance.new("TextLabel")
flyHeader.Size = UDim2.new(1, -38, 0, 35)
flyHeader.Position = UDim2.fromOffset(10, 0)
flyHeader.BackgroundTransparency = 1
flyHeader.Text = "TDUONG MINI FLY"
flyHeader.TextColor3 = ACCENT
flyHeader.Font = Enum.Font.GothamBold
flyHeader.TextSize = 13
flyHeader.TextXAlignment = Enum.TextXAlignment.Left
flyHeader.Parent = flyMini

local flyClose = Instance.new("TextButton")
flyClose.Size = UDim2.fromOffset(28, 27)
flyClose.Position = UDim2.new(1, -33, 0, 4)
flyClose.BackgroundColor3 = Color3.fromRGB(175, 55, 65)
flyClose.Text = "×"
flyClose.TextColor3 = WHITE
flyClose.Font = Enum.Font.GothamBold
flyClose.TextSize = 15
flyClose.Parent = flyMini
corner(flyClose, 7)

makeDraggable(flyMini, flyHeader)

local function flyButton(text, pos, size)
    local b = Instance.new("TextButton")
    b.Size = size or UDim2.fromOffset(90, 36)
    b.Position = pos
    b.BackgroundColor3 = PANEL
    b.Text = text
    b.TextColor3 = WHITE
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.Parent = flyMini
    corner(b, 8)
    return b
end

local flyToggle = flyButton(
    "FLY: OFF",
    UDim2.fromOffset(10, 43),
    UDim2.new(1, -20, 0, 35)
)

local upButton = flyButton("UP ▲", UDim2.fromOffset(10, 87))
local downButton = flyButton("DOWN ▼", UDim2.fromOffset(118, 87))
local slowerButton = flyButton("SPEED −", UDim2.fromOffset(10, 132))
local fasterButton = flyButton("SPEED +", UDim2.fromOffset(118, 132))

local upHeld = false
local downHeld = false

--==================================================
-- FLY V2.1 (FLYGUIV3 STYLE CAMERA + VERTICAL)
--==================================================

local function clearFlyObjects()
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end

    if flyVelocity then
        flyVelocity:Destroy()
        flyVelocity = nil
    end

    if flyAttachment then
        flyAttachment:Destroy()
        flyAttachment = nil
    end
end

local function stopFly()
    flying = false
    upHeld = false
    downHeld = false

    clearFlyObjects()

    local hum = humanoid()
    if hum then
        hum.PlatformStand = false
    end

    local root = rootPart()
    if root then
        root.AssemblyLinearVelocity = Vector3.zero
    end

    flyToggle.Text = "FLY: OFF"
    flyToggle.BackgroundColor3 = PANEL
end

local function startFly()
    if flying then return end

    local hum = humanoid()
    local root = rootPart()

    if not hum or not root then return end

    clearFlyObjects()

    flying = true
    hum.Sit = false

    flyAttachment = Instance.new("Attachment")
    flyAttachment.Name = "TDUONG_FLY_ATTACHMENT"
    flyAttachment.Parent = root

    flyVelocity = Instance.new("LinearVelocity")
    flyVelocity.Name = "TDUONG_FLY_VELOCITY"
    flyVelocity.Attachment0 = flyAttachment
    flyVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
    flyVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
    flyVelocity.ForceLimitsEnabled = false
    flyVelocity.VectorVelocity = Vector3.zero
    flyVelocity.Parent = root

    flyToggle.Text = "FLY: ON"
    flyToggle.BackgroundColor3 = Color3.fromRGB(30, 120, 75)

    flyConnection = RunService.Heartbeat:Connect(function()
        if not flying or not root.Parent or not hum.Parent then
            stopFly()
            return
        end

        local camera = workspace.CurrentCamera
        if not camera then
            flyVelocity.VectorVelocity = Vector3.zero
            return
        end

        local camCF = camera.CFrame
        local moveDir = hum.MoveDirection
        local moveVel = Vector3.zero

        if moveDir.Magnitude > 0.05 then
            local localMove = camCF:VectorToObjectSpace(moveDir)
            local forwardVec = camCF.LookVector * (-localMove.Z)
            local rightVec = camCF.RightVector * localMove.X
            moveVel = (forwardVec + rightVec)
            if moveVel.Magnitude > 1 then
                moveVel = moveVel.Unit
            end
            moveVel = moveVel * flySpeed
        end

        local verticalSpeed = 0
        if upHeld or UIS:IsKeyDown(Enum.KeyCode.Space) then
            verticalSpeed += flySpeed
        end
        if downHeld or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
            verticalSpeed -= flySpeed
        end

        local finalVel = moveVel + Vector3.new(0, verticalSpeed, 0)
        flyVelocity.VectorVelocity = finalVel

        if moveDir.Magnitude > 0.05 then
            local lookTarget = root.Position + Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
            if (lookTarget - root.Position).Magnitude > 0.01 then
                root.CFrame = CFrame.lookAt(root.Position, lookTarget)
            end
        end
    end)
end

flyToggle.Activated:Connect(function()
    if flying then
        stopFly()
    else
        startFly()
    end
end)

local function holdButton(button, callbackStart, callbackEnd)
    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            callbackStart()
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            callbackEnd()
        end
    end)
end

holdButton(
    upButton,
    function() upHeld = true end,
    function() upHeld = false end
)

holdButton(
    downButton,
    function() downHeld = true end,
    function() downHeld = false end
)

slowerButton.Activated:Connect(function()
    flySpeed = math.max(10, flySpeed - 5)
end)

fasterButton.Activated:Connect(function()
    flySpeed = math.min(200, flySpeed + 5)
end)

flyClose.Activated:Connect(function()
    stopFly()
    flyMini.Visible = false
end)

--==================================================
-- CONTENT HELPERS & SEARCHABLE ITEMS
--==================================================

local function clearContent()
    activePlayerListContainer = nil
    refreshPlayerListUI = nil

    for _, child in ipairs(content:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end
end

local function matchesSearch(text)
    local q = string.lower(string.match(searchQuery or "", "^%s*(.-)%s*$") or "")
    if q == "" then return true end
    return string.find(string.lower(text or ""), q, 1, true) ~= nil
end

local function section(text)
    if not matchesSearch(text) then return nil end

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -5, 0, 27)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = ACCENT
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = content
    return label
end

local function info(text)
    if not matchesSearch(text) then return nil end

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -5, 0, 38)
    label.BackgroundColor3 = PANEL
    label.Text = text
    label.TextColor3 = WHITE
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextWrapped = true
    label.Parent = content
    corner(label, 8)
    return label
end

local function button(text, callback)
    if not matchesSearch(text) then return nil end

    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -5, 0, 40)
    b.BackgroundColor3 = PANEL
    b.Text = text
    b.TextColor3 = WHITE
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 13
    b.Parent = content
    corner(b, 9)
    outline(b)

    b.Activated:Connect(function()
        if callback then callback(b) end
    end)

    return b
end

local function input(placeholder, value)
    if searchQuery ~= "" and not matchesSearch(placeholder .. " " .. (value or "")) then
        return nil
    end

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -5, 0, 40)
    box.BackgroundColor3 = PANEL
    box.PlaceholderText = placeholder
    box.Text = value or ""
    box.TextColor3 = WHITE
    box.PlaceholderColor3 = Color3.fromRGB(150, 160, 180)
    box.Font = Enum.Font.Gotham
    box.TextSize = 13
    box.ClearTextOnFocus = false
    box.Parent = content
    corner(box, 9)
    return box
end

--==================================================
-- PLAYER MATCH, LIVE PLAYER PICKER & FUN
--==================================================

local function findPlayerByPartialName(queryText)
    if not queryText or queryText == "" then
        return nil
    end

    local cleaned = string.gsub(queryText, "^@", "")
    cleaned = string.lower(string.match(cleaned, "^%s*(.-)%s*$") or "")
    if cleaned == "" then
        return nil
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local uname = string.lower(plr.Name)
            local dname = string.lower(plr.DisplayName)
            if string.sub(uname, 1, #cleaned) == cleaned
            or string.sub(dname, 1, #cleaned) == cleaned then
                return plr
            end
        end
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local uname = string.lower(plr.Name)
            local dname = string.lower(plr.DisplayName)
            if string.find(uname, cleaned, 1, true)
            or string.find(dname, cleaned, 1, true) then
                return plr
            end
        end
    end

    return nil
end

local function addLivePlayerPicker(targetBox)
    if searchQuery ~= "" and not matchesSearch("danh sách người chơi player picker") then
        return
    end

    local holder = Instance.new("Frame")
    holder.Name = "LivePlayerPicker"
    holder.Size = UDim2.new(1, -5, 0, 96)
    holder.BackgroundColor3 = Color3.fromRGB(18, 26, 43)
    holder.BorderSizePixel = 0
    holder.Parent = content
    corner(holder, 9)
    outline(holder)

    local topBar = Instance.new("Frame")
    topBar.Size = UDim2.new(1, 0, 0, 26)
    topBar.BackgroundTransparency = 1
    topBar.Parent = holder

    local lbl = Instance.new("TextLabel")
    lbl.Position = UDim2.fromOffset(10, 0)
    lbl.Size = UDim2.new(1, -86, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = "NGƯỜI CHƠI TRONG PHÒNG (BẤM ĐỂ CHỌN)"
    lbl.TextColor3 = ACCENT
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = topBar

    local refreshBtn = Instance.new("TextButton")
    refreshBtn.Position = UDim2.new(1, -72, 0, 3)
    refreshBtn.Size = UDim2.fromOffset(64, 20)
    refreshBtn.BackgroundColor3 = PANEL
    refreshBtn.Text = "LÀM MỚI"
    refreshBtn.TextColor3 = WHITE
    refreshBtn.Font = Enum.Font.GothamBold
    refreshBtn.TextSize = 10
    refreshBtn.Parent = topBar
    corner(refreshBtn, 6)

    local listScroll = Instance.new("ScrollingFrame")
    listScroll.Position = UDim2.fromOffset(6, 28)
    listScroll.Size = UDim2.new(1, -12, 1, -34)
    listScroll.BackgroundTransparency = 1
    listScroll.BorderSizePixel = 0
    listScroll.ScrollBarThickness = 3
    listScroll.ScrollBarImageColor3 = ACCENT
    listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    listScroll.CanvasSize = UDim2.new()
    listScroll.Parent = holder

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 4)
    listLayout.Parent = listScroll

    local function rebuildList()
        for _, child in ipairs(listScroll:GetChildren()) do
            if child:IsA("TextButton") or child:IsA("TextLabel") then
                child:Destroy()
            end
        end

        local others = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= player then
                table.insert(others, plr)
            end
        end

        if #others == 0 then
            local emptyLbl = Instance.new("TextLabel")
            emptyLbl.Size = UDim2.new(1, 0, 0, 24)
            emptyLbl.BackgroundTransparency = 1
            emptyLbl.Text = "Không có người chơi khác trong server."
            emptyLbl.TextColor3 = Color3.fromRGB(165, 175, 195)
            emptyLbl.Font = Enum.Font.Gotham
            emptyLbl.TextSize = 11
            emptyLbl.Parent = listScroll
            return
        end

        for _, plr in ipairs(others) do
            local itemBtn = Instance.new("TextButton")
            itemBtn.Size = UDim2.new(1, -4, 0, 26)
            itemBtn.BackgroundColor3 = PANEL
            itemBtn.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
            itemBtn.TextColor3 = WHITE
            itemBtn.Font = Enum.Font.GothamSemibold
            itemBtn.TextSize = 11
            itemBtn.Parent = listScroll
            corner(itemBtn, 6)

            itemBtn.Activated:Connect(function()
                selectedTargetName = plr.Name
                if targetBox then
                    targetBox.Text = plr.Name
                end
            end)
        end
    end

    refreshBtn.Activated:Connect(rebuildList)
    activePlayerListContainer = holder
    refreshPlayerListUI = rebuildList
    rebuildList()
end

local function setSitting(on)
    sittingEnabled = on
    local h = humanoid()
    if h then
        h.Sit = on
    end
end

local function stopLay()
    layingEnabled = false

    if layConnection then
        layConnection:Disconnect()
        layConnection = nil
    end

    local h = humanoid()
    if h then
        h.PlatformStand = false
        if oldLayAutoRotate ~= nil then
            h.AutoRotate = oldLayAutoRotate
        end
    end
    oldLayAutoRotate = nil

    local root = rootPart()
    if root then
        root.AssemblyLinearVelocity = Vector3.zero
        local pos = root.Position
        local _, yaw, _ = root.CFrame:ToOrientation()
        root.CFrame = CFrame.new(pos) * CFrame.Angles(0, yaw, 0)
    end
end

local function startLay()
    stopLay()

    local h = humanoid()
    local root = rootPart()
    if not h or not root then return end

    layingEnabled = true
    oldLayAutoRotate = h.AutoRotate
    h.AutoRotate = false
    h.Sit = false
    h.PlatformStand = true

    local pos = root.Position
    local _, yaw, _ = root.CFrame:ToOrientation()
    root.CFrame = CFrame.new(pos.X, pos.Y - 1.2, pos.Z)
        * CFrame.Angles(0, yaw, 0)
        * CFrame.Angles(math.rad(90), 0, 0)

    layConnection = RunService.Heartbeat:Connect(function()
        if not layingEnabled then return end
        local curRoot = rootPart()
        local curHum = humanoid()
        if not curRoot or not curHum or curHum.Health <= 0 then
            stopLay()
            return
        end
        curHum.PlatformStand = true
        curRoot.AssemblyLinearVelocity = Vector3.new(0, curRoot.AssemblyLinearVelocity.Y, 0)
    end)
end

local function setLay(on)
    if on then
        startLay()
    else
        stopLay()
    end
end

local function stopHeadsit()
    headsitEnabled = false

    if headsitConnection then
        headsitConnection:Disconnect()
        headsitConnection = nil
    end

    local h = humanoid()
    if h then
        h.Sit = false
    end
end

local function startHeadsit(queryText)
    stopHeadsit()

    local target = findPlayerByPartialName(queryText)
    if not target then
        return false, "KHÔNG TÌM THẤY NGƯỜI CHƠI"
    end

    headsitTargetName = queryText
    selectedTargetName = queryText
    headsitEnabled = true

    local h = humanoid()
    if h then
        h.Sit = true
    end

    headsitConnection = RunService.Heartbeat:Connect(function()
        if not headsitEnabled then return end

        local myRoot = rootPart()
        local myHum = humanoid()
        if not myRoot or not myHum or myHum.Health <= 0 then
            stopHeadsit()
            return
        end

        local liveTarget = findPlayerByPartialName(headsitTargetName) or target
        local tRoot = liveTarget and liveTarget.Character and liveTarget.Character:FindFirstChild("HumanoidRootPart")
        if not tRoot then return end

        myHum.Sit = true
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, -2.2)
    end)

    return true, "HEADSIT: " .. target.DisplayName
end

local function setHeadsit(on, queryText)
    if on then
        return startHeadsit(queryText)
    else
        stopHeadsit()
        return true, "HEADSIT: OFF"
    end
end

local function stopFollow()
    followEnabled = false
    if followConnection then
        followConnection:Disconnect()
        followConnection = nil
    end
end

local function startFollow(queryText)
    stopFollow()

    local target = findPlayerByPartialName(queryText)
    if not target then
        return false, "KHÔNG TÌM THẤY NGƯỜI CHƠI"
    end

    followTargetName = queryText
    selectedTargetName = queryText
    followEnabled = true

    followConnection = RunService.Heartbeat:Connect(function()
        if not followEnabled then return end

        local myRoot = rootPart()
        local myHum = humanoid()
        if not myRoot or not myHum or myHum.Health <= 0 then
            stopFollow()
            return
        end

        local liveTarget = findPlayerByPartialName(followTargetName) or target
        local tRoot = liveTarget and liveTarget.Character and liveTarget.Character:FindFirstChild("HumanoidRootPart")
        if not tRoot then return end

        local behindPos = (tRoot.CFrame * CFrame.new(0, 0, 3.5)).Position
        local dist = (behindPos - myRoot.Position).Magnitude
        if dist > 25 then
            myRoot.AssemblyLinearVelocity = Vector3.zero
            myRoot.CFrame = CFrame.new(behindPos, tRoot.Position)
        else
            myHum:MoveTo(behindPos)
        end
    end)

    return true, "FOLLOW: " .. target.DisplayName
end

local function setFollow(on, queryText)
    if on then
        return startFollow(queryText)
    else
        stopFollow()
        return true, "FOLLOW: OFF"
    end
end

local function stopSpin()
    spinEnabled = false
    if spinConnection then
        spinConnection:Disconnect()
        spinConnection = nil
    end
end

local function startSpin()
    stopSpin()
    spinEnabled = true

    spinConnection = RunService.Heartbeat:Connect(function(dt)
        if not spinEnabled then return end
        local root = rootPart()
        if not root then return end
        root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(spinSpeed * 20) * dt, 0)
    end)
end

local function setSpin(on)
    if on then
        startSpin()
    else
        stopSpin()
    end
end

--==================================================
-- SPECTATE & SERVER (REJOIN / HOP)
--==================================================

local function stopSpectate()
    spectateEnabled = false
    if spectateConnection then
        spectateConnection:Disconnect()
        spectateConnection = nil
    end

    local cam = workspace.CurrentCamera
    local myHum = humanoid()
    if cam and myHum then
        cam.CameraSubject = myHum
    end
end

local function startSpectate(queryText)
    stopSpectate()

    local target = findPlayerByPartialName(queryText)
    if not target then
        return false, "KHÔNG TÌM THẤY NGƯỜI CHƠI"
    end

    spectateTargetName = queryText
    selectedTargetName = queryText
    spectateEnabled = true

    spectateConnection = RunService.RenderStepped:Connect(function()
        if not spectateEnabled then return end
        local cam = workspace.CurrentCamera
        if not cam then return end

        local liveTarget = findPlayerByPartialName(spectateTargetName) or target
        local tHum = liveTarget and liveTarget.Character and liveTarget.Character:FindFirstChildOfClass("Humanoid")
        if tHum then
            cam.CameraSubject = tHum
        end
    end)

    return true, "SPECTATE: " .. target.DisplayName
end

local function setSpectate(on, queryText)
    if on then
        return startSpectate(queryText)
    else
        stopSpectate()
        return true, "SPECTATE: OFF"
    end
end

local function rejoinServer()
    pcall(function()
        if #Players:GetPlayers() <= 1 then
            player:Kick("\nRejoining...")
            task.wait()
            TeleportService:Teleport(game.PlaceId, player)
        else
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
        end
    end)
end

local function serverHop()
    task.spawn(function()
        local ok, result = pcall(function()
            local url = string.format(
                "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100",
                game.PlaceId
            )
            return HttpService:JSONDecode(game:HttpGet(url))
        end)

        if ok and result and result.data then
            for _, srv in ipairs(result.data) do
                if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, player)
                    return
                end
            end
        end

        pcall(function()
            TeleportService:Teleport(game.PlaceId, player)
        end)
    end)
end

--==================================================
-- TELEPORT HELPERS & PORTAL A-B (2 MODES)
--==================================================

local function teleportToCFrame(targetCF)
    local root = rootPart()
    local hum = humanoid()
    if not root or not hum or hum.Health <= 0 or not targetCF then return end

    root.Anchored = false
    frozenEnabled = false
    syncFreezeButtons()
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = targetCF + Vector3.new(0, 3, 0)
end

local function tpToPlayer(queryText)
    local others = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            table.insert(others, plr)
        end
    end

    if #others == 0 then
        return nil
    end

    local chosen = findPlayerByPartialName(queryText)

    if not chosen then
        if tpTargetIndex > #others then
            tpTargetIndex = 1
        end
        chosen = others[tpTargetIndex]
        tpTargetIndex += 1
    end

    local targetRoot = chosen.Character and chosen.Character:FindFirstChild("HumanoidRootPart")
    if targetRoot then
        teleportToCFrame(targetRoot.CFrame * CFrame.new(0, 0, 3))
        return chosen
    end

    return nil
end

local function removeClickTPTool()
    if clickToolConn then
        clickToolConn:Disconnect()
        clickToolConn = nil
    end

    if clickTool and clickTool.Parent then
        clickTool:Destroy()
    end
    clickTool = nil

    local char = player.Character
    if char then
        local equipped = char:FindFirstChild("Teleport Tool")
        if equipped and equipped:IsA("Tool") then
            equipped:Destroy()
        end
    end
end

local function giveClickTPTool()
    removeClickTPTool()

    local backpack = player:FindFirstChildOfClass("Backpack") or player:WaitForChild("Backpack", 5)
    if not backpack then return end

    local tool = Instance.new("Tool")
    tool.Name = "Teleport Tool"
    tool.RequiresHandle = false
    tool.CanBeDropped = false
    tool.Parent = backpack

    clickToolConn = tool.Activated:Connect(function()
        if not clickTPEnabled then return end
        local mouse = player:GetMouse()
        if mouse and mouse.Hit then
            teleportToCFrame(CFrame.new(mouse.Hit.Position))
        end
    end)

    clickTool = tool
end

local function setClickTP(on)
    clickTPEnabled = on
    if on then
        giveClickTPTool()
    else
        removeClickTPTool()
    end
end

local function destroyPortals()
    if portalAConn then
        portalAConn:Disconnect()
        portalAConn = nil
    end
    if portalBConn then
        portalBConn:Disconnect()
        portalBConn = nil
    end
    if portalA and portalA.Parent then
        portalA:Destroy()
    end
    if portalB and portalB.Parent then
        portalB:Destroy()
    end
    portalA = nil
    portalB = nil
end

local function createPortalPart(name, cframe, color)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = Vector3.new(4, 6, 1)
    part.CFrame = cframe
    part.Anchored = true
    part.CanCollide = false
    part.Material = Enum.Material.Neon
    part.Color = color
    part.Transparency = 0.25
    part.Parent = workspace

    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.fromOffset(90, 28)
    billboard.StudsOffset = Vector3.new(0, 4, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = part

    local tag = Instance.new("TextLabel")
    tag.Size = UDim2.fromScale(1, 1)
    tag.BackgroundTransparency = 1
    tag.Text = name
    tag.TextColor3 = WHITE
    tag.TextStrokeTransparency = 0.2
    tag.Font = Enum.Font.GothamBold
    tag.TextSize = 13
    tag.Parent = billboard

    return part
end

local function bindPortalTouch()
    if portalAConn then portalAConn:Disconnect() portalAConn = nil end
    if portalBConn then portalBConn:Disconnect() portalBConn = nil end

    if portalA and portalB then
        portalAConn = portalA.Touched:Connect(function(hit)
            if portalCooldown or not portalB or not portalB.Parent then return end
            local char = player.Character
            if char and hit:IsDescendantOf(char) then
                portalCooldown = true
                teleportToCFrame(portalB.CFrame * CFrame.new(0, 0, -3.5))
                task.wait(0.8)
                portalCooldown = false
            end
        end)

        portalBConn = portalB.Touched:Connect(function(hit)
            if portalCooldown or not portalA or not portalA.Parent then return end
            local char = player.Character
            if char and hit:IsDescendantOf(char) then
                portalCooldown = true
                teleportToCFrame(portalA.CFrame * CFrame.new(0, 0, -3.5))
                task.wait(0.8)
                portalCooldown = false
            end
        end)
    end
end

local function getActivePortalColors()
    return portalColorPresets[portalColorName] or portalColorPresets.CYAN
end

local function placePortalStep(posCF)
    if not posCF then return "LỖI" end
    local pal = getActivePortalColors()

    if not portalA then
        destroyPortals()
        portalA = createPortalPart("PORTAL A", posCF, pal.a)
        return "ĐÃ ĐẶT CỔNG A"
    elseif not portalB then
        portalB = createPortalPart("PORTAL B", posCF, pal.b)
        bindPortalTouch()
        return "ĐÃ ĐẶT CỔNG B (A <-> B)"
    else
        destroyPortals()
        portalA = createPortalPart("PORTAL A", posCF, pal.a)
        return "ĐẶT LẠI CỔNG A"
    end
end

local function removePortalTool()
    if portalToolConn then
        portalToolConn:Disconnect()
        portalToolConn = nil
    end

    if portalTool and portalTool.Parent then
        portalTool:Destroy()
    end
    portalTool = nil

    local char = player.Character
    if char then
        local equipped = char:FindFirstChild("Portal A-B Tool")
        if equipped and equipped:IsA("Tool") then
            equipped:Destroy()
        end
    end
end

local function givePortalTool()
    removePortalTool()

    local backpack = player:FindFirstChildOfClass("Backpack") or player:WaitForChild("Backpack", 5)
    if not backpack then return end

    local tool = Instance.new("Tool")
    tool.Name = "Portal A-B Tool"
    tool.RequiresHandle = false
    tool.CanBeDropped = false
    tool.Parent = backpack

    portalToolConn = tool.Activated:Connect(function()
        if not portalToolEnabled then return end
        local root = rootPart()
        if not root then return end

        local targetCF
        if portalPlacementMode == "CLICK" then
            local mouse = player:GetMouse()
            if mouse and mouse.Hit then
                local hitPos = mouse.Hit.Position
                targetCF = CFrame.new(hitPos + Vector3.new(0, 2.5, 0))
            end
        end

        if not targetCF then
            targetCF = root.CFrame * CFrame.new(0, 0, -4)
        end

        local status = placePortalStep(targetCF)
        warn("TDUONG HUB - PORTAL (" .. portalPlacementMode .. "):", status)
    end)

    portalTool = tool
end

local function setPortalTool(on)
    portalToolEnabled = on
    if on then
        givePortalTool()
    else
        removePortalTool()
        destroyPortals()
    end
end

--==================================================
-- ANTI AFK, FULLBRIGHT (BẢN 1.8), NOFOG (LIÊN TỤC) & ESP NÂNG CAO
--==================================================

local function setAntiAFK(on)
    antiAFK = on

    if idledConnection then
        idledConnection:Disconnect()
        idledConnection = nil
    end

    if on then
        idledConnection = player.Idled:Connect(function()
            if not antiAFK then return end
            pcall(function()
                local vu = game:GetService("VirtualUser")
                local cam = workspace.CurrentCamera
                vu:CaptureController()
                vu:ClickButton2(Vector2.zero, cam and cam.CFrame or CFrame.new())
            end)
        end)
    end
end

local function setFullbright(on)
    fullbright = on

    if on then
        oldLighting = {
            Brightness = Lighting.Brightness,
            ClockTime = Lighting.ClockTime,
            GlobalShadows = Lighting.GlobalShadows,
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient
        }

        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.fromRGB(200, 200, 200)
        Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
    else
        for property, value in pairs(oldLighting) do
            pcall(function()
                Lighting[property] = value
            end)
        end
    end
end

local function applyNoFogValues()
    Lighting.FogStart = 100000
    Lighting.FogEnd = 100000

    for _, child in ipairs(Lighting:GetChildren()) do
        if child:IsA("Atmosphere") then
            if savedFogData and savedFogData.Atmospheres[child] == nil then
                savedFogData.Atmospheres[child] = child.Density
            end
            pcall(function()
                child.Density = 0
            end)
        end
    end
end

local function setNoFog(on)
    if noFogConnection then
        noFogConnection:Disconnect()
        noFogConnection = nil
    end

    if on then
        if not noFogEnabled or not savedFogData then
            local atmospheres = {}
            for _, child in ipairs(Lighting:GetChildren()) do
                if child:IsA("Atmosphere") then
                    atmospheres[child] = child.Density
                end
            end

            savedFogData = {
                FogStart = Lighting.FogStart,
                FogEnd = Lighting.FogEnd,
                FogColor = Lighting.FogColor,
                Atmospheres = atmospheres
            }
        end

        noFogEnabled = true
        applyNoFogValues()

        noFogConnection = RunService.Heartbeat:Connect(function()
            if noFogEnabled then
                applyNoFogValues()
            end
        end)
    else
        noFogEnabled = false
        if savedFogData then
            pcall(function()
                Lighting.FogStart = savedFogData.FogStart
                Lighting.FogEnd = savedFogData.FogEnd
                Lighting.FogColor = savedFogData.FogColor
            end)

            for atm, density in pairs(savedFogData.Atmospheres or {}) do
                if atm and atm.Parent then
                    pcall(function()
                        atm.Density = density
                    end)
                end
            end

            savedFogData = nil
        end
    end
end

local function resolveESPColorsForPlayer(plr)
    if espTeamColor and plr.Team and plr.Team.TeamColor then
        local tc = plr.Team.TeamColor.Color
        return tc, tc
    end
    local preset = espColorPresets[espColorName] or espColorPresets.RED
    return preset.fill, preset.outline
end

local function clearESP()
    espEnabled = false

    if espLoopConnection then
        espLoopConnection:Disconnect()
        espLoopConnection = nil
    end
    if espPlayerAddedConn then
        espPlayerAddedConn:Disconnect()
        espPlayerAddedConn = nil
    end
    if espPlayerRemovingConn then
        espPlayerRemovingConn:Disconnect()
        espPlayerRemovingConn = nil
    end

    if espFolder and espFolder.Parent then
        espFolder:Destroy()
    end
    espFolder = nil
end

local function getOrCreateESPForPlayer(plr)
    if plr == player or not espFolder then return end
    local char = plr.Character
    local tRoot = char and char:FindFirstChild("HumanoidRootPart")
    local head = char and char:FindFirstChild("Head")
    if not char or not tRoot then return end

    local tagName = "ESP_" .. plr.UserId
    local existing = espFolder:FindFirstChild(tagName)
    if existing then
        return existing
    end

    local fillCol, outlineCol = resolveESPColorsForPlayer(plr)

    local holder = Instance.new("Folder")
    holder.Name = tagName
    holder.Parent = espFolder

    local hl = Instance.new("Highlight")
    hl.Name = "ESPHighlight"
    hl.Adornee = char
    hl.FillColor = fillCol
    hl.FillTransparency = 0.65
    hl.OutlineColor = outlineCol
    hl.OutlineTransparency = 0.1
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Enabled = espShowHighlight
    hl.Parent = holder

    local bb = Instance.new("BillboardGui")
    bb.Name = "ESPTag"
    bb.Adornee = head or tRoot
    bb.Size = UDim2.fromOffset(140, 34)
    bb.StudsOffset = Vector3.new(0, 2.5, 0)
    bb.AlwaysOnTop = true
    bb.Enabled = espShowNameTag
    bb.Parent = holder

    local lbl = Instance.new("TextLabel")
    lbl.Name = "Label"
    lbl.Size = UDim2.fromScale(1, 1)
    lbl.BackgroundTransparency = 1
    lbl.Text = plr.DisplayName
    lbl.TextColor3 = WHITE
    lbl.TextStrokeTransparency = 0.15
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.Parent = bb

    return holder
end

local function refreshESPStyleNow()
    if not espEnabled or not espFolder then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local holder = espFolder:FindFirstChild("ESP_" .. plr.UserId)
            if holder then
                local fillCol, outlineCol = resolveESPColorsForPlayer(plr)
                local hl = holder:FindFirstChild("ESPHighlight")
                if hl then
                    hl.Enabled = espShowHighlight
                    hl.FillColor = fillCol
                    hl.OutlineColor = outlineCol
                end
                local bb = holder:FindFirstChild("ESPTag")
                if bb then
                    bb.Enabled = espShowNameTag
                end
            end
        end
    end
end

local function setESP(on)
    clearESP()
    if not on then return end

    espEnabled = true
    espFolder = Instance.new("Folder")
    espFolder.Name = "TDUONG_ESP_FOLDER"
    espFolder.Parent = gui

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            getOrCreateESPForPlayer(plr)
        end
    end

    espPlayerAddedConn = Players.PlayerAdded:Connect(function(plr)
        if not espEnabled or plr == player then return end
        plr.CharacterAdded:Connect(function()
            task.wait(0.3)
            if espEnabled then
                getOrCreateESPForPlayer(plr)
            end
        end)
    end)

    espPlayerRemovingConn = Players.PlayerRemoving:Connect(function(plr)
        if espFolder then
            local found = espFolder:FindFirstChild("ESP_" .. plr.UserId)
            if found then found:Destroy() end
        end
    end)

    espLoopConnection = RunService.RenderStepped:Connect(function()
        if not espEnabled or not espFolder then return end
        local myRoot = rootPart()

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= player then
                local char = plr.Character
                local tRoot = char and char:FindFirstChild("HumanoidRootPart")
                local holder = espFolder:FindFirstChild("ESP_" .. plr.UserId)

                if char and tRoot then
                    if not holder then
                        holder = getOrCreateESPForPlayer(plr)
                    end
                    local fillCol, outlineCol = resolveESPColorsForPlayer(plr)
                    local hl = holder and holder:FindFirstChild("ESPHighlight")
                    if hl then
                        hl.Adornee = char
                        hl.Enabled = espShowHighlight
                        hl.FillColor = fillCol
                        hl.OutlineColor = outlineCol
                    end

                    local bb = holder and holder:FindFirstChild("ESPTag")
                    if bb then
                        bb.Enabled = espShowNameTag
                    end
                    local lbl = bb and bb:FindFirstChild("Label")
                    if lbl then
                        local distText = ""
                        if myRoot then
                            distText = " [" .. math.floor((tRoot.Position - myRoot.Position).Magnitude) .. "m]"
                        end
                        lbl.Text = plr.DisplayName .. distText
                    end
                elseif holder then
                    holder:Destroy()
                end
            end
        end
    end)
end

local function applyFOV(value)
    fovValue = math.clamp(value, 40, 120)
    local cam = workspace.CurrentCamera
    if cam then
        cam.FieldOfView = fovValue
    end
end

if fovConnection then
    fovConnection:Disconnect()
end
fovConnection = RunService.RenderStepped:Connect(function()
    local cam = workspace.CurrentCamera
    if cam and fovValue ~= 70 and math.abs(cam.FieldOfView - fovValue) > 0.05 then
        cam.FieldOfView = fovValue
    end
end)

--==================================================
-- INFINITE JUMP & NOCLIP
--==================================================

local function setInfiniteJump(on)
    infiniteJump = on

    if jumpRequestConnection then
        jumpRequestConnection:Disconnect()
        jumpRequestConnection = nil
    end

    if on then
        jumpRequestConnection = UIS.JumpRequest:Connect(function()
            if not infiniteJump then return end
            local h = humanoid()
            if h and h.Health > 0 then
                h:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end
end

local function setNoclip(on)
    noclip = on

    if noclipConnection then
        noclipConnection:Disconnect()
        noclipConnection = nil
    end

    if on then
        noclipConnection = RunService.Stepped:Connect(function()
            local char = player.Character
            if not char then return end

            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end)
    else
        local char = player.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                    part.CanCollide = true
                end
            end
        end
    end
end

--==================================================
-- BOOST FPS
--==================================================

local function setBoostFPS(on)
    boostFPS = on

    if on then
        savedBoostData = {
            GlobalShadows = Lighting.GlobalShadows,
            EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
            EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
            Effects = {},
            Parts = {}
        }

        pcall(function()
            Lighting.GlobalShadows = false
            Lighting.EnvironmentSpecularScale = 0
            Lighting.EnvironmentDiffuseScale = 0
        end)

        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("PostEffect") or obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
                savedBoostData.Effects[obj] = obj.Enabled
                pcall(function()
                    obj.Enabled = false
                end)
            elseif obj:IsA("BasePart") then
                savedBoostData.Parts[obj] = obj.Material
                pcall(function()
                    obj.Material = Enum.Material.SmoothPlastic
                end)
            end
        end
    else
        if savedBoostData then
            pcall(function()
                Lighting.GlobalShadows = savedBoostData.GlobalShadows
                Lighting.EnvironmentSpecularScale = savedBoostData.EnvironmentSpecularScale
                Lighting.EnvironmentDiffuseScale = savedBoostData.EnvironmentDiffuseScale
            end)

            for obj, enabled in pairs(savedBoostData.Effects) do
                if obj and obj.Parent then
                    pcall(function()
                        obj.Enabled = enabled
                    end)
                end
            end

            for part, mat in pairs(savedBoostData.Parts) do
                if part and part.Parent then
                    pcall(function()
                        part.Material = mat
                    end)
                end
            end

            savedBoostData = nil
        end
    end
end

--==================================================
-- EMOTE LOADER
--==================================================

local function loadEmoteLibrary(btn)
    if loadingEmote then return end
    loadingEmote = true

    local oldText = btn and btn.Text or "KÍCH HOẠT EMOTE"
    if btn then
        btn.Text = "ĐANG TẢI EMOTE..."
    end

    task.spawn(function()
        local success, err = pcall(function()
            local source = game:HttpGet(emoteLoaderURL)
            local fn = loadstring(source)

            if not fn then
                error("Không thể biên dịch thư viện emote.")
            end

            fn()
        end)

        if not success then
            warn("TDUONG HUB - EMOTE ERROR:", err)
        end

        if btn and btn.Parent then
            btn.Text = success and "ĐÃ KÍCH HOẠT!" or "LỖI TẢI EMOTE"
            task.wait(1.5)
            if btn and btn.Parent then
                btn.Text = oldText
            end
        end

        loadingEmote = false
    end)
end

--==================================================
-- PAGES
--==================================================

local function showPage(page)
    currentPage = page
    clearContent()
    pageTitle.Text = page

    if page == "HOME" then
        section("WELCOME TO TDUONG HUB")
        info("Xin chào, " .. player.DisplayName .. "!")
        info("TDUONG HUB V2.1")
        info("Có nút FRZ nổi ngoài màn hình & ô Tìm tính năng ở trên.")
        button("MỞ FLY MINI", function()
            flyMini.Visible = true
        end)
        button("FREEZE: " .. (frozenEnabled and "ON" or "OFF"), function(b)
            setFreeze(not frozenEnabled)
            b.Text = "FREEZE: " .. (frozenEnabled and "ON" or "OFF")
        end)
        button("♫  KÍCH HOẠT EMOTE", function(b)
            loadEmoteLibrary(b)
        end)

    elseif page == "FUN" then
        section("1. CHỌN NGƯỜI CHƠI (TỰ CẬP NHẬT)")

        local sharedBox = input("Nhập @iduser hoặc 2-3 chữ tên người chơi", selectedTargetName)
        if sharedBox then
            sharedBox:GetPropertyChangedSignal("Text"):Connect(function()
                selectedTargetName = sharedBox.Text
            end)
        end
        addLivePlayerPicker(sharedBox)

        section("2. HEADSIT")

        button("HEADSIT: ON", function(b)
            local q = sharedBox and sharedBox.Text or selectedTargetName
            local ok, msg = setHeadsit(true, q)
            local oldText = b.Text
            b.Text = ok and msg or msg
            task.wait(1.2)
            if b and b.Parent then b.Text = oldText end
        end)

        button("HEADSIT: OFF", function(b)
            setHeadsit(false)
            local oldText = b.Text
            b.Text = "ĐÃ TẮT HEADSIT!"
            task.wait(1.2)
            if b and b.Parent then b.Text = oldText end
        end)

        section("3. FOLLOW NGƯỜI CHƠI")

        button("FOLLOW: ON", function(b)
            local q = sharedBox and sharedBox.Text or selectedTargetName
            local ok, msg = setFollow(true, q)
            local oldText = b.Text
            b.Text = ok and msg or msg
            task.wait(1.2)
            if b and b.Parent then b.Text = oldText end
        end)

        button("FOLLOW: OFF", function(b)
            setFollow(false)
            local oldText = b.Text
            b.Text = "ĐÃ TẮT FOLLOW!"
            task.wait(1.2)
            if b and b.Parent then b.Text = oldText end
        end)

        section("4. SPIN (XOAY NHÂN VẬT)")

        local spinBox = input("Tốc độ xoay (1 - 100)", tostring(spinSpeed))

        button("ÁP DỤNG TỐC ĐỘ SPIN", function()
            local n = spinBox and tonumber(spinBox.Text)
            if n then
                spinSpeed = math.clamp(n, 1, 100)
                if spinBox then spinBox.Text = tostring(spinSpeed) end
            end
        end)

        button("SPIN: " .. (spinEnabled and "ON" or "OFF"), function(b)
            setSpin(not spinEnabled)
            b.Text = "SPIN: " .. (spinEnabled and "ON" or "OFF")
        end)

        section("5. SIT & LAY (NGỒI / NẰM)")

        button("SIT", function(b)
            setSitting(true)
            local oldText = b.Text
            b.Text = "ĐANG NGỒI (SIT)!"
            task.wait(1.2)
            if b and b.Parent then b.Text = oldText end
        end)

        button("STAND UP", function(b)
            setSitting(false)
            setLay(false)
            local oldText = b.Text
            b.Text = "ĐÃ ĐỨNG DẬY!"
            task.wait(1.2)
            if b and b.Parent then b.Text = oldText end
        end)

        button("LAY: " .. (layingEnabled and "ON" or "OFF"), function(b)
            setLay(not layingEnabled)
            b.Text = "LAY: " .. (layingEnabled and "ON" or "OFF")
        end)

    elseif page == "SETTP" then
        section("1. TP ĐẾN NGƯỜI CHƠI")

        local targetNameBox = input("Tên người chơi (để trống = đổi lần lượt)", selectedTargetName)
        if targetNameBox then
            targetNameBox:GetPropertyChangedSignal("Text"):Connect(function()
                selectedTargetName = targetNameBox.Text
            end)
        end
        addLivePlayerPicker(targetNameBox)

        button("TP ĐẾN NGƯỜI CHƠI", function(b)
            local q = targetNameBox and targetNameBox.Text or selectedTargetName
            local target = tpToPlayer(q)
            local oldText = b.Text
            if target then
                b.Text = "ĐÃ TP: " .. target.DisplayName
            else
                b.Text = "KHÔNG TÌM THẤY / KHÔNG CÓ AI"
            end
            task.wait(1.2)
            if b and b.Parent then b.Text = oldText end
        end)

        section("2. VẬT PHẨM CLICK TP")

        button("VẬT PHẨM CLICK TP: " .. (clickTPEnabled and "ON" or "OFF"), function(b)
            setClickTP(not clickTPEnabled)
            b.Text = "VẬT PHẨM CLICK TP: " .. (clickTPEnabled and "ON" or "OFF")
        end)

        section("3. VẬT PHẨM CỔNG A <-> B (2 CHẾ ĐỘ)")

        button("CHẾ ĐỘ ĐẶT CỔNG: " .. (portalPlacementMode == "CLICK" and "THEO CHUỘT (CLICK)" or "TRƯỚC MẶT (FRONT)"), function(b)
            portalPlacementMode = (portalPlacementMode == "FRONT") and "CLICK" or "FRONT"
            b.Text = "CHẾ ĐỘ ĐẶT CỔNG: " .. (portalPlacementMode == "CLICK" and "THEO CHUỘT (CLICK)" or "TRƯỚC MẶT (FRONT)")
        end)

        button("MÀU CỔNG: " .. portalColorName, function(b)
            local order = { "CYAN", "PURPLE", "NEON" }
            local idx = 1
            for i, k in ipairs(order) do
                if k == portalColorName then idx = i break end
            end
            portalColorName = order[(idx % #order) + 1]
            b.Text = "MÀU CỔNG: " .. portalColorName
        end)

        button("VẬT PHẨM CỔNG A-B: " .. (portalToolEnabled and "ON" or "OFF"), function(b)
            setPortalTool(not portalToolEnabled)
            b.Text = "VẬT PHẨM CỔNG A-B: " .. (portalToolEnabled and "ON" or "OFF")
        end)

        info("Chế độ Trước mặt đặt cổng trước nhân vật; Chế độ Theo chuột đặt cổng đúng vị trí chuột/chạm.")

        button("XÓA CỔNG A-B", function(b)
            destroyPortals()
            local oldText = b.Text
            b.Text = "ĐÃ XÓA CỔNG A-B"
            task.wait(1.2)
            if b and b.Parent then b.Text = oldText end
        end)

        section("4. SETTP / TP / DEL")

        button("SETTP", function(b)
            local root = rootPart()
            if root then
                savedSetTP = root.CFrame
                local oldText = b.Text
                b.Text = "ĐÃ LƯU SETTP!"
                task.wait(1.2)
                if b and b.Parent then b.Text = oldText end
            end
        end)

        button("TP", function(b)
            local oldText = b.Text
            if savedSetTP then
                teleportToCFrame(savedSetTP)
                b.Text = "ĐÃ TP VỀ SETTP!"
            else
                b.Text = "CHƯA CÓ SETTP!"
            end
            task.wait(1.2)
            if b and b.Parent then b.Text = oldText end
        end)

        button("DEL", function(b)
            savedSetTP = nil
            local oldText = b.Text
            b.Text = "ĐÃ XÓA SETTP!"
            task.wait(1.2)
            if b and b.Parent then b.Text = oldText end
        end)

        section("5. WAYPOINTS (3 MỐC TỌA ĐỘ)")

        for slot = 1, 3 do
            button("LƯU WAYPOINT " .. slot, function(b)
                local root = rootPart()
                if root then
                    savedWaypoints[slot] = root.CFrame
                    local oldText = b.Text
                    b.Text = "ĐÃ LƯU WAYPOINT " .. slot .. "!"
                    task.wait(1.2)
                    if b and b.Parent then b.Text = oldText end
                end
            end)

            button("TP WAYPOINT " .. slot, function(b)
                local oldText = b.Text
                if savedWaypoints[slot] then
                    teleportToCFrame(savedWaypoints[slot])
                    b.Text = "ĐÃ TP WAYPOINT " .. slot .. "!"
                else
                    b.Text = "CHƯA LƯU WAYPOINT " .. slot .. "!"
                end
                task.wait(1.2)
                if b and b.Parent then b.Text = oldText end
            end)

            button("DEL WAYPOINT " .. slot, function(b)
                savedWaypoints[slot] = nil
                local oldText = b.Text
                b.Text = "ĐÃ XÓA WAYPOINT " .. slot .. "!"
                task.wait(1.2)
                if b and b.Parent then b.Text = oldText end
            end)
        end

    elseif page == "MỌI GAME" then
        section("GENERAL & VISUAL")

        button("ANTI AFK: " .. (antiAFK and "ON" or "OFF"), function(b)
            setAntiAFK(not antiAFK)
            b.Text = "ANTI AFK: " .. (antiAFK and "ON" or "OFF")
        end)

        button("FULLBRIGHT: " .. (fullbright and "ON" or "OFF"), function(b)
            setFullbright(not fullbright)
            b.Text = "FULLBRIGHT: " .. (fullbright and "ON" or "OFF")
        end)

        button("NOFOG: " .. (noFogEnabled and "ON" or "OFF"), function(b)
            setNoFog(not noFogEnabled)
            b.Text = "NOFOG: " .. (noFogEnabled and "ON" or "OFF")
        end)

        button("ESP: " .. (espEnabled and "ON" or "OFF"), function(b)
            setESP(not espEnabled)
            b.Text = "ESP: " .. (espEnabled and "ON" or "OFF")
        end)

        section("TÙY CHỈNH ESP NÂNG CAO")

        button("MÀU ESP: " .. espColorName, function(b)
            local colors = { "RED", "BLUE", "GREEN", "YELLOW", "WHITE" }
            local idx = 1
            for i, c in ipairs(colors) do
                if c == espColorName then idx = i break end
            end
            espColorName = colors[(idx % #colors) + 1]
            b.Text = "MÀU ESP: " .. espColorName
            refreshESPStyleNow()
        end)

        button("ESP KHUNG (HIGHLIGHT): " .. (espShowHighlight and "ON" or "OFF"), function(b)
            espShowHighlight = not espShowHighlight
            b.Text = "ESP KHUNG (HIGHLIGHT): " .. (espShowHighlight and "ON" or "OFF")
            refreshESPStyleNow()
        end)

        button("ESP TÊN & KHOẢNG CÁCH: " .. (espShowNameTag and "ON" or "OFF"), function(b)
            espShowNameTag = not espShowNameTag
            b.Text = "ESP TÊN & KHOẢNG CÁCH: " .. (espShowNameTag and "ON" or "OFF")
            refreshESPStyleNow()
        end)

        button("ESP MÀU THEO TEAM: " .. (espTeamColor and "ON" or "OFF"), function(b)
            espTeamColor = not espTeamColor
            b.Text = "ESP MÀU THEO TEAM: " .. (espTeamColor and "ON" or "OFF")
            refreshESPStyleNow()
        end)

        section("SPECTATE NGƯỜI CHƠI")

        local specBox = input("Nhập @iduser hoặc 2-3 chữ để soi góc nhìn", spectateTargetName or selectedTargetName)
        if specBox then
            specBox:GetPropertyChangedSignal("Text"):Connect(function()
                selectedTargetName = specBox.Text
            end)
        end
        addLivePlayerPicker(specBox)

        button("SPECTATE: ON", function(b)
            local q = specBox and specBox.Text or selectedTargetName
            local ok, msg = setSpectate(true, q)
            local oldText = b.Text
            b.Text = ok and msg or msg
            task.wait(1.2)
            if b and b.Parent then b.Text = oldText end
        end)

        button("SPECTATE: OFF", function(b)
            setSpectate(false)
            local oldText = b.Text
            b.Text = "ĐÃ TẮT SPECTATE!"
            task.wait(1.2)
            if b and b.Parent then b.Text = oldText end
        end)

        section("SERVER (REJOIN / ĐỔI PHÒNG)")

        button("REJOIN SERVER", function(b)
            b.Text = "ĐANG VÀO LẠI SERVER..."
            rejoinServer()
        end)

        button("SERVER HOP (ĐỔI SERVER)", function(b)
            b.Text = "ĐANG TÌM SERVER KHÁC..."
            serverHop()
        end)

        section("CAMERA FOV")

        local fovBox = input("FOV (40 - 120)", tostring(fovValue))

        button("ÁP DỤNG FOV", function()
            local n = fovBox and tonumber(fovBox.Text)
            if n then
                applyFOV(n)
                if fovBox then fovBox.Text = tostring(fovValue) end
            end
        end)

        button("ĐẶT LẠI FOV (70)", function()
            applyFOV(70)
            if fovBox then fovBox.Text = "70" end
        end)

    elseif page == "MOVEMENT" then
        section("MOVEMENT SETTINGS")

        local speedBox = input("WalkSpeed", tostring(walkSpeed))

        button("ÁP DỤNG WALKSPEED", function()
            local n = speedBox and tonumber(speedBox.Text)
            if n then
                walkSpeed = math.clamp(n, 0, 100)
                local h = humanoid()
                if h then h.WalkSpeed = walkSpeed end
            end
        end)

        local jumpBox = input("JumpPower", tostring(jumpPower))

        button("ÁP DỤNG JUMPPOWER", function()
            local n = jumpBox and tonumber(jumpBox.Text)
            if n then
                jumpPower = math.clamp(n, 0, 150)
                local h = humanoid()
                if h then
                    h.UseJumpPower = true
                    h.JumpPower = jumpPower
                end
            end
        end)

        button("MỞ TDUONG MINI FLY", function()
            flyMini.Visible = true
        end)

        button("FREEZE NHÂN VẬT: " .. (frozenEnabled and "ON" or "OFF"), function(b)
            setFreeze(not frozenEnabled)
            b.Text = "FREEZE NHÂN VẬT: " .. (frozenEnabled and "ON" or "OFF")
        end)

        button("INFINITE JUMP: " .. (infiniteJump and "ON" or "OFF"), function(b)
            setInfiniteJump(not infiniteJump)
            b.Text = "INFINITE JUMP: " .. (infiniteJump and "ON" or "OFF")
        end)

        button("NOCLIP: " .. (noclip and "ON" or "OFF"), function(b)
            setNoclip(not noclip)
            b.Text = "NOCLIP: " .. (noclip and "ON" or "OFF")
        end)

        info("Fly Mini hỗ trợ joystick, WASD, UP và DOWN. Nút FRZ nổi ngoài màn hình kéo thả được.")

    elseif page == "EMOTE" then
        section("FREE EMOTE LIBRARY")
        info("Mở thư viện Free-emote bên ngoài bằng nút bên dưới.")

        button("♫  MỞ FREE EMOTE", function(b)
            loadEmoteLibrary(b)
        end)

    elseif page == "SETTINGS" then
        section("UI CUSTOM")

        button("THEME BLUE", function()
            ACCENT = Color3.fromRGB(55, 125, 255)
            outline(main, ACCENT)
            pageTitle.TextColor3 = ACCENT
        end)

        button("THEME PURPLE", function()
            ACCENT = Color3.fromRGB(155, 90, 255)
            outline(main, ACCENT)
            pageTitle.TextColor3 = ACCENT
        end)

        button("THEME RED", function()
            ACCENT = Color3.fromRGB(255, 75, 90)
            outline(main, ACCENT)
            pageTitle.TextColor3 = ACCENT
        end)

        local transparencyBox = input("Transparency 0 - 0.5", "0.06")

        button("ÁP DỤNG TRANSPARENCY", function()
            local n = transparencyBox and tonumber(transparencyBox.Text)
            if n then
                main.BackgroundTransparency = math.clamp(n, 0, 0.5)
            end
        end)

        local sizeBox = input("Menu Scale 0.7 - 1.2", "1")

        button("ÁP DỤNG MENU SIZE", function()
            local n = sizeBox and tonumber(sizeBox.Text)
            if n then
                local scale = main:FindFirstChildOfClass("UIScale")

                if not scale then
                    scale = Instance.new("UIScale")
                    scale.Parent = main
                end

                scale.Scale = math.clamp(n, 0.7, 1.2)
            end
        end)

        section("SAVE CONFIG")

        button("SAVE CONFIG", function()
            savedConfig = {
                WalkSpeed = walkSpeed,
                JumpPower = jumpPower,
                FlySpeed = flySpeed,
                Fullbright = fullbright,
                NoFog = noFogEnabled,
                ESP = espEnabled,
                ESPColor = espColorName,
                ESPTeamColor = espTeamColor,
                InfiniteJump = infiniteJump,
                AntiAFK = antiAFK,
                FOV = fovValue
            }

            info("Đã lưu cấu hình trong phiên hiện tại.")
        end)

        button("LOAD CONFIG", function()
            if next(savedConfig) then
                walkSpeed = savedConfig.WalkSpeed
                jumpPower = savedConfig.JumpPower
                flySpeed = savedConfig.FlySpeed
                if savedConfig.ESPColor then
                    espColorName = savedConfig.ESPColor
                end
                if savedConfig.ESPTeamColor ~= nil then
                    espTeamColor = savedConfig.ESPTeamColor
                end
                if savedConfig.InfiniteJump ~= nil then
                    setInfiniteJump(savedConfig.InfiniteJump)
                end
                if savedConfig.AntiAFK ~= nil then
                    setAntiAFK(savedConfig.AntiAFK)
                end
                if savedConfig.NoFog ~= nil then
                    setNoFog(savedConfig.NoFog)
                end
                if savedConfig.ESP ~= nil then
                    setESP(savedConfig.ESP)
                end
                if savedConfig.FOV then
                    applyFOV(savedConfig.FOV)
                end

                setFullbright(savedConfig.Fullbright)

                local h = humanoid()
                if h then
                    h.WalkSpeed = walkSpeed
                    h.UseJumpPower = true
                    h.JumpPower = jumpPower
                end
            end
        end)

        section("COMMUNITY")

        button("DISCORD SERVER", function()
            pcall(function()
                GuiService:OpenBrowserWindow("https://discord.gg/aurelle")
            end)
        end)

        info("Save Config chỉ lưu trong phiên hiện tại.")

    elseif page == "PERFORMANCE" then
        section("PERFORMANCE")
        info("FPS/Ping đã hiển thị riêng bên ngoài menu.")

        button("BOOST FPS: " .. (boostFPS and "ON" or "OFF"), function(b)
            setBoostFPS(not boostFPS)
            b.Text = "BOOST FPS: " .. (boostFPS and "ON" or "OFF")
        end)

        button("ẨN / HIỆN FPS PANEL", function()
            monitor.Visible = not monitor.Visible
            monitorToggle.Visible = not monitor.Visible
        end)

        button("ĐẶT LẠI VỊ TRÍ FPS", function()
            monitor.Position = UDim2.new(1, -175, 0, 25)
        end)

    elseif page == "QUICK ACTIONS" then
        section("QUICK TOGGLES")

        button("TOGGLE ANTI AFK", function()
            setAntiAFK(not antiAFK)
        end)

        button("TOGGLE FULLBRIGHT", function()
            setFullbright(not fullbright)
        end)

        button("TOGGLE NOFOG", function()
            setNoFog(not noFogEnabled)
        end)

        button("TOGGLE ESP", function()
            setESP(not espEnabled)
        end)

        button("TOGGLE FREEZE", function()
            setFreeze(not frozenEnabled)
        end)

        button("TOGGLE SPIN", function()
            setSpin(not spinEnabled)
        end)

        button("MỞ FLY MINI", function()
            flyMini.Visible = true
        end)

        button("TOGGLE INFINITE JUMP", function()
            setInfiniteJump(not infiniteJump)
        end)

        button("TOGGLE NOCLIP", function()
            setNoclip(not noclip)
        end)

        button("REJOIN SERVER", function()
            rejoinServer()
        end)

        button("RESET CHARACTER", function()
            local h = humanoid()
            if h then h.Health = 0 end
        end)

    elseif page == "MUSIC PLAYER" then
        section("MUSIC PLAYER")

        local audioBox = input("Roblox Audio ID bạn có quyền sử dụng")

        button("PLAY MUSIC", function()
            local id = audioBox and tonumber(audioBox.Text)
            if not id then return end

            if music then music:Destroy() end

            music = Instance.new("Sound")
            music.Name = "TDUONG_MUSIC"
            music.SoundId = "rbxassetid://" .. math.floor(id)
            music.Volume = 0.5
            music.Looped = true
            music.Parent = SoundService
            music:Play()
        end)

        button("STOP MUSIC", function()
            if music then
                music:Stop()
                music:Destroy()
                music = nil
            end
        end)

        info("Chỉ sử dụng audio bạn sở hữu hoặc được phép sử dụng.")
    end
end

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    searchQuery = searchBox.Text
    showPage(currentPage)
end)

Players.PlayerAdded:Connect(function()
    if refreshPlayerListUI then
        refreshPlayerListUI()
    end
end)

Players.PlayerRemoving:Connect(function(plr)
    if selectedTargetName ~= "" and string.find(string.lower(plr.Name), string.lower(string.gsub(selectedTargetName, "^@", "")), 1, true) then
        if headsitEnabled then stopHeadsit() end
        if followEnabled then stopFollow() end
        if spectateEnabled then stopSpectate() end
    end
    task.defer(function()
        if refreshPlayerListUI then
            refreshPlayerListUI()
        end
    end)
end)

--==================================================
-- NAVIGATION
--==================================================

local pages = {
    "HOME",
    "FUN",
    "SETTP",
    "MỌI GAME",
    "MOVEMENT",
    "EMOTE",
    "SETTINGS",
    "PERFORMANCE",
    "QUICK ACTIONS",
    "MUSIC PLAYER"
}

for i, page in ipairs(pages) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 39)
    b.LayoutOrder = i
    b.BackgroundColor3 = PANEL
    b.Text = page
    b.TextColor3 = WHITE
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 11
    b.Parent = sidebar
    corner(b, 8)

    b.Activated:Connect(function()
        for _, item in ipairs(sidebar:GetChildren()) do
            if item:IsA("TextButton") then
                item.BackgroundColor3 = PANEL
            end
        end

        b.BackgroundColor3 = ACCENT
        showPage(page)
    end)
end

--==================================================
-- RESPAWN
--==================================================

player.CharacterAdded:Connect(function(char)
    if flying then
        stopFly()
    end

    if frozenEnabled then
        setFreeze(false)
    end

    if headsitEnabled then
        stopHeadsit()
    end

    if followEnabled then
        stopFollow()
    end

    if spinEnabled then
        stopSpin()
    end

    if layingEnabled then
        stopLay()
    end

    sittingEnabled = false

    task.wait(0.5)

    if spectateEnabled then
        stopSpectate()
    end

    local h = char:FindFirstChildOfClass("Humanoid")
    if h then
        h.WalkSpeed = walkSpeed
        h.UseJumpPower = true
        h.JumpPower = jumpPower
    end

    if fovValue ~= 70 then
        applyFOV(fovValue)
    end

    if clickTPEnabled then
        giveClickTPTool()
    end

    if portalToolEnabled then
        givePortalTool()
    end
end)

--==================================================
-- CLEANUP
--==================================================

close.Activated:Connect(function()
    stopFly()
    setFreeze(false)
    stopHeadsit()
    stopFollow()
    stopSpin()
    stopLay()
    stopSpectate()
    setNoclip(false)
    setInfiniteJump(false)
    setAntiAFK(false)
    setClickTP(false)
    setPortalTool(false)
    clearESP()
    applyFOV(70)

    if noFogEnabled then
        setNoFog(false)
    end

    if boostFPS then
        setBoostFPS(false)
    end

    if fullbright then
        setFullbright(false)
    end

    if fovConnection then
        fovConnection:Disconnect()
        fovConnection = nil
    end

    if music then
        music:Destroy()
        music = nil
    end

    if emoteTrack then
        emoteTrack:Stop()
    end

    gui:Destroy()
end)

showPage("HOME")

print("TDUONG HUB V2.1 loaded")
