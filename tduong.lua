--==================================================
-- TDUONG HUB V2.2 - MULTI THEME + SETTINGS + ESP TAB + DRAGGABLE FLY
--==================================================

-- [1] DANH SÁCH NHẠC MẶC ĐỊNH
local DEFAULT_MUSIC_LIST = {
	{ name = "Nhạc mẫu 1 (Chill)", id = "1843529601" },
	{ name = "Nhạc mẫu 2 (Phonk)", id = "9048375035" },
	{ name = "Nhạc mẫu 3 (Lobby)", id = "1837879082" },
}

-- [2] ĐƯỜNG DẪN FILE LƯU NHẠC
local MUSIC_FOLDER = "TduongMenu"
local MUSIC_FILE_PATH = MUSIC_FOLDER .. "/music_list.json"
local MUSIC_TXT_PATH = MUSIC_FOLDER .. "/music_list.txt"

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local TeleportService = game:GetService("TeleportService")
local SoundService = game:GetService("SoundService")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")

local canUseFS = (type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function")
local canWriteFile = (type(writefile) == "function")

local function cloneMusicList(src)
	local out = {}
	for _, item in ipairs(src or {}) do
		if type(item) == "table" and item.id then
			table.insert(out, {
				name = tostring(item.name or ("ID: " .. tostring(item.id))),
				id = tostring(item.id),
			})
		end
	end
	return out
end

local function ensureMusicFolder()
	if type(makefolder) == "function" and type(isfolder) == "function" then
		pcall(function()
			if not isfolder(MUSIC_FOLDER) then
				makefolder(MUSIC_FOLDER)
			end
		end)
	end
end

local function saveMusicListToFile(listData)
	if not canUseFS then return false end
	ensureMusicFolder()
	local ok = pcall(function()
		local encoded = HttpService:JSONEncode(listData)
		writefile(MUSIC_FILE_PATH, encoded)
	end)
	return ok
end

local function exportMusicListToTxt(listData)
	if not canWriteFile then return false end
	ensureMusicFolder()
	local lines = {
		"TDUONG HUB V2.2 - DANH SÁCH NHẠC",
		"Cập nhật: " .. os.date("%d/%m/%Y %H:%M:%S"),
		"Tổng số bài: " .. tostring(#(listData or {})),
		string.rep("-", 44),
	}
	for idx, item in ipairs(listData or {}) do
		local idStr = tostring(item.id or "")
		local nameStr = tostring(item.name or ("ID: " .. idStr))
		table.insert(lines, string.format("%d. %s | ID: %s | rbxassetid://%s", idx, nameStr, idStr, idStr))
	end
	local ok = pcall(function()
		writefile(MUSIC_TXT_PATH, table.concat(lines, "\n"))
	end)
	return ok
end

local function loadMusicListFromFile()
	local fallback = cloneMusicList(DEFAULT_MUSIC_LIST)
	if not canUseFS then return fallback end
	ensureMusicFolder()
	local exists = false
	pcall(function() exists = isfile(MUSIC_FILE_PATH) end)
	if not exists then
		saveMusicListToFile(fallback)
		return fallback
	end
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(readfile(MUSIC_FILE_PATH))
	end)
	if ok and type(decoded) == "table" then
		local valid = {}
		for _, item in ipairs(decoded) do
			if type(item) == "table" and item.id then
				local cleanId = string.match(tostring(item.id), "%d+")
				if cleanId and cleanId ~= "" then
					table.insert(valid, {
						name = tostring(item.name or ("ID: " .. cleanId)),
						id = cleanId,
					})
				end
			end
		end
		if #valid > 0 then return valid end
	end
	return fallback
end

local MUSIC_LIST = loadMusicListFromFile()
local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local playerGui = player:WaitForChild("PlayerGui")

pcall(function()
	for _, name in ipairs({ "TduongNewMenu", "TduongNewUI_Shell", "TduongAimMenu", "TDUONG_HUB_V21_MONO", "tduong_fly_gui" }) do
		for _, g in ipairs(playerGui:GetChildren()) do
			if g.Name == name then g:Destroy() end
		end
	end
	for _, s in ipairs(SoundService:GetChildren()) do
		if s.Name == "TduongMenuMusic" then s:Destroy() end
	end
	for _, wName in ipairs({ "TduongNewMenu_ESP", "TduongNewMenu_NPC_ESP", "TduongNewMenu_ITEM_ESP", "TDUONG_V21_ESP_FOLDER" }) do
		local oldW = workspace:FindFirstChild(wName)
		if oldW then oldW:Destroy() end
	end
end)

--==================================================
-- HỆ THỐNG MÀU SẮC (THEMES)
--==================================================
local THEMES = {
	Crimson = {
		label = "CRIMSON",
		bg = Color3.fromRGB(22, 12, 16),
		panel = Color3.fromRGB(34, 17, 23),
		card = Color3.fromRGB(48, 22, 30),
		cardHover = Color3.fromRGB(66, 29, 40),
		accent = Color3.fromRGB(255, 76, 102),
		accentSoft = Color3.fromRGB(115, 28, 42),
		text = Color3.fromRGB(255, 246, 248),
		subText = Color3.fromRGB(214, 174, 182),
		stroke = Color3.fromRGB(228, 86, 108),
		danger = Color3.fromRGB(158, 24, 42),
	},
	CyberBlue = {
		label = "CYBER BLUE",
		bg = Color3.fromRGB(12, 16, 26),
		panel = Color3.fromRGB(18, 24, 40),
		card = Color3.fromRGB(24, 34, 56),
		cardHover = Color3.fromRGB(34, 48, 78),
		accent = Color3.fromRGB(66, 165, 255),
		accentSoft = Color3.fromRGB(26, 68, 118),
		text = Color3.fromRGB(242, 248, 255),
		subText = Color3.fromRGB(168, 194, 222),
		stroke = Color3.fromRGB(82, 174, 255),
		danger = Color3.fromRGB(178, 44, 58),
	},
	Emerald = {
		label = "EMERALD",
		bg = Color3.fromRGB(12, 22, 18),
		panel = Color3.fromRGB(18, 34, 26),
		card = Color3.fromRGB(24, 48, 36),
		cardHover = Color3.fromRGB(34, 66, 50),
		accent = Color3.fromRGB(52, 211, 134),
		accentSoft = Color3.fromRGB(24, 92, 60),
		text = Color3.fromRGB(242, 255, 248),
		subText = Color3.fromRGB(166, 218, 190),
		stroke = Color3.fromRGB(64, 218, 146),
		danger = Color3.fromRGB(168, 42, 48),
	},
	Violet = {
		label = "VIOLET",
		bg = Color3.fromRGB(18, 12, 26),
		panel = Color3.fromRGB(28, 18, 40),
		card = Color3.fromRGB(40, 26, 58),
		cardHover = Color3.fromRGB(56, 36, 80),
		accent = Color3.fromRGB(182, 98, 255),
		accentSoft = Color3.fromRGB(78, 34, 122),
		text = Color3.fromRGB(250, 244, 255),
		subText = Color3.fromRGB(198, 172, 222),
		stroke = Color3.fromRGB(188, 112, 255),
		danger = Color3.fromRGB(168, 38, 62),
	},
	Gold = {
		label = "GOLD",
		bg = Color3.fromRGB(22, 18, 10),
		panel = Color3.fromRGB(34, 28, 16),
		card = Color3.fromRGB(48, 38, 22),
		cardHover = Color3.fromRGB(66, 52, 30),
		accent = Color3.fromRGB(255, 192, 52),
		accentSoft = Color3.fromRGB(118, 82, 18),
		text = Color3.fromRGB(255, 250, 238),
		subText = Color3.fromRGB(222, 200, 152),
		stroke = Color3.fromRGB(245, 188, 66),
		danger = Color3.fromRGB(168, 42, 36),
	},
}

local THEME = {}
for k, v in pairs(THEMES.Crimson) do THEME[k] = v end

local DEFAULT_POS = {
	main = UDim2.new(0.5, -222, 0.5, -134),
	reopen = UDim2.new(0, 14, 0.34, 0),
	hud = UDim2.new(1, -218, 0, 14),
	info = UDim2.new(0.5, -118, 0.08, 0),
	freeze = UDim2.new(0.03, 0, 0.45, 0),
	portal = UDim2.new(0.03, 0, 0.54, 0),
	freecamPad = UDim2.new(0.03, 0, 0.48, 0),
}

local gui = Instance.new("ScreenGui")
gui.Name = "TduongNewMenu"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 500
gui.Enabled = true
gui.Parent = playerGui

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

local function styleFrame(obj, radius, color, transp, strokeColor, strokeTrans, strokeThick)
	obj.BackgroundColor3 = color or THEME.panel
	obj.BackgroundTransparency = transp or 0.08
	obj.BorderSizePixel = 0
	Instance.new("UICorner", obj).CornerRadius = UDim.new(0, radius or 12)
	if strokeColor then
		local st = Instance.new("UIStroke")
		st.Color = strokeColor
		st.Transparency = strokeTrans or 0.45
		st.Thickness = strokeThick or 1.1
		st.Parent = obj
		return st
	end
	return nil
end

-- Vòng tròn FOV Aim
local aimFovCircle = Instance.new("Frame")
aimFovCircle.Name = "AimFovCircle"
aimFovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
aimFovCircle.Position = UDim2.fromScale(0.5, 0.5)
aimFovCircle.Size = UDim2.fromOffset(220, 220)
aimFovCircle.BackgroundTransparency = 1
aimFovCircle.Visible = false
aimFovCircle.ZIndex = 2
aimFovCircle.Parent = gui
Instance.new("UICorner", aimFovCircle).CornerRadius = UDim.new(1, 0)
local aimFovStroke = Instance.new("UIStroke")
aimFovStroke.Color = THEME.accent
aimFovStroke.Thickness = 1.4
aimFovStroke.Transparency = 0.25
aimFovStroke.Parent = aimFovCircle

-- Nút mở lại
local reopenBtn = Instance.new("TextButton")
reopenBtn.Name = "ReopenPill"
reopenBtn.Size = UDim2.fromOffset(92, 32)
reopenBtn.Position = DEFAULT_POS.reopen
reopenBtn.Text = "✦ TDUONG"
reopenBtn.TextColor3 = THEME.text
reopenBtn.Font = Enum.Font.GothamBold
reopenBtn.TextSize = 11
reopenBtn.Visible = false
reopenBtn.ZIndex = 20
reopenBtn.Parent = gui
local reopenStroke = styleFrame(reopenBtn, 10, THEME.bg, 0.06, THEME.accent, 0.25, 1.3)

-- Cửa sổ chính
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainMenu"
mainFrame.Size = UDim2.fromOffset(444, 268)
mainFrame.Position = DEFAULT_POS.main
mainFrame.Visible = true
mainFrame.ZIndex = 5
mainFrame.Parent = gui
local mainStroke = styleFrame(mainFrame, 16, THEME.bg, 0.06, THEME.stroke, 0.35, 1.35)

-- Thanh tiêu đề
local topBar = Instance.new("Frame")
topBar.Name = "Header"
topBar.Size = UDim2.new(1, -12, 0, 36)
topBar.Position = UDim2.fromOffset(6, 6)
topBar.ZIndex = 6
topBar.Parent = mainFrame
local topBarStroke = styleFrame(topBar, 12, THEME.panel, 0.1, THEME.stroke, 0.55, 1)

local accentDot = Instance.new("Frame")
accentDot.Size = UDim2.fromOffset(9, 9)
accentDot.Position = UDim2.new(0, 11, 0.5, -4.5)
accentDot.BackgroundColor3 = THEME.accent
accentDot.BorderSizePixel = 0
accentDot.ZIndex = 7
accentDot.Parent = topBar
Instance.new("UICorner", accentDot).CornerRadius = UDim.new(1, 0)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -96, 1, 0)
title.Position = UDim2.fromOffset(26, 0)
title.BackgroundTransparency = 1
title.Text = "TDUONG HUB V2.2  •  " .. THEME.label
title.TextColor3 = THEME.text
title.Font = Enum.Font.GothamBold
title.TextSize = 12
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 7
title.Parent = topBar

local hideBtn = Instance.new("TextButton")
hideBtn.Size = UDim2.fromOffset(26, 22)
hideBtn.Position = UDim2.new(1, -32, 0.5, -11)
hideBtn.BackgroundColor3 = THEME.danger
hideBtn.Text = "✕"
hideBtn.TextColor3 = THEME.text
hideBtn.Font = Enum.Font.GothamBold
hideBtn.TextSize = 11
hideBtn.ZIndex = 8
hideBtn.Parent = topBar
Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 7)

-- HUD
local hudFrame = Instance.new("Frame")
hudFrame.Name = "MonoHUD"
hudFrame.Size = UDim2.fromOffset(204, 54)
hudFrame.Position = DEFAULT_POS.hud
hudFrame.Visible = false
hudFrame.ZIndex = 18
hudFrame.Parent = gui
local hudStroke = styleFrame(hudFrame, 11, THEME.panel, 0.1, THEME.stroke, 0.45, 1.1)

local hudLabel = Instance.new("TextLabel")
hudLabel.Size = UDim2.new(1, -12, 1, -8)
hudLabel.Position = UDim2.fromOffset(6, 4)
hudLabel.BackgroundTransparency = 1
hudLabel.Text = "FPS: 60 | Ping: 0ms\nTọa độ: 0, 0, 0"
hudLabel.TextColor3 = THEME.text
hudLabel.Font = Enum.Font.GothamSemibold
hudLabel.TextSize = 11
hudLabel.TextXAlignment = Enum.TextXAlignment.Left
hudLabel.TextYAlignment = Enum.TextYAlignment.Top
hudLabel.ZIndex = 19
hudLabel.Parent = hudFrame

-- Check Info Card
local infoCardGui = Instance.new("Frame")
infoCardGui.Name = "CheckInfoCard"
infoCardGui.Size = UDim2.fromOffset(236, 98)
infoCardGui.Position = DEFAULT_POS.info
infoCardGui.Visible = false
infoCardGui.ZIndex = 25
infoCardGui.Parent = gui
local infoStroke = styleFrame(infoCardGui, 12, THEME.panel, 0.08, THEME.stroke, 0.4, 1.2)

local infoText = Instance.new("TextLabel")
infoText.Size = UDim2.new(1, -34, 1, -10)
infoText.Position = UDim2.fromOffset(8, 5)
infoText.BackgroundTransparency = 1
infoText.Text = ""
infoText.TextColor3 = THEME.text
infoText.Font = Enum.Font.GothamSemibold
infoText.TextSize = 10
infoText.TextXAlignment = Enum.TextXAlignment.Left
infoText.TextYAlignment = Enum.TextYAlignment.Top
infoText.TextWrapped = true
infoText.ZIndex = 26
infoText.Parent = infoCardGui

local hideInfoBtn = Instance.new("TextButton")
hideInfoBtn.Size = UDim2.fromOffset(20, 20)
hideInfoBtn.Position = UDim2.new(1, -24, 0, 5)
hideInfoBtn.BackgroundColor3 = THEME.danger
hideInfoBtn.Text = "✕"
hideInfoBtn.TextColor3 = THEME.text
hideInfoBtn.Font = Enum.Font.GothamBold
hideInfoBtn.TextSize = 10
hideInfoBtn.ZIndex = 27
hideInfoBtn.Parent = infoCardGui
Instance.new("UICorner", hideInfoBtn).CornerRadius = UDim.new(0, 6)
hideInfoBtn.Activated:Connect(function() infoCardGui.Visible = false end)

-- Menu Freeze nhỏ
local freezeMiniFrame = Instance.new("Frame")
freezeMiniFrame.Name = "FreezeMiniMenu"
freezeMiniFrame.Size = UDim2.fromOffset(146, 58)
freezeMiniFrame.Position = DEFAULT_POS.freeze
freezeMiniFrame.Visible = false
freezeMiniFrame.ZIndex = 22
freezeMiniFrame.Parent = gui
local freezeStroke = styleFrame(freezeMiniFrame, 11, THEME.panel, 0.1, THEME.stroke, 0.45, 1.1)

local freezeMiniTitle = Instance.new("TextLabel")
freezeMiniTitle.Size = UDim2.new(1, -10, 0, 18)
freezeMiniTitle.Position = UDim2.fromOffset(7, 3)
freezeMiniTitle.BackgroundTransparency = 1
freezeMiniTitle.Text = "FREEZE"
freezeMiniTitle.TextColor3 = THEME.subText
freezeMiniTitle.Font = Enum.Font.GothamBold
freezeMiniTitle.TextSize = 10
freezeMiniTitle.TextXAlignment = Enum.TextXAlignment.Left
freezeMiniTitle.ZIndex = 23
freezeMiniTitle.Parent = freezeMiniFrame

local freezeToggleBtn = Instance.new("TextButton")
freezeToggleBtn.Size = UDim2.new(1, -12, 0, 27)
freezeToggleBtn.Position = UDim2.new(0, 6, 1, -33)
freezeToggleBtn.BackgroundColor3 = THEME.card
freezeToggleBtn.Text = "Đóng băng: TẮT"
freezeToggleBtn.TextColor3 = THEME.text
freezeToggleBtn.Font = Enum.Font.GothamBold
freezeToggleBtn.TextSize = 10
freezeToggleBtn.ZIndex = 23
freezeToggleBtn.Parent = freezeMiniFrame
Instance.new("UICorner", freezeToggleBtn).CornerRadius = UDim.new(0, 7)

-- Menu Tạo cổng A-J
local portalMenuFrame = Instance.new("Frame")
portalMenuFrame.Name = "PortalMiniMenu"
portalMenuFrame.Size = UDim2.fromOffset(212, 174)
portalMenuFrame.Position = DEFAULT_POS.portal
portalMenuFrame.ClipsDescendants = true
portalMenuFrame.Visible = false
portalMenuFrame.ZIndex = 22
portalMenuFrame.Parent = gui
local portalStroke = styleFrame(portalMenuFrame, 12, THEME.panel, 0.1, THEME.stroke, 0.45, 1.1)

local portalTitle = Instance.new("TextLabel")
portalTitle.Size = UDim2.new(1, -12, 0, 18)
portalTitle.Position = UDim2.fromOffset(7, 4)
portalTitle.BackgroundTransparency = 1
portalTitle.Text = "CỔNG TP (0/10)"
portalTitle.TextColor3 = THEME.text
portalTitle.Font = Enum.Font.GothamBold
portalTitle.TextSize = 10
portalTitle.TextXAlignment = Enum.TextXAlignment.Left
portalTitle.ZIndex = 23
portalTitle.Parent = portalMenuFrame

local createPortalBtn = Instance.new("TextButton")
createPortalBtn.Size = UDim2.new(0.56, -6, 0, 26)
createPortalBtn.Position = UDim2.fromOffset(6, 24)
createPortalBtn.BackgroundColor3 = THEME.card
createPortalBtn.Text = "Tạo cổng"
createPortalBtn.TextColor3 = THEME.text
createPortalBtn.Font = Enum.Font.GothamBold
createPortalBtn.TextSize = 10
createPortalBtn.ZIndex = 23
createPortalBtn.Parent = portalMenuFrame
Instance.new("UICorner", createPortalBtn).CornerRadius = UDim.new(0, 6)

local clearAllPortalBtn = Instance.new("TextButton")
clearAllPortalBtn.Size = UDim2.new(0.44, -6, 0, 26)
clearAllPortalBtn.Position = UDim2.new(0.56, 0, 0, 24)
clearAllPortalBtn.BackgroundColor3 = THEME.danger
clearAllPortalBtn.Text = "Xóa"
clearAllPortalBtn.TextColor3 = THEME.text
clearAllPortalBtn.Font = Enum.Font.GothamBold
clearAllPortalBtn.TextSize = 10
clearAllPortalBtn.ZIndex = 23
clearAllPortalBtn.Parent = portalMenuFrame
Instance.new("UICorner", clearAllPortalBtn).CornerRadius = UDim.new(0, 6)

local portalListScroll = Instance.new("ScrollingFrame")
portalListScroll.Size = UDim2.new(1, -12, 1, -58)
portalListScroll.Position = UDim2.fromOffset(6, 54)
portalListScroll.BackgroundColor3 = THEME.bg
portalListScroll.BackgroundTransparency = 0.25
portalListScroll.BorderSizePixel = 0
portalListScroll.ScrollBarThickness = 2
portalListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
portalListScroll.CanvasSize = UDim2.new()
portalListScroll.ZIndex = 23
portalListScroll.Parent = portalMenuFrame
Instance.new("UICorner", portalListScroll).CornerRadius = UDim.new(0, 7)
Instance.new("UIListLayout", portalListScroll).Padding = UDim.new(0, 4)

-- Freecam Pad
local freecamPadFrame = Instance.new("Frame")
freecamPadFrame.Name = "AndroidFreecamPad"
freecamPadFrame.Size = UDim2.fromOffset(172, 126)
freecamPadFrame.Position = DEFAULT_POS.freecamPad
freecamPadFrame.Visible = false
freecamPadFrame.ZIndex = 23
freecamPadFrame.Parent = gui
local fcPadStroke = styleFrame(freecamPadFrame, 12, THEME.panel, 0.1, THEME.stroke, 0.45, 1.1)

local fcPadTitle = Instance.new("TextLabel")
fcPadTitle.Size = UDim2.new(1, -12, 0, 16)
fcPadTitle.Position = UDim2.fromOffset(7, 3)
fcPadTitle.BackgroundTransparency = 1
fcPadTitle.Text = "FREECAM • KHÓA NV"
fcPadTitle.TextColor3 = THEME.subText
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
	b.BackgroundColor3 = THEME.card
	b.Text = txt
	b.TextColor3 = THEME.text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.ZIndex = 24
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

	local function pressDown()
		padDirState[keyName] = true
		b.BackgroundColor3 = THEME.accent
		b.TextColor3 = THEME.text
	end
	local function releaseUp()
		padDirState[keyName] = false
		b.BackgroundColor3 = THEME.card
		b.TextColor3 = THEME.text
	end

	b.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
			pressDown()
		end
	end)
	b.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
			releaseUp()
		end
	end)
	b.MouseLeave:Connect(releaseUp)
end

makePadBtn("▲ W", UDim2.fromOffset(42, 21), UDim2.fromOffset(38, 28), "fwd")
makePadBtn("▼ S", UDim2.fromOffset(42, 85), UDim2.fromOffset(38, 28), "back")
makePadBtn("◀ A", UDim2.fromOffset(5, 53), UDim2.fromOffset(35, 28), "left")
makePadBtn("▶ D", UDim2.fromOffset(82, 53), UDim2.fromOffset(35, 28), "right")
makePadBtn("UP", UDim2.fromOffset(123, 29), UDim2.fromOffset(43, 36), "up")
makePadBtn("DN", UDim2.fromOffset(123, 71), UDim2.fromOffset(43, 36), "down")

local function setMiniMenuVisible(frame, defaultPos, isOn)
	if not frame then return end
	if isOn and defaultPos then frame.Position = defaultPos end
	frame.Visible = isOn
end

-- Khung tab & nội dung
local tabScroll = Instance.new("ScrollingFrame")
tabScroll.Size = UDim2.new(0, 118, 1, -54)
tabScroll.Position = UDim2.fromOffset(8, 48)
tabScroll.ScrollBarThickness = 2
tabScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
tabScroll.CanvasSize = UDim2.new()
tabScroll.ZIndex = 6
tabScroll.Parent = mainFrame
local tabScrollStroke = styleFrame(tabScroll, 12, THEME.panel, 0.16, THEME.stroke, 0.65, 1)
Instance.new("UIListLayout", tabScroll).Padding = UDim.new(0, 5)

local tabPad = Instance.new("UIPadding")
tabPad.PaddingTop = UDim.new(0, 6)
tabPad.PaddingLeft = UDim.new(0, 6)
tabPad.PaddingRight = UDim.new(0, 6)
tabPad.PaddingBottom = UDim.new(0, 6)
tabPad.Parent = tabScroll

local contentScroll = Instance.new("ScrollingFrame")
contentScroll.Size = UDim2.new(1, -138, 1, -54)
contentScroll.Position = UDim2.fromOffset(132, 48)
contentScroll.BackgroundTransparency = 1
contentScroll.BorderSizePixel = 0
contentScroll.ScrollBarThickness = 3
contentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
contentScroll.CanvasSize = UDim2.new()
contentScroll.ZIndex = 6
contentScroll.Parent = mainFrame

local contentPad = Instance.new("UIPadding")
contentPad.PaddingBottom = UDim.new(0, 8)
contentPad.Parent = contentScroll

local pages, tabBtns = {}, {}
local currentTabName = "Chính"
local styledActionBtns = {}
local styledStepRows = {}

local function selectTab(name)
	currentTabName = name
	for k, page in pairs(pages) do page.Visible = (k == name) end
	for k, info in pairs(tabBtns) do
		local active = (k == name)
		info.btn.BackgroundColor3 = active and THEME.accentSoft or THEME.card
		info.btn.TextColor3 = active and THEME.text or THEME.subText
		info.bar.BackgroundColor3 = THEME.accent
		info.bar.Visible = active
	end
	contentScroll.CanvasPosition = Vector2.zero
end

local function createTabPage(name)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 29)
	btn.BackgroundColor3 = THEME.card
	btn.Text = "  " .. name
	btn.TextColor3 = THEME.subText
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.ZIndex = 7
	btn.Parent = tabScroll
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromOffset(3, 17)
	bar.Position = UDim2.new(0, 3, 0.5, -8.5)
	bar.BackgroundColor3 = THEME.accent
	bar.BorderSizePixel = 0
	bar.Visible = false
	bar.ZIndex = 8
	bar.Parent = btn
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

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
	tabBtns[name] = { btn = btn, bar = bar }
	return page
end

local function addActionBtn(parent, txt, cb)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 30)
	b.BackgroundColor3 = THEME.card
	b.Text = txt
	b.TextColor3 = THEME.text
	b.Font = Enum.Font.GothamSemibold
	b.TextSize = 11
	b.ZIndex = 8
	b.Parent = parent
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	local st = Instance.new("UIStroke")
	st.Color = THEME.stroke
	st.Transparency = 0.62
	st.Thickness = 0.9
	st.Parent = b
	b.Activated:Connect(function()
		if cb then pcall(cb, b) end
	end)
	table.insert(styledActionBtns, { btn = b, stroke = st })
	return b
end

local function addStepRow(parent, labelTxt, defVal, minVal, maxVal, stepVal, onChanged)
	local cur = math.clamp(defVal, minVal, maxVal)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 30)
	row.BackgroundColor3 = THEME.panel
	row.BorderSizePixel = 0
	row.ZIndex = 7
	row.Parent = parent
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

	local minus = Instance.new("TextButton")
	minus.Size = UDim2.fromOffset(30, 24)
	minus.Position = UDim2.fromOffset(3, 3)
	minus.BackgroundColor3 = THEME.cardHover
	minus.Text = "-"
	minus.TextColor3 = THEME.text
	minus.Font = Enum.Font.GothamBold
	minus.TextSize = 14
	minus.ZIndex = 8
	minus.Parent = row
	Instance.new("UICorner", minus).CornerRadius = UDim.new(0, 6)

	local plus = Instance.new("TextButton")
	plus.Size = UDim2.fromOffset(30, 24)
	plus.Position = UDim2.new(1, -33, 0, 3)
	plus.BackgroundColor3 = THEME.cardHover
	plus.Text = "+"
	plus.TextColor3 = THEME.text
	plus.Font = Enum.Font.GothamBold
	plus.TextSize = 14
	plus.ZIndex = 8
	plus.Parent = row
	Instance.new("UICorner", plus).CornerRadius = UDim.new(0, 6)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -72, 1, 0)
	lbl.Position = UDim2.fromOffset(36, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelTxt .. ": " .. tostring(cur)
	lbl.TextColor3 = THEME.text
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
	table.insert(styledStepRows, { row = row, minus = minus, plus = plus, lbl = lbl })
	return applyValue
end

local function applyThemeByKey(themeKey)
	local t = THEMES[themeKey]
	if not t then return end
	for k, v in pairs(t) do THEME[k] = v end

	mainFrame.BackgroundColor3 = THEME.bg
	mainStroke.Color = THEME.stroke
	topBar.BackgroundColor3 = THEME.panel
	topBarStroke.Color = THEME.stroke
	accentDot.BackgroundColor3 = THEME.accent
	title.Text = "TDUONG HUB V2.2  •  " .. THEME.label
	title.TextColor3 = THEME.text
	hideBtn.BackgroundColor3 = THEME.danger

	reopenBtn.BackgroundColor3 = THEME.bg
	reopenStroke.Color = THEME.accent
	reopenBtn.TextColor3 = THEME.text

	hudFrame.BackgroundColor3 = THEME.panel
	hudStroke.Color = THEME.stroke
	hudLabel.TextColor3 = THEME.text

	infoCardGui.BackgroundColor3 = THEME.panel
	infoStroke.Color = THEME.stroke
	infoText.TextColor3 = THEME.text

	freezeMiniFrame.BackgroundColor3 = THEME.panel
	freezeStroke.Color = THEME.stroke
	freezeMiniTitle.TextColor3 = THEME.subText

	portalMenuFrame.BackgroundColor3 = THEME.panel
	portalStroke.Color = THEME.stroke
	portalTitle.TextColor3 = THEME.text

	freecamPadFrame.BackgroundColor3 = THEME.panel
	fcPadStroke.Color = THEME.stroke
	fcPadTitle.TextColor3 = THEME.subText

	tabScroll.BackgroundColor3 = THEME.panel
	tabScrollStroke.Color = THEME.stroke
	aimFovStroke.Color = THEME.accent

	for _, info in ipairs(styledActionBtns) do
		if info.btn and info.btn.Parent then
			info.btn.BackgroundColor3 = THEME.card
			info.btn.TextColor3 = THEME.text
		end
		if info.stroke and info.stroke.Parent then
			info.stroke.Color = THEME.stroke
		end
	end
	for _, info in ipairs(styledStepRows) do
		if info.row and info.row.Parent then
			info.row.BackgroundColor3 = THEME.panel
			info.minus.BackgroundColor3 = THEME.cardHover
			info.minus.TextColor3 = THEME.text
			info.plus.BackgroundColor3 = THEME.cardHover
			info.plus.TextColor3 = THEME.text
			info.lbl.TextColor3 = THEME.text
		end
	end
	selectTab(currentTabName)
end

-- TẠO CÁC TAB (CÓ TAB ESP & CÀI ĐẶT RIÊNG)
local pageMain = createTabPage("Chính")
local pageTp = createTabPage("Dịch chuyển")
local pagePlayer = createTabPage("Người chơi")
local pageEsp = createTabPage("ESP")
local pageVis = createTabPage("Hiển thị")
local pageAim = createTabPage("Aim")
local pageMusic = createTabPage("Nhạc")
local pageEmote = createTabPage("Biểu cảm")
local pageTroll = createTabPage("Trêu chọc")
local pageSettings = createTabPage("Cài đặt")

local walkSpeed, jumpPower, fovVal, spinSpeed = 16, 50, 70, 12
local freecamSpeed = 80
local speedBoostOn = false
local thirdPersonOn = false
local thirdPersonDist = 16
local oldCameraBackup = nil
local frozen, sitting, layDownOn, noclipOn, infJumpOn, lockFovOn = false, false, false, false, false, false
local espOn, nameEspOn, npcEspOn, itemEspOn, freecamOn, fullbrightOn, noFogOn, xrayOn, waterXrayOn, noFxOn = false, false, false, false, false, false, false, false, false, false
local headsitOn, specOn, fakeLagOn, clickToolOn, checkToolOn, emoteLoaded, flySpawned = false, false, false, false, false, false, false
local noclipConn, jumpConn, fovConn, espConn, freecamRenderConn, freecamInputConn, freecamEndConn, headsitConn, specConn, noFogConn, fullbrightConn, spinConn, checkTouchConn, fakeLagThread
local oldLight, oldFog, xrayBackup, waterPartBackup, oldTerrainWater, fxBackup = nil, nil, {}, {}, nil, {}
local xrayToken = 0
local lastPos, savedSpot = nil, nil
local targetName = ""
local targetBoxRef = nil
local fcPos, fcYaw, fcPitch = Vector3.zero, 0, 0
local fcAnchorCFrame = nil
local savedHumWalk, savedHumJump = nil, nil
local activeLookTouchId = nil
local lastLookScreenPos = nil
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

local function syncCharacterAnchor()
	local hrp = getHRP()
	if not hrp then return end
	local shouldAnchor = freecamOn or frozen or fakeLagOn
	pcall(function() hrp.Anchored = shouldAnchor end)
end

local function applyMoveStatsNow()
	if freecamOn then return end
	local h = getHum()
	if not h then return end
	if speedBoostOn or walkSpeed ~= 16 then
		if h.WalkSpeed ~= walkSpeed then
			pcall(function() h.WalkSpeed = walkSpeed end)
		end
	end
	if jumpPower ~= 50 then
		pcall(function()
			h.UseJumpPower = true
			if h.JumpPower ~= jumpPower then
				h.JumpPower = jumpPower
			end
		end)
	end
end

local function applyThirdPersonNow()
	if not thirdPersonOn or freecamOn then return end
	pcall(function()
		player.CameraMode = Enum.CameraMode.Classic
		player.CameraMaxZoomDistance = math.max(thirdPersonDist, 20)
		player.CameraMinZoomDistance = thirdPersonDist
	end)
	local cam = workspace.CurrentCamera
	local hum = getHum()
	if cam and not specOn then
		if cam.CameraType ~= Enum.CameraType.Custom then
			cam.CameraType = Enum.CameraType.Custom
		end
		if hum and cam.CameraSubject ~= hum then
			cam.CameraSubject = hum
		end
	end
end

local freezeBtnRef = nil
local function syncFreezeBtn()
	if freezeBtnRef then
		freezeBtnRef.Text = frozen and "Đóng băng: BẬT" or "Đóng băng: TẮT"
	end
	freezeToggleBtn.Text = frozen and "Đóng băng: BẬT" or "Đóng băng: TẮT"
	freezeToggleBtn.BackgroundColor3 = frozen and THEME.accent or THEME.card
	freezeToggleBtn.TextColor3 = THEME.text
end

local function setFrozen(on)
	frozen = on and true or false
	syncCharacterAnchor()
	syncFreezeBtn()
end

freezeToggleBtn.Activated:Connect(function() setFrozen(not frozen) end)

--==================================================
-- tduong fly (ĐÃ FIX KÉO THẢ DI CHUYỂN MENU)
--==================================================
local function openTduongFly()
	local existing = playerGui:FindFirstChild("tduong_fly_gui")
	if existing then
		existing.Enabled = true
		local f = existing:FindFirstChild("Frame")
		if f then f.Visible = true end
		return
	end
	flySpawned = true

	local main = Instance.new("ScreenGui")
	main.Name = "tduong_fly_gui"
	main.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	main.ResetOnSpawn = false
	main.DisplayOrder = 520
	main.Parent = playerGui

	local Frame = Instance.new("Frame")
	Frame.Name = "Frame"
	Frame.Parent = main
	Frame.Position = UDim2.new(0.10, 0, 0.38, 0)
	Frame.Size = UDim2.fromOffset(194, 58)
	Frame.Active = true
	local fStroke = styleFrame(Frame, 10, THEME.bg, 0.08, THEME.stroke, 0.35, 1.25)

	local function styleBox(obj, bg, fg, r)
		obj.BackgroundColor3 = bg
		obj.TextColor3 = fg
		obj.BorderSizePixel = 0
		obj.Font = Enum.Font.GothamBold
		Instance.new("UICorner", obj).CornerRadius = UDim.new(0, r or 6)
	end

	local up = Instance.new("TextButton", Frame)
	up.Name = "up"
	up.Size = UDim2.fromOffset(44, 26)
	up.Position = UDim2.fromOffset(3, 3)
	up.Text = "UP"
	up.TextSize = 11
	styleBox(up, THEME.card, THEME.text, 6)

	local down = Instance.new("TextButton", Frame)
	down.Name = "down"
	down.Size = UDim2.fromOffset(44, 26)
	down.Position = UDim2.fromOffset(3, 30)
	down.Text = "DOWN"
	down.TextSize = 10
	styleBox(down, THEME.panel, THEME.subText, 6)

	local plus = Instance.new("TextButton", Frame)
	plus.Name = "plus"
	plus.Size = UDim2.fromOffset(38, 26)
	plus.Position = UDim2.fromOffset(50, 3)
	plus.Text = "+"
	plus.TextSize = 14
	styleBox(plus, THEME.cardHover, THEME.text, 6)

	local mine = Instance.new("TextButton", Frame)
	mine.Name = "mine"
	mine.Size = UDim2.fromOffset(38, 26)
	mine.Position = UDim2.fromOffset(50, 30)
	mine.Text = "-"
	mine.TextSize = 15
	styleBox(mine, THEME.cardHover, THEME.text, 6)

	local TextLabel = Instance.new("TextLabel", Frame)
	TextLabel.Size = UDim2.fromOffset(100, 26)
	TextLabel.Position = UDim2.fromOffset(91, 3)
	TextLabel.Text = "tduong fly"
	TextLabel.TextSize = 11
	TextLabel.Active = true
	styleBox(TextLabel, THEME.panel, THEME.text, 6)

	local speed = Instance.new("TextLabel", Frame)
	speed.Name = "speed"
	speed.Size = UDim2.fromOffset(42, 26)
	speed.Position = UDim2.fromOffset(91, 30)
	speed.Text = "1"
	speed.TextSize = 12
	styleBox(speed, THEME.card, THEME.subText, 6)

	local onof = Instance.new("TextButton", Frame)
	onof.Name = "onof"
	onof.Size = UDim2.fromOffset(55, 26)
	onof.Position = UDim2.fromOffset(136, 30)
	onof.Text = "fly"
	onof.TextSize = 11
	styleBox(onof, THEME.accent, THEME.text, 6)

	local closebutton = Instance.new("TextButton", Frame)
	closebutton.Name = "Close"
	closebutton.Size = UDim2.fromOffset(26, 22)
	closebutton.Position = UDim2.fromOffset(0, -25)
	closebutton.Text = "✕"
	closebutton.TextSize = 11
	styleBox(closebutton, THEME.danger, THEME.text, 6)

	local mini = Instance.new("TextButton", Frame)
	mini.Name = "minimize"
	mini.Size = UDim2.fromOffset(26, 22)
	mini.Position = UDim2.fromOffset(29, -25)
	mini.Text = "-"
	mini.TextSize = 14
	styleBox(mini, THEME.card, THEME.text, 6)

	local mini2 = Instance.new("TextButton", Frame)
	mini2.Name = "minimize2"
	mini2.Size = UDim2.fromOffset(26, 22)
	mini2.Position = UDim2.fromOffset(29, -25)
	mini2.Text = "+"
	mini2.TextSize = 14
	mini2.Visible = false
	styleBox(mini2, THEME.accentSoft, THEME.text, 6)

	-- Fix di chuyển menu Fly
	makeDraggable(Frame, Frame)
	makeDraggable(Frame, TextLabel)

	local speeds = 1
	local flying = false
	local holdingUp = false
	local holdingDown = false
	local flySession = 0

	local function clearFlyForces(hrp)
		if not hrp then return end
		for _, obj in ipairs(hrp:GetChildren()) do
			if obj.Name == "TduongFlyGyro" or obj.Name == "TduongFlyVel" then
				pcall(function() obj:Destroy() end)
			end
		end
	end

	local function stopFlyPhysics()
		local chr = player.Character
		local hum = chr and chr:FindFirstChildOfClass("Humanoid")
		local hrp = chr and chr:FindFirstChild("HumanoidRootPart")
		clearFlyForces(hrp)
		if hrp then
			pcall(function()
				hrp.Anchored = freecamOn or frozen or fakeLagOn
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
			end)
		end
		if hum then
			pcall(function()
				hum.PlatformStand = false
				if hum:GetState() == Enum.HumanoidStateType.Physics then
					hum:ChangeState(Enum.HumanoidStateType.GettingUp)
				end
			end)
		end
		if chr and chr:FindFirstChild("Animate") then
			pcall(function() chr.Animate.Disabled = false end)
		end
	end

	local function setFlying(enable)
		flying = enable and true or false
		flySession = flySession + 1
		local mySession = flySession
		if flying then
			onof.Text = "ON"
			onof.BackgroundColor3 = THEME.accentSoft
			onof.TextColor3 = THEME.text

			local chr = player.Character
			local hum = chr and chr:FindFirstChildOfClass("Humanoid")
			local hrp = chr and chr:FindFirstChild("HumanoidRootPart")
			if not chr or not hum or not hrp then
				flying = false
				onof.Text = "fly"
				onof.BackgroundColor3 = THEME.accent
				return
			end

			clearFlyForces(hrp)
			pcall(function() hrp.Anchored = false end)
			if chr:FindFirstChild("Animate") then
				pcall(function() chr.Animate.Disabled = true end)
			end
			pcall(function() hum.PlatformStand = true end)

			local bg = Instance.new("BodyGyro")
			bg.Name = "TduongFlyGyro"
			bg.P = 9e4
			bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
			bg.CFrame = hrp.CFrame
			bg.Parent = hrp

			local bv = Instance.new("BodyVelocity")
			bv.Name = "TduongFlyVel"
			bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
			bv.Velocity = Vector3.zero
			bv.Parent = hrp

			task.spawn(function()
				while flying and flySession == mySession and main.Parent do
					local dt = RunService.RenderStepped:Wait()
					local curChr = player.Character
					local curHum = curChr and curChr:FindFirstChildOfClass("Humanoid")
					local curHrp = curChr and curChr:FindFirstChild("HumanoidRootPart")
					local cam = workspace.CurrentCamera
					if not curChr or not curHum or not curHrp or curHum.Health <= 0 then
						break
					end
					if not curHrp:FindFirstChild("TduongFlyGyro") or not curHrp:FindFirstChild("TduongFlyVel") then
						break
					end

					local moveDir = curHum.MoveDirection
					local vel = Vector3.zero
					if moveDir.Magnitude > 0 and cam then
						local look = cam.CFrame.LookVector
						local right = cam.CFrame.RightVector
						local flatLook = Vector3.new(look.X, 0, look.Z)
						local flatRight = Vector3.new(right.X, 0, right.Z)
						local forwardAmt = flatLook.Magnitude > 0 and moveDir:Dot(flatLook.Unit) or 0
						local rightAmt = flatRight.Magnitude > 0 and moveDir:Dot(flatRight.Unit) or 0
						local flyDir = (cam.CFrame.LookVector * forwardAmt + cam.CFrame.RightVector * rightAmt)
						if flyDir.Magnitude > 0 then
							vel = flyDir.Unit * (24 + speeds * 14)
						end
					end

					if holdingUp then
						vel = vel + Vector3.new(0, 18 + speeds * 8, 0)
					elseif holdingDown then
						vel = vel - Vector3.new(0, 18 + speeds * 8, 0)
					end

					bv.Velocity = vel
					if cam then
						bg.CFrame = CFrame.lookAt(curHrp.Position, curHrp.Position + cam.CFrame.LookVector)
					end
					if dt and vel.Magnitude == 0 then
						curHrp.AssemblyLinearVelocity = Vector3.zero
					end
				end
				if not flying or flySession == mySession then
					flying = false
					onof.Text = "fly"
					onof.BackgroundColor3 = THEME.accent
					onof.TextColor3 = THEME.text
					stopFlyPhysics()
				end
			end)
		else
			onof.Text = "fly"
			onof.BackgroundColor3 = THEME.accent
			onof.TextColor3 = THEME.text
			stopFlyPhysics()
		end
	end

	onof.MouseButton1Click:Connect(function() setFlying(not flying) end)
	up.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then holdingUp = true end
	end)
	up.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then holdingUp = false end
	end)
	up.MouseLeave:Connect(function() holdingUp = false end)

	down.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then holdingDown = true end
	end)
	down.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then holdingDown = false end
	end)
	down.MouseLeave:Connect(function() holdingDown = false end)

	plus.MouseButton1Click:Connect(function()
		speeds = math.min(speeds + 1, 20)
		speed.Text = tostring(speeds)
	end)
	mine.MouseButton1Click:Connect(function()
		speeds = math.max(speeds - 1, 1)
		speed.Text = tostring(speeds)
	end)
	closebutton.MouseButton1Click:Connect(function()
		flying = false
		flySession = flySession + 1
		holdingUp = false
		holdingDown = false
		stopFlyPhysics()
		main:Destroy()
		flySpawned = false
	end)
	mini.MouseButton1Click:Connect(function()
		for _, ch in ipairs(Frame:GetChildren()) do
			if ch:IsA("GuiObject") and ch ~= mini and ch ~= closebutton and ch ~= mini2 then
				ch.Visible = false
			end
		end
		mini.Visible = false
		mini2.Visible = true
		Frame.BackgroundTransparency = 1
		fStroke.Enabled = false
	end)
	mini2.MouseButton1Click:Connect(function()
		for _, ch in ipairs(Frame:GetChildren()) do
			if ch:IsA("GuiObject") and ch ~= mini2 then
				ch.Visible = true
			end
		end
		mini2.Visible = false
		Frame.BackgroundTransparency = 0.08
		fStroke.Enabled = true
	end)
end

--==================================================
-- Tab Chính
--==================================================
local setSpeedRowVal = addStepRow(pageMain, "Tốc độ chạy", walkSpeed, 8, 220, 4, function(v)
	walkSpeed = v
	speedBoostOn = (walkSpeed ~= 16)
	applyMoveStatsNow()
end)

local setJumpRowVal = addStepRow(pageMain, "Lực nhảy", jumpPower, 20, 260, 10, function(v)
	jumpPower = v
	applyMoveStatsNow()
end)

addActionBtn(pageMain, "Khóa tốc độ (Chống reset): BẬT", function(btn)
	speedBoostOn = not speedBoostOn
	btn.Text = speedBoostOn and "Khóa tốc độ (Chống reset): BẬT" or "Khóa tốc độ (Chống reset): TẮT"
	applyMoveStatsNow()
end)
speedBoostOn = true

freezeBtnRef = addActionBtn(pageMain, "Đóng băng: TẮT", function()
	setFrozen(not frozen)
end)

local sitBtnRef = addActionBtn(pageMain, "Ngồi: TẮT", function(btn)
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
			if h and not freecamOn then h:ChangeState(Enum.HumanoidStateType.Jumping) end
		end)
	end
	btn.Text = infJumpOn and "Nhảy vô hạn: BẬT" or "Nhảy vô hạn: TẮT"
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

--==================================================
-- Tab Dịch chuyển
--==================================================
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
				if res then tpTo(CFrame.new(res.Position + Vector3.new(0, 3, 0))) end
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
		row.BackgroundColor3 = THEME.card
		row.BackgroundTransparency = 0.15
		row.BorderSizePixel = 0
		row.ZIndex = 24
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

		local lbl = Instance.new("TextLabel", row)
		lbl.Size = UDim2.new(0.42, 0, 1, 0)
		lbl.Position = UDim2.fromOffset(6, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = "Điểm " .. item.letter
		lbl.TextColor3 = THEME.text
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 10
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 25

		local tpBtn = Instance.new("TextButton", row)
		tpBtn.Size = UDim2.new(0.36, -2, 1, -4)
		tpBtn.Position = UDim2.new(0.43, 0, 0, 2)
		tpBtn.BackgroundColor3 = THEME.accentSoft
		tpBtn.Text = "Dịch chuyển"
		tpBtn.TextColor3 = THEME.text
		tpBtn.Font = Enum.Font.GothamBold
		tpBtn.TextSize = 9
		tpBtn.ZIndex = 25
		Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 5)

		local delBtn = Instance.new("TextButton", row)
		delBtn.Size = UDim2.new(0.20, -2, 1, -4)
		delBtn.Position = UDim2.new(0.79, 0, 0, 2)
		delBtn.BackgroundColor3 = THEME.danger
		delBtn.Text = "Xóa"
		delBtn.TextColor3 = THEME.text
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
	p.Color = THEME.accent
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

--==================================================
-- Tab Người chơi
--==================================================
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
targetBox.BackgroundColor3 = THEME.panel
targetBox.PlaceholderText = "Nhập tên người chơi..."
targetBox.PlaceholderColor3 = THEME.subText
targetBox.Text = ""
targetBox.TextColor3 = THEME.text
targetBox.Font = Enum.Font.Gotham
targetBox.TextSize = 11
targetBox.ClearTextOnFocus = false
targetBox.ZIndex = 8
targetBoxRef = targetBox
Instance.new("UICorner", targetBox).CornerRadius = UDim.new(0, 8)
targetBox:GetPropertyChangedSignal("Text"):Connect(function() targetName = targetBox.Text end)

local picker = Instance.new("ScrollingFrame", pagePlayer)
picker.Size = UDim2.new(1, 0, 0, 54)
picker.BackgroundColor3 = THEME.bg
picker.BorderSizePixel = 0
picker.ScrollBarThickness = 2
picker.AutomaticCanvasSize = Enum.AutomaticSize.Y
picker.CanvasSize = UDim2.new()
picker.ZIndex = 8
Instance.new("UICorner", picker).CornerRadius = UDim.new(0, 8)
Instance.new("UIListLayout", picker).Padding = UDim.new(0, 3)

local function refreshPicker()
	for _, ch in ipairs(picker:GetChildren()) do
		if ch:IsA("TextButton") then ch:Destroy() end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			local b = Instance.new("TextButton", picker)
			b.Size = UDim2.new(1, -4, 0, 22)
			b.BackgroundColor3 = (string.lower(targetName) == string.lower(plr.Name)) and THEME.accentSoft or THEME.card
			b.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
			b.TextColor3 = THEME.text
			b.Font = Enum.Font.GothamSemibold
			b.TextSize = 10
			b.TextXAlignment = Enum.TextXAlignment.Left
			b.ZIndex = 9
			Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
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

--==================================================
-- Tab ESP (GOM TẤT CẢ ESP + THÊM ESP ĐỒ VẬT)
--==================================================
local function clearAllNameTags()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character then
			for _, obj in ipairs(plr.Character:GetDescendants()) do
				if obj.Name == "TduongNameTag" then
					pcall(function() obj:Destroy() end)
				end
			end
		end
	end
end

local function isPlayerModel(model)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character == model then return true end
	end
	return false
end

local function isInsideAnyPlayer(inst)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character and inst:IsDescendantOf(plr.Character) then
			return true
		end
	end
	return false
end

local ITEM_KEYWORDS = { "chest", "coin", "drop", "fruit", "gem", "key", "loot", "box", "crate", "diamond", "gold", "orb", "potion" }
local function isEspItemObject(obj)
	if obj:IsA("Tool") and not isInsideAnyPlayer(obj) then
		return true
	end
	if (obj:IsA("Model") or obj:IsA("BasePart")) and not obj:IsA("Terrain") then
		if obj:IsA("Model") and (obj:FindFirstChildOfClass("Humanoid") or isPlayerModel(obj)) then
			return false
		end
		if isInsideAnyPlayer(obj) then return false end
		local n = string.lower(obj.Name)
		for _, kw in ipairs(ITEM_KEYWORDS) do
			if string.find(n, kw, 1, true) then
				return true
			end
		end
	end
	return false
end

local function refreshNpcEsp()
	local f = workspace:FindFirstChild("TduongNewMenu_NPC_ESP")
	if not npcEspOn then
		if f then f:Destroy() end
		return
	end
	if not f then
		f = Instance.new("Folder")
		f.Name = "TduongNewMenu_NPC_ESP"
		f.Parent = workspace
	end

	local myHrp = getHRP()
	local seen = {}
	local count = 0

	for _, obj in ipairs(workspace:GetDescendants()) do
		if count >= 45 then break end
		if obj:IsA("Humanoid") and obj.Health > 0 then
			local model = obj.Parent
			if model and model:IsA("Model") and not isPlayerModel(model) then
				local anchor = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
				if anchor then
					count = count + 1
					seen[model] = true

					local hl = f:FindFirstChild("NH_" .. tostring(count))
					if not hl then
						hl = Instance.new("Highlight", f)
						hl.Name = "NH_" .. tostring(count)
						hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
						hl.FillColor = Color3.fromRGB(255, 165, 45)
						hl.OutlineColor = THEME.text
						hl.FillTransparency = 0.55
					end
					hl.Adornee = model

					local bb = anchor:FindFirstChild("TduongNpcTag")
					if not bb then
						bb = Instance.new("BillboardGui")
						bb.Name = "TduongNpcTag"
						bb.Size = UDim2.new(0, 160, 0, 22)
						bb.StudsOffset = Vector3.new(0, 2.5, 0)
						bb.AlwaysOnTop = true
						bb.MaxDistance = 350
						bb.ResetOnSpawn = false
						bb.Adornee = anchor
						bb.Parent = anchor

						local tl = Instance.new("TextLabel")
						tl.Name = "TagLabel"
						tl.Size = UDim2.fromScale(1, 1)
						tl.BackgroundColor3 = THEME.panel
						tl.BackgroundTransparency = 0.2
						tl.BorderSizePixel = 0
						tl.TextColor3 = Color3.fromRGB(255, 215, 130)
						tl.Font = Enum.Font.GothamBold
						tl.TextSize = 10
						tl.Parent = bb
						Instance.new("UICorner", tl).CornerRadius = UDim.new(0, 5)
					end

					local dStr = myHrp and string.format(" [%dm]", math.floor((anchor.Position - myHrp.Position).Magnitude + 0.5)) or ""
					local tl = bb:FindFirstChild("TagLabel")
					if tl then
						tl.Text = model.Name .. " (" .. math.floor(obj.Health) .. " HP)" .. dStr
					end
				end
			end
		end
	end

	for _, ch in ipairs(f:GetChildren()) do
		if ch:IsA("Highlight") and (not ch.Adornee or not seen[ch.Adornee]) then
			ch:Destroy()
		end
	end
end

local function refreshItemEsp()
	local f = workspace:FindFirstChild("TduongNewMenu_ITEM_ESP")
	if not itemEspOn then
		if f then f:Destroy() end
		return
	end
	if not f then
		f = Instance.new("Folder")
		f.Name = "TduongNewMenu_ITEM_ESP"
		f.Parent = workspace
	end

	local myHrp = getHRP()
	local seen = {}
	local count = 0

	for _, obj in ipairs(workspace:GetDescendants()) do
		if count >= 40 then break end
		if isEspItemObject(obj) then
			local anchor = obj:IsA("BasePart") and obj or (obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart"))
			if anchor then
				count = count + 1
				seen[obj] = true

				local hl = f:FindFirstChild("IH_" .. tostring(count))
				if not hl then
					hl = Instance.new("Highlight", f)
					hl.Name = "IH_" .. tostring(count)
					hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					hl.FillColor = Color3.fromRGB(48, 224, 196)
					hl.OutlineColor = Color3.fromRGB(255, 255, 255)
					hl.FillTransparency = 0.45
				end
				hl.Adornee = obj

				local bb = anchor:FindFirstChild("TduongItemTag")
				if not bb then
					bb = Instance.new("BillboardGui")
					bb.Name = "TduongItemTag"
					bb.Size = UDim2.new(0, 150, 0, 20)
					bb.StudsOffset = Vector3.new(0, 2, 0)
					bb.AlwaysOnTop = true
					bb.MaxDistance = 400
					bb.ResetOnSpawn = false
					bb.Adornee = anchor
					bb.Parent = anchor

					local tl = Instance.new("TextLabel")
					tl.Name = "TagLabel"
					tl.Size = UDim2.fromScale(1, 1)
					tl.BackgroundColor3 = THEME.panel
					tl.BackgroundTransparency = 0.2
					tl.BorderSizePixel = 0
					tl.TextColor3 = Color3.fromRGB(115, 255, 228)
					tl.Font = Enum.Font.GothamBold
					tl.TextSize = 10
					tl.Parent = bb
					Instance.new("UICorner", tl).CornerRadius = UDim.new(0, 5)
				end

				local dStr = myHrp and string.format(" [%dm]", math.floor((anchor.Position - myHrp.Position).Magnitude + 0.5)) or ""
				local tl = bb:FindFirstChild("TagLabel")
				if tl then
					tl.Text = "★ " .. obj.Name .. dStr
				end
			end
		end
	end

	for _, ch in ipairs(f:GetChildren()) do
		if ch:IsA("Highlight") and (not ch.Adornee or not seen[ch.Adornee]) then
			ch:Destroy()
		end
	end
end

local function refreshEsp()
	local f = workspace:FindFirstChild("TduongNewMenu_ESP")
	if not espOn then
		if f then f:Destroy() end
	else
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
			local n = string.match(ch.Name, "^HL_(.+)$")
			if not n or not active[n] then ch:Destroy() end
		end
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player and plr.Character then
				local hl = f:FindFirstChild("HL_" .. plr.Name)
				if not hl then
					hl = Instance.new("Highlight", f)
					hl.Name = "HL_" .. plr.Name
					hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					hl.FillColor = THEME.accent
					hl.OutlineColor = THEME.text
					hl.FillTransparency = 0.5
				end
				hl.Adornee = plr.Character
			end
		end
	end

	if not nameEspOn then
		clearAllNameTags()
	else
		local myHrp = getHRP()
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player and plr.Character then
				local anchorPart = plr.Character:FindFirstChild("Head") or plr.Character:FindFirstChild("HumanoidRootPart")
				local tHrp = plr.Character:FindFirstChild("HumanoidRootPart") or anchorPart
				if anchorPart then
					local bb = anchorPart:FindFirstChild("TduongNameTag")
					if not bb then
						bb = Instance.new("BillboardGui")
						bb.Name = "TduongNameTag"
						bb.Size = UDim2.new(0, 170, 0, 26)
						bb.StudsOffset = Vector3.new(0, 2.8, 0)
						bb.AlwaysOnTop = true
						bb.MaxDistance = math.huge
						bb.ResetOnSpawn = false
						bb.Adornee = anchorPart
						bb.Parent = anchorPart

						local tl = Instance.new("TextLabel")
						tl.Name = "TagLabel"
						tl.Size = UDim2.fromScale(1, 1)
						tl.BackgroundColor3 = THEME.panel
						tl.BackgroundTransparency = 0.15
						tl.BorderSizePixel = 0
						tl.TextColor3 = THEME.text
						tl.Font = Enum.Font.GothamBold
						tl.TextSize = 11
						tl.TextScaled = false
						tl.Parent = bb
						Instance.new("UICorner", tl).CornerRadius = UDim.new(0, 6)
					else
						bb.Adornee = anchorPart
					end

					local dStr = (myHrp and tHrp) and string.format(" [%dm]", math.floor((tHrp.Position - myHrp.Position).Magnitude + 0.5)) or ""
					local tl = bb:FindFirstChild("TagLabel")
					if tl then
						tl.Text = tostring(plr.DisplayName) .. dStr
					end
				end
			end
		end
	end

	refreshNpcEsp()
	refreshItemEsp()
end

local lastEspTick = 0
local function syncEspLoop()
	if espConn then espConn:Disconnect() espConn = nil end
	refreshEsp()
	if espOn or nameEspOn or npcEspOn or itemEspOn then
		espConn = RunService.Heartbeat:Connect(function()
			if os.clock() - lastEspTick >= 0.25 then
				lastEspTick = os.clock()
				if espOn or nameEspOn or npcEspOn or itemEspOn then refreshEsp() end
			end
		end)
	end
end

addActionBtn(pageEsp, "Nhìn xuyên người (ESP): TẮT", function(btn)
	espOn = not espOn
	syncEspLoop()
	btn.Text = espOn and "Nhìn xuyên người (ESP): BẬT" or "Nhìn xuyên người (ESP): TẮT"
end)

addActionBtn(pageEsp, "Hiện tên & khoảng cách: TẮT", function(btn)
	nameEspOn = not nameEspOn
	syncEspLoop()
	btn.Text = nameEspOn and "Hiện tên & khoảng cách: BẬT" or "Hiện tên & khoảng cách: TẮT"
end)

addActionBtn(pageEsp, "ESP NPC / Quái vật: TẮT", function(btn)
	npcEspOn = not npcEspOn
	syncEspLoop()
	btn.Text = npcEspOn and "ESP NPC / Quái vật: BẬT" or "ESP NPC / Quái vật: TẮT"
end)

addActionBtn(pageEsp, "ESP Đồ vật (Tool / Chest / Loot): TẮT", function(btn)
	itemEspOn = not itemEspOn
	syncEspLoop()
	btn.Text = itemEspOn and "ESP Đồ vật (Tool / Chest / Loot): BẬT" or "ESP Đồ vật (Tool / Chest / Loot): TẮT"
end)

--==================================================
-- Tab Hiển thị
--==================================================
addActionBtn(pageVis, "Góc nhìn thứ 3 (Mở khóa): TẮT", function(btn)
	thirdPersonOn = not thirdPersonOn
	if thirdPersonOn then
		if not oldCameraBackup then
			oldCameraBackup = {
				CameraMode = player.CameraMode,
				MaxZoom = player.CameraMaxZoomDistance,
				MinZoom = player.CameraMinZoomDistance,
			}
		end
		applyThirdPersonNow()
	elseif oldCameraBackup then
		pcall(function()
			player.CameraMode = oldCameraBackup.CameraMode
			player.CameraMaxZoomDistance = oldCameraBackup.MaxZoom
			player.CameraMinZoomDistance = oldCameraBackup.MinZoom
		end)
		oldCameraBackup = nil
	end
	btn.Text = thirdPersonOn and "Góc nhìn thứ 3 (Mở khóa): BẬT" or "Góc nhìn thứ 3 (Mở khóa): TẮT"
end)

addStepRow(pageVis, "Khoảng cách góc nhìn 3", thirdPersonDist, 8, 120, 4, function(v)
	thirdPersonDist = v
	applyThirdPersonNow()
end)

addStepRow(pageVis, "Tốc độ Freecam", freecamSpeed, 20, 400, 20, function(v)
	freecamSpeed = v
end)

local function lockCharacterForFreecam(enable)
	local hum = getHum()
	local hrp = getHRP()
	if enable then
		if hum then
			savedHumWalk = hum.WalkSpeed
			savedHumJump = hum.JumpPower
			hum.WalkSpeed = 0
			hum.JumpPower = 0
		end
		if hrp then
			fcAnchorCFrame = hrp.CFrame
			hrp.Anchored = true
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end
	else
		syncCharacterAnchor()
		if hrp then
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end
		if hum then
			hum.WalkSpeed = savedHumWalk or walkSpeed
			hum.JumpPower = savedHumJump or jumpPower
		end
		savedHumWalk = nil
		savedHumJump = nil
		fcAnchorCFrame = nil
	end
end

local function stopFreecam()
	freecamOn = false
	activeLookTouchId = nil
	lastLookScreenPos = nil
	for k in pairs(padDirState) do padDirState[k] = false end
	if freecamRenderConn then freecamRenderConn:Disconnect() freecamRenderConn = nil end
	if freecamInputConn then freecamInputConn:Disconnect() freecamInputConn = nil end
	if freecamEndConn then freecamEndConn:Disconnect() freecamEndConn = nil end
	freecamPadFrame.Visible = false
	lockCharacterForFreecam(false)
	local cam = workspace.CurrentCamera
	local hum = getHum()
	if cam then
		cam.CameraType = Enum.CameraType.Custom
		if hum then cam.CameraSubject = hum end
	end
end

addActionBtn(pageVis, "Freecam: TẮT", function(btn)
	if freecamOn then
		stopFreecam()
		btn.Text = "Freecam: TẮT"
		return
	end

	local cam = workspace.CurrentCamera
	if not cam then return end

	freecamOn = true
	activeLookTouchId = nil
	lastLookScreenPos = nil
	setMiniMenuVisible(freecamPadFrame, DEFAULT_POS.freecamPad, true)
	lockCharacterForFreecam(true)

	fcPos = cam.CFrame.Position
	local look = cam.CFrame.LookVector
	fcYaw = math.atan2(-look.X, -look.Z)
	fcPitch = math.clamp(math.asin(math.clamp(look.Y, -1, 1)), -math.rad(82), math.rad(82))
	cam.CameraType = Enum.CameraType.Scriptable

	freecamInputConn = UIS.InputChanged:Connect(function(inp, gp)
		if not freecamOn or gp then return end
		if inp.UserInputType == Enum.UserInputType.Touch then
			if activeLookTouchId == nil then
				activeLookTouchId = inp
				lastLookScreenPos = Vector2.new(inp.Position.X, inp.Position.Y)
			elseif activeLookTouchId == inp then
				local cur = Vector2.new(inp.Position.X, inp.Position.Y)
				if lastLookScreenPos then
					local dx = cur.X - lastLookScreenPos.X
					local dy = cur.Y - lastLookScreenPos.Y
					fcYaw = fcYaw - dx * 0.0048
					fcPitch = math.clamp(fcPitch - dy * 0.0048, -math.rad(82), math.rad(82))
				end
				lastLookScreenPos = cur
			end
		elseif inp.UserInputType == Enum.UserInputType.MouseMovement then
			if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) or UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
				fcYaw = fcYaw - inp.Delta.X * 0.004
				fcPitch = math.clamp(fcPitch - inp.Delta.Y * 0.004, -math.rad(82), math.rad(82))
			end
		end
	end)

	freecamEndConn = UIS.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch and activeLookTouchId == inp then
			activeLookTouchId = nil
			lastLookScreenPos = nil
		end
	end)

	freecamRenderConn = RunService.RenderStepped:Connect(function(dt)
		if not freecamOn or not cam then return end
		local curHum = getHum()
		local curHrp = getHRP()
		if curHum then
			if curHum.WalkSpeed ~= 0 then curHum.WalkSpeed = 0 end
			if curHum.JumpPower ~= 0 then curHum.JumpPower = 0 end
		end
		if curHrp and fcAnchorCFrame then
			curHrp.Anchored = true
			curHrp.CFrame = fcAnchorCFrame
			curHrp.AssemblyLinearVelocity = Vector3.zero
		end

		local horizLen = math.cos(fcPitch)
		local dir = Vector3.new(-math.sin(fcYaw) * horizLen, math.sin(fcPitch), -math.cos(fcYaw) * horizLen).Unit
		local right = Vector3.new(math.cos(fcYaw), 0, -math.sin(fcYaw)).Unit
		local upVec = right:Cross(dir).Unit

		local move = Vector3.zero
		if padDirState.fwd or UIS:IsKeyDown(Enum.KeyCode.W) then move = move + dir end
		if padDirState.back or UIS:IsKeyDown(Enum.KeyCode.S) then move = move - dir end
		if padDirState.right or UIS:IsKeyDown(Enum.KeyCode.D) then move = move + right end
		if padDirState.left or UIS:IsKeyDown(Enum.KeyCode.A) then move = move - right end
		if padDirState.up or UIS:IsKeyDown(Enum.KeyCode.Space) then move = move + upVec end
		if padDirState.down or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - upVec end

		if move.Magnitude > 0 then
			fcPos = fcPos + move.Unit * (freecamSpeed * dt)
		end
		cam.CameraType = Enum.CameraType.Scriptable
		cam.CFrame = CFrame.lookAt(fcPos, fcPos + dir)
	end)

	btn.Text = "Freecam: BẬT"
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
	xrayToken = xrayToken + 1
	local myToken = xrayToken

	if xrayOn then
		btn.Text = "X-Ray: Đang quét..."
		task.spawn(function()
			xrayBackup = {}
			local c = getChar()
			local desc = workspace:GetDescendants()
			for i = 1, #desc do
				if not xrayOn or xrayToken ~= myToken then return end
				local obj = desc[i]
				if obj:IsA("BasePart") and not obj:IsA("Terrain") then
					if not (c and obj:IsDescendantOf(c)) and obj.Transparency < 0.7 then
						local parent = obj.Parent
						if not (parent and parent:FindFirstChildOfClass("Humanoid")) then
							xrayBackup[obj] = obj.LocalTransparencyModifier
							obj.LocalTransparencyModifier = 0.72
						end
					end
				end
				if i % 600 == 0 then RunService.Heartbeat:Wait() end
			end
			if xrayOn and xrayToken == myToken then
				btn.Text = "Xuyên tường map (X-Ray): BẬT"
			end
		end)
	else
		for obj, mod in pairs(xrayBackup) do
			if obj and obj.Parent then pcall(function() obj.LocalTransparencyModifier = mod end) end
		end
		xrayBackup = {}
		btn.Text = "Xuyên tường map (X-Ray): TẮT"
	end
end)

local function isWaterLikePart(part)
	if not part:IsA("BasePart") or part:IsA("Terrain") then return false end
	if part.Material == Enum.Material.Water then return true end
	local n = string.lower(part.Name)
	return string.find(n, "water", 1, true) ~= nil or string.find(n, "ocean", 1, true) ~= nil or string.find(n, "sea", 1, true) ~= nil
end

addActionBtn(pageVis, "Nhìn xuyên nước: TẮT", function(btn)
	waterXrayOn = not waterXrayOn
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if waterXrayOn then
		if terrain then
			pcall(function()
				oldTerrainWater = { WaterTransparency = terrain.WaterTransparency, WaterWaveSize = terrain.WaterWaveSize }
				terrain.WaterTransparency = 1
				terrain.WaterWaveSize = 0
			end)
		end
		waterPartBackup = {}
		for _, obj in ipairs(workspace:GetDescendants()) do
			if isWaterLikePart(obj) then
				waterPartBackup[obj] = { Transparency = obj.Transparency, LocalTransparencyModifier = obj.LocalTransparencyModifier }
				pcall(function()
					obj.Transparency = 1
					obj.LocalTransparencyModifier = 1
				end)
			end
		end
		btn.Text = "Nhìn xuyên nước: BẬT"
	else
		if terrain and oldTerrainWater then
			pcall(function()
				terrain.WaterTransparency = oldTerrainWater.WaterTransparency
				terrain.WaterWaveSize = oldTerrainWater.WaterWaveSize
			end)
		end
		for obj, bak in pairs(waterPartBackup) do
			if obj and obj.Parent then
				pcall(function()
					obj.Transparency = bak.Transparency
					obj.LocalTransparencyModifier = bak.LocalTransparencyModifier
				end)
			end
		end
		waterPartBackup = {}
		btn.Text = "Nhìn xuyên nước: TẮT"
	end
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

local function applyFullbrightNow()
	Lighting.Brightness = 2.8
	Lighting.ClockTime = 14
	Lighting.GlobalShadows = false
	Lighting.Ambient = Color3.fromRGB(215, 215, 215)
	Lighting.OutdoorAmbient = Color3.fromRGB(215, 215, 215)
	Lighting.ExposureCompensation = 0.25
end

addActionBtn(pageVis, "Sáng toàn map: TẮT", function(btn)
	fullbrightOn = not fullbrightOn
	if fullbrightConn then fullbrightConn:Disconnect() fullbrightConn = nil end
	if fullbrightOn then
		if not oldLight then
			oldLight = {
				Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
				GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient,
				OutdoorAmbient = Lighting.OutdoorAmbient, ExposureCompensation = Lighting.ExposureCompensation,
			}
		end
		applyFullbrightNow()
		fullbrightConn = RunService.RenderStepped:Connect(function() if fullbrightOn then applyFullbrightNow() end end)
	elseif oldLight then
		Lighting.Brightness = oldLight.Brightness
		Lighting.ClockTime = oldLight.ClockTime
		Lighting.GlobalShadows = oldLight.GlobalShadows
		Lighting.Ambient = oldLight.Ambient
		Lighting.OutdoorAmbient = oldLight.OutdoorAmbient
		Lighting.ExposureCompensation = oldLight.ExposureCompensation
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

--==================================================
-- Tab Aim
--==================================================
local aimEnabled, aimModeNearest, aimWallCheckOn, aimShowFovOn = false, true, false, true
local aimPartName = "Head"
local aimFovRadius, aimSmoothness = 110, 18
local aimManualTargetName = ""

local aimStatusCard = Instance.new("Frame", pageAim)
aimStatusCard.Size = UDim2.new(1, 0, 0, 28)
aimStatusCard.BackgroundColor3 = THEME.panel
aimStatusCard.BorderSizePixel = 0
aimStatusCard.ZIndex = 7
Instance.new("UICorner", aimStatusCard).CornerRadius = UDim.new(0, 8)

local aimStatusLbl = Instance.new("TextLabel", aimStatusCard)
aimStatusLbl.Size = UDim2.new(1, -12, 1, 0)
aimStatusLbl.Position = UDim2.fromOffset(6, 0)
aimStatusLbl.BackgroundTransparency = 1
aimStatusLbl.Text = "Mục tiêu: Đang tắt"
aimStatusLbl.TextColor3 = THEME.text
aimStatusLbl.Font = Enum.Font.GothamBold
aimStatusLbl.TextSize = 10
aimStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
aimStatusLbl.TextTruncate = Enum.TextTruncate.AtEnd
aimStatusLbl.ZIndex = 8

local function isAimPlayerAlive(plr)
	if not plr or plr == player then return false end
	local char = plr.Character
	if not char then return false end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local part = char:FindFirstChild(aimPartName) or char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
	return (hum and hum.Health > 0 and part ~= nil)
end

local function getAimPart(plr)
	local char = plr and plr.Character
	if not char then return nil end
	return char:FindFirstChild(aimPartName) or char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
end

local function isAimVisible(cam, targetPos, targetChar)
	if not aimWallCheckOn then return true end
	local origin = cam.CFrame.Position
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character }
	local res = workspace:Raycast(origin, targetPos - origin, params)
	if not res then return true end
	return (targetChar and res.Instance:IsDescendantOf(targetChar)) or false
end

local function findAimManualPlayer()
	local queryName = (aimManualTargetName ~= "") and aimManualTargetName or targetName
	if queryName == "" then return nil end
	local q = string.lower(queryName)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and (string.find(string.lower(plr.Name), q, 1, true) or string.find(string.lower(plr.DisplayName), q, 1, true)) then
			if isAimPlayerAlive(plr) then return plr end
		end
	end
	return nil
end

local function getBestAimTarget(cam)
	if not cam then return nil, nil end
	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	if not aimModeNearest then
		local mPlr = findAimManualPlayer()
		local mPart = mPlr and getAimPart(mPlr)
		if mPart and isAimVisible(cam, mPart.Position, mPlr.Character) then return mPlr, mPart end
		return nil, nil
	end
	local bestPlr, bestPart, bestDist = nil, nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if isAimPlayerAlive(plr) then
			local part = getAimPart(plr)
			if part then
				local screenPt, onScreen = cam:WorldToViewportPoint(part.Position)
				if onScreen and screenPt.Z > 0 then
					local d2d = (Vector2.new(screenPt.X, screenPt.Y) - center).Magnitude
					if d2d <= aimFovRadius and d2d < bestDist and isAimVisible(cam, part.Position, plr.Character) then
						bestDist, bestPlr, bestPart = d2d, plr, part
					end
				end
			end
		end
	end
	return bestPlr, bestPart
end

addActionBtn(pageAim, "Bật / Tắt Aim: TẮT", function(btn)
	aimEnabled = not aimEnabled
	btn.Text = aimEnabled and "Bật / Tắt Aim: BẬT" or "Bật / Tắt Aim: TẮT"
	btn.BackgroundColor3 = aimEnabled and THEME.accent or THEME.card
	btn.TextColor3 = THEME.text
	if not aimEnabled then aimStatusLbl.Text = "Mục tiêu: Đang tắt" end
end)

addActionBtn(pageAim, "Chế độ: Gần tâm FOV", function(btn)
	aimModeNearest = not aimModeNearest
	btn.Text = aimModeNearest and "Chế độ: Gần tâm FOV" or "Chế độ: Tên mục tiêu"
end)

addActionBtn(pageAim, "Khóa bộ phận: Đầu (Head)", function(btn)
	if aimPartName == "Head" then
		aimPartName = "HumanoidRootPart"
		btn.Text = "Khóa bộ phận: Thân (HRP)"
	else
		aimPartName = "Head"
		btn.Text = "Khóa bộ phận: Đầu (Head)"
	end
end)

addActionBtn(pageAim, "Check vật cản: TẮT", function(btn)
	aimWallCheckOn = not aimWallCheckOn
	btn.Text = aimWallCheckOn and "Check vật cản: BẬT" or "Check vật cản: TẮT"
end)

addActionBtn(pageAim, "Vòng FOV Aim: BẬT", function(btn)
	aimShowFovOn = not aimShowFovOn
	btn.Text = aimShowFovOn and "Vòng FOV Aim: BẬT" or "Vòng FOV Aim: TẮT"
end)

addStepRow(pageAim, "Bán kính FOV Aim", aimFovRadius, 40, 320, 15, function(v) aimFovRadius = v end)
addStepRow(pageAim, "Độ mượt bám", aimSmoothness, 2, 100, 4, function(v) aimSmoothness = v end)

local aimTargetBox = Instance.new("TextBox", pageAim)
aimTargetBox.Size = UDim2.new(1, 0, 0, 30)
aimTargetBox.BackgroundColor3 = THEME.panel
aimTargetBox.PlaceholderText = "Tên người chơi (nếu chọn Tên mục tiêu)..."
aimTargetBox.PlaceholderColor3 = THEME.subText
aimTargetBox.Text = ""
aimTargetBox.TextColor3 = THEME.text
aimTargetBox.Font = Enum.Font.Gotham
aimTargetBox.TextSize = 11
aimTargetBox.ClearTextOnFocus = false
aimTargetBox.ZIndex = 8
Instance.new("UICorner", aimTargetBox).CornerRadius = UDim.new(0, 8)
aimTargetBox:GetPropertyChangedSignal("Text"):Connect(function() aimManualTargetName = aimTargetBox.Text end)

--==================================================
-- Tab Nhạc
--==================================================
local musicVolume, musicLooped = 1.0, true
local currentMusicId, currentMusicName = "", "Chưa phát"
local musicSound = Instance.new("Sound")
musicSound.Name = "TduongMenuMusic"
musicSound.Volume = musicVolume
musicSound.Looped = musicLooped
musicSound.Parent = SoundService

local statusCard = Instance.new("Frame", pageMusic)
statusCard.Size = UDim2.new(1, 0, 0, 34)
statusCard.BackgroundColor3 = THEME.panel
statusCard.BorderSizePixel = 0
statusCard.ZIndex = 7
Instance.new("UICorner", statusCard).CornerRadius = UDim.new(0, 8)

local musicStatusLbl = Instance.new("TextLabel", statusCard)
musicStatusLbl.Size = UDim2.new(1, -14, 1, 0)
musicStatusLbl.Position = UDim2.fromOffset(7, 0)
musicStatusLbl.BackgroundTransparency = 1
musicStatusLbl.Text = "Đang phát: Chưa phát"
musicStatusLbl.TextColor3 = THEME.text
musicStatusLbl.Font = Enum.Font.GothamBold
musicStatusLbl.TextSize = 11
musicStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
musicStatusLbl.TextTruncate = Enum.TextTruncate.AtEnd
musicStatusLbl.ZIndex = 8

local function cleanSoundId(raw)
	if not raw then return "" end
	return string.match(tostring(raw), "%d+") or ""
end

local pauseBtnRef = nil
local function updateMusicUI()
	local stateTxt = (currentMusicId == "") and "" or (musicSound.IsPlaying and "▶ " or "❚❚ ")
	musicStatusLbl.Text = "Đang phát: " .. stateTxt .. currentMusicName
	if pauseBtnRef then pauseBtnRef.Text = musicSound.IsPlaying and "Tạm dừng" or "Tiếp tục" end
end

local function playMusicById(rawId, customName)
	local idNum = cleanSoundId(rawId)
	if idNum == "" then musicStatusLbl.Text = "Lỗi: ID nhạc không hợp lệ" return end
	currentMusicId, currentMusicName = idNum, customName or ("ID: " .. idNum)
	musicStatusLbl.Text = "Đang tải: " .. currentMusicName .. "..."
	pcall(function()
		musicSound:Stop()
		musicSound.SoundId = "rbxassetid://" .. idNum
		musicSound.Volume = musicVolume
		musicSound.Looped = musicLooped
		musicSound:Play()
	end)
	if not customName then
		task.spawn(function()
			local ok, info = pcall(function() return MarketplaceService:GetProductInfo(tonumber(idNum), Enum.InfoType.Asset) end)
			if ok and info and info.Name and currentMusicId == idNum then
				currentMusicName = info.Name .. " (" .. idNum .. ")"
				updateMusicUI()
			end
		end)
	end
	updateMusicUI()
end

local ctrlRow = Instance.new("Frame", pageMusic)
ctrlRow.Size = UDim2.new(1, 0, 0, 30)
ctrlRow.BackgroundTransparency = 1
ctrlRow.ZIndex = 7

pauseBtnRef = Instance.new("TextButton", ctrlRow)
pauseBtnRef.Size = UDim2.new(0.5, -3, 1, 0)
pauseBtnRef.BackgroundColor3 = THEME.cardHover
pauseBtnRef.Text = "Tạm dừng"
pauseBtnRef.TextColor3 = THEME.text
pauseBtnRef.Font = Enum.Font.GothamBold
pauseBtnRef.TextSize = 11
pauseBtnRef.ZIndex = 8
Instance.new("UICorner", pauseBtnRef).CornerRadius = UDim.new(0, 8)
pauseBtnRef.Activated:Connect(function()
	if currentMusicId == "" then return end
	if musicSound.IsPlaying then musicSound:Pause() else musicSound:Resume() end
	updateMusicUI()
end)

local stopMusicBtn = Instance.new("TextButton", ctrlRow)
stopMusicBtn.Size = UDim2.new(0.5, -3, 1, 0)
stopMusicBtn.Position = UDim2.new(0.5, 3, 0, 0)
stopMusicBtn.BackgroundColor3 = THEME.danger
stopMusicBtn.Text = "Dừng hẳn"
stopMusicBtn.TextColor3 = THEME.text
stopMusicBtn.Font = Enum.Font.GothamBold
stopMusicBtn.TextSize = 11
stopMusicBtn.ZIndex = 8
Instance.new("UICorner", stopMusicBtn).CornerRadius = UDim.new(0, 8)
stopMusicBtn.Activated:Connect(function()
	pcall(function() musicSound:Stop() end)
	currentMusicId, currentMusicName = "", "Chưa phát"
	updateMusicUI()
end)

addStepRow(pageMusic, "Âm lượng (%)", 100, 0, 200, 10, function(v)
	musicVolume = v / 100
	musicSound.Volume = musicVolume
end)

addActionBtn(pageMusic, "Lặp lại bài: BẬT", function(btn)
	musicLooped = not musicLooped
	musicSound.Looped = musicLooped
	btn.Text = musicLooped and "Lặp lại bài: BẬT" or "Lặp lại bài: TẮT"
end)

addActionBtn(pageMusic, "Xuất danh sách ra file .TXT", function(btn)
	if not canWriteFile then
		btn.Text = "Executor không hỗ trợ ghi file"
		task.delay(1.4, function() if btn then btn.Text = "Xuất danh sách ra file .TXT" end end)
		return
	end
	local ok = exportMusicListToTxt(MUSIC_LIST)
	btn.Text = ok and ("Đã xuất: " .. MUSIC_TXT_PATH) or "Xuất file .TXT thất bại"
	task.delay(1.6, function() if btn then btn.Text = "Xuất danh sách ra file .TXT" end end)
end)

local musicListBox = Instance.new("ScrollingFrame", pageMusic)
musicListBox.Size = UDim2.new(1, 0, 0, 96)
musicListBox.BackgroundColor3 = THEME.bg
musicListBox.BorderSizePixel = 0
musicListBox.ScrollBarThickness = 2
musicListBox.AutomaticCanvasSize = Enum.AutomaticSize.Y
musicListBox.CanvasSize = UDim2.new()
musicListBox.ZIndex = 7
Instance.new("UICorner", musicListBox).CornerRadius = UDim.new(0, 8)
Instance.new("UIListLayout", musicListBox).Padding = UDim.new(0, 4)

local mListPad = Instance.new("UIPadding", musicListBox)
mListPad.PaddingTop, mListPad.PaddingBottom = UDim.new(0, 4), UDim.new(0, 4)
mListPad.PaddingLeft, mListPad.PaddingRight = UDim.new(0, 4), UDim.new(0, 4)

local function rebuildMusicList()
	for _, ch in ipairs(musicListBox:GetChildren()) do
		if ch:IsA("TextButton") then ch:Destroy() end
	end
	for idx, item in ipairs(MUSIC_LIST) do
		local b = Instance.new("TextButton", musicListBox)
		b.Size = UDim2.new(1, 0, 0, 26)
		b.BackgroundColor3 = THEME.card
		b.Text = string.format("  %d. %s  [%s]", idx, item.name, item.id)
		b.TextColor3 = THEME.text
		b.Font = Enum.Font.GothamSemibold
		b.TextSize = 10
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.TextTruncate = Enum.TextTruncate.AtEnd
		b.ZIndex = 8
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
		b.Activated:Connect(function() playMusicById(item.id, item.name) end)
	end
end
rebuildMusicList()

local musicIdBox = Instance.new("TextBox", pageMusic)
musicIdBox.Size = UDim2.new(1, 0, 0, 30)
musicIdBox.BackgroundColor3 = THEME.panel
musicIdBox.PlaceholderText = "Dán Sound ID vào đây (VD: 1843529601)..."
musicIdBox.PlaceholderColor3 = THEME.subText
musicIdBox.Text = ""
musicIdBox.TextColor3 = THEME.text
musicIdBox.Font = Enum.Font.Gotham
musicIdBox.TextSize = 11
musicIdBox.ClearTextOnFocus = false
musicIdBox.ZIndex = 8
Instance.new("UICorner", musicIdBox).CornerRadius = UDim.new(0, 8)

local inputBtnRow = Instance.new("Frame", pageMusic)
inputBtnRow.Size = UDim2.new(1, 0, 0, 30)
inputBtnRow.BackgroundTransparency = 1
inputBtnRow.ZIndex = 7

local playInputBtn = Instance.new("TextButton", inputBtnRow)
playInputBtn.Size = UDim2.new(0.55, -3, 1, 0)
playInputBtn.BackgroundColor3 = THEME.accent
playInputBtn.Text = "Phát ID đã nhập"
playInputBtn.TextColor3 = THEME.text
playInputBtn.Font = Enum.Font.GothamBold
playInputBtn.TextSize = 11
playInputBtn.ZIndex = 8
Instance.new("UICorner", playInputBtn).CornerRadius = UDim.new(0, 8)
playInputBtn.Activated:Connect(function() playMusicById(musicIdBox.Text, nil) end)

local saveInputBtn = Instance.new("TextButton", inputBtnRow)
saveInputBtn.Size = UDim2.new(0.45, -3, 1, 0)
saveInputBtn.Position = UDim2.new(0.55, 3, 0, 0)
saveInputBtn.BackgroundColor3 = THEME.accentSoft
saveInputBtn.Text = "+ Lưu danh sách"
saveInputBtn.TextColor3 = THEME.text
saveInputBtn.Font = Enum.Font.GothamBold
saveInputBtn.TextSize = 10
saveInputBtn.ZIndex = 8
Instance.new("UICorner", saveInputBtn).CornerRadius = UDim.new(0, 8)
saveInputBtn.Activated:Connect(function()
	local idNum = cleanSoundId(musicIdBox.Text)
	if idNum == "" then return end
	for _, item in ipairs(MUSIC_LIST) do
		if item.id == idNum then
			saveInputBtn.Text = "Đã có sẵn"
			task.delay(1.2, function() if saveInputBtn then saveInputBtn.Text = "+ Lưu danh sách" end end)
			return
		end
	end
	local entry = { name = "Bài lưu #" .. tostring(#MUSIC_LIST + 1), id = idNum }
	table.insert(MUSIC_LIST, entry)
	saveMusicListToFile(MUSIC_LIST)
	exportMusicListToTxt(MUSIC_LIST)
	rebuildMusicList()
	task.spawn(function()
		local ok, info = pcall(function() return MarketplaceService:GetProductInfo(tonumber(idNum), Enum.InfoType.Asset) end)
		if ok and info and info.Name then
			entry.name = info.Name
			saveMusicListToFile(MUSIC_LIST)
			exportMusicListToTxt(MUSIC_LIST)
			rebuildMusicList()
		end
	end)
	saveInputBtn.Text = canUseFS and "Đã lưu file!" or "Đã lưu tạm!"
	task.delay(1.2, function() if saveInputBtn then saveInputBtn.Text = "+ Lưu danh sách" end end)
end)

--==================================================
-- Tab Biểu cảm
--==================================================
addActionBtn(pageEmote, "Mở tduong emote", function(btn)
	if emoteLoaded then btn.Text = "Đã chạy tduong emote" return end
	local ok, src = pcall(function()
		return game:HttpGet("https://raw.githubusercontent.com/Gazer-Ha/Free-emote/refs/heads/main/Delta%20mad%20stuffs")
	end)
	if ok and type(src) == "string" then
		local fn = loadstring(src)
		if fn then pcall(fn) emoteLoaded = true btn.Text = "Đã chạy tduong emote" return end
	end
	btn.Text = "Lỗi tải tduong emote"
end)

--==================================================
-- Tab Trêu chọc
--==================================================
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
				syncCharacterAnchor()
				task.wait(0.18)
			end
			syncCharacterAnchor()
		end)
	else
		syncCharacterAnchor()
	end
	btn.Text = fakeLagOn and "Fake lag (Giả lag): BẬT" or "Fake lag (Giả lag): TẮT"
end)

local spinReverse, spinOn = false, false
addActionBtn(pageTroll, "Xoay vòng vòng: TẮT", function(btn)
	spinOn = not spinOn
	if spinConn then spinConn:Disconnect() spinConn = nil end
	if spinOn then
		spinConn = RunService.RenderStepped:Connect(function(dt)
			local hrp = getHRP()
			if spinOn and hrp then
				hrp.CFrame = hrp.CFrame * CFrame.Angles(0, spinSpeed * (spinReverse and -1 or 1) * dt, 0)
			end
		end)
	end
	btn.Text = spinOn and "Xoay vòng vòng: BẬT" or "Xoay vòng vòng: TẮT"
end)

addActionBtn(pageTroll, "Xoay đảo chiều: TẮT", function(btn)
	spinReverse = not spinReverse
	btn.Text = spinReverse and "Xoay đảo chiều: BẬT" or "Xoay đảo chiều: TẮT"
end)

addStepRow(pageTroll, "Tốc độ xoay", spinSpeed, 2, 40, 2, function(v) spinSpeed = v end)

--==================================================
-- Tab Cài đặt (FPS/HUD, Reset, Rejoin, Đổi màu)
--==================================================
addActionBtn(pageSettings, "Bảng thông số (FPS / Ping / Tọa độ): TẮT", function(btn)
	local nextOn = not hudFrame.Visible
	setMiniMenuVisible(hudFrame, DEFAULT_POS.hud, nextOn)
	btn.Text = nextOn and "Bảng thông số (FPS / Ping / Tọa độ): BẬT" or "Bảng thông số (FPS / Ping / Tọa độ): TẮT"
end)

addActionBtn(pageSettings, "Hồi sinh nhân vật (Reset)", function()
	local h = getHum()
	if h then h.Health = 0 end
end)

addActionBtn(pageSettings, "Vào lại máy chủ (Rejoin Server)", function()
	TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
end)

addActionBtn(pageSettings, "Đặt lại chỉ số mặc định", function()
	walkSpeed, jumpPower, fovVal = 16, 50, 70
	setSpeedRowVal(16)
	setJumpRowVal(50)
	frozen, sitting, layDownOn = false, false, false
	syncFreezeBtn()
	if sitBtnRef then sitBtnRef.Text = "Ngồi: TẮT" end
	local h = getHum()
	if h then
		h.WalkSpeed = freecamOn and 0 or 16
		h.UseJumpPower = true
		h.JumpPower = freecamOn and 0 or 50
		h.Sit = false
		h.PlatformStand = false
	end
	syncCharacterAnchor()
	if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = 70 end
end)

local themeLbl = Instance.new("TextLabel", pageSettings)
themeLbl.Size = UDim2.new(1, 0, 0, 18)
themeLbl.BackgroundTransparency = 1
themeLbl.Text = "ĐỔI MÀU MENU"
themeLbl.TextColor3 = THEME.subText
themeLbl.Font = Enum.Font.GothamBold
themeLbl.TextSize = 10
themeLbl.TextXAlignment = Enum.TextXAlignment.Left
themeLbl.ZIndex = 7

local themeRow1 = Instance.new("Frame", pageSettings)
themeRow1.Size = UDim2.new(1, 0, 0, 28)
themeRow1.BackgroundTransparency = 1
themeRow1.ZIndex = 7
local tr1 = Instance.new("UIListLayout", themeRow1)
tr1.FillDirection = Enum.FillDirection.Horizontal
tr1.Padding = UDim.new(0, 4)

local themeRow2 = Instance.new("Frame", pageSettings)
themeRow2.Size = UDim2.new(1, 0, 0, 28)
themeRow2.BackgroundTransparency = 1
themeRow2.ZIndex = 7
local tr2 = Instance.new("UIListLayout", themeRow2)
tr2.FillDirection = Enum.FillDirection.Horizontal
tr2.Padding = UDim.new(0, 4)

local function addThemeChip(parent, text, key, widthScale)
	local b = Instance.new("TextButton", parent)
	b.Size = UDim2.new(widthScale, -3, 1, 0)
	b.BackgroundColor3 = THEMES[key].accentSoft
	b.Text = text
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.ZIndex = 8
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	local st = Instance.new("UIStroke", b)
	st.Color = THEMES[key].accent
	st.Thickness = 1
	b.Activated:Connect(function() applyThemeByKey(key) end)
end

addThemeChip(themeRow1, "Đỏ", "Crimson", 0.33)
addThemeChip(themeRow1, "Xanh dương", "CyberBlue", 0.33)
addThemeChip(themeRow1, "Xanh lá", "Emerald", 0.33)
addThemeChip(themeRow2, "Tím", "Violet", 0.5)
addThemeChip(themeRow2, "Vàng cam", "Gold", 0.5)

--==================================================
-- VÒNG LẶP CHÍNH
--==================================================
RunService.Heartbeat:Connect(function() applyMoveStatsNow() end)

RunService.RenderStepped:Connect(function(dt)
	if hudFrame.Visible then
		local fps = dt > 0 and math.floor(1 / dt + 0.5) or 60
		local ping = 0
		pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
		local hrp = getHRP()
		local posStr = hrp and string.format("%d, %d, %d", math.floor(hrp.Position.X), math.floor(hrp.Position.Y), math.floor(hrp.Position.Z)) or "0, 0, 0"
		hudLabel.Text = string.format("FPS: %d | Ping: %dms\nTọa độ: %s", fps, ping, posStr)
	end

	applyThirdPersonNow()

	local cam = workspace.CurrentCamera
	if cam then
		aimFovCircle.Visible = aimShowFovOn and (aimEnabled or (mainFrame.Visible and pages["Aim"].Visible))
		aimFovCircle.Size = UDim2.fromOffset(aimFovRadius * 2, aimFovRadius * 2)
		aimFovCircle.Position = UDim2.fromOffset(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)

		if aimEnabled and not freecamOn and not specOn then
			local targetPlr, targetPart = getBestAimTarget(cam)
			if targetPlr and targetPart then
				aimStatusLbl.Text = "Đang khóa: " .. targetPlr.DisplayName .. " (@" .. targetPlr.Name .. ")"
				local curCF = cam.CFrame
				local goalCF = CFrame.lookAt(curCF.Position, targetPart.Position)
				local alpha = math.clamp(1 - math.exp(-aimSmoothness * 0.35 * math.max(dt, 1/120)), 0.05, 1)
				cam.CFrame = curCF:Lerp(goalCF, alpha)
			else
				aimStatusLbl.Text = "Mục tiêu: Không tìm thấy trong FOV"
			end
		end
	end
end)

player.CharacterAdded:Connect(function(char)
	if freecamOn then stopFreecam() end
	local hum = char:WaitForChild("Humanoid", 3)
	if hum then applyMoveStatsNow() end
	applyThirdPersonNow()
	if frozen or fakeLagOn then
		task.wait(0.2)
		syncCharacterAnchor()
	end
	if nameEspOn or espOn or npcEspOn or itemEspOn then
		task.wait(0.3)
		refreshEsp()
	end
end)

hideBtn.Activated:Connect(function()
	mainFrame.Visible = false
	reopenBtn.Position = DEFAULT_POS.reopen
	reopenBtn.Visible = true
end)

reopenBtn.Activated:Connect(function()
	mainFrame.Position = DEFAULT_POS.main
	mainFrame.Visible = true
	reopenBtn.Visible = false
end)

makeDraggable(mainFrame, topBar)
makeDraggable(reopenBtn, reopenBtn)
makeDraggable(hudFrame, hudFrame)
makeDraggable(infoCardGui, infoCardGui)
makeDraggable(freezeMiniFrame, freezeMiniTitle)
makeDraggable(portalMenuFrame, portalTitle)
makeDraggable(freecamPadFrame, fcPadTitle)

selectTab("Chính")
gui.Enabled = true
mainFrame.Visible = true
