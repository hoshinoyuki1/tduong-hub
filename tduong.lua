--==================================================
-- TDUONG NEW MENU - FULL V2.1 (FLY GỐC + STABLE BASE)
--==================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local TeleportService = game:GetService("TeleportService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

pcall(function()
	for _, name in ipairs({ "TduongNewMenu", "TDUONG_HUB_V21_MONO", "tduong_fly_gui" }) do
		local old = playerGui:FindFirstChild(name)
		if old then old:Destroy() end
	end
	for _, wName in ipairs({ "TduongNewMenu_ESP", "TDUONG_V21_ESP_FOLDER" }) do
		if workspace:FindFirstChild(wName) then
			workspace[wName]:Destroy()
		end
	end
end)

local DEFAULT_POS = {
	hud = UDim2.new(1, -220, 0, 16),
	info = UDim2.new(0.5, -115, 0.1, 0),
	freeze = UDim2.new(0.03, 0, 0.46, 0),
	portal = UDim2.new(0.03, 0, 0.56, 0),
	freecamPad = UDim2.new(0.04, 0, 0.52, 0),
}

local gui = Instance.new("ScreenGui")
gui.Name = "TduongNewMenu"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 500
gui.Enabled = true
gui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainMenu"
mainFrame.Size = UDim2.new(0, 440, 0, 265)
mainFrame.Position = UDim2.new(0.5, -220, 0.5, -132)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
mainFrame.BackgroundTransparency = 0.15
mainFrame.BorderSizePixel = 0
mainFrame.Visible = true
mainFrame.ZIndex = 5
mainFrame.Parent = gui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(225, 228, 242)
stroke.Thickness = 1.5
stroke.Parent = mainFrame

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 34)
topBar.BackgroundColor3 = Color3.fromRGB(28, 31, 42)
topBar.BorderSizePixel = 0
topBar.ZIndex = 6
topBar.Parent = mainFrame
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "TDUONG NEW MENU • FULL V2.1"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 7
title.Parent = topBar

local hideBtn = Instance.new("TextButton")
hideBtn.Size = UDim2.new(0, 28, 0, 24)
hideBtn.Position = UDim2.new(1, -34, 0.5, -12)
hideBtn.BackgroundColor3 = Color3.fromRGB(170, 50, 65)
hideBtn.Text = "X"
hideBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
hideBtn.Font = Enum.Font.GothamBold
hideBtn.TextSize = 12
hideBtn.ZIndex = 8
hideBtn.Parent = topBar
Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 6)

local reopenBtn = Instance.new("TextButton")
reopenBtn.Size = UDim2.new(0, 76, 0, 32)
reopenBtn.Position = UDim2.new(0, 16, 0.25, 0)
reopenBtn.BackgroundColor3 = Color3.fromRGB(24, 27, 36)
reopenBtn.Text = "MỞ"
reopenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
reopenBtn.Font = Enum.Font.GothamBold
reopenBtn.TextSize = 11
reopenBtn.Visible = false
reopenBtn.ZIndex = 20
reopenBtn.Parent = gui
Instance.new("UICorner", reopenBtn).CornerRadius = UDim.new(0, 8)

-- HUD
local hudFrame = Instance.new("Frame")
hudFrame.Name = "MonoHUD"
hudFrame.Size = UDim2.new(0, 205, 0, 56)
hudFrame.Position = DEFAULT_POS.hud
hudFrame.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
hudFrame.BackgroundTransparency = 0.25
hudFrame.BorderSizePixel = 0
hudFrame.Visible = false
hudFrame.ZIndex = 18
hudFrame.Parent = gui
Instance.new("UICorner", hudFrame).CornerRadius = UDim.new(0, 9)

local hudLabel = Instance.new("TextLabel")
hudLabel.Size = UDim2.new(1, -12, 1, -8)
hudLabel.Position = UDim2.new(0, 6, 0, 4)
hudLabel.BackgroundTransparency = 1
hudLabel.Text = "FPS: 60 | Ping: 0ms\nTọa độ: 0, 0, 0"
hudLabel.TextColor3 = Color3.fromRGB(245, 246, 252)
hudLabel.Font = Enum.Font.GothamSemibold
hudLabel.TextSize = 11
hudLabel.TextXAlignment = Enum.TextXAlignment.Left
hudLabel.TextYAlignment = Enum.TextYAlignment.Top
hudLabel.ZIndex = 19
hudLabel.Parent = hudFrame

-- Check Info Card
local infoCardGui = Instance.new("Frame")
infoCardGui.Name = "CheckInfoCard"
infoCardGui.Size = UDim2.new(0, 230, 0, 96)
infoCardGui.Position = DEFAULT_POS.info
infoCardGui.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
infoCardGui.BackgroundTransparency = 0.15
infoCardGui.BorderSizePixel = 0
infoCardGui.Visible = false
infoCardGui.ZIndex = 25
infoCardGui.Parent = gui
Instance.new("UICorner", infoCardGui).CornerRadius = UDim.new(0, 10)

local infoText = Instance.new("TextLabel")
infoText.Size = UDim2.new(1, -14, 1, -10)
infoText.Position = UDim2.fromOffset(7, 5)
infoText.BackgroundTransparency = 1
infoText.Text = ""
infoText.TextColor3 = Color3.fromRGB(245, 246, 252)
infoText.Font = Enum.Font.GothamSemibold
infoText.TextSize = 10
infoText.TextXAlignment = Enum.TextXAlignment.Left
infoText.TextYAlignment = Enum.TextYAlignment.Top
infoText.TextWrapped = true
infoText.ZIndex = 26
infoText.Parent = infoCardGui

local hideInfoBtn = Instance.new("TextButton")
hideInfoBtn.Size = UDim2.new(0, 20, 0, 20)
hideInfoBtn.Position = UDim2.new(1, -24, 0, 4)
hideInfoBtn.BackgroundColor3 = Color3.fromRGB(170, 50, 65)
hideInfoBtn.Text = "X"
hideInfoBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
hideInfoBtn.Font = Enum.Font.GothamBold
hideInfoBtn.TextSize = 10
hideInfoBtn.ZIndex = 27
hideInfoBtn.Parent = infoCardGui
Instance.new("UICorner", hideInfoBtn).CornerRadius = UDim.new(0, 5)
hideInfoBtn.Activated:Connect(function() infoCardGui.Visible = false end)

-- Menu Freeze nhỏ
local freezeMiniFrame = Instance.new("Frame")
freezeMiniFrame.Name = "FreezeMiniMenu"
freezeMiniFrame.Size = UDim2.new(0, 148, 0, 58)
freezeMiniFrame.Position = DEFAULT_POS.freeze
freezeMiniFrame.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
freezeMiniFrame.BackgroundTransparency = 0.16
freezeMiniFrame.BorderSizePixel = 0
freezeMiniFrame.Visible = false
freezeMiniFrame.ZIndex = 22
freezeMiniFrame.Parent = gui
Instance.new("UICorner", freezeMiniFrame).CornerRadius = UDim.new(0, 10)

local freezeMiniTitle = Instance.new("TextLabel")
freezeMiniTitle.Size = UDim2.new(1, -10, 0, 18)
freezeMiniTitle.Position = UDim2.fromOffset(6, 3)
freezeMiniTitle.BackgroundTransparency = 1
freezeMiniTitle.Text = "FREEZE"
freezeMiniTitle.TextColor3 = Color3.fromRGB(235, 238, 250)
freezeMiniTitle.Font = Enum.Font.GothamBold
freezeMiniTitle.TextSize = 10
freezeMiniTitle.TextXAlignment = Enum.TextXAlignment.Left
freezeMiniTitle.ZIndex = 23
freezeMiniTitle.Parent = freezeMiniFrame

local freezeToggleBtn = Instance.new("TextButton")
freezeToggleBtn.Size = UDim2.new(1, -12, 0, 28)
freezeToggleBtn.Position = UDim2.new(0, 6, 1, -33)
freezeToggleBtn.BackgroundColor3 = Color3.fromRGB(48, 52, 68)
freezeToggleBtn.Text = "Đóng băng: TẮT"
freezeToggleBtn.TextColor3 = Color3.fromRGB(245, 246, 252)
freezeToggleBtn.Font = Enum.Font.GothamBold
freezeToggleBtn.TextSize = 10
freezeToggleBtn.ZIndex = 23
freezeToggleBtn.Parent = freezeMiniFrame
Instance.new("UICorner", freezeToggleBtn).CornerRadius = UDim.new(0, 7)

-- Menu Tạo cổng A-J
local portalMenuFrame = Instance.new("Frame")
portalMenuFrame.Name = "PortalMiniMenu"
portalMenuFrame.Size = UDim2.new(0, 214, 0, 178)
portalMenuFrame.Position = DEFAULT_POS.portal
portalMenuFrame.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
portalMenuFrame.BackgroundTransparency = 0.16
portalMenuFrame.BorderSizePixel = 0
portalMenuFrame.ClipsDescendants = true
portalMenuFrame.Visible = false
portalMenuFrame.ZIndex = 22
portalMenuFrame.Parent = gui
Instance.new("UICorner", portalMenuFrame).CornerRadius = UDim.new(0, 10)

local portalTitle = Instance.new("TextLabel")
portalTitle.Size = UDim2.new(1, -12, 0, 18)
portalTitle.Position = UDim2.fromOffset(6, 4)
portalTitle.BackgroundTransparency = 1
portalTitle.Text = "CỔNG TP (0/10)"
portalTitle.TextColor3 = Color3.fromRGB(245, 246, 252)
portalTitle.Font = Enum.Font.GothamBold
portalTitle.TextSize = 10
portalTitle.TextXAlignment = Enum.TextXAlignment.Left
portalTitle.ZIndex = 23
portalTitle.Parent = portalMenuFrame

local createPortalBtn = Instance.new("TextButton")
createPortalBtn.Size = UDim2.new(0.56, -6, 0, 26)
createPortalBtn.Position = UDim2.new(0, 6, 0, 24)
createPortalBtn.BackgroundColor3 = Color3.fromRGB(44, 48, 66)
createPortalBtn.Text = "Tạo cổng"
createPortalBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
createPortalBtn.Font = Enum.Font.GothamBold
createPortalBtn.TextSize = 10
createPortalBtn.ZIndex = 23
createPortalBtn.Parent = portalMenuFrame
Instance.new("UICorner", createPortalBtn).CornerRadius = UDim.new(0, 6)

local clearAllPortalBtn = Instance.new("TextButton")
clearAllPortalBtn.Size = UDim2.new(0.44, -6, 0, 26)
clearAllPortalBtn.Position = UDim2.new(0.56, 0, 0, 24)
clearAllPortalBtn.BackgroundColor3 = Color3.fromRGB(145, 45, 58)
clearAllPortalBtn.Text = "Xóa"
clearAllPortalBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
clearAllPortalBtn.Font = Enum.Font.GothamBold
clearAllPortalBtn.TextSize = 10
clearAllPortalBtn.ZIndex = 23
clearAllPortalBtn.Parent = portalMenuFrame
Instance.new("UICorner", clearAllPortalBtn).CornerRadius = UDim.new(0, 6)

local portalListScroll = Instance.new("ScrollingFrame")
portalListScroll.Size = UDim2.new(1, -12, 1, -58)
portalListScroll.Position = UDim2.new(0, 6, 0, 54)
portalListScroll.BackgroundColor3 = Color3.fromRGB(22, 24, 33)
portalListScroll.BackgroundTransparency = 0.35
portalListScroll.BorderSizePixel = 0
portalListScroll.ScrollBarThickness = 2
portalListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
portalListScroll.CanvasSize = UDim2.new()
portalListScroll.ZIndex = 23
portalListScroll.Parent = portalMenuFrame
Instance.new("UICorner", portalListScroll).CornerRadius = UDim.new(0, 7)
Instance.new("UIListLayout", portalListScroll).Padding = UDim.new(0, 4)

-- Freecam Pad cho Android
local freecamPadFrame = Instance.new("Frame")
freecamPadFrame.Name = "AndroidFreecamPad"
freecamPadFrame.Size = UDim2.new(0, 174, 0, 134)
freecamPadFrame.Position = DEFAULT_POS.freecamPad
freecamPadFrame.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
freecamPadFrame.BackgroundTransparency = 0.18
freecamPadFrame.BorderSizePixel = 0
freecamPadFrame.Visible = false
freecamPadFrame.ZIndex = 23
freecamPadFrame.Parent = gui
Instance.new("UICorner", freecamPadFrame).CornerRadius = UDim.new(0, 10)

local fcPadTitle = Instance.new("TextLabel")
fcPadTitle.Size = UDim2.new(1, -10, 0, 16)
fcPadTitle.Position = UDim2.fromOffset(6, 3)
fcPadTitle.BackgroundTransparency = 1
fcPadTitle.Text = "FREECAM PAD"
fcPadTitle.TextColor3 = Color3.fromRGB(240, 242, 250)
fcPadTitle.Font = Enum.Font.GothamBold
fcPadTitle.TextSize = 9
fcPadTitle.TextXAlignment = Enum.TextXAlignment.Left
fcPadTitle.ZIndex = 24
fcPadTitle.Parent = freecamPadFrame

local padDirState = { fwd = false, back = false, left = false, right = false, up = false, down = false }

local function makePadBtn(txt, pos, sz, keyName)
	local b = Instance.new("TextButton", freecamPadFrame)
	b.Size = sz
	b.Position = pos
	b.BackgroundColor3 = Color3.fromRGB(40, 44, 60)
	b.Text = txt
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.ZIndex = 24
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

	b.MouseButton1Down:Connect(function()
		padDirState[keyName] = true
		b.BackgroundColor3 = Color3.fromRGB(225, 228, 240)
		b.TextColor3 = Color3.fromRGB(16, 18, 24)
	end)
	b.MouseButton1Up:Connect(function()
		padDirState[keyName] = false
		b.BackgroundColor3 = Color3.fromRGB(40, 44, 60)
		b.TextColor3 = Color3.fromRGB(255, 255, 255)
	end)
	b.MouseLeave:Connect(function()
		padDirState[keyName] = false
		b.BackgroundColor3 = Color3.fromRGB(40, 44, 60)
		b.TextColor3 = Color3.fromRGB(255, 255, 255)
	end)
end

makePadBtn("▲ W", UDim2.new(0, 42, 0, 22), UDim2.new(0, 38, 0, 30), "fwd")
makePadBtn("▼ S", UDim2.new(0, 42, 0, 90), UDim2.new(0, 38, 0, 30), "back")
makePadBtn("◀ A", UDim2.new(0, 4, 0, 56), UDim2.new(0, 36, 0, 30), "left")
makePadBtn("▶ D", UDim2.new(0, 82, 0, 56), UDim2.new(0, 36, 0, 30), "right")
makePadBtn("UP", UDim2.new(0, 124, 0, 34), UDim2.new(0, 44, 0, 36), "up")
makePadBtn("DN", UDim2.new(0, 124, 0, 76), UDim2.new(0, 44, 0, 36), "down")

local function setMiniMenuVisible(frame, defaultPos, isOn)
	if not frame then return end
	if isOn and defaultPos then frame.Position = defaultPos end
	frame.Visible = isOn
end

local tabScroll = Instance.new("ScrollingFrame")
tabScroll.Size = UDim2.new(0, 112, 1, -46)
tabScroll.Position = UDim2.new(0, 8, 0, 40)
tabScroll.BackgroundColor3 = Color3.fromRGB(24, 27, 36)
tabScroll.BackgroundTransparency = 0.25
tabScroll.BorderSizePixel = 0
tabScroll.ScrollBarThickness = 2
tabScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
tabScroll.CanvasSize = UDim2.new()
tabScroll.ZIndex = 6
tabScroll.Parent = mainFrame
Instance.new("UICorner", tabScroll).CornerRadius = UDim.new(0, 8)
Instance.new("UIListLayout", tabScroll).Padding = UDim.new(0, 6)

local tabPad = Instance.new("UIPadding")
tabPad.PaddingTop = UDim.new(0, 6)
tabPad.PaddingLeft = UDim.new(0, 6)
tabPad.PaddingRight = UDim.new(0, 6)
tabPad.Parent = tabScroll

local contentScroll = Instance.new("ScrollingFrame")
contentScroll.Size = UDim2.new(1, -132, 1, -46)
contentScroll.Position = UDim2.new(0, 126, 0, 40)
contentScroll.BackgroundTransparency = 1
contentScroll.BorderSizePixel = 0
contentScroll.ScrollBarThickness = 3
contentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
contentScroll.CanvasSize = UDim2.new()
contentScroll.ZIndex = 6
contentScroll.Parent = mainFrame

local pages, tabBtns = {}, {}

local function selectTab(name)
	for k, page in pairs(pages) do page.Visible = (k == name) end
	for k, btn in pairs(tabBtns) do
		local active = (k == name)
		btn.BackgroundColor3 = active and Color3.fromRGB(85, 92, 118) or Color3.fromRGB(36, 40, 54)
		btn.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(185, 190, 210)
	end
end

local function createTabPage(name)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 28)
	btn.BackgroundColor3 = Color3.fromRGB(36, 40, 54)
	btn.Text = name
	btn.TextColor3 = Color3.fromRGB(185, 190, 210)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 11
	btn.ZIndex = 7
	btn.Parent = tabScroll
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

	local page = Instance.new("Frame")
	page.Size = UDim2.new(1, 0, 0, 0)
	page.AutomaticSize = Enum.AutomaticSize.Y
	page.BackgroundTransparency = 1
	page.Visible = false
	page.ZIndex = 6
	page.Parent = contentScroll
	Instance.new("UIListLayout", page).Padding = UDim.new(0, 6)

	btn.Activated:Connect(function() selectTab(name) end)
	pages[name] = page
	tabBtns[name] = btn
	return page
end

local function addActionBtn(parent, txt, cb)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 30)
	b.BackgroundColor3 = Color3.fromRGB(45, 50, 68)
	b.Text = txt
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.Font = Enum.Font.GothamSemibold
	b.TextSize = 11
	b.ZIndex = 8
	b.Parent = parent
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	b.Activated:Connect(function()
		if cb then pcall(cb, b) end
	end)
	return b
end

local function addStepRow(parent, labelTxt, defVal, minVal, maxVal, stepVal, onChanged)
	local cur = math.clamp(defVal, minVal, maxVal)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 30)
	row.BackgroundColor3 = Color3.fromRGB(34, 37, 50)
	row.BorderSizePixel = 0
	row.ZIndex = 7
	row.Parent = parent
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

	local minus = Instance.new("TextButton")
	minus.Size = UDim2.new(0, 30, 1, -6)
	minus.Position = UDim2.fromOffset(3, 3)
	minus.BackgroundColor3 = Color3.fromRGB(52, 57, 76)
	minus.Text = "-"
	minus.TextColor3 = Color3.fromRGB(255, 255, 255)
	minus.Font = Enum.Font.GothamBold
	minus.TextSize = 14
	minus.ZIndex = 8
	minus.Parent = row
	Instance.new("UICorner", minus).CornerRadius = UDim.new(0, 5)

	local plus = Instance.new("TextButton")
	plus.Size = UDim2.new(0, 30, 1, -6)
	plus.Position = UDim2.new(1, -33, 0, 3)
	plus.BackgroundColor3 = Color3.fromRGB(52, 57, 76)
	plus.Text = "+"
	plus.TextColor3 = Color3.fromRGB(255, 255, 255)
	plus.Font = Enum.Font.GothamBold
	plus.TextSize = 14
	plus.ZIndex = 8
	plus.Parent = row
	Instance.new("UICorner", plus).CornerRadius = UDim.new(0, 5)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -72, 1, 0)
	lbl.Position = UDim2.fromOffset(36, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelTxt .. ": " .. tostring(cur)
	lbl.TextColor3 = Color3.fromRGB(245, 246, 252)
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 11
	lbl.ZIndex = 8
	lbl.Parent = row

	local function applyValue(v)
		cur = math.clamp(v, minVal, maxVal)
		lbl.Text = labelTxt .. ": " .. tostring(cur)
		if onChanged then pcall(onChanged, cur) end
	end

	minus.Activated:Connect(function() applyValue(cur - stepVal) end)
	plus.Activated:Connect(function() applyValue(cur + stepVal) end)
end

local pageMain = createTabPage("Chính")
local pageTp = createTabPage("Dịch chuyển")
local pagePlayer = createTabPage("Người chơi")
local pageVis = createTabPage("Hiển thị")
local pageEmote = createTabPage("Biểu cảm")
local pageTroll = createTabPage("Trêu chọc")

local walkSpeed, jumpPower, fovVal, spinSpeed = 16, 50, 70, 12
local frozen, sitting, layDownOn, noclipOn, infJumpOn, lockFovOn = false, false, false, false, false, false
local espOn, nameEspOn, freecamOn, fullbrightOn, noFogOn, xrayOn, noFxOn = false, false, false, false, false, false, false
local headsitOn, specOn, fakeLagOn, clickToolOn, checkToolOn, emoteLoaded, flySpawned = false, false, false, false, false, false, false
local noclipConn, jumpConn, fovConn, espConn, freecamConn, headsitConn, specConn, noFogConn, spinConn, checkTouchConn, fakeLagThread
local oldLight, oldFog, xrayBackup, fxBackup = nil, nil, {}, {}
local lastPos, savedSpot = nil, nil
local targetName = ""
local targetBoxRef = nil
local fcPos, fcYaw, fcPitch = Vector3.zero, 0, 0
local lastClickTpTime = 0

local portalLetters = { "A", "B", "C", "D", "E", "F", "G", "H", "I", "J" }
local portals = {}
local portalCooldown = 0

local function getChar() return player.Character end
local function getHRP()
	local c = getChar()
	return c and c:FindFirstChild("HumanoidRootPart")
end
local function getHum()
	local c = getChar()
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function tpTo(cf)
	local hrp = getHRP()
	if hrp and cf then
		lastPos = hrp.CFrame
		hrp.CFrame = cf
	end
end

local freezeBtnRef = nil
local function syncFreezeBtn()
	if freezeBtnRef then
		freezeBtnRef.Text = frozen and "Đóng băng: BẬT" or "Đóng băng: TẮT"
	end
	freezeToggleBtn.Text = frozen and "Đóng băng: BẬT" or "Đóng băng: TẮT"
	freezeToggleBtn.BackgroundColor3 = frozen and Color3.fromRGB(225, 228, 240) or Color3.fromRGB(48, 52, 68)
	freezeToggleBtn.TextColor3 = frozen and Color3.fromRGB(16, 18, 24) or Color3.fromRGB(245, 246, 252)
end

local function setFrozen(on)
	frozen = on and true or false
	local hrp = getHRP()
	if hrp then pcall(function() hrp.Anchored = frozen end) end
	syncFreezeBtn()
end

freezeToggleBtn.Activated:Connect(function() setFrozen(not frozen) end)

-- tduong fly (bay gốc)
local function openTduongFly()
	if flySpawned and playerGui:FindFirstChild("tduong_fly_gui") then
		playerGui.tduong_fly_gui.Enabled = true
		local f = playerGui.tduong_fly_gui:FindFirstChild("Frame")
		if f then f.Visible = true end
		return
	end
	flySpawned = true

	local main = Instance.new("ScreenGui")
	main.Name = "tduong_fly_gui"
	main.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	main.ResetOnSpawn = false
	main.Parent = playerGui

	local Frame = Instance.new("Frame")
	Frame.Name = "Frame"
	Frame.Parent = main
	Frame.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
	Frame.BackgroundTransparency = 0.18
	Frame.BorderSizePixel = 0
	Frame.Position = UDim2.new(0.100320168, 0, 0.379746825, 0)
	Frame.Size = UDim2.new(0, 190, 0, 57)
	Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 8)

	local fStroke = Instance.new("UIStroke")
	fStroke.Thickness = 1.4
	fStroke.Color = Color3.fromRGB(225, 228, 242)
	fStroke.Parent = Frame

	local function styleBox(obj, bg, fg, r)
		obj.BackgroundColor3 = bg
		obj.TextColor3 = fg
		obj.BorderSizePixel = 0
		obj.Font = Enum.Font.GothamBold
		Instance.new("UICorner", obj).CornerRadius = UDim.new(0, r or 5)
	end

	local up = Instance.new("TextButton", Frame)
	up.Name = "up"
	up.Size = UDim2.new(0, 44, 0, 26)
	up.Position = UDim2.new(0, 2, 0, 2)
	up.Text = "UP"
	up.TextSize = 11
	styleBox(up, Color3.fromRGB(38, 42, 56), Color3.fromRGB(245, 246, 252), 5)

	local down = Instance.new("TextButton", Frame)
	down.Name = "down"
	down.Size = UDim2.new(0, 44, 0, 26)
	down.Position = UDim2.new(0, 2, 0, 29)
	down.Text = "DOWN"
	down.TextSize = 10
	styleBox(down, Color3.fromRGB(32, 35, 48), Color3.fromRGB(215, 220, 238), 5)

	local plus = Instance.new("TextButton", Frame)
	plus.Name = "plus"
	plus.Size = UDim2.new(0, 38, 0, 26)
	plus.Position = UDim2.new(0, 49, 0, 2)
	plus.Text = "+"
	plus.TextSize = 14
	styleBox(plus, Color3.fromRGB(44, 48, 66), Color3.fromRGB(255, 255, 255), 5)

	local mine = Instance.new("TextButton", Frame)
	mine.Name = "mine"
	mine.Size = UDim2.new(0, 38, 0, 26)
	mine.Position = UDim2.new(0, 49, 0, 29)
	mine.Text = "-"
	mine.TextSize = 15
	styleBox(mine, Color3.fromRGB(44, 48, 66), Color3.fromRGB(255, 255, 255), 5)

	local TextLabel = Instance.new("TextLabel", Frame)
	TextLabel.Size = UDim2.new(0, 99, 0, 26)
	TextLabel.Position = UDim2.new(0, 89, 0, 2)
	TextLabel.Text = "tduong fly"
	TextLabel.TextSize = 11
	styleBox(TextLabel, Color3.fromRGB(24, 26, 36), Color3.fromRGB(240, 242, 252), 5)

	local speed = Instance.new("TextLabel", Frame)
	speed.Name = "speed"
	speed.Size = UDim2.new(0, 42, 0, 26)
	speed.Position = UDim2.new(0, 89, 0, 29)
	speed.Text = "1"
	speed.TextSize = 12
	styleBox(speed, Color3.fromRGB(28, 31, 42), Color3.fromRGB(225, 228, 242), 5)

	local onof = Instance.new("TextButton", Frame)
	onof.Name = "onof"
	onof.Size = UDim2.new(0, 54, 0, 26)
	onof.Position = UDim2.new(0, 134, 0, 29)
	onof.Text = "fly"
	onof.TextSize = 11
	styleBox(onof, Color3.fromRGB(225, 228, 240), Color3.fromRGB(16, 18, 24), 5)

	local closebutton = Instance.new("TextButton", Frame)
	closebutton.Name = "Close"
	closebutton.Size = UDim2.new(0, 28, 0, 22)
	closebutton.Position = UDim2.new(0, 0, 0, -25)
	closebutton.Text = "X"
	closebutton.TextSize = 12
	styleBox(closebutton, Color3.fromRGB(170, 50, 65), Color3.fromRGB(255, 255, 255), 5)

	local mini = Instance.new("TextButton", Frame)
	mini.Name = "minimize"
	mini.Size = UDim2.new(0, 28, 0, 22)
	mini.Position = UDim2.new(0, 31, 0, -25)
	mini.Text = "-"
	mini.TextSize = 14
	styleBox(mini, Color3.fromRGB(36, 40, 54), Color3.fromRGB(240, 242, 250), 5)

	local mini2 = Instance.new("TextButton", Frame)
	mini2.Name = "minimize2"
	mini2.Size = UDim2.new(0, 28, 0, 22)
	mini2.Position = UDim2.new(0, 31, 0, -25)
	mini2.Text = "+"
	mini2.TextSize = 14
	mini2.Visible = false
	styleBox(mini2, Color3.fromRGB(36, 40, 54), Color3.fromRGB(240, 242, 250), 5)

	local speeds = 1
	local speaker = Players.LocalPlayer
	local nowe = false
	local tpwalking = false

	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "tduong fly";
			Text = "Bay như cũ đã sẵn sàng";
			Icon = "rbxthumb://type=Asset&id=5107182114&w=150&h=150"
		})
	end)

	Frame.Active = true
	Frame.Draggable = true

	local function startTpWalk()
		tpwalking = false
		task.wait()
		tpwalking = true
		for _ = 1, speeds do
			task.spawn(function()
				local hb = RunService.Heartbeat
				local chr = speaker.Character
				local hum = chr and chr:FindFirstChildWhichIsA("Humanoid")
				while tpwalking and hb:Wait() and chr and hum and hum.Parent do
					if hum.MoveDirection.Magnitude > 0 then
						chr:TranslateBy(hum.MoveDirection)
					end
				end
			end)
		end
	end

	local function setHumanoidStates(hum, enabled)
		if not hum or not hum:IsA("Humanoid") then return end
		local states = {
			Enum.HumanoidStateType.Climbing,
			Enum.HumanoidStateType.FallingDown,
			Enum.HumanoidStateType.Flying,
			Enum.HumanoidStateType.Freefall,
			Enum.HumanoidStateType.GettingUp,
			Enum.HumanoidStateType.Jumping,
			Enum.HumanoidStateType.Landed,
			Enum.HumanoidStateType.Physics,
			Enum.HumanoidStateType.PlatformStanding,
			Enum.HumanoidStateType.Ragdoll,
			Enum.HumanoidStateType.Running,
			Enum.HumanoidStateType.RunningNoPhysics,
			Enum.HumanoidStateType.Seated,
			Enum.HumanoidStateType.StrafingNoPhysics,
			Enum.HumanoidStateType.Swimming,
		}
		for _, st in ipairs(states) do
			hum:SetStateEnabled(st, enabled)
		end
		hum:ChangeState(enabled and Enum.HumanoidStateType.RunningNoPhysics or Enum.HumanoidStateType.Swimming)
	end

	onof.MouseButton1Down:Connect(function()
		if nowe == true then
			nowe = false
			tpwalking = false
			onof.Text = "fly"
			onof.BackgroundColor3 = Color3.fromRGB(225, 228, 240)
			onof.TextColor3 = Color3.fromRGB(16, 18, 24)
			local h = speaker.Character and speaker.Character:FindFirstChildOfClass("Humanoid")
			setHumanoidStates(h, true)
		else
			nowe = true
			onof.Text = "ON"
			onof.BackgroundColor3 = Color3.fromRGB(90, 98, 128)
			onof.TextColor3 = Color3.fromRGB(255, 255, 255)
			startTpWalk()
			if speaker.Character and speaker.Character:FindFirstChild("Animate") then
				speaker.Character.Animate.Disabled = true
			end
			local Char = speaker.Character
			local Hum = Char and (Char:FindFirstChildOfClass("Humanoid") or Char:FindFirstChildOfClass("AnimationController"))
			if Hum then
				for _, v in next, Hum:GetPlayingAnimationTracks() do
					v:AdjustSpeed(0)
				end
			end
			setHumanoidStates(Hum, false)
		end

		local curChar = speaker.Character
		local curHum = curChar and curChar:FindFirstChildOfClass("Humanoid")
		if not curChar or not curHum then return end

		local part = (curHum.RigType == Enum.HumanoidRigType.R6) and curChar:FindFirstChild("Torso") or curChar:FindFirstChild("UpperTorso")
		if not part then return end

		local ctrl = { f = 0, b = 0, l = 0, r = 0 }
		local lastctrl = { f = 0, b = 0, l = 0, r = 0 }
		local maxspeed = 50
		local spd = 0

		local bg = Instance.new("BodyGyro", part)
		bg.P = 9e4
		bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
		bg.cframe = part.CFrame

		local bv = Instance.new("BodyVelocity", part)
		bv.velocity = Vector3.new(0, 0.1, 0)
		bv.maxForce = Vector3.new(9e9, 9e9, 9e9)

		if nowe == true then
			curHum.PlatformStand = true
		end

		local isR6 = (curHum.RigType == Enum.HumanoidRigType.R6)
		while nowe == true or curHum.Health == 0 do
			if isR6 then
				RunService.RenderStepped:Wait()
			else
				task.wait()
			end
			if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
				spd = spd + .5 + (spd / maxspeed)
				if spd > maxspeed then spd = maxspeed end
			elseif not (ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0) and spd ~= 0 then
				spd = spd - 1
				if spd < 0 then spd = 0 end
			end
			local cam = workspace.CurrentCamera
			if (ctrl.l + ctrl.r) ~= 0 or (ctrl.f + ctrl.b) ~= 0 then
				bv.velocity = ((cam.CoordinateFrame.lookVector * (ctrl.f + ctrl.b)) + ((cam.CoordinateFrame * CFrame.new(ctrl.l + ctrl.r, (ctrl.f + ctrl.b) * .2, 0).p) - cam.CoordinateFrame.p)) * spd
				lastctrl = { f = ctrl.f, b = ctrl.b, l = ctrl.l, r = ctrl.r }
			elseif (ctrl.l + ctrl.r) == 0 and (ctrl.f + ctrl.b) == 0 and spd ~= 0 then
				bv.velocity = ((cam.CoordinateFrame.lookVector * (lastctrl.f + lastctrl.b)) + ((cam.CoordinateFrame * CFrame.new(lastctrl.l + lastctrl.r, (lastctrl.f + lastctrl.b) * .2, 0).p) - cam.CoordinateFrame.p)) * spd
			else
				bv.velocity = Vector3.new(0, 0, 0)
			end
			bg.cframe = cam.CoordinateFrame * CFrame.Angles(-math.rad((ctrl.f + ctrl.b) * 50 * spd / maxspeed), 0, 0)
		end

		bg:Destroy()
		bv:Destroy()
		curHum.PlatformStand = false
		if curChar:FindFirstChild("Animate") then curChar.Animate.Disabled = false end
		tpwalking = false
	end

	local tis
	up.MouseButton1Down:Connect(function()
		tis = up.MouseEnter:Connect(function()
			while tis do
				task.wait()
				local hrp = speaker.Character and speaker.Character:FindFirstChild("HumanoidRootPart")
				if hrp then hrp.CFrame = hrp.CFrame * CFrame.new(0, 1, 0) end
			end
		end)
	end)
	up.MouseLeave:Connect(function()
		if tis then tis:Disconnect() tis = nil end
	end)

	local dis
	down.MouseButton1Down:Connect(function()
		dis = down.MouseEnter:Connect(function()
			while dis do
				task.wait()
				local hrp = speaker.Character and speaker.Character:FindFirstChild("HumanoidRootPart")
				if hrp then hrp.CFrame = hrp.CFrame * CFrame.new(0, -1, 0) end
			end
		end)
	end)
	down.MouseLeave:Connect(function()
		if dis then dis:Disconnect() dis = nil end
	end)

	speaker.CharacterAdded:Connect(function(char)
		task.wait(0.7)
		local h = char:FindFirstChildOfClass("Humanoid")
		if h then h.PlatformStand = false end
		if char:FindFirstChild("Animate") then char.Animate.Disabled = false end
	end)

	plus.MouseButton1Down:Connect(function()
		speeds = speeds + 1
		speed.Text = tostring(speeds)
		if nowe == true then startTpWalk() end
	end)

	mine.MouseButton1Down:Connect(function()
		if speeds == 1 then
			speed.Text = "min 1"
			task.wait(1)
			speed.Text = tostring(speeds)
		else
			speeds = speeds - 1
			speed.Text = tostring(speeds)
			if nowe == true then startTpWalk() end
		end
	end)

	closebutton.MouseButton1Click:Connect(function()
		nowe = false
		tpwalking = false
		main:Destroy()
		flySpawned = false
	end)

	mini.MouseButton1Click:Connect(function()
		up.Visible = false
		down.Visible = false
		onof.Visible = false
		plus.Visible = false
		speed.Visible = false
		mine.Visible = false
		TextLabel.Visible = false
		mini.Visible = false
		mini2.Visible = true
		Frame.BackgroundTransparency = 1
		fStroke.Enabled = false
	end)

	mini2.MouseButton1Click:Connect(function()
		up.Visible = true
		down.Visible = true
		onof.Visible = true
		plus.Visible = true
		speed.Visible = true
		mine.Visible = true
		TextLabel.Visible = true
		mini.Visible = true
		mini2.Visible = false
		Frame.BackgroundTransparency = 0.18
		fStroke.Enabled = true
	end)
end

-- Tab Chính
addStepRow(pageMain, "Tốc độ chạy", walkSpeed, 8, 160, 4, function(v)
	walkSpeed = v
	local h = getHum()
	if h then h.WalkSpeed = walkSpeed end
end)

addStepRow(pageMain, "Lực nhảy", jumpPower, 20, 250, 10, function(v)
	jumpPower = v
	local h = getHum()
	if h then
		h.UseJumpPower = true
		h.JumpPower = jumpPower
	end
end)

freezeBtnRef = addActionBtn(pageMain, "Đóng băng: TẮT", function()
	setFrozen(not frozen)
end)

local sitBtnRef = nil
sitBtnRef = addActionBtn(pageMain, "Ngồi: TẮT", function(btn)
	sitting = not sitting
	local h = getHum()
	if h then h.Sit = sitting end
	btn.Text = sitting and "Ngồi: BẬT" or "Ngồi: TẮT"
end)

addActionBtn(pageMain, "Đi xuyên tường: TẮT", function(btn)
	noclipOn = not noclipOn
	if noclipConn then noclipConn:Disconnect() noclipConn = nil end
	if noclipOn then
		noclipConn = RunService.Stepped:Connect(function()
			local c = getChar()
			if not c then return end
			for _, p in ipairs(c:GetDescendants()) do
				if p:IsA("BasePart") then p.CanCollide = false end
			end
		end)
	end
	btn.Text = noclipOn and "Đi xuyên tường: BẬT" or "Đi xuyên tường: TẮT"
end)

addActionBtn(pageMain, "Nhảy vô hạn: TẮT", function(btn)
	infJumpOn = not infJumpOn
	if jumpConn then jumpConn:Disconnect() jumpConn = nil end
	if infJumpOn then
		jumpConn = UIS.JumpRequest:Connect(function()
			local h = getHum()
			if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
		end)
	end
	btn.Text = infJumpOn and "Nhảy vô hạn: BẬT" or "Nhảy vô hạn: TẮT"
end)

addActionBtn(pageMain, "Hồi sinh nhân vật", function()
	local h = getHum()
	if h then h.Health = 0 end
end)

addActionBtn(pageMain, "Vào lại máy chủ", function()
	TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
end)

addActionBtn(pageMain, "Đặt lại chỉ số", function()
	walkSpeed, jumpPower, fovVal = 16, 50, 70
	frozen, sitting, layDownOn = false, false, false
	syncFreezeBtn()
	if sitBtnRef then sitBtnRef.Text = "Ngồi: TẮT" end
	local h = getHum()
	local hrp = getHRP()
	if h then
		h.WalkSpeed = 16
		h.UseJumpPower = true
		h.JumpPower = 50
		h.Sit = false
		h.PlatformStand = false
	end
	if hrp then hrp.Anchored = false end
	if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = 70 end
end)

addActionBtn(pageMain, "Fly (Mở tduong fly)", openTduongFly)

addActionBtn(pageMain, "Nằm xuống: TẮT", function(btn)
	layDownOn = not layDownOn
	local hrp = getHRP()
	local h = getHum()
	if h then h.PlatformStand = layDownOn end
	if hrp and layDownOn then
		hrp.CFrame = hrp.CFrame * CFrame.Angles(math.rad(-90), 0, 0)
	elseif hrp and not layDownOn then
		hrp.CFrame = CFrame.new(hrp.Position + Vector3.new(0, 2, 0))
	end
	btn.Text = layDownOn and "Nằm xuống: BẬT" or "Nằm xuống: TẮT"
end)

addActionBtn(pageMain, "Menu Freeze nhỏ: TẮT", function(btn)
	local nextOn = not freezeMiniFrame.Visible
	setMiniMenuVisible(freezeMiniFrame, DEFAULT_POS.freeze, nextOn)
	btn.Text = nextOn and "Menu Freeze nhỏ: BẬT" or "Menu Freeze nhỏ: TẮT"
end)

-- Tab Dịch chuyển
addActionBtn(pageTp, "Về điểm hồi sinh (Spawn)", function()
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("SpawnLocation") then
			tpTo(obj.CFrame + Vector3.new(0, 3, 0))
			return
		end
	end
	tpTo(CFrame.new(0, 12, 0))
end)

addActionBtn(pageTp, "Lưu vị trí hiện tại", function(btn)
	local hrp = getHRP()
	if hrp then
		savedSpot = hrp.CFrame
		btn.Text = "Đã lưu vị trí"
	end
end)

addActionBtn(pageTp, "Dịch chuyển điểm đã lưu", function()
	if savedSpot then tpTo(savedSpot) end
end)

addActionBtn(pageTp, "Quay lại vị trí cũ", function()
	if lastPos then tpTo(lastPos) end
end)

addActionBtn(pageTp, "Sao chép tọa độ hiện tại", function(btn)
	local hrp = getHRP()
	if not hrp then return end
	local p = hrp.Position
	local txt = string.format("%d, %d, %d", math.floor(p.X), math.floor(p.Y), math.floor(p.Z))
	local clipFn = setclipboard or toclipboard or (syn and syn.set_clipboard)
	if clipFn then
		pcall(clipFn, txt)
		btn.Text = "Đã chép: " .. txt
	else
		btn.Text = "Tọa độ: " .. txt
	end
end)

local function removeToolByName(toolName)
	local bp = player:FindFirstChildOfClass("Backpack")
	for _, container in ipairs({ bp, getChar() }) do
		if container then
			for _, item in ipairs(container:GetChildren()) do
				if item:IsA("Tool") and item.Name == toolName then
					pcall(function() item:Destroy() end)
				end
			end
		end
	end
end

local function raycastScreen(screenPos)
	local cam = workspace.CurrentCamera
	if not cam then return nil end
	local ray = cam:ViewportPointToRay(screenPos.X, screenPos.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	if getChar() then table.insert(ignore, getChar()) end
	for _, item in ipairs(portals) do
		if item.part then table.insert(ignore, item.part) end
	end
	params.FilterDescendantsInstances = ignore
	return workspace:Raycast(ray.Origin, ray.Direction * 1200, params)
end

addActionBtn(pageTp, "Click TP (Vật phẩm): TẮT", function(btn)
	clickToolOn = not clickToolOn
	removeToolByName("Click TP")
	if clickToolOn then
		local bp = player:FindFirstChildOfClass("Backpack")
		if bp then
			local tool = Instance.new("Tool")
			tool.Name = "Click TP"
			tool.RequiresHandle = false
			tool.Parent = bp
			tool.Activated:Connect(function()
				if not clickToolOn or os.clock() - lastClickTpTime < 0.22 then return end
				lastClickTpTime = os.clock()
				local res = raycastScreen(UIS:GetMouseLocation())
				if res then
					tpTo(CFrame.new(res.Position + Vector3.new(0, 3, 0)))
				end
			end)
		end
	end
	btn.Text = clickToolOn and "Click TP (Vật phẩm): BẬT" or "Click TP (Vật phẩm): TẮT"
end)

local function rebuildPortals()
	for _, ch in ipairs(portalListScroll:GetChildren()) do
		if ch:IsA("Frame") then ch:Destroy() end
	end
	portalTitle.Text = string.format("CỔNG TP (%d/%d)", #portals, #portalLetters)
	for _, item in ipairs(portals) do
		local row = Instance.new("Frame", portalListScroll)
		row.Size = UDim2.new(1, 0, 0, 26)
		row.BackgroundColor3 = Color3.fromRGB(34, 37, 50)
		row.BackgroundTransparency = 0.25
		row.BorderSizePixel = 0
		row.ZIndex = 24
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

		local lbl = Instance.new("TextLabel", row)
		lbl.Size = UDim2.new(0.42, 0, 1, 0)
		lbl.Position = UDim2.fromOffset(6, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = "Điểm " .. item.letter
		lbl.TextColor3 = Color3.fromRGB(245, 246, 252)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 10
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 25

		local tpBtn = Instance.new("TextButton", row)
		tpBtn.Size = UDim2.new(0.36, -2, 1, -4)
		tpBtn.Position = UDim2.new(0.43, 0, 0, 2)
		tpBtn.BackgroundColor3 = Color3.fromRGB(58, 64, 86)
		tpBtn.Text = "Dịch chuyển"
		tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		tpBtn.Font = Enum.Font.GothamBold
		tpBtn.TextSize = 9
		tpBtn.ZIndex = 25
		Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 5)

		local delBtn = Instance.new("TextButton", row)
		delBtn.Size = UDim2.new(0.20, -2, 1, -4)
		delBtn.Position = UDim2.new(0.79, 0, 0, 2)
		delBtn.BackgroundColor3 = Color3.fromRGB(155, 48, 62)
		delBtn.Text = "Xóa"
		delBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		delBtn.Font = Enum.Font.GothamBold
		delBtn.TextSize = 9
		delBtn.ZIndex = 25
		Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 5)

		tpBtn.Activated:Connect(function()
			if item.part and item.part.Parent then
				portalCooldown = os.clock()
				tpTo(CFrame.new(item.part.Position + Vector3.new(0, 3, 0)))
			end
		end)
		delBtn.Activated:Connect(function()
			for i, e in ipairs(portals) do
				if e == item then
					if e.conn then pcall(function() e.conn:Disconnect() end) end
					if e.part and e.part.Parent then pcall(function() e.part:Destroy() end) end
					table.remove(portals, i)
					break
				end
			end
			rebuildPortals()
		end)
	end
end

local function clearPortals()
	for _, item in ipairs(portals) do
		if item.conn then pcall(function() item.conn:Disconnect() end) end
		if item.part and item.part.Parent then pcall(function() item.part:Destroy() end) end
	end
	portals = {}
	rebuildPortals()
end

createPortalBtn.Activated:Connect(function()
	if #portals >= #portalLetters then return end
	local hrp = getHRP()
	if not hrp then return end
	local letter = portalLetters[#portals + 1]
	local p = Instance.new("Part")
	p.Name = "TduongPortal_" .. letter
	p.Shape = Enum.PartType.Cylinder
	p.Material = Enum.Material.Neon
	p.Color = Color3.fromRGB(235, 238, 250)
	p.Size = Vector3.new(0.4, 5, 5)
	p.CFrame = CFrame.new((hrp.CFrame * CFrame.new(0, 0, -6)).Position) * CFrame.Angles(0, 0, math.rad(90))
	p.Anchored = true
	p.CanCollide = false
	p.Transparency = 0.22
	p.Parent = workspace

	local entry = { letter = letter, part = p, conn = nil }
	entry.conn = p.Touched:Connect(function(hit)
		if os.clock() - portalCooldown < 1.1 then return end
		local c = getChar()
		if not c or not hit:IsDescendantOf(c) or #portals < 2 then return end
		for idx, cur in ipairs(portals) do
			if cur == entry then
				local nxt = portals[(idx % #portals) + 1]
				if nxt and nxt.part and nxt.part.Parent then
					portalCooldown = os.clock()
					tpTo(CFrame.new(nxt.part.Position + Vector3.new(0, 3, 0)))
				end
				break
			end
		end
	end)
	table.insert(portals, entry)
	rebuildPortals()
end)

clearAllPortalBtn.Activated:Connect(clearPortals)

addActionBtn(pageTp, "Menu Tạo cổng A-J (Max 10): TẮT", function(btn)
	local nextOn = not portalMenuFrame.Visible
	setMiniMenuVisible(portalMenuFrame, DEFAULT_POS.portal, nextOn)
	if not nextOn then clearPortals() else rebuildPortals() end
	btn.Text = nextOn and "Menu Tạo cổng A-J (Max 10): BẬT" or "Menu Tạo cổng A-J (Max 10): TẮT"
end)

-- Tab Người chơi
local function setTarget(nameStr)
	targetName = nameStr or ""
	if targetBoxRef and targetBoxRef.Text ~= targetName then
		targetBoxRef.Text = targetName
	end
end

local function findTargetPlayer()
	if targetName == "" then return nil end
	local q = string.lower(targetName)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and (string.find(string.lower(plr.Name), q, 1, true) or string.find(string.lower(plr.DisplayName), q, 1, true)) then
			return plr
		end
	end
	return nil
end

local function showCheckCard(plr)
	if not plr then return end
	setTarget(plr.Name)
	local myHrp = getHRP()
	local tHrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
	local distTxt = (myHrp and tHrp) and (tostring(math.floor((tHrp.Position - myHrp.Position).Magnitude + 0.5)) .. "m") or "N/A"
	local yrs = math.floor((plr.AccountAge or 0) / 365)
	local days = math.floor((plr.AccountAge or 0) % 365)
	local joinDate = os.date("%d/%m/%Y", math.max(0, os.time() - math.floor((plr.AccountAge or 0) * 86400)))
	infoText.Text = string.format("%s (@%s)\nID: %d | Cách: %s\nTạo acc: %s (~%d năm %d ngày)", plr.DisplayName, plr.Name, plr.UserId, distTxt, joinDate, yrs, days)
	setMiniMenuVisible(infoCardGui, DEFAULT_POS.info, true)
end

local function findPlayerAtScreen(screenPos)
	local res = raycastScreen(screenPos)
	if res and res.Instance then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player and plr.Character and res.Instance:IsDescendantOf(plr.Character) then
				return plr
			end
		end
	end
	local cam = workspace.CurrentCamera
	if cam then
		local ray = cam:ViewportPointToRay(screenPos.X, screenPos.Y)
		local best, bestD = nil, 9
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player and plr.Character then
				local root = plr.Character:FindFirstChild("HumanoidRootPart") or plr.Character:FindFirstChild("Head")
				if root then
					local proj = math.max(0, (root.Position - ray.Origin):Dot(ray.Direction))
					local d = (root.Position - (ray.Origin + ray.Direction * proj)).Magnitude
					if d < bestD then bestD = d best = plr end
				end
			end
		end
		return best
	end
	return nil
end

addActionBtn(pagePlayer, "Vật phẩm Check (Chọn & Soi info): TẮT", function(btn)
	checkToolOn = not checkToolOn
	if checkTouchConn then checkTouchConn:Disconnect() checkTouchConn = nil end
	removeToolByName("Check")
	if checkToolOn then
		local bp = player:FindFirstChildOfClass("Backpack")
		if bp then
			local tool = Instance.new("Tool")
			tool.Name = "Check"
			tool.RequiresHandle = false
			tool.Parent = bp
			local equipped = false
			tool.Equipped:Connect(function() equipped = true end)
			tool.Unequipped:Connect(function() equipped = false end)
			tool.Activated:Connect(function()
				local hitPlr = findPlayerAtScreen(UIS:GetMouseLocation())
				if hitPlr then showCheckCard(hitPlr) end
			end)
			checkTouchConn = UIS.InputBegan:Connect(function(inp, gp)
				if not gp and equipped and inp.UserInputType == Enum.UserInputType.Touch then
					local hitPlr = findPlayerAtScreen(inp.Position)
					if hitPlr then showCheckCard(hitPlr) end
				end
			end)
		end
	else
		infoCardGui.Visible = false
	end
	btn.Text = checkToolOn and "Vật phẩm Check (Chọn & Soi info): BẬT" or "Vật phẩm Check (Chọn & Soi info): TẮT"
end)

local targetBox = Instance.new("TextBox", pagePlayer)
targetBox.Size = UDim2.new(1, 0, 0, 30)
targetBox.BackgroundColor3 = Color3.fromRGB(30, 33, 45)
targetBox.PlaceholderText = "Nhập tên người chơi..."
targetBox.PlaceholderColor3 = Color3.fromRGB(150, 155, 175)
targetBox.Text = ""
targetBox.TextColor3 = Color3.fromRGB(255, 255, 255)
targetBox.Font = Enum.Font.Gotham
targetBox.TextSize = 11
targetBox.ClearTextOnFocus = false
targetBox.ZIndex = 8
targetBoxRef = targetBox
Instance.new("UICorner", targetBox).CornerRadius = UDim.new(0, 7)
targetBox:GetPropertyChangedSignal("Text"):Connect(function() targetName = targetBox.Text end)

local picker = Instance.new("ScrollingFrame", pagePlayer)
picker.Size = UDim2.new(1, 0, 0, 54)
picker.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
picker.BorderSizePixel = 0
picker.ScrollBarThickness = 2
picker.AutomaticCanvasSize = Enum.AutomaticSize.Y
picker.CanvasSize = UDim2.new()
picker.ZIndex = 8
Instance.new("UICorner", picker).CornerRadius = UDim.new(0, 7)
Instance.new("UIListLayout", picker).Padding = UDim.new(0, 3)

local function refreshPicker()
	for _, ch in ipairs(picker:GetChildren()) do
		if ch:IsA("TextButton") then ch:Destroy() end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			local b = Instance.new("TextButton", picker)
			b.Size = UDim2.new(1, -4, 0, 22)
			b.BackgroundColor3 = (string.lower(targetName) == string.lower(plr.Name)) and Color3.fromRGB(85, 92, 118) or Color3.fromRGB(36, 40, 54)
			b.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
			b.TextColor3 = Color3.fromRGB(245, 246, 252)
			b.Font = Enum.Font.GothamSemibold
			b.TextSize = 10
			b.TextXAlignment = Enum.TextXAlignment.Left
			b.ZIndex = 9
			Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
			b.Activated:Connect(function()
				setTarget(plr.Name)
				refreshPicker()
			end)
		end
	end
end
refreshPicker()
Players.PlayerAdded:Connect(refreshPicker)
Players.PlayerRemoving:Connect(refreshPicker)

addActionBtn(pagePlayer, "Soi thông tin mục tiêu", function()
	local plr = findTargetPlayer()
	if plr then showCheckCard(plr) end
end)

addActionBtn(pagePlayer, "Dịch chuyển tới mục tiêu", function()
	local plr = findTargetPlayer()
	local tHrp = plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
	if tHrp then tpTo(tHrp.CFrame + Vector3.new(0, 3, 0)) end
end)

addActionBtn(pagePlayer, "Dịch chuyển tới trước mặt", function()
	local plr = findTargetPlayer()
	local tHrp = plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
	if tHrp then tpTo(tHrp.CFrame * CFrame.new(0, 0, -4) + Vector3.new(0, 1, 0)) end
end)

addActionBtn(pagePlayer, "Dịch chuyển tới người gần nhất", function()
	local hrp = getHRP()
	if not hrp then return end
	local best, dist = nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
			local d = (plr.Character.HumanoidRootPart.Position - hrp.Position).Magnitude
			if d < dist then dist = d best = plr.Character.HumanoidRootPart end
		end
	end
	if best then tpTo(best.CFrame + Vector3.new(0, 3, 0)) end
end)

addActionBtn(pagePlayer, "Headsit (Ngồi lên đầu): TẮT", function(btn)
	headsitOn = not headsitOn
	if headsitConn then headsitConn:Disconnect() headsitConn = nil end
	local h = getHum()
	if headsitOn then
		if h then h.Sit = true end
		headsitConn = RunService.RenderStepped:Connect(function()
			if not headsitOn then return end
			local plr = findTargetPlayer()
			local tHead = plr and plr.Character and plr.Character:FindFirstChild("Head")
			local hrp = getHRP()
			if tHead and hrp then hrp.CFrame = tHead.CFrame * CFrame.new(0, 1.5, 0) end
		end)
	elseif h then
		h.Sit = false
	end
	btn.Text = headsitOn and "Headsit (Ngồi lên đầu): BẬT" or "Headsit (Ngồi lên đầu): TẮT"
end)

addActionBtn(pagePlayer, "Xem spe mục tiêu: TẮT", function(btn)
	specOn = not specOn
	if specConn then specConn:Disconnect() specConn = nil end
	local cam = workspace.CurrentCamera
	if specOn and cam then
		specConn = RunService.RenderStepped:Connect(function()
			local plr = findTargetPlayer()
			local tHum = plr and plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
			if tHum then
				cam.CameraType = Enum.CameraType.Custom
				cam.CameraSubject = tHum
			end
		end)
	elseif cam then
		cam.CameraType = Enum.CameraType.Custom
		if getHum() then cam.CameraSubject = getHum() end
	end
	btn.Text = specOn and "Xem spe mục tiêu: BẬT" or "Xem spe mục tiêu: TẮT"
end)

local function refreshEsp()
	local f = workspace:FindFirstChild("TduongNewMenu_ESP")
	if not espOn and not nameEspOn then
		if f then f:Destroy() end
		return
	end
	if not f then
		f = Instance.new("Folder")
		f.Name = "TduongNewMenu_ESP"
		f.Parent = workspace
	end
	local active = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then active[plr.Name] = true end
	end
	for _, ch in ipairs(f:GetChildren()) do
		local n = string.match(ch.Name, "^HL_(.+)$") or string.match(ch.Name, "^NB_(.+)$")
		if not n or not active[n] then ch:Destroy() end
	end
	local myHrp = getHRP()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character then
			local hl = f:FindFirstChild("HL_" .. plr.Name)
			if espOn then
				if not hl then
					hl = Instance.new("Highlight", f)
					hl.Name = "HL_" .. plr.Name
					hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					hl.FillColor = Color3.fromRGB(235, 238, 250)
					hl.OutlineColor = Color3.fromRGB(255, 255, 255)
					hl.FillTransparency = 0.55
				end
				hl.Adornee = plr.Character
			elseif hl then
				hl:Destroy()
			end

			local head = plr.Character:FindFirstChild("Head") or plr.Character:FindFirstChild("HumanoidRootPart")
			local tHrp = plr.Character:FindFirstChild("HumanoidRootPart")
			local nb = f:FindFirstChild("NB_" .. plr.Name)
			if nameEspOn and head then
				if not nb then
					nb = Instance.new("BillboardGui", f)
					nb.Name = "NB_" .. plr.Name
					nb.Size = UDim2.new(0, 150, 0, 24)
					nb.StudsOffset = Vector3.new(0, 2.5, 0)
					nb.AlwaysOnTop = true
					local tl = Instance.new("TextLabel", nb)
					tl.Name = "Tag"
					tl.Size = UDim2.fromScale(1, 1)
					tl.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
					tl.BackgroundTransparency = 0.25
					tl.TextColor3 = Color3.fromRGB(255, 255, 255)
					tl.Font = Enum.Font.GothamBold
					tl.TextSize = 10
					Instance.new("UICorner", tl).CornerRadius = UDim.new(0, 5)
				end
				nb.Adornee = head
				local dStr = (myHrp and tHrp) and string.format(" [%dm]", math.floor((tHrp.Position - myHrp.Position).Magnitude + 0.5)) or ""
				local tag = nb:FindFirstChild("Tag")
				if tag then tag.Text = plr.DisplayName .. dStr end
			elseif nb then
				nb:Destroy()
			end
		end
	end
end

local function syncEspLoop()
	if espConn then espConn:Disconnect() espConn = nil end
	refreshEsp()
	if espOn or nameEspOn then
		espConn = RunService.Heartbeat:Connect(function()
			if espOn or nameEspOn then refreshEsp() end
		end)
	end
end

addActionBtn(pagePlayer, "Nhìn xuyên người (ESP): TẮT", function(btn)
	espOn = not espOn
	syncEspLoop()
	btn.Text = espOn and "Nhìn xuyên người (ESP): BẬT" or "Nhìn xuyên người (ESP): TẮT"
end)

addActionBtn(pagePlayer, "Hiện tên & khoảng cách: TẮT", function(btn)
	nameEspOn = not nameEspOn
	syncEspLoop()
	btn.Text = nameEspOn and "Hiện tên & khoảng cách: BẬT" or "Hiện tên & khoảng cách: TẮT"
end)

-- Tab Hiển thị
addActionBtn(pageVis, "Bảng thông số (HUD): TẮT", function(btn)
	local nextOn = not hudFrame.Visible
	setMiniMenuVisible(hudFrame, DEFAULT_POS.hud, nextOn)
	btn.Text = nextOn and "Bảng thông số (HUD): BẬT" or "Bảng thông số (HUD): TẮT"
end)

addActionBtn(pageVis, "Freecam: TẮT", function(btn)
	freecamOn = not freecamOn
	for k in pairs(padDirState) do padDirState[k] = false end
	if freecamConn then freecamConn:Disconnect() freecamConn = nil end
	local cam = workspace.CurrentCamera
	local hum = getHum()
	if freecamOn and cam then
		setMiniMenuVisible(freecamPadFrame, DEFAULT_POS.freecamPad, true)
		fcPos = cam.CFrame.Position
		local _, y, p = cam.CFrame:ToOrientation()
		fcYaw, fcPitch = y, p
		cam.CameraType = Enum.CameraType.Scriptable
		freecamConn = RunService.RenderStepped:Connect(function(dt)
			if not freecamOn or not cam then return end
			local delta = UIS:GetMouseDelta()
			if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) or UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or UIS.TouchEnabled then
				fcYaw = fcYaw - delta.X * 0.004
				fcPitch = math.clamp(fcPitch - delta.Y * 0.004, -math.rad(85), math.rad(85))
			end
			local rot = CFrame.fromOrientation(fcYaw, fcPitch, 0)
			local move = Vector3.zero
			if padDirState.fwd or UIS:IsKeyDown(Enum.KeyCode.W) then move = move + rot.LookVector end
			if padDirState.back or UIS:IsKeyDown(Enum.KeyCode.S) then move = move - rot.LookVector end
			if padDirState.right or UIS:IsKeyDown(Enum.KeyCode.D) then move = move + rot.RightVector end
			if padDirState.left or UIS:IsKeyDown(Enum.KeyCode.A) then move = move - rot.RightVector end
			if padDirState.up or UIS:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
			if padDirState.down or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0, 1, 0) end
			if move.Magnitude > 0 then fcPos = fcPos + move.Unit * (45 * dt) end
			cam.CFrame = CFrame.new(fcPos) * rot
		end)
	else
		freecamPadFrame.Visible = false
		if cam then
			cam.CameraType = Enum.CameraType.Custom
			if hum then cam.CameraSubject = hum end
		end
	end
	btn.Text = freecamOn and "Freecam: BẬT" or "Freecam: TẮT"
end)

addStepRow(pageVis, "Góc nhìn (FOV)", fovVal, 45, 120, 5, function(v)
	fovVal = v
	if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = fovVal end
end)

addActionBtn(pageVis, "Khóa góc nhìn (FOV): TẮT", function(btn)
	lockFovOn = not lockFovOn
	if fovConn then fovConn:Disconnect() fovConn = nil end
	if lockFovOn then
		fovConn = RunService.RenderStepped:Connect(function()
			if lockFovOn and workspace.CurrentCamera then
				workspace.CurrentCamera.FieldOfView = fovVal
			end
		end)
	end
	btn.Text = lockFovOn and "Khóa góc nhìn (FOV): BẬT" or "Khóa góc nhìn (FOV): TẮT"
end)

addActionBtn(pageVis, "Xuyên tường map (X-Ray): TẮT", function(btn)
	xrayOn = not xrayOn
	if xrayOn then
		xrayBackup = {}
		local c = getChar()
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("BasePart") and not (c and obj:IsDescendantOf(c)) and obj.Parent and not obj.Parent:FindFirstChildOfClass("Humanoid") then
				xrayBackup[obj] = obj.LocalTransparencyModifier
				if obj.Transparency < 0.7 then obj.LocalTransparencyModifier = 0.65 end
			end
		end
	else
		for obj, mod in pairs(xrayBackup) do
			if obj and obj.Parent then obj.LocalTransparencyModifier = mod end
		end
		xrayBackup = {}
	end
	btn.Text = xrayOn and "Xuyên tường map (X-Ray): BẬT" or "Xuyên tường map (X-Ray): TẮT"
end)

addActionBtn(pageVis, "Xóa hiệu ứng ánh sáng: TẮT", function(btn)
	noFxOn = not noFxOn
	if noFxOn then
		fxBackup = {}
		for _, obj in ipairs(Lighting:GetDescendants()) do
			if obj:IsA("PostEffect") then
				fxBackup[obj] = obj.Enabled
				obj.Enabled = false
			end
		end
	else
		for obj, en in pairs(fxBackup) do
			if obj and obj.Parent then obj.Enabled = en end
		end
		fxBackup = {}
	end
	btn.Text = noFxOn and "Xóa hiệu ứng ánh sáng: BẬT" or "Xóa hiệu ứng ánh sáng: TẮT"
end)

addActionBtn(pageVis, "Sáng toàn map: TẮT", function(btn)
	fullbrightOn = not fullbrightOn
	if fullbrightOn then
		oldLight = { Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, GlobalShadows = Lighting.GlobalShadows }
		Lighting.Brightness = 2.5
		Lighting.ClockTime = 14
		Lighting.GlobalShadows = false
	elseif oldLight then
		Lighting.Brightness = oldLight.Brightness
		Lighting.ClockTime = oldLight.ClockTime
		Lighting.GlobalShadows = oldLight.GlobalShadows
	end
	btn.Text = fullbrightOn and "Sáng toàn map: BẬT" or "Sáng toàn map: TẮT"
end)

addActionBtn(pageVis, "Xóa sương mù: TẮT", function(btn)
	noFogOn = not noFogOn
	if noFogConn then noFogConn:Disconnect() noFogConn = nil end
	if noFogOn then
		oldFog = { FogStart = Lighting.FogStart, FogEnd = Lighting.FogEnd }
		local function clearFog()
			Lighting.FogStart = 1e6
			Lighting.FogEnd = 1e6
			for _, obj in ipairs(Lighting:GetDescendants()) do
				if obj:IsA("Atmosphere") then obj.Density = 0 end
			end
		end
		clearFog()
		noFogConn = RunService.Heartbeat:Connect(function() if noFogOn then clearFog() end end)
	elseif oldFog then
		Lighting.FogStart = oldFog.FogStart
		Lighting.FogEnd = oldFog.FogEnd
	end
	btn.Text = noFogOn and "Xóa sương mù: BẬT" or "Xóa sương mù: TẮT"
end)

-- Tab Biểu cảm
addActionBtn(pageEmote, "Mở tduong emote", function(btn)
	if emoteLoaded then
		btn.Text = "Đã chạy tduong emote"
		return
	end
	local ok = pcall(function()
		loadstring(game:HttpGet("https://raw.githubusercontent.com/Gazer-Ha/Free-emote/refs/heads/main/Delta%20mad%20stuffs"))()
	end)
	if ok then
		emoteLoaded = true
		btn.Text = "Đã chạy tduong emote"
	else
		btn.Text = "Lỗi tải tduong emote"
	end
end)

-- Tab Trêu chọc
addActionBtn(pageTroll, "Fake lag (Giả lag): TẮT", function(btn)
	fakeLagOn = not fakeLagOn
	fakeLagThread = nil
	if fakeLagOn then
		local curThread = {}
		fakeLagThread = curThread
		task.spawn(function()
			while fakeLagOn and fakeLagThread == curThread do
				local hrp = getHRP()
				if hrp then pcall(function() hrp.Anchored = true end) end
				task.wait(0.28)
				if not fakeLagOn or fakeLagThread ~= curThread then break end
				if hrp then pcall(function() hrp.Anchored = frozen end) end
				task.wait(0.18)
			end
			local hrp = getHRP()
			if hrp then pcall(function() hrp.Anchored = frozen end) end
		end)
	else
		local hrp = getHRP()
		if hrp then pcall(function() hrp.Anchored = frozen end) end
	end
	btn.Text = fakeLagOn and "Fake lag (Giả lag): BẬT" or "Fake lag (Giả lag): TẮT"
end)

local spinReverse = false
local spinOn = false
addActionBtn(pageTroll, "Xoay vòng vòng: TẮT", function(btn)
	spinOn = not spinOn
	if spinConn then spinConn:Disconnect() spinConn = nil end
	if spinOn then
		spinConn = RunService.RenderStepped:Connect(function(dt)
			local hrp = getHRP()
			if spinOn and hrp then
				local dir = spinReverse and -1 or 1
				hrp.CFrame = hrp.CFrame * CFrame.Angles(0, spinSpeed * dir * dt, 0)
			end
		end)
	end
	btn.Text = spinOn and "Xoay vòng vòng: BẬT" or "Xoay vòng vòng: TẮT"
end)

addActionBtn(pageTroll, "Xoay đảo chiều: TẮT", function(btn)
	spinReverse = not spinReverse
	btn.Text = spinReverse and "Xoay đảo chiều: BẬT" or "Xoay đảo chiều: TẮT"
end)

addStepRow(pageTroll, "Tốc độ xoay", spinSpeed, 2, 40, 2, function(v)
	spinSpeed = v
end)

-- HUD loop & Respawn restore
RunService.RenderStepped:Connect(function(dt)
	if hudFrame.Visible then
		local fps = dt > 0 and math.floor(1 / dt + 0.5) or 60
		local ping = 0
		pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
		local hrp = getHRP()
		local posStr = hrp and string.format("%d, %d, %d", math.floor(hrp.Position.X), math.floor(hrp.Position.Y), math.floor(hrp.Position.Z)) or "0, 0, 0"
		hudLabel.Text = string.format("FPS: %d | Ping: %dms\nTọa độ: %s", fps, ping, posStr)
	end
end)

player.CharacterAdded:Connect(function(char)
	if frozen then
		task.wait(0.2)
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp then pcall(function() hrp.Anchored = true end) end
	end
end)

hideBtn.Activated:Connect(function()
	mainFrame.Visible = false
	reopenBtn.Visible = true
end)

reopenBtn.Activated:Connect(function()
	mainFrame.Visible = true
	reopenBtn.Visible = false
end)

local function makeDraggable(frame, handle)
	handle = handle or frame
	local dragging = false
	local dragStart, startPos
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
end

makeDraggable(mainFrame, topBar)
makeDraggable(reopenBtn, reopenBtn)
makeDraggable(hudFrame, hudFrame)
makeDraggable(infoCardGui, infoCardGui)
makeDraggable(freezeMiniFrame, freezeMiniTitle)
makeDraggable(portalMenuFrame, portalTitle)
makeDraggable(freecamPadFrame, fcPadTitle)

selectTab("Chính")
