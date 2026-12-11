--==================================================
-- TDUONG HUB V2.3 - FULL + FORCE VISIBLE
--==================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local SoundService = game:GetService("SoundService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local function resolveGuiParent()
	if type(gethui) == "function" then
		local ok, h = pcall(gethui)
		if ok and typeof(h) == "Instance" then
			return h
		end
	end
	local okCore, core = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCore and typeof(core) == "Instance" then
		local okCan = pcall(function()
			local probe = Instance.new("Frame")
			probe.Parent = core
			probe:Destroy()
		end)
		if okCan then
			return core
		end
	end
	return playerGui
end

local guiParent = resolveGuiParent()

for _, target in ipairs({ playerGui, guiParent }) do
	local old = target:FindFirstChild("TDUONG_HUB")
	if old then
		pcall(function() old:Destroy() end)
	end
end

-- COLORS & INTERFACE SETTINGS
local ACCENT = Color3.fromRGB(55, 125, 255)
local DARK = Color3.fromRGB(13, 19, 34)
local PANEL = Color3.fromRGB(24, 34, 54)
local WHITE = Color3.fromRGB(240, 245, 255)
local MUTED = Color3.fromRGB(155, 175, 205)

local showWelcomeMsg = true
local interfaceAnimation = true
local accentCallbacks = {}

local function registerAccent(fn)
	table.insert(accentCallbacks, fn)
end

local function setAccentColor(col)
	ACCENT = col
	for _, fn in ipairs(accentCallbacks) do
		pcall(fn, ACCENT)
	end
end

-- HOME & SYSTEM STATE
local boostFPS = false
local antiAFK = false
local savedBoostData = nil
local idledConnection
local savedConfig = {}
local serverHopBusy = false

-- MOVEMENT STATE
local walkSpeed = 16
local jumpPower = 50
local flySpeed = 55
local flying = false
local noclip = false
local infiniteJump = false
local flyConnection
local flyAttachment
local flyVelocity
local noclipConnection
local jumpRequestConnection

-- VISUAL & AUDIO STATE
local fullbright = false
local brightAmbientEnabled = false
local savedAmbientData = nil
local noFogEnabled = false
local xrayEnabled = false
local savedXrayParts = {}
local fovValue = 70
local oldLighting = {}
local savedFogData = nil
local noFogConnection = nil
local fovConnection
local music

local thirdPersonEnabled = false
local savedMinZoom = nil
local savedMaxZoom = nil
local thirdPersonConnection

local freecamEnabled = false
local freecamSpeed = 50
local freecamCFrame = CFrame.new()
local freecamYaw = 0
local freecamPitch = 0
local freecamConnection
local freecamSavedCharAnchored = {}
local syncFreecamUI = nil

-- FREEZE STATE
local frozenEnabled = false
local syncFreezeUI = nil

-- FAKE LAG STATE + MINI BUTTON
local fakeLagMenuEnabled = false
local fakeLagActive = false
local fakeLagConnection
local fakeLagAccum = 0
local fakeLagPaused = false
local syncFakeLagMenuUI = nil
local syncFakeLagActiveUI = nil

-- PLAYER (ESP + SPECTATE + AIM + FACE TARGET) STATE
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

local spectateEnabled = false
local spectateConnection
local spectateTargetConn
local syncSpectateUI = nil

local aimEnabled = false
local aimSmoothEnabled = false
local aimPartMode = "Head"
local aimConnection
local syncAimUI = nil

local faceTargetEnabled = false
local faceTargetConnection

-- SHARED TARGET NAME & REALTIME PLAYER LIST
local selectedTargetName = ""
local refreshPlayerListUI = nil
local setTargetNameGlobal = nil

-- TELEPORT & PORTAL STATE
local lastTPPos = nil
local savedSetTP = nil
local savedWaypoints = { nil, nil, nil }
local tpTargetIndex = 1
local clickTPEnabled = false
local clickTool
local clickToolConn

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

-- FUN STATE
local headsitEnabled = false
local headsitTargetName = ""
local headsitConnection

local followEnabled = false
local followTargetName = ""
local followConnection

local spinEnabled = false
local spinReverse = false
local spinSpeed = 12
local spinConnection

local microHopEnabled = false
local microHopConnection
local microHopAccum = 0

local wobbleEnabled = false
local wobbleConnection
local wobbleTime = 0

local fakeRagdollEnabled = false
local fakeRagdollConnection

local bounceLoopEnabled = false
local bounceLoopConnection
local bounceLoopAccum = 0

local sitEnabled = false
local layEnabled = false
local emoteTrack

-- TROLL STATE
local orbitEnabled = false
local orbitTargetName = ""
local orbitAngle = 0
local orbitRadius = 7
local orbitSpeed = 4
local orbitConnection

local bangEnabled = false
local bangTargetName = ""
local bangPhase = 0
local bangConnection

local flingEnabled = false
local flingTargetName = ""
local flingConnection

local touchFlingEnabled = false
local touchFlingConnection
local touchFlingCooldowns = {}

--==================================================
-- HELPERS
--==================================================
local function getChar()
	return player.Character
end

local function getHRP()
	local char = getChar()
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function getHum()
	local char = getChar()
	return char and char:FindFirstChildOfClass("Humanoid")
end

local function notify(title, text, duration)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = title,
			Text = text,
			Duration = duration or 2.2
		})
	end)
end

local function corner(obj, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 10)
	c.Parent = obj
	return c
end

local function stroke(obj, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or ACCENT
	s.Thickness = thickness or 1
	s.Transparency = 0.25
	s.Parent = obj
	return s
end

local function makeDraggable(frame, handle)
	handle = handle or frame
	local dragging = false
	local dragStart
	local startPos

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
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
-- GUI & FLOATING BUTTONS (MOUNT FIRST)
--==================================================
local gui = Instance.new("ScreenGui")
gui.Name = "TDUONG_HUB"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = guiParent

local toggle = Instance.new("TextButton")
toggle.Name = "ToggleHubBtn"
toggle.Size = UDim2.fromOffset(58, 58)
toggle.Position = UDim2.new(0, 32, 0.3, 0)
toggle.BackgroundColor3 = DARK
toggle.Text = "TD"
toggle.TextColor3 = WHITE
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 18
toggle.ZIndex = 10
toggle.Parent = gui
corner(toggle, 16)
local toggleStroke = stroke(toggle, ACCENT, 2)
makeDraggable(toggle, toggle)
registerAccent(function(col)
	toggleStroke.Color = col
end)

local freezeMiniBtn = Instance.new("TextButton")
freezeMiniBtn.Name = "FreezeMiniBtn"
freezeMiniBtn.Size = UDim2.fromOffset(58, 40)
freezeMiniBtn.Position = UDim2.new(0, 32, 0.3, 68)
freezeMiniBtn.BackgroundColor3 = Color3.fromRGB(28, 38, 60)
freezeMiniBtn.Text = "FRZ"
freezeMiniBtn.TextColor3 = Color3.fromRGB(160, 215, 255)
freezeMiniBtn.Font = Enum.Font.GothamBold
freezeMiniBtn.TextSize = 13
freezeMiniBtn.Visible = false
freezeMiniBtn.ZIndex = 10
freezeMiniBtn.Parent = gui
corner(freezeMiniBtn, 10)
stroke(freezeMiniBtn, Color3.fromRGB(90, 180, 255), 1.5)
makeDraggable(freezeMiniBtn, freezeMiniBtn)

local fakeLagMiniBtn = Instance.new("TextButton")
fakeLagMiniBtn.Name = "FakeLagMiniBtn"
fakeLagMiniBtn.Size = UDim2.fromOffset(66, 40)
fakeLagMiniBtn.Position = UDim2.new(0, 32, 0.3, 118)
fakeLagMiniBtn.BackgroundColor3 = Color3.fromRGB(28, 38, 60)
fakeLagMiniBtn.Text = "LAG: OFF"
fakeLagMiniBtn.TextColor3 = Color3.fromRGB(220, 230, 250)
fakeLagMiniBtn.Font = Enum.Font.GothamBold
fakeLagMiniBtn.TextSize = 11
fakeLagMiniBtn.Visible = false
fakeLagMiniBtn.ZIndex = 10
fakeLagMiniBtn.Parent = gui
corner(fakeLagMiniBtn, 10)
stroke(fakeLagMiniBtn, Color3.fromRGB(115, 165, 255), 1.5)
makeDraggable(fakeLagMiniBtn, fakeLagMiniBtn)

-- STATUS HUD
local statusHud = Instance.new("Frame")
statusHud.Name = "StatusHUD"
statusHud.Size = UDim2.fromOffset(225, 96)
statusHud.Position = UDim2.new(1, -240, 0, 18)
statusHud.BackgroundColor3 = DARK
statusHud.BackgroundTransparency = 0.08
statusHud.Visible = false
statusHud.ZIndex = 9
statusHud.Parent = gui
corner(statusHud, 12)
local hudStroke = stroke(statusHud, ACCENT, 1.2)
makeDraggable(statusHud, statusHud)
registerAccent(function(col)
	hudStroke.Color = col
end)

local statusTitle = Instance.new("TextLabel")
statusTitle.Size = UDim2.new(1, -16, 0, 22)
statusTitle.Position = UDim2.fromOffset(10, 6)
statusTitle.BackgroundTransparency = 1
statusTitle.Text = "TDUONG STATUS"
statusTitle.TextColor3 = Color3.fromRGB(120, 180, 255)
statusTitle.Font = Enum.Font.GothamBold
statusTitle.TextSize = 12
statusTitle.TextXAlignment = Enum.TextXAlignment.Left
statusTitle.Parent = statusHud

local statusBody = Instance.new("TextLabel")
statusBody.Size = UDim2.new(1, -16, 1, -32)
statusBody.Position = UDim2.fromOffset(10, 28)
statusBody.BackgroundTransparency = 1
statusBody.Text = "FPS: 60 | Ping: 0ms\nPos: 0, 0, 0"
statusBody.TextColor3 = WHITE
statusBody.Font = Enum.Font.Gotham
statusBody.TextSize = 12
statusBody.TextXAlignment = Enum.TextXAlignment.Left
statusBody.TextYAlignment = Enum.TextYAlignment.Top
statusBody.Parent = statusHud

-- MAIN WINDOW
local main = Instance.new("Frame")
main.Name = "MainFrame"
main.Size = UDim2.fromOffset(520, 330)
main.Position = UDim2.new(0.5, -260, 0.5, -165)
main.BackgroundColor3 = DARK
main.Visible = true
main.ZIndex = 8
main.Parent = gui
corner(main, 14)
local mainStroke = stroke(main, ACCENT, 1.5)
registerAccent(function(col)
	mainStroke.Color = col
end)

local minimized = false
local isSmallViewport = false

local function applyMainSize()
	local camera = workspace.CurrentCamera
	if not camera then return end
	local viewport = camera.ViewportSize
	isSmallViewport = viewport.X < 600

	if minimized then
		if isSmallViewport then
			main.Size = UDim2.new(0.92, 0, 0, 43)
			main.Position = UDim2.new(0.04, 0, 0.14, 0)
		else
			main.Size = UDim2.fromOffset(520, 43)
			main.Position = UDim2.new(0.5, -260, 0.5, -165)
		end
	else
		if isSmallViewport then
			main.Size = UDim2.new(0.92, 0, 0.72, 0)
			main.Position = UDim2.new(0.04, 0, 0.14, 0)
		else
			main.Size = UDim2.fromOffset(520, 330)
			main.Position = UDim2.new(0.5, -260, 0.5, -165)
		end
	end
end

applyMainSize()

if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(applyMainSize)
end

-- TOP BAR
local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 43)
top.BackgroundColor3 = PANEL
top.Parent = main
corner(top, 14)
makeDraggable(main, top)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -110, 1, 0)
title.Position = UDim2.fromOffset(14, 0)
title.BackgroundTransparency = 1
title.Text = "TDUONG HUB  |  V2.3"
title.TextColor3 = WHITE
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top
registerAccent(function(col)
	title.TextColor3 = col
end)

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(32, 28)
close.Position = UDim2.new(1, -40, 0.5, -14)
close.BackgroundColor3 = Color3.fromRGB(170, 50, 65)
close.Text = "X"
close.TextColor3 = WHITE
close.Font = Enum.Font.GothamBold
close.TextSize = 14
close.Parent = top
corner(close, 7)

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(32, 28)
minimize.Position = UDim2.new(1, -78, 0.5, -14)
minimize.BackgroundColor3 = Color3.fromRGB(45, 65, 100)
minimize.Text = "-"
minimize.TextColor3 = WHITE
minimize.Font = Enum.Font.GothamBold
minimize.TextSize = 18
minimize.Parent = top
corner(minimize, 7)

-- SIDEBAR
local sidebar = Instance.new("ScrollingFrame")
sidebar.Size = UDim2.new(0, 120, 1, -53)
sidebar.Position = UDim2.fromOffset(8, 48)
sidebar.BackgroundColor3 = PANEL
sidebar.BorderSizePixel = 0
sidebar.ScrollBarThickness = 3
sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
sidebar.CanvasSize = UDim2.new()
sidebar.Parent = main
corner(sidebar, 10)

local sideLayout = Instance.new("UIListLayout")
sideLayout.Padding = UDim.new(0, 7)
sideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
sideLayout.SortOrder = Enum.SortOrder.LayoutOrder
sideLayout.Parent = sidebar

local sidePadding = Instance.new("UIPadding")
sidePadding.PaddingTop = UDim.new(0, 8)
sidePadding.PaddingBottom = UDim.new(0, 8)
sidePadding.PaddingLeft = UDim.new(0, 6)
sidePadding.PaddingRight = UDim.new(0, 6)
sidePadding.Parent = sidebar

-- CONTENT
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -142, 1, -53)
content.Position = UDim2.fromOffset(134, 48)
content.BackgroundTransparency = 1
content.Parent = main

local pages = {}
local tabButtons = {}
local activeTabName = "Home"

local function refreshTabsVisual()
	for tabName, page in pairs(pages) do
		page.Visible = tabName == activeTabName
	end
	for tabName, tab in pairs(tabButtons) do
		tab.BackgroundColor3 = tabName == activeTabName and ACCENT or PANEL
		tab.TextColor3 = tabName == activeTabName and WHITE or MUTED
	end
end

registerAccent(function()
	refreshTabsVisual()
end)

local function createPage(name)
	local page = Instance.new("ScrollingFrame")
	page.Name = name .. "Page"
	page.Size = UDim2.fromScale(1, 1)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.CanvasSize = UDim2.new()
	page.Visible = false
	page.Parent = content

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = page

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 5)
	padding.PaddingBottom = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 7)
	padding.Parent = page

	pages[name] = page
	return page
end

local function createTab(name, order)
	local button = Instance.new("TextButton")
	button.Name = name .. "Tab"
	button.Size = UDim2.new(1, 0, 0, 35)
	button.LayoutOrder = order
	button.BackgroundColor3 = PANEL
	button.Text = name
	button.TextColor3 = MUTED
	button.Font = Enum.Font.GothamSemibold
	button.TextSize = 12
	button.Parent = sidebar
	corner(button, 8)

	button.Activated:Connect(function()
		activeTabName = name
		refreshTabsVisual()
	end)

	tabButtons[name] = button
	return button
end

local function addSection(page, text)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, 27)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = ACCENT
	label.Font = Enum.Font.GothamBold
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = page
	registerAccent(function(col)
		if label and label.Parent then
			label.TextColor3 = col
		end
	end)
	return label
end

local function addButton(page, text, callback)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, 0, 0, 36)
	button.BackgroundColor3 = PANEL
	button.Text = text
	button.TextColor3 = WHITE
	button.Font = Enum.Font.GothamSemibold
	button.TextSize = 12
	button.TextTruncate = Enum.TextTruncate.AtEnd
	button.Parent = page
	corner(button, 8)
	stroke(button, Color3.fromRGB(70, 100, 165), 1)

	button.Activated:Connect(function()
		if interfaceAnimation then
			TweenService:Create(button, TweenInfo.new(0.12), {
				BackgroundColor3 = ACCENT
			}):Play()

			task.delay(0.15, function()
				if button.Parent then
					TweenService:Create(button, TweenInfo.new(0.12), {
						BackgroundColor3 = PANEL
					}):Play()
				end
			end)
		end

		if callback then
			pcall(callback, button)
		end
	end)

	return button
end

local function addToggle(page, name, default, callback)
	local state = default or false

	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, 0, 0, 36)
	button.Font = Enum.Font.GothamSemibold
	button.TextSize = 12
	button.TextTruncate = Enum.TextTruncate.AtEnd
	button.Parent = page
	corner(button, 8)
	local bStroke = stroke(button, Color3.fromRGB(70, 100, 165), 1)

	local function render()
		button.Text = name .. ": " .. (state and "ON" or "OFF")
		button.BackgroundColor3 = state and Color3.fromRGB(35, 90, 175) or PANEL
		button.TextColor3 = WHITE
		bStroke.Color = state and ACCENT or Color3.fromRGB(70, 100, 165)
	end

	local function setState(v, skipCallback)
		state = v and true or false
		render()
		if not skipCallback and callback then
			pcall(callback, state)
		end
	end

	registerAccent(function()
		if button and button.Parent then
			render()
		end
	end)

	render()

	button.Activated:Connect(function()
		setState(not state, false)
	end)

	return button, setState
end

local function addNumberRow(page, titleText, defaultValue, minVal, maxVal, stepVal, onValue)
	local current = math.clamp(tonumber(defaultValue) or minVal, minVal, maxVal)

	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 36)
	row.BackgroundColor3 = PANEL
	row.Parent = page
	corner(row, 8)
	stroke(row, Color3.fromRGB(70, 100, 165), 1)

	local minusBtn = Instance.new("TextButton")
	minusBtn.Size = UDim2.new(0, 36, 1, -6)
	minusBtn.Position = UDim2.fromOffset(3, 3)
	minusBtn.BackgroundColor3 = Color3.fromRGB(34, 48, 78)
	minusBtn.Text = "-"
	minusBtn.TextColor3 = WHITE
	minusBtn.Font = Enum.Font.GothamBold
	minusBtn.TextSize = 15
	minusBtn.Parent = row
	corner(minusBtn, 6)

	local plusBtn = Instance.new("TextButton")
	plusBtn.Size = UDim2.new(0, 36, 1, -6)
	plusBtn.Position = UDim2.new(1, -39, 0, 3)
	plusBtn.BackgroundColor3 = Color3.fromRGB(34, 48, 78)
	plusBtn.Text = "+"
	plusBtn.TextColor3 = WHITE
	plusBtn.Font = Enum.Font.GothamBold
	plusBtn.TextSize = 15
	plusBtn.Parent = row
	corner(plusBtn, 6)

	local valLbl = Instance.new("TextLabel")
	valLbl.Size = UDim2.new(1, -84, 1, 0)
	valLbl.Position = UDim2.fromOffset(42, 0)
	valLbl.BackgroundTransparency = 1
	valLbl.Text = titleText .. ": " .. tostring(current)
	valLbl.TextColor3 = WHITE
	valLbl.Font = Enum.Font.GothamSemibold
	valLbl.TextSize = 12
	valLbl.TextTruncate = Enum.TextTruncate.AtEnd
	valLbl.Parent = row

	local function applyVal(v)
		current = math.clamp(math.floor(v + 0.5), minVal, maxVal)
		valLbl.Text = titleText .. ": " .. tostring(current)
		if onValue then pcall(onValue, current) end
	end

	minusBtn.Activated:Connect(function()
		applyVal(current - stepVal)
	end)

	plusBtn.Activated:Connect(function()
		applyVal(current + stepVal)
	end)

	return row, applyVal
end

local selectors = {}

local function addSearchablePlayerSelector(page, titleText, initialName, onSelect)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 148)
	frame.BackgroundColor3 = Color3.fromRGB(17, 25, 42)
	frame.Parent = page
	corner(frame, 10)
	stroke(frame, Color3.fromRGB(70, 105, 175), 1)

	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, -16, 0, 20)
	header.Position = UDim2.fromOffset(8, 4)
	header.BackgroundTransparency = 1
	header.Text = titleText
	header.TextColor3 = Color3.fromRGB(130, 185, 255)
	header.Font = Enum.Font.GothamBold
	header.TextSize = 11
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.Parent = frame

	local searchBox = Instance.new("TextBox")
	searchBox.Size = UDim2.new(1, -16, 0, 28)
	searchBox.Position = UDim2.fromOffset(8, 25)
	searchBox.BackgroundColor3 = Color3.fromRGB(25, 36, 60)
	searchBox.Text = initialName or ""
	searchBox.PlaceholderText = "Search player..."
	searchBox.PlaceholderColor3 = Color3.fromRGB(135, 150, 180)
	searchBox.TextColor3 = WHITE
	searchBox.Font = Enum.Font.Gotham
	searchBox.TextSize = 12
	searchBox.ClearTextOnFocus = false
	searchBox.Parent = frame
	corner(searchBox, 7)
	stroke(searchBox, Color3.fromRGB(80, 115, 185), 1)

	local listScroll = Instance.new("ScrollingFrame")
	listScroll.Size = UDim2.new(1, -16, 0, 82)
	listScroll.Position = UDim2.fromOffset(8, 58)
	listScroll.BackgroundColor3 = Color3.fromRGB(13, 20, 35)
	listScroll.BorderSizePixel = 0
	listScroll.ScrollBarThickness = 3
	listScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	listScroll.Parent = frame
	corner(listScroll, 7)

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 4)
	listLayout.Parent = listScroll

	local listPad = Instance.new("UIPadding")
	listPad.PaddingTop = UDim.new(0, 4)
	listPad.PaddingBottom = UDim.new(0, 4)
	listPad.PaddingLeft = UDim.new(0, 4)
	listPad.PaddingRight = UDim.new(0, 4)
	listPad.Parent = listScroll

	listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		listScroll.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 8)
	end)

	local function rebuildList()
		for _, child in ipairs(listScroll:GetChildren()) do
			if child:IsA("TextButton") or child:IsA("TextLabel") then
				child:Destroy()
			end
		end

		local query = string.lower((searchBox.Text or ""):gsub("^%s+", ""):gsub("%s+$", ""))
		local matchedCount = 0

		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player then
				local uname = plr.Name
				local dname = plr.DisplayName
				local match = (query == "")
					or string.find(string.lower(uname), query, 1, true) ~= nil
					or string.find(string.lower(dname), query, 1, true) ~= nil

				if match then
					matchedCount += 1
					local itemBtn = Instance.new("TextButton")
					itemBtn.Size = UDim2.new(1, 0, 0, 26)
					local isSelected = (string.lower(selectedTargetName) == string.lower(uname))
					itemBtn.BackgroundColor3 = isSelected and ACCENT or Color3.fromRGB(28, 40, 66)
					itemBtn.Text = (dname ~= uname) and (dname .. " (@" .. uname .. ")") or uname
					itemBtn.TextColor3 = WHITE
					itemBtn.Font = Enum.Font.GothamSemibold
					itemBtn.TextSize = 11
					itemBtn.TextTruncate = Enum.TextTruncate.AtEnd
					itemBtn.Parent = listScroll
					corner(itemBtn, 6)

					itemBtn.Activated:Connect(function()
						if setTargetNameGlobal then
							setTargetNameGlobal(uname)
						end
					end)
				end
			end
		end

		if matchedCount == 0 then
			local emptyLbl = Instance.new("TextLabel")
			emptyLbl.Size = UDim2.new(1, 0, 0, 26)
			emptyLbl.BackgroundTransparency = 1
			emptyLbl.Text = "No player found"
			emptyLbl.TextColor3 = Color3.fromRGB(150, 165, 195)
			emptyLbl.Font = Enum.Font.Gotham
			emptyLbl.TextSize = 11
			emptyLbl.Parent = listScroll
		end
	end

	local syncing = false
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		if syncing then return end
		selectedTargetName = searchBox.Text
		headsitTargetName = selectedTargetName
		followTargetName = selectedTargetName
		orbitTargetName = selectedTargetName
		bangTargetName = selectedTargetName
		flingTargetName = selectedTargetName
		if onSelect then pcall(onSelect, selectedTargetName) end
		for _, sel in ipairs(selectors) do
			if sel.box ~= searchBox then
				sel.setBoxSilent(selectedTargetName)
			end
		end
		rebuildList()
	end)

	local api = {
		frame = frame,
		box = searchBox,
		rebuild = rebuildList,
		setBoxSilent = function(val)
			syncing = true
			searchBox.Text = val or ""
			syncing = false
		end
	}
	table.insert(selectors, api)
	return api
end

--==================================================
-- CREATE TABS & PAGES (V2.3 + FULL V2.2)
--==================================================
local tabNames = {
	"Home",
	"Player",
	"Main",
	"Teleport",
	"Visual",
	"Fun",
	"Troll",
	"Settings",
	"About"
}

for idx, name in ipairs(tabNames) do
	createTab(name, idx)
	createPage(name)
end

local homePage = pages["Home"]
local playerPage = pages["Player"]
local mainPage = pages["Main"]
local tpPage = pages["Teleport"]
local visPage = pages["Visual"]
local funPage = pages["Fun"]
local trollPage = pages["Troll"]
local settingsPage = pages["Settings"]
local aboutPage = pages["About"]

--==================================================
-- CORE FUNCTIONS
--==================================================
local function getHRPOfPlayer(plr)
	return plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
end

local function getAimPartOfPlayer(plr)
	local char = plr and plr.Character
	if not char then return nil end
	if aimPartMode == "Head" then
		return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
	end
	return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
end

local function findPlayerByName(partial)
	if not partial or partial == "" then return nil end
	local q = string.lower(partial)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and string.lower(plr.Name) == q then
			return plr
		end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and (string.find(string.lower(plr.Name), q, 1, true) or string.find(string.lower(plr.DisplayName), q, 1, true)) then
			return plr
		end
	end
	return nil
end

local function findNearestPlayer()
	local myHrp = getHRP()
	if not myHrp then return nil end
	local bestPlr = nil
	local bestDist = math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			local tHrp = getHRPOfPlayer(plr)
			if tHrp then
				local d = (tHrp.Position - myHrp.Position).Magnitude
				if d < bestDist then
					bestDist = d
					bestPlr = plr
				end
			end
		end
	end
	return bestPlr
end

local function tpToCFrame(cf, recordBack)
	local hrp = getHRP()
	if hrp and cf then
		if recordBack ~= false then
			lastTPPos = hrp.CFrame
		end
		hrp.CFrame = cf + Vector3.new(0, 3, 0)
	end
end

local function findSpawnCFrame()
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("SpawnLocation") then
			return obj.CFrame + Vector3.new(0, 2, 0)
		end
	end
	return CFrame.new(0, 10, 0)
end

local function serverHopLowPop()
	if serverHopBusy then return end
	serverHopBusy = true
	task.spawn(function()
		local ok, raw = pcall(function()
			local url = string.format(
				"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100",
				game.PlaceId
			)
			return game:HttpGet(url)
		end)
		if ok and raw then
			pcall(function()
				local data = HttpService:JSONDecode(raw)
				local candidates = {}
				if data and type(data.data) == "table" then
					for _, srv in ipairs(data.data) do
						if srv.id and srv.id ~= game.JobId and type(srv.playing) == "number" and type(srv.maxPlayers) == "number" then
							if srv.playing < srv.maxPlayers then
								table.insert(candidates, srv)
							end
						end
					end
				end
				table.sort(candidates, function(a, b)
					return a.playing < b.playing
				end)
				if #candidates > 0 then
					TeleportService:TeleportToPlaceInstance(game.PlaceId, candidates[1].id, player)
					return
				end
			end)
		end
		pcall(function()
			TeleportService:Teleport(game.PlaceId, player)
		end)
		task.wait(2)
		serverHopBusy = false
	end)
end

local function applySpeed()
	local hum = getHum()
	if hum then hum.WalkSpeed = walkSpeed end
end

local function applyJump()
	local hum = getHum()
	if hum then
		hum.UseJumpPower = true
		hum.JumpPower = jumpPower
	end
end

local function stopFly()
	flying = false
	if flyConnection then flyConnection:Disconnect() flyConnection = nil end
	if flyVelocity then flyVelocity:Destroy() flyVelocity = nil end
	if flyAttachment then flyAttachment:Destroy() flyAttachment = nil end
	local hum = getHum()
	if hum then hum.PlatformStand = false end
end

local function startFly()
	stopFly()
	local hrp = getHRP()
	local hum = getHum()
	if not hrp or not hum then return end

	flying = true
	hum.PlatformStand = true

	flyAttachment = Instance.new("Attachment")
	flyAttachment.Name = "TduongFlyAttachment"
	flyAttachment.Parent = hrp

	flyVelocity = Instance.new("LinearVelocity")
	flyVelocity.Name = "TduongFlyVelocity"
	flyVelocity.Attachment0 = flyAttachment
	flyVelocity.MaxForce = math.huge
	flyVelocity.VectorVelocity = Vector3.zero
	flyVelocity.Parent = hrp

	flyConnection = RunService.RenderStepped:Connect(function()
		if not flying then return end
		local curHrp = getHRP()
		local curHum = getHum()
		local cam = workspace.CurrentCamera
		if not curHrp or not curHum or not cam then return end

		if flyVelocity.Parent ~= curHrp then
			startFly()
			return
		end

		curHum.PlatformStand = true
		local moveDir = curHum.MoveDirection
		local vertical = 0
		if UIS:IsKeyDown(Enum.KeyCode.Space) then vertical += 1 end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.C) then vertical -= 1 end

		local dir = cam.CFrame:VectorToWorldSpace(Vector3.new(moveDir.X, 0, moveDir.Z))
		if dir.Magnitude > 1 then dir = dir.Unit end
		flyVelocity.VectorVelocity = (dir * flySpeed) + Vector3.new(0, vertical * flySpeed, 0)
	end)
end

local function setNoclip(state)
	noclip = state
	if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end
	if noclip then
		noclipConnection = RunService.Stepped:Connect(function()
			local char = getChar()
			if not char then return end
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = false
				end
			end
		end)
	end
end

local function setInfiniteJump(state)
	infiniteJump = state
	if jumpRequestConnection then jumpRequestConnection:Disconnect() jumpRequestConnection = nil end
	if infiniteJump then
		jumpRequestConnection = UIS.JumpRequest:Connect(function()
			local hum = getHum()
			if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
		end)
	end
end

local function setFullbright(state)
	fullbright = state
	if fullbright then
		oldLighting = {
			Brightness = Lighting.Brightness,
			ClockTime = Lighting.ClockTime,
			GlobalShadows = Lighting.GlobalShadows,
			Ambient = Lighting.Ambient,
			OutdoorAmbient = Lighting.OutdoorAmbient
		}
		Lighting.Brightness = 2.5
		Lighting.ClockTime = 14
		Lighting.GlobalShadows = false
		Lighting.Ambient = Color3.fromRGB(190, 190, 190)
		Lighting.OutdoorAmbient = Color3.fromRGB(190, 190, 190)
	elseif next(oldLighting) ~= nil then
		Lighting.Brightness = oldLighting.Brightness
		Lighting.ClockTime = oldLighting.ClockTime
		Lighting.GlobalShadows = oldLighting.GlobalShadows
		Lighting.Ambient = oldLighting.Ambient
		Lighting.OutdoorAmbient = oldLighting.OutdoorAmbient
	end
end

local function setBrightAmbient(state)
	brightAmbientEnabled = state and true or false
	if brightAmbientEnabled then
		if not savedAmbientData then
			savedAmbientData = {
				Ambient = Lighting.Ambient,
				OutdoorAmbient = Lighting.OutdoorAmbient
			}
		end
		Lighting.Ambient = Color3.fromRGB(155, 165, 185)
		Lighting.OutdoorAmbient = Color3.fromRGB(155, 165, 185)
	elseif savedAmbientData then
		Lighting.Ambient = savedAmbientData.Ambient
		Lighting.OutdoorAmbient = savedAmbientData.OutdoorAmbient
	end
end

local function applyNoFogNow()
	for _, obj in ipairs(Lighting:GetDescendants()) do
		if obj:IsA("Atmosphere") or obj:IsA("BlurEffect") or obj:IsA("SunRaysEffect") then
			obj:Destroy()
		end
	end
	Lighting.FogStart = 1e6
	Lighting.FogEnd = 1e6
end

local function setNoFog(state)
	noFogEnabled = state
	if noFogConnection then noFogConnection:Disconnect() noFogConnection = nil end
	if noFogEnabled then
		if not savedFogData then
			savedFogData = { FogStart = Lighting.FogStart, FogEnd = Lighting.FogEnd, FogColor = Lighting.FogColor }
		end
		applyNoFogNow()
		noFogConnection = RunService.Heartbeat:Connect(function()
			if noFogEnabled then applyNoFogNow() end
		end)
	elseif savedFogData then
		Lighting.FogStart = savedFogData.FogStart
		Lighting.FogEnd = savedFogData.FogEnd
		Lighting.FogColor = savedFogData.FogColor
	end
end

local function setXRay(state)
	xrayEnabled = state and true or false
	if xrayEnabled then
		savedXrayParts = {}
		local myChar = getChar()
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("BasePart") and not obj:IsDescendantOf(workspace.CurrentCamera) then
				if not (myChar and obj:IsDescendantOf(myChar)) and not obj.Parent:FindFirstChildOfClass("Humanoid") then
					savedXrayParts[obj] = {
						LocalTransparencyModifier = obj.LocalTransparencyModifier,
						Transparency = obj.Transparency
					}
					if obj.Transparency < 0.7 then
						obj.LocalTransparencyModifier = 0.65
					end
				end
			end
		end
	else
		for obj, data in pairs(savedXrayParts) do
			if obj and obj.Parent then
				obj.LocalTransparencyModifier = data.LocalTransparencyModifier
				obj.Transparency = data.Transparency
			end
		end
		savedXrayParts = {}
	end
end

local function setBoostFPS(state)
	boostFPS = state
	if boostFPS then
		if not savedBoostData then
			savedBoostData = {}
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("BasePart") then
					savedBoostData[obj] = { Material = obj.Material, CastShadow = obj.CastShadow }
				end
			end
		end
		pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("BasePart") then
				obj.Material = Enum.Material.SmoothPlastic
				obj.CastShadow = false
			elseif obj:IsA("Decal") or obj:IsA("Texture") then
				obj.Transparency = 1
			elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
				obj.Enabled = false
			end
		end
	elseif savedBoostData then
		for obj, data in pairs(savedBoostData) do
			if obj and obj.Parent then
				obj.Material = data.Material
				obj.CastShadow = data.CastShadow
			end
		end
	end
end

local function applyFOV()
	local cam = workspace.CurrentCamera
	if cam then cam.FieldOfView = fovValue end
end

local function setFOVLock(state)
	if fovConnection then fovConnection:Disconnect() fovConnection = nil end
	if state then
		applyFOV()
		fovConnection = RunService.RenderStepped:Connect(function() applyFOV() end)
	end
end

local function applyThirdPersonZoom()
	pcall(function()
		if player.CameraMaxZoomDistance < 12 then
			player.CameraMaxZoomDistance = 60
		end
		if player.CameraMinZoomDistance > 10 then
			player.CameraMinZoomDistance = 12
		end
	end)
end

local function setThirdPerson(state)
	thirdPersonEnabled = state and true or false
	if thirdPersonConnection then thirdPersonConnection:Disconnect() thirdPersonConnection = nil end

	if thirdPersonEnabled then
		if savedMinZoom == nil then
			savedMinZoom = player.CameraMinZoomDistance
		end
		if savedMaxZoom == nil then
			savedMaxZoom = player.CameraMaxZoomDistance
		end
		applyThirdPersonZoom()
		local cam = workspace.CurrentCamera
		local hrp = getHRP()
		if cam and hrp and (cam.CFrame.Position - hrp.Position).Magnitude < 4 then
			cam.CFrame = CFrame.lookAt(hrp.Position + Vector3.new(0, 3, 12), hrp.Position + Vector3.new(0, 1.5, 0))
		end
		thirdPersonConnection = RunService.RenderStepped:Connect(function()
			if thirdPersonEnabled then
				applyThirdPersonZoom()
			end
		end)
	else
		pcall(function()
			if savedMinZoom ~= nil then player.CameraMinZoomDistance = savedMinZoom end
			if savedMaxZoom ~= nil then player.CameraMaxZoomDistance = savedMaxZoom end
		end)
	end
end

local function setAntiAFK(state)
	antiAFK = state
	if idledConnection then idledConnection:Disconnect() idledConnection = nil end
	if antiAFK then
		idledConnection = player.Idled:Connect(function()
			local vu = game:GetService("VirtualUser")
			vu:CaptureController()
			vu:ClickButton2(Vector2.new())
		end)
	end
end

local function toggleMusic(state)
	if state then
		if not music then
			music = Instance.new("Sound")
			music.Name = "TduongMusic"
			music.SoundId = "rbxassetid://1837849285"
			music.Volume = 0.45
			music.Looped = true
			music.Parent = SoundService
		end
		music:Play()
	elseif music then
		music:Stop()
	end
end

--==================================================
-- FREECAM SYSTEM
--==================================================
local function restoreFreecamCharacterAnchor()
	for part, wasAnchored in pairs(freecamSavedCharAnchored) do
		if part and part.Parent then
			part.Anchored = wasAnchored
		end
	end
	freecamSavedCharAnchored = {}
end

local function stopFreecam()
	freecamEnabled = false
	if freecamConnection then freecamConnection:Disconnect() freecamConnection = nil end
	restoreFreecamCharacterAnchor()
	local cam = workspace.CurrentCamera
	local hum = getHum()
	if cam then
		cam.CameraType = Enum.CameraType.Custom
		if hum then cam.CameraSubject = hum end
	end
	if syncFreecamUI then syncFreecamUI(false) end
end

local function startFreecam()
	if spectateEnabled then stopSpectate() end
	if aimEnabled then stopAim() end
	if freecamConnection then freecamConnection:Disconnect() freecamConnection = nil end
	restoreFreecamCharacterAnchor()

	local cam = workspace.CurrentCamera
	if not cam then
		if syncFreecamUI then syncFreecamUI(false) end
		return
	end

	freecamEnabled = true
	if syncFreecamUI then syncFreecamUI(true) end

	local char = getChar()
	if char then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				freecamSavedCharAnchored[part] = part.Anchored
				part.Anchored = true
				part.AssemblyLinearVelocity = Vector3.zero
				part.AssemblyAngularVelocity = Vector3.zero
			end
		end
	end

	freecamCFrame = cam.CFrame
	local _, yRot, xRot = freecamCFrame:ToOrientation(Enum.RotationOrder.YXZ)
	freecamYaw = yRot
	freecamPitch = xRot
	cam.CameraType = Enum.CameraType.Scriptable

	freecamConnection = RunService.RenderStepped:Connect(function(dt)
		if not freecamEnabled then return end
		local curCam = workspace.CurrentCamera
		if not curCam then return end
		curCam.CameraType = Enum.CameraType.Scriptable

		local delta = UIS:GetMouseDelta()
		if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) or UIS.TouchEnabled then
			freecamYaw -= delta.X * 0.0045
			freecamPitch = math.clamp(freecamPitch - delta.Y * 0.0045, math.rad(-85), math.rad(85))
		end

		local rotCF = CFrame.fromOrientation(freecamPitch, freecamYaw, 0)
		local moveVec = Vector3.zero

		local hum = getHum()
		if hum and hum.MoveDirection.Magnitude > 0.05 then
			local md = hum.MoveDirection
			local forward = Vector3.new(rotCF.LookVector.X, 0, rotCF.LookVector.Z)
			if forward.Magnitude > 0.001 then forward = forward.Unit else forward = Vector3.new(0, 0, -1) end
			local right = Vector3.new(rotCF.RightVector.X, 0, rotCF.RightVector.Z)
			if right.Magnitude > 0.001 then right = right.Unit else right = Vector3.new(1, 0, 0) end
			moveVec += (right * md.X) + (forward * (-md.Z))
		else
			if UIS:IsKeyDown(Enum.KeyCode.W) then moveVec += rotCF.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.S) then moveVec -= rotCF.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.D) then moveVec += rotCF.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.A) then moveVec -= rotCF.RightVector end
		end

		if UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.E) then
			moveVec += Vector3.new(0, 1, 0)
		end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.Q) then
			moveVec -= Vector3.new(0, 1, 0)
		end

		local spd = freecamSpeed
		if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then
			spd *= 2
		end

		if moveVec.Magnitude > 1 then
			moveVec = moveVec.Unit
		end

		local nextPos = freecamCFrame.Position + moveVec * spd * dt
		freecamCFrame = CFrame.new(nextPos) * rotCF
		curCam.CFrame = freecamCFrame
	end)
end

--==================================================
-- FREEZE CHARACTER + FLOATING FRZ BUTTON
--==================================================
local function setFreezeState(state)
	frozenEnabled = state and true or false
	freezeMiniBtn.Visible = frozenEnabled
	if syncFreezeUI then syncFreezeUI(frozenEnabled) end

	local char = getChar()
	if char then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.Anchored = frozenEnabled
				if frozenEnabled then
					part.AssemblyLinearVelocity = Vector3.zero
					part.AssemblyAngularVelocity = Vector3.zero
				end
			end
		end
	end

	if frozenEnabled then
		freezeMiniBtn.BackgroundColor3 = Color3.fromRGB(35, 115, 225)
		freezeMiniBtn.Text = "UNFRZ"
	else
		freezeMiniBtn.BackgroundColor3 = Color3.fromRGB(28, 38, 60)
		freezeMiniBtn.Text = "FRZ"
	end
end

freezeMiniBtn.Activated:Connect(function()
	setFreezeState(not frozenEnabled)
end)

--==================================================
-- FAKE LAG + FLOATING MINI TOGGLE
--==================================================
local function renderFakeLagMiniBtn()
	fakeLagMiniBtn.Visible = fakeLagMenuEnabled
	if fakeLagActive then
		fakeLagMiniBtn.Text = "LAG: ON"
		fakeLagMiniBtn.BackgroundColor3 = Color3.fromRGB(34, 92, 195)
		fakeLagMiniBtn.TextColor3 = WHITE
	else
		fakeLagMiniBtn.Text = "LAG: OFF"
		fakeLagMiniBtn.BackgroundColor3 = Color3.fromRGB(28, 38, 60)
		fakeLagMiniBtn.TextColor3 = Color3.fromRGB(220, 230, 250)
	end
end

local function stopFakeLagLoop()
	if fakeLagConnection then fakeLagConnection:Disconnect() fakeLagConnection = nil end
	fakeLagAccum = 0
	fakeLagPaused = false
	local hrp = getHRP()
	if hrp and not frozenEnabled then
		hrp.Anchored = false
	end
end

local function setFakeLagActive(state)
	fakeLagActive = state and true or false
	stopFakeLagLoop()
	if fakeLagActive then
		fakeLagConnection = RunService.Heartbeat:Connect(function(dt)
			if not fakeLagActive then return end
			local hrp = getHRP()
			if not hrp then return end
			fakeLagAccum += dt
			if not fakeLagPaused and fakeLagAccum >= 0.35 then
				fakeLagPaused = true
				fakeLagAccum = 0
				hrp.Anchored = true
			elseif fakeLagPaused and fakeLagAccum >= 0.16 then
				fakeLagPaused = false
				fakeLagAccum = 0
				if not frozenEnabled then
					hrp.Anchored = false
				end
			end
		end)
	end
	renderFakeLagMiniBtn()
	if syncFakeLagActiveUI then syncFakeLagActiveUI(fakeLagActive) end
end

local function setFakeLagMenu(state)
	fakeLagMenuEnabled = state and true or false
	if not fakeLagMenuEnabled then
		setFakeLagActive(false)
	end
	renderFakeLagMiniBtn()
	if syncFakeLagMenuUI then syncFakeLagMenuUI(fakeLagMenuEnabled) end
end

fakeLagMiniBtn.Activated:Connect(function()
	setFakeLagActive(not fakeLagActive)
end)

--==================================================
-- FUN EXTRA HELPERS (MICRO HOP, WOBBLE, RAGDOLL, BOUNCE)
--==================================================
local function setMicroHop(state)
	microHopEnabled = state and true or false
	if microHopConnection then microHopConnection:Disconnect() microHopConnection = nil end
	microHopAccum = 0
	if microHopEnabled then
		microHopConnection = RunService.Heartbeat:Connect(function(dt)
			if not microHopEnabled then return end
			microHopAccum += dt
			if microHopAccum >= 0.24 then
				microHopAccum = 0
				local hum = getHum()
				local hrp = getHRP()
				if hum and hrp and hum.FloorMaterial ~= Enum.Material.Air then
					hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, 18, hrp.AssemblyLinearVelocity.Z)
				end
			end
		end)
	end
end

local function setWobble(state)
	wobbleEnabled = state and true or false
	if wobbleConnection then wobbleConnection:Disconnect() wobbleConnection = nil end
	wobbleTime = 0
	if wobbleEnabled then
		wobbleConnection = RunService.RenderStepped:Connect(function(dt)
			if not wobbleEnabled then return end
			local hrp = getHRP()
			if hrp then
				wobbleTime += dt * 7
				local tilt = math.sin(wobbleTime) * math.rad(14)
				local basePos = hrp.Position
				local _, yaw, _ = hrp.CFrame:ToOrientation(Enum.RotationOrder.YXZ)
				hrp.CFrame = CFrame.new(basePos) * CFrame.fromOrientation(0, yaw, tilt)
			end
		end)
	end
end

local function setFakeRagdoll(state)
	fakeRagdollEnabled = state and true or false
	if fakeRagdollConnection then fakeRagdollConnection:Disconnect() fakeRagdollConnection = nil end
	local hum = getHum()
	local hrp = getHRP()
	if fakeRagdollEnabled then
		if hum then hum.PlatformStand = true end
		if hrp then
			hrp.CFrame = hrp.CFrame * CFrame.Angles(math.rad(82), 0, math.rad(18))
		end
		fakeRagdollConnection = RunService.Heartbeat:Connect(function()
			local curHum = getHum()
			if fakeRagdollEnabled and curHum then
				curHum.PlatformStand = true
			end
		end)
	else
		if hum and not flying and not layEnabled then
			hum.PlatformStand = false
		end
	end
end

local function setBounceLoop(state)
	bounceLoopEnabled = state and true or false
	if bounceLoopConnection then bounceLoopConnection:Disconnect() bounceLoopConnection = nil end
	bounceLoopAccum = 0
	if bounceLoopEnabled then
		bounceLoopConnection = RunService.Heartbeat:Connect(function(dt)
			if not bounceLoopEnabled then return end
			bounceLoopAccum += dt
			if bounceLoopAccum >= 0.45 then
				bounceLoopAccum = 0
				local hum = getHum()
				local hrp = getHRP()
				if hum and hrp and hum.FloorMaterial ~= Enum.Material.Air then
					hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, 46, hrp.AssemblyLinearVelocity.Z)
				end
			end
		end)
	end
end

--==================================================
-- SPECTATE, AIM, NEXT TARGET & ESP
--==================================================
local function fixCamera()
	local cam = workspace.CurrentCamera
	local hum = getHum()
	if cam then
		cam.CameraType = Enum.CameraType.Custom
		if hum then cam.CameraSubject = hum end
	end
end

local function stopSpectate()
	spectateEnabled = false
	if spectateConnection then spectateConnection:Disconnect() spectateConnection = nil end
	if spectateTargetConn then spectateTargetConn:Disconnect() spectateTargetConn = nil end
	fixCamera()
	if syncSpectateUI then syncSpectateUI(false) end
end

local function startSpectate()
	if freecamEnabled then stopFreecam() end
	stopSpectate()
	local targetPlr = findPlayerByName(selectedTargetName)
	if not targetPlr then
		if syncSpectateUI then syncSpectateUI(false) end
		return
	end

	spectateEnabled = true
	if syncSpectateUI then syncSpectateUI(true) end

	local function bindSubject()
		local cam = workspace.CurrentCamera
		local tChar = targetPlr.Character
		local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
		if cam and tHum then
			cam.CameraType = Enum.CameraType.Custom
			cam.CameraSubject = tHum
		end
	end

	bindSubject()
	spectateTargetConn = targetPlr.CharacterAdded:Connect(function()
		task.wait(0.1)
		if spectateEnabled then bindSubject() end
	end)

	spectateConnection = RunService.RenderStepped:Connect(function()
		if not spectateEnabled then return end
		if not targetPlr or not targetPlr.Parent then
			stopSpectate()
			return
		end
		bindSubject()
	end)
end

local function stopAim()
	aimEnabled = false
	if aimConnection then aimConnection:Disconnect() aimConnection = nil end
	if syncAimUI then syncAimUI(false) end
end

local function startAim()
	if freecamEnabled then stopFreecam() end
	stopAim()
	local targetPlr = findPlayerByName(selectedTargetName)
	if not targetPlr then
		if syncAimUI then syncAimUI(false) end
		return
	end

	aimEnabled = true
	if syncAimUI then syncAimUI(true) end

	aimConnection = RunService.RenderStepped:Connect(function(dt)
		if not aimEnabled then return end
		local tPlr = findPlayerByName(selectedTargetName)
		local aimPart = getAimPartOfPlayer(tPlr)
		local cam = workspace.CurrentCamera
		if aimPart and cam then
			local goal = CFrame.lookAt(cam.CFrame.Position, aimPart.Position)
			if aimSmoothEnabled then
				cam.CFrame = cam.CFrame:Lerp(goal, math.clamp(dt * 14, 0.05, 1))
			else
				cam.CFrame = goal
			end
		end
	end)
end

local function cycleNextTarget()
	local list = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			table.insert(list, plr.Name)
		end
	end
	if #list == 0 then return end

	local nextIdx = 1
	for i, name in ipairs(list) do
		if string.lower(name) == string.lower(selectedTargetName) then
			nextIdx = (i % #list) + 1
			break
		end
	end

	if setTargetNameGlobal then
		setTargetNameGlobal(list[nextIdx])
	end
	if spectateEnabled then
		startSpectate()
	end
end

local function ensureEspFolder()
	if not espFolder or not espFolder.Parent then
		espFolder = Instance.new("Folder")
		espFolder.Name = "TduongESP_Folder"
		espFolder.Parent = gui
	end
	return espFolder
end

local function clearEspVisuals()
	if espFolder then
		for _, child in ipairs(espFolder:GetChildren()) do
			child:Destroy()
		end
	end
end

local function getEspColorsForPlayer(plr)
	if espTeamColor and plr.Team and plr.Team.TeamColor then
		local tc = plr.Team.TeamColor.Color
		return tc, Color3.new(1, 1, 1)
	end
	local preset = espColorPresets[espColorName] or espColorPresets.RED
	return preset.fill, preset.outline
end

local function updateEspVisuals()
	local folder = ensureEspFolder()
	if not espEnabled then
		clearEspVisuals()
		return
	end

	local activeKeys = {}
	local myHrp = getHRP()

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character then
			local char = plr.Character
			local hrp = char:FindFirstChild("HumanoidRootPart")
			local head = char:FindFirstChild("Head") or hrp
			local hum = char:FindFirstChildOfClass("Humanoid")

			if hrp and head then
				local key = tostring(plr.UserId)
				activeKeys[key] = true
				local fillCol, outlineCol = getEspColorsForPlayer(plr)

				local hl = folder:FindFirstChild("HL_" .. key)
				if espShowHighlight then
					if not hl then
						hl = Instance.new("Highlight")
						hl.Name = "HL_" .. key
						hl.Parent = folder
					end
					hl.Adornee = char
					hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					hl.FillColor = fillCol
					hl.OutlineColor = outlineCol
					hl.FillTransparency = 0.55
					hl.OutlineTransparency = 0.05
				elseif hl then
					hl:Destroy()
				end

				local bb = folder:FindFirstChild("TAG_" .. key)
				if espShowNameTag then
					if not bb then
						bb = Instance.new("BillboardGui")
						bb.Name = "TAG_" .. key
						bb.Size = UDim2.fromOffset(175, 34)
						bb.StudsOffset = Vector3.new(0, 2.8, 0)
						bb.AlwaysOnTop = true
						bb.Parent = folder

						local lbl = Instance.new("TextLabel")
						lbl.Name = "Info"
						lbl.Size = UDim2.fromScale(1, 1)
						lbl.BackgroundColor3 = Color3.fromRGB(15, 22, 38)
						lbl.BackgroundTransparency = 0.25
						lbl.TextColor3 = WHITE
						lbl.Font = Enum.Font.GothamBold
						lbl.TextSize = 11
						lbl.TextStrokeTransparency = 0.25
						lbl.Parent = bb
						corner(lbl, 6)
						stroke(lbl, outlineCol, 1)
					end

					bb.Adornee = head
					local lbl = bb:FindFirstChild("Info")
					if lbl then
						local distText = ""
						if myHrp then
							distText = " | " .. tostring(math.floor((myHrp.Position - hrp.Position).Magnitude)) .. "m"
						end
						local hpText = hum and (" [" .. tostring(math.floor(hum.Health)) .. " HP]") or ""
						lbl.Text = plr.DisplayName .. hpText .. distText
						lbl.TextColor3 = outlineCol
					end
				elseif bb then
					bb:Destroy()
				end
			end
		end
	end

	for _, child in ipairs(folder:GetChildren()) do
		local k1 = string.match(child.Name, "^HL_(.+)$")
		local k2 = string.match(child.Name, "^TAG_(.+)$")
		local k = k1 or k2
		if k and not activeKeys[k] then
			child:Destroy()
		end
	end
end

local function setEspEnabled(state)
	espEnabled = state and true or false
	if espLoopConnection then espLoopConnection:Disconnect() espLoopConnection = nil end
	if espPlayerAddedConn then espPlayerAddedConn:Disconnect() espPlayerAddedConn = nil end
	if espPlayerRemovingConn then espPlayerRemovingConn:Disconnect() espPlayerRemovingConn = nil end

	if espEnabled then
		updateEspVisuals()
		espLoopConnection = RunService.RenderStepped:Connect(function()
			if espEnabled then updateEspVisuals() end
		end)
		espPlayerAddedConn = Players.PlayerAdded:Connect(function()
			task.wait(0.2)
			if espEnabled then updateEspVisuals() end
		end)
		espPlayerRemovingConn = Players.PlayerRemoving:Connect(function()
			if espEnabled then updateEspVisuals() end
		end)
	else
		clearEspVisuals()
	end
end

--==================================================
-- PORTAL A <-> B SYSTEM
--==================================================
local function getPortalColors()
	return portalColorPresets[portalColorName] or portalColorPresets.CYAN
end

local function createPortalPart(name, cframe, color)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(4, 6, 0.7)
	p.CFrame = cframe
	p.Anchored = true
	p.CanCollide = false
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Transparency = 0.25
	p.Parent = workspace

	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(74, 22)
	bb.StudsOffset = Vector3.new(0, 4.2, 0)
	bb.AlwaysOnTop = true
	bb.Parent = p

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundColor3 = Color3.fromRGB(16, 24, 42)
	lbl.BackgroundTransparency = 0.2
	lbl.Text = name == "TduongPortalA" and "PORTAL A" or "PORTAL B"
	lbl.TextColor3 = WHITE
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.Parent = bb
	corner(lbl, 6)

	return p
end

local function bindPortalTeleport(sourcePart, destPart)
	if not sourcePart then return end
	return sourcePart.Touched:Connect(function(hit)
		if portalCooldown then return end
		if not destPart or not destPart.Parent then return end
		local char = getChar()
		local hrp = getHRP()
		if char and hrp and hit:IsDescendantOf(char) then
			portalCooldown = true
			lastTPPos = hrp.CFrame
			hrp.CFrame = destPart.CFrame * CFrame.new(0, 0, -4) + Vector3.new(0, 1.5, 0)
			task.delay(0.65, function()
				portalCooldown = false
			end)
		end
	end)
end

local function rebindPortals()
	if portalAConn then portalAConn:Disconnect() portalAConn = nil end
	if portalBConn then portalBConn:Disconnect() portalBConn = nil end
	if portalA and portalB then
		portalAConn = bindPortalTeleport(portalA, portalB)
		portalBConn = bindPortalTeleport(portalB, portalA)
	end
end

local function placePortalAtCFrame(cf)
	local cols = getPortalColors()
	if not portalA or not portalA.Parent then
		portalA = createPortalPart("TduongPortalA", cf, cols.a)
		rebindPortals()
	elseif not portalB or not portalB.Parent then
		portalB = createPortalPart("TduongPortalB", cf, cols.b)
		rebindPortals()
	else
		portalA.CFrame = portalB.CFrame
		portalA.Color = cols.a
		portalB.CFrame = cf
		portalB.Color = cols.b
		rebindPortals()
	end
end

local function clearPortals()
	if portalAConn then portalAConn:Disconnect() portalAConn = nil end
	if portalBConn then portalBConn:Disconnect() portalBConn = nil end
	if portalA then portalA:Destroy() portalA = nil end
	if portalB then portalB:Destroy() portalB = nil end
end

local function setPortalTool(state)
	portalToolEnabled = state
	if portalToolConn then portalToolConn:Disconnect() portalToolConn = nil end
	if portalTool then portalTool:Destroy() portalTool = nil end

	if portalToolEnabled then
		local backpack = player:FindFirstChildOfClass("Backpack")
		if backpack then
			portalTool = Instance.new("Tool")
			portalTool.Name = "Portal A-B"
			portalTool.RequiresHandle = false
			portalTool.Parent = backpack

			portalToolConn = portalTool.Activated:Connect(function()
				if portalPlacementMode == "FRONT" then
					local hrp = getHRP()
					if hrp then
						placePortalAtCFrame(hrp.CFrame * CFrame.new(0, 0, -5))
					end
				else
					local mouse = player:GetMouse()
					if mouse and mouse.Hit then
						placePortalAtCFrame(CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0)))
					end
				end
			end)
		end
	end
end

--==================================================
-- TOUCH FLING (NO SPIN)
--==================================================
local function launchPlayerOnTouch(otherPlr)
	if not otherPlr or otherPlr == player then return end
	local now = os.clock()
	if touchFlingCooldowns[otherPlr] and (now - touchFlingCooldowns[otherPlr]) < 0.25 then
		return
	end
	touchFlingCooldowns[otherPlr] = now

	local myHrp = getHRP()
	local tHrp = getHRPOfPlayer(otherPlr)
	if not myHrp or not tHrp then return end

	local dir = tHrp.Position - myHrp.Position
	if dir.Magnitude < 0.05 then
		dir = myHrp.CFrame.LookVector
	else
		dir = dir.Unit
	end

	local launchVel = Vector3.new(dir.X * 195, 115, dir.Z * 195)
	pcall(function()
		tHrp.AssemblyLinearVelocity = launchVel
	end)
	pcall(function()
		local bv = Instance.new("BodyVelocity")
		bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
		bv.Velocity = launchVel
		bv.Parent = tHrp
		game:GetService("Debris"):AddItem(bv, 0.14)
	end)
end

local function bindTouchFlingCharacter()
	if touchFlingConnection then touchFlingConnection:Disconnect() touchFlingConnection = nil end
	local char = getChar()
	local hrp = getHRP()
	if not char or not hrp then return end

	touchFlingConnection = hrp.Touched:Connect(function(hit)
		if not touchFlingEnabled then return end
		if not hit or not hit.Parent then return end
		if hit:IsDescendantOf(char) then return end
		local hitPlr = Players:GetPlayerFromCharacter(hit.Parent)
			or (hit.Parent.Parent and Players:GetPlayerFromCharacter(hit.Parent.Parent))
		if hitPlr and hitPlr ~= player then
			launchPlayerOnTouch(hitPlr)
		end
	end)
end

local function setTouchFling(state)
	touchFlingEnabled = state and true or false
	touchFlingCooldowns = {}
	if touchFlingEnabled then
		bindTouchFlingCharacter()
	elseif touchFlingConnection then
		touchFlingConnection:Disconnect()
		touchFlingConnection = nil
	end
end

--==================================================
-- HOME TAB (V2.3 WELCOME + V2.2 ESSENTIALS & CONFIG)
--==================================================
addSection(homePage, "WELCOME")

local welcome = Instance.new("TextLabel")
welcome.Size = UDim2.new(1, 0, 0, 62)
welcome.BackgroundColor3 = PANEL
welcome.Text = "Welcome to TDUONG HUB!\nHello, " .. player.DisplayName
welcome.TextColor3 = WHITE
welcome.Font = Enum.Font.GothamSemibold
welcome.TextSize = 14
welcome.Parent = homePage
corner(welcome, 10)

addSection(homePage, "QUICK ESSENTIALS")
addToggle(homePage, "Status HUD", false, function(state)
	statusHud.Visible = state
end)

addToggle(homePage, "Anti AFK", false, function(state)
	setAntiAFK(state)
end)

addToggle(homePage, "Boost FPS", false, function(state)
	setBoostFPS(state)
end)

addButton(homePage, "Fix Camera", function()
	stopFreecam()
	stopSpectate()
	stopAim()
	fixCamera()
end)

addButton(homePage, "Reset Character", function()
	local hum = getHum()
	if hum then hum.Health = 0 end
end)

addButton(homePage, "Rejoin Server", function()
	pcall(function()
		TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
	end)
end)

addButton(homePage, "Server Hop Low Pop", function()
	serverHopLowPop()
end)

addSection(homePage, "CONFIG")
addButton(homePage, "Save Config", function()
	savedConfig = {
		walkSpeed = walkSpeed,
		jumpPower = jumpPower,
		flySpeed = flySpeed,
		fovValue = fovValue,
		selectedTargetName = selectedTargetName,
		espEnabled = espEnabled,
		espShowHighlight = espShowHighlight,
		espShowNameTag = espShowNameTag,
		espTeamColor = espTeamColor,
		espColorName = espColorName,
		portalPlacementMode = portalPlacementMode,
		portalColorName = portalColorName,
		spinSpeed = spinSpeed,
		spinReverse = spinReverse,
		aimPartMode = aimPartMode,
		aimSmoothEnabled = aimSmoothEnabled
	}
	notify("TDUONG HUB", "Saved config", 2)
end)

addButton(homePage, "Load Config", function()
	if next(savedConfig) == nil then return end
	walkSpeed = savedConfig.walkSpeed or walkSpeed
	jumpPower = savedConfig.jumpPower or jumpPower
	flySpeed = savedConfig.flySpeed or flySpeed
	fovValue = savedConfig.fovValue or fovValue
	espShowHighlight = (savedConfig.espShowHighlight ~= nil) and savedConfig.espShowHighlight or espShowHighlight
	espShowNameTag = (savedConfig.espShowNameTag ~= nil) and savedConfig.espShowNameTag or espShowNameTag
	espTeamColor = (savedConfig.espTeamColor ~= nil) and savedConfig.espTeamColor or espTeamColor
	espColorName = savedConfig.espColorName or espColorName
	portalPlacementMode = savedConfig.portalPlacementMode or portalPlacementMode
	portalColorName = savedConfig.portalColorName or portalColorName
	spinSpeed = savedConfig.spinSpeed or spinSpeed
	spinReverse = (savedConfig.spinReverse ~= nil) and savedConfig.spinReverse or spinReverse
	aimPartMode = savedConfig.aimPartMode or aimPartMode
	aimSmoothEnabled = (savedConfig.aimSmoothEnabled ~= nil) and savedConfig.aimSmoothEnabled or aimSmoothEnabled
	applySpeed()
	applyJump()
	applyFOV()
	setEspEnabled(savedConfig.espEnabled == true)
	if savedConfig.selectedTargetName and setTargetNameGlobal then
		setTargetNameGlobal(savedConfig.selectedTargetName)
	end
	notify("TDUONG HUB", "Loaded config", 2)
end)

--==================================================
-- PLAYER TAB (SPECTATE + AIM + NEXT TARGET + ESP)
--==================================================
addSection(playerPage, "TARGET & CAMERA")
addButton(playerPage, "Next Target", function()
	cycleNextTarget()
end)

local _, setSpectateState = addToggle(playerPage, "Spectate", false, function(state)
	if state then startSpectate() else stopSpectate() end
end)
syncSpectateUI = function(v)
	setSpectateState(v, true)
end

local _, setAimState = addToggle(playerPage, "Aim", false, function(state)
	if state then startAim() else stopAim() end
end)
syncAimUI = function(v)
	setAimState(v, true)
end

addToggle(playerPage, "Aim Smooth", false, function(state)
	aimSmoothEnabled = state
end)

addButton(playerPage, "Aim Part: Head", function(btn)
	aimPartMode = (aimPartMode == "Head") and "HRP" or "Head"
	btn.Text = "Aim Part: " .. aimPartMode
end)

addSearchablePlayerSelector(playerPage, "Target Player", selectedTargetName, function(name)
	selectedTargetName = name
end)

addToggle(playerPage, "Face Target", false, function(state)
	faceTargetEnabled = state
	if faceTargetConnection then faceTargetConnection:Disconnect() faceTargetConnection = nil end
	if faceTargetEnabled then
		faceTargetConnection = RunService.RenderStepped:Connect(function()
			local tHrp = getHRPOfPlayer(findPlayerByName(selectedTargetName))
			local hrp = getHRP()
			if tHrp and hrp then
				local lookPos = Vector3.new(tHrp.Position.X, hrp.Position.Y, tHrp.Position.Z)
				hrp.CFrame = CFrame.lookAt(hrp.Position, lookPos)
			end
		end)
	end
end)

addSection(playerPage, "ESP")
addToggle(playerPage, "ESP", false, function(state)
	setEspEnabled(state)
end)

addToggle(playerPage, "Highlight", true, function(state)
	espShowHighlight = state
	if espEnabled then updateEspVisuals() end
end)

addToggle(playerPage, "Name Tag", true, function(state)
	espShowNameTag = state
	if espEnabled then updateEspVisuals() end
end)

addToggle(playerPage, "Team Color", false, function(state)
	espTeamColor = state
	if espEnabled then updateEspVisuals() end
end)

addButton(playerPage, "ESP Color: RED", function(btn)
	local order = { "RED", "BLUE", "GREEN", "YELLOW", "WHITE" }
	local idx = table.find(order, espColorName) or 1
	espColorName = order[(idx % #order) + 1]
	btn.Text = "ESP Color: " .. espColorName
	if espEnabled then updateEspVisuals() end
end)

--==================================================
-- MAIN TAB (MOVEMENT)
--==================================================
addSection(mainPage, "MOVEMENT")
addNumberRow(mainPage, "WalkSpeed", walkSpeed, 8, 150, 4, function(v)
	walkSpeed = v
	applySpeed()
end)

addNumberRow(mainPage, "JumpPower", jumpPower, 20, 250, 10, function(v)
	jumpPower = v
	applyJump()
end)

addToggle(mainPage, "Fly", false, function(state)
	if state then startFly() else stopFly() end
end)

addNumberRow(mainPage, "Fly Speed", flySpeed, 15, 220, 10, function(v)
	flySpeed = v
end)

addToggle(mainPage, "Noclip", false, function(state)
	setNoclip(state)
end)

addToggle(mainPage, "Infinite Jump", false, function(state)
	setInfiniteJump(state)
end)

--==================================================
-- TELEPORT TAB
--==================================================
addSection(tpPage, "TARGET & QUICK TELEPORT")
addSearchablePlayerSelector(tpPage, "Target Player", selectedTargetName, function(name)
	selectedTargetName = name
end)

addButton(tpPage, "TP To Player", function()
	local tHrp = getHRPOfPlayer(findPlayerByName(selectedTargetName))
	if tHrp then tpToCFrame(tHrp.CFrame, true) end
end)

addButton(tpPage, "TP To Nearest", function()
	local nearPlr = findNearestPlayer()
	local tHrp = getHRPOfPlayer(nearPlr)
	if tHrp then
		if setTargetNameGlobal then setTargetNameGlobal(nearPlr.Name) end
		tpToCFrame(tHrp.CFrame, true)
	end
end)

addButton(tpPage, "TP Above Target", function()
	local tHrp = getHRPOfPlayer(findPlayerByName(selectedTargetName))
	if tHrp then tpToCFrame(tHrp.CFrame + Vector3.new(0, 7, 0), true) end
end)

addButton(tpPage, "TP In Front Target", function()
	local tHrp = getHRPOfPlayer(findPlayerByName(selectedTargetName))
	if tHrp then tpToCFrame(tHrp.CFrame * CFrame.new(0, 0, -4.5), true) end
end)

addButton(tpPage, "TP Behind Target", function()
	local tHrp = getHRPOfPlayer(findPlayerByName(selectedTargetName))
	if tHrp then tpToCFrame(tHrp.CFrame * CFrame.new(0, 0, 4.5), true) end
end)

addButton(tpPage, "TP Back Last Pos", function()
	local hrp = getHRP()
	if hrp and lastTPPos then
		local prev = lastTPPos
		lastTPPos = hrp.CFrame
		hrp.CFrame = prev
	end
end)

addButton(tpPage, "TP To Spawn", function()
	tpToCFrame(findSpawnCFrame(), true)
end)

addButton(tpPage, "TP Forward Dash", function()
	local hrp = getHRP()
	local cam = workspace.CurrentCamera
	if hrp and cam then
		lastTPPos = hrp.CFrame
		local dir = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
		if dir.Magnitude > 0.01 then
			hrp.CFrame = hrp.CFrame + dir.Unit * 16
		end
	end
end)

addSection(tpPage, "SAVED POSITIONS & WAYPOINTS")
addButton(tpPage, "Set TP", function()
	local hrp = getHRP()
	if hrp then savedSetTP = hrp.CFrame end
end)

addButton(tpPage, "TP To SetTP", function()
	if savedSetTP then tpToCFrame(savedSetTP, true) end
end)

addButton(tpPage, "Save WP 1", function()
	local hrp = getHRP()
	if hrp then savedWaypoints[1] = hrp.CFrame end
end)

addButton(tpPage, "Save WP 2", function()
	local hrp = getHRP()
	if hrp then savedWaypoints[2] = hrp.CFrame end
end)

addButton(tpPage, "Save WP 3", function()
	local hrp = getHRP()
	if hrp then savedWaypoints[3] = hrp.CFrame end
end)

addButton(tpPage, "TP WP: 1", function(btn)
	local cf = savedWaypoints[tpTargetIndex]
	if cf then tpToCFrame(cf, true) end
	tpTargetIndex = (tpTargetIndex % 3) + 1
	btn.Text = "TP WP: " .. tostring(tpTargetIndex)
end)

addSection(tpPage, "CLICK TP")
addToggle(tpPage, "Click TP Tool", false, function(state)
	clickTPEnabled = state
	if clickToolConn then clickToolConn:Disconnect() clickToolConn = nil end
	if clickTool then clickTool:Destroy() clickTool = nil end
	if clickTPEnabled then
		local backpack = player:FindFirstChildOfClass("Backpack")
		if backpack then
			clickTool = Instance.new("Tool")
			clickTool.Name = "Click TP"
			clickTool.RequiresHandle = false
			clickTool.Parent = backpack
			clickToolConn = clickTool.Activated:Connect(function()
				local mouse = player:GetMouse()
				if mouse and mouse.Hit then
					tpToCFrame(CFrame.new(mouse.Hit.Position), true)
				end
			end)
		end
	end
end)

addSection(tpPage, "PORTAL A <-> B")
addToggle(tpPage, "Portal Tool", false, function(state)
	setPortalTool(state)
end)

addButton(tpPage, "Portal Mode: FRONT", function(btn)
	portalPlacementMode = (portalPlacementMode == "FRONT") and "CLICK" or "FRONT"
	btn.Text = "Portal Mode: " .. portalPlacementMode
end)

addButton(tpPage, "Portal Color: CYAN", function(btn)
	local order = { "CYAN", "PURPLE", "NEON" }
	local idx = table.find(order, portalColorName) or 1
	portalColorName = order[(idx % #order) + 1]
	btn.Text = "Portal Color: " .. portalColorName
	local cols = getPortalColors()
	if portalA and portalA.Parent then portalA.Color = cols.a end
	if portalB and portalB.Parent then portalB.Color = cols.b end
end)

addButton(tpPage, "Place Portal A/B", function()
	local hrp = getHRP()
	if hrp then
		placePortalAtCFrame(hrp.CFrame * CFrame.new(0, 0, -5))
	end
end)

addButton(tpPage, "Clear Portals", function()
	clearPortals()
end)

--==================================================
-- VISUAL TAB (WORLD, FREECAM, X-RAY, CAMERA & MUSIC)
--==================================================
addSection(visPage, "WORLD & CAMERA")
local _, setFreecamState = addToggle(visPage, "Freecam", false, function(state)
	if state then startFreecam() else stopFreecam() end
end)
syncFreecamUI = function(v)
	setFreecamState(v, true)
end

addToggle(visPage, "Third Person", false, function(state)
	setThirdPerson(state)
end)

addToggle(visPage, "Fullbright", false, function(state)
	setFullbright(state)
end)

addToggle(visPage, "Bright Ambient", false, function(state)
	setBrightAmbient(state)
end)

addToggle(visPage, "No Fog", false, function(state)
	setNoFog(state)
end)

addToggle(visPage, "X-Ray", false, function(state)
	setXRay(state)
end)

addNumberRow(visPage, "FOV", fovValue, 40, 120, 5, function(v)
	fovValue = v
	applyFOV()
end)

addToggle(visPage, "Lock FOV", false, function(state)
	setFOVLock(state)
end)

addSection(visPage, "AUDIO")
addToggle(visPage, "Music", false, function(state)
	toggleMusic(state)
end)

--==================================================
-- FUN TAB (FREEZE + FAKE LAG + FUN ACTIONS + SELF)
--==================================================
addSection(funPage, "FREEZE & FAKE LAG")
local _, setFreezeMenuToggle = addToggle(funPage, "Freeze", false, function(state)
	setFreezeState(state)
end)
syncFreezeUI = function(v)
	setFreezeMenuToggle(v, true)
end

local _, setFakeLagMenuToggle = addToggle(funPage, "Fake Lag Menu", false, function(state)
	setFakeLagMenu(state)
end)
syncFakeLagMenuUI = function(v)
	setFakeLagMenuToggle(v, true)
end

local _, setFakeLagRunToggle = addToggle(funPage, "Fake Lag", false, function(state)
	setFakeLagActive(state)
end)
syncFakeLagActiveUI = function(v)
	setFakeLagRunToggle(v, true)
end

addSection(funPage, "PLAYER INTERACTION")
addSearchablePlayerSelector(funPage, "Target Player", selectedTargetName, function(name)
	selectedTargetName = name
	headsitTargetName = name
	followTargetName = name
end)

addToggle(funPage, "Headsit", false, function(state)
	headsitEnabled = state
	headsitTargetName = selectedTargetName
	if headsitConnection then headsitConnection:Disconnect() headsitConnection = nil end
	if headsitEnabled then
		headsitConnection = RunService.RenderStepped:Connect(function()
			local tPlr = findPlayerByName(headsitTargetName)
			local tHead = tPlr and tPlr.Character and tPlr.Character:FindFirstChild("Head")
			local hrp = getHRP()
			local hum = getHum()
			if tHead and hrp and hum then
				hum.Sit = true
				hrp.CFrame = tHead.CFrame * CFrame.new(0, 1.8, 0)
			end
		end)
	end
end)

addToggle(funPage, "Follow", false, function(state)
	followEnabled = state
	followTargetName = selectedTargetName
	if followConnection then followConnection:Disconnect() followConnection = nil end
	if followEnabled then
		followConnection = RunService.RenderStepped:Connect(function()
			local tHrp = getHRPOfPlayer(findPlayerByName(followTargetName))
			local hrp = getHRP()
			if tHrp and hrp then
				hrp.CFrame = tHrp.CFrame * CFrame.new(0, 0, 4)
			end
		end)
	end
end)

addSection(funPage, "SELF & FUN ACTIONS")
addToggle(funPage, "Micro Hop", false, function(state)
	setMicroHop(state)
end)

addToggle(funPage, "Wobble", false, function(state)
	setWobble(state)
end)

addToggle(funPage, "Fake Ragdoll", false, function(state)
	setFakeRagdoll(state)
end)

addToggle(funPage, "Bounce Loop", false, function(state)
	setBounceLoop(state)
end)

addToggle(funPage, "Spin", false, function(state)
	spinEnabled = state
	if spinConnection then spinConnection:Disconnect() spinConnection = nil end
	if spinEnabled then
		spinConnection = RunService.RenderStepped:Connect(function(dt)
			local hrp = getHRP()
			if hrp then
				local dir = spinReverse and -1 or 1
				hrp.CFrame = hrp.CFrame * CFrame.Angles(0, spinSpeed * dir * dt, 0)
			end
		end)
	end
end)

addToggle(funPage, "Spin Reverse", false, function(state)
	spinReverse = state
end)

addNumberRow(funPage, "Spin Speed", spinSpeed, 2, 40, 2, function(v)
	spinSpeed = v
end)

addToggle(funPage, "Sit", false, function(state)
	sitEnabled = state
	local hum = getHum()
	if hum then hum.Sit = sitEnabled end
end)

addToggle(funPage, "Lay", false, function(state)
	layEnabled = state
	local hrp = getHRP()
	local hum = getHum()
	if hrp and hum then
		if layEnabled then
			hum.PlatformStand = true
			hrp.CFrame = hrp.CFrame * CFrame.Angles(math.rad(85), 0, 0)
		else
			hum.PlatformStand = false
		end
	end
end)

addButton(funPage, "Wave Emote", function()
	local hum = getHum()
	if hum then pcall(function() hum:PlayEmote("Wave") end) end
end)

addButton(funPage, "Dance Emote", function()
	local hum = getHum()
	if hum then pcall(function() hum:PlayEmote("Dance1") end) end
end)

addButton(funPage, "Stop Emote", function()
	if emoteTrack then emoteTrack:Stop() end
end)

--==================================================
-- TROLL TAB
--==================================================
addSection(trollPage, "TARGET")
addSearchablePlayerSelector(trollPage, "Target Player", selectedTargetName, function(name)
	selectedTargetName = name
	orbitTargetName = name
	bangTargetName = name
	flingTargetName = name
end)

addSection(trollPage, "TROLL ACTIONS")
addToggle(trollPage, "Touch Fling", false, function(state)
	setTouchFling(state)
end)

addToggle(trollPage, "Orbit", false, function(state)
	orbitEnabled = state
	orbitTargetName = selectedTargetName
	if orbitConnection then orbitConnection:Disconnect() orbitConnection = nil end
	if orbitEnabled then
		orbitConnection = RunService.RenderStepped:Connect(function(dt)
			local tHrp = getHRPOfPlayer(findPlayerByName(orbitTargetName))
			local hrp = getHRP()
			if tHrp and hrp then
				orbitAngle += orbitSpeed * dt
				local offset = Vector3.new(math.cos(orbitAngle) * orbitRadius, 0, math.sin(orbitAngle) * orbitRadius)
				hrp.CFrame = CFrame.lookAt(tHrp.Position + offset, tHrp.Position)
			end
		end)
	end
end)

addToggle(trollPage, "Bang", false, function(state)
	bangEnabled = state
	bangTargetName = selectedTargetName
	if bangConnection then bangConnection:Disconnect() bangConnection = nil end
	if bangEnabled then
		bangConnection = RunService.RenderStepped:Connect(function(dt)
			local tHrp = getHRPOfPlayer(findPlayerByName(bangTargetName))
			local hrp = getHRP()
			if tHrp and hrp then
				bangPhase += dt * 14
				local zOffset = 2.2 + math.sin(bangPhase) * 1.1
				hrp.CFrame = tHrp.CFrame * CFrame.new(0, 0, zOffset)
			end
		end)
	end
end)

addToggle(trollPage, "Fling", false, function(state)
	flingEnabled = state
	flingTargetName = selectedTargetName
	if flingConnection then flingConnection:Disconnect() flingConnection = nil end
	if flingEnabled then
		flingConnection = RunService.Heartbeat:Connect(function()
			local tHrp = getHRPOfPlayer(findPlayerByName(flingTargetName))
			local hrp = getHRP()
			if tHrp and hrp then
				hrp.CFrame = tHrp.CFrame * CFrame.new(0, 0, -1.5) * CFrame.Angles(0, math.rad(180), 0)
				hrp.AssemblyAngularVelocity = Vector3.new(0, 9999, 0)
				hrp.AssemblyLinearVelocity = (tHrp.Position - hrp.Position).Unit * 180 + Vector3.new(0, 90, 0)
			end
		end)
	end
end)

addButton(trollPage, "Push Target", function()
	local tHrp = getHRPOfPlayer(findPlayerByName(selectedTargetName))
	local hrp = getHRP()
	if tHrp and hrp then
		local dir = (tHrp.Position - hrp.Position)
		if dir.Magnitude < 0.1 then dir = hrp.CFrame.LookVector end
		hrp.CFrame = CFrame.lookAt(tHrp.Position - dir.Unit * 3, tHrp.Position)
		hrp.AssemblyLinearVelocity = dir.Unit * 140 + Vector3.new(0, 45, 0)
	end
end)

addButton(trollPage, "Side Knock", function()
	local tHrp = getHRPOfPlayer(findPlayerByName(selectedTargetName))
	local hrp = getHRP()
	if tHrp and hrp then
		local dir = (tHrp.Position - hrp.Position)
		if dir.Magnitude < 0.1 then dir = hrp.CFrame.LookVector end
		local sideDir = Vector3.new(-dir.Z, 0, dir.X)
		if sideDir.Magnitude < 0.01 then sideDir = Vector3.new(1, 0, 0) else sideDir = sideDir.Unit end
		hrp.CFrame = CFrame.lookAt(tHrp.Position - sideDir * 3, tHrp.Position)
		hrp.AssemblyLinearVelocity = sideDir * 165 + Vector3.new(0, 55, 0)
	end
end)

--==================================================
-- SETTINGS TAB
--==================================================
addSection(settingsPage, "INTERFACE SETTINGS")

addToggle(settingsPage, "Show welcome message", true, function(state)
	showWelcomeMsg = state
	welcome.Visible = state
end)

addToggle(settingsPage, "Interface animation", true, function(state)
	interfaceAnimation = state
end)

addButton(settingsPage, "Reset interface position", function()
	minimized = false
	minimize.Text = "-"
	sidebar.Visible = true
	content.Visible = true
	applyMainSize()
	toggle.Position = UDim2.new(0, 32, 0.3, 0)
	freezeMiniBtn.Position = UDim2.new(0, 32, 0.3, 68)
	fakeLagMiniBtn.Position = UDim2.new(0, 32, 0.3, 118)
	statusHud.Position = UDim2.new(1, -240, 0, 18)
end)

addButton(settingsPage, "Change accent color", function()
	local colors = {
		Color3.fromRGB(55, 125, 255),
		Color3.fromRGB(160, 90, 255),
		Color3.fromRGB(30, 190, 140),
		Color3.fromRGB(255, 130, 60)
	}
	local current = math.random(1, #colors)
	setAccentColor(colors[current])
end)

--==================================================
-- ABOUT TAB
--==================================================
addSection(aboutPage, "TDUONG HUB")

local aboutText = Instance.new("TextLabel")
aboutText.Size = UDim2.new(1, 0, 0, 125)
aboutText.BackgroundColor3 = PANEL
aboutText.Text = "TDUONG HUB V2.3\n\nFull Edition\n\nMerged V2.3 UI with all V2.2 features.\nHome, Player, Main, Teleport, Visual, Fun, Troll."
aboutText.TextColor3 = WHITE
aboutText.Font = Enum.Font.Gotham
aboutText.TextSize = 13
aboutText.TextWrapped = true
aboutText.Parent = aboutPage
corner(aboutText, 10)

--==================================================
-- REALTIME PLAYER LIST SYNC
--==================================================
refreshPlayerListUI = function()
	for _, sel in ipairs(selectors) do
		pcall(sel.rebuild)
	end
end

setTargetNameGlobal = function(name)
	selectedTargetName = name or ""
	headsitTargetName = selectedTargetName
	followTargetName = selectedTargetName
	orbitTargetName = selectedTargetName
	bangTargetName = selectedTargetName
	flingTargetName = selectedTargetName
	for _, sel in ipairs(selectors) do
		pcall(sel.setBoxSilent, selectedTargetName)
		pcall(sel.rebuild)
	end
end

Players.PlayerAdded:Connect(function()
	task.wait(0.15)
	refreshPlayerListUI()
end)

Players.PlayerRemoving:Connect(function(plr)
	if string.lower(selectedTargetName) == string.lower(plr.Name) then
		if spectateEnabled then pcall(stopSpectate) end
		if aimEnabled then pcall(stopAim) end
	end
	refreshPlayerListUI()
end)

pcall(refreshPlayerListUI)

--==================================================
-- OPEN / CLOSE, MINIMIZE, CHARACTER RESET & HUD LOOP
--==================================================
local function openHub()
	main.Visible = true
	applyMainSize()
end

local function closeHub()
	main.Visible = false
end

toggle.Activated:Connect(function()
	if main.Visible then
		closeHub()
	else
		openHub()
	end
end)

close.Activated:Connect(closeHub)

minimize.Activated:Connect(function()
	minimized = not minimized
	sidebar.Visible = not minimized
	content.Visible = not minimized
	minimize.Text = minimized and "+" or "-"
	applyMainSize()
end)

player.CharacterAdded:Connect(function()
	task.wait(0.25)
	pcall(applySpeed)
	pcall(applyJump)
	if flying then pcall(startFly) end
	if noclip then pcall(setNoclip, true) end
	if infiniteJump then pcall(setInfiniteJump, true) end
	if frozenEnabled then pcall(setFreezeState, true) end
	if fakeLagActive then pcall(setFakeLagActive, true) end
	if microHopEnabled then pcall(setMicroHop, true) end
	if wobbleEnabled then pcall(setWobble, true) end
	if fakeRagdollEnabled then pcall(setFakeRagdoll, true) end
	if bounceLoopEnabled then pcall(setBounceLoop, true) end
	if touchFlingEnabled then pcall(bindTouchFlingCharacter) end
	if spectateEnabled then pcall(startSpectate) end
	if freecamEnabled then pcall(startFreecam) end
	if thirdPersonEnabled then pcall(setThirdPerson, true) end
	if brightAmbientEnabled then pcall(setBrightAmbient, true) end
	if xrayEnabled then pcall(setXRay, true) end
end)

RunService.RenderStepped:Connect(function(dt)
	if statusHud.Visible then
		local fps = dt > 0 and math.floor(1 / dt + 0.5) or 60
		local ping = 0
		pcall(function()
			ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
		end)
		local hrp = getHRP()
		local posText = "0, 0, 0"
		if hrp then
			local p = hrp.Position
			posText = string.format("%d, %d, %d", math.floor(p.X), math.floor(p.Y), math.floor(p.Z))
		end
		statusBody.Text = string.format("FPS: %d | Ping: %dms\nPos: %s", fps, ping, posText)
	end
end)

activeTabName = "Home"
refreshTabsVisual()
main.Visible = true
applyMainSize()

print("[TDUONG HUB V2.3] Force-visible full edition loaded in:", tostring(guiParent))
