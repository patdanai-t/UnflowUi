--!strict
-- UNFLOW UI | A reusable, client-side Roblox UI library.
-- Place this ModuleScript in ReplicatedStorage and require it from a LocalScript.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Library = {}
Library.__index = Library

Library.Theme = {
	Background = Color3.fromRGB(5, 20, 42),
	Panel = Color3.fromRGB(9, 35, 65),
	PanelLight = Color3.fromRGB(13, 52, 86),
	PanelDeep = Color3.fromRGB(7, 27, 52),
	Stroke = Color3.fromRGB(46, 203, 248),
	Accent = Color3.fromRGB(22, 211, 250),
	AccentDark = Color3.fromRGB(0, 143, 211),
	Text = Color3.fromRGB(239, 249, 255),
	Muted = Color3.fromRGB(150, 189, 216),
	Green = Color3.fromRGB(53, 229, 149),
	Red = Color3.fromRGB(239, 72, 104),
}

local function new(className: string, properties: {[string]: any}?, parent: Instance?): Instance
	local object = Instance.new(className)
	if properties then
		for key, value in pairs(properties) do
			(object :: any)[key] = value
		end
	end
	if parent then object.Parent = parent end
	return object
end

local function corner(parent: Instance, radius: number?)
	new("UICorner", {CornerRadius = UDim.new(0, radius or 12)}, parent)
end

local function stroke(parent: Instance, color: Color3?, transparency: number?, thickness: number?)
	new("UIStroke", {
		Color = color or Library.Theme.Stroke,
		Transparency = transparency or 0.35,
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function text(parent: Instance, value: string, size: number, color: Color3?, bold: boolean?)
	return new("TextLabel", {
		BackgroundTransparency = 1,
		Text = value,
		TextColor3 = color or Library.Theme.Text,
		Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium,
		TextSize = size,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = true,
	}, parent)
end

local function button(parent: Instance, name: string, properties: {[string]: any}?)
	local props = properties or {}
	props.Name = name
	props.AutoButtonColor = false
	props.Text = props.Text or ""
	props.Font = props.Font or Enum.Font.GothamMedium
	return new("TextButton", props, parent) :: TextButton
end

local function tween(object: Instance, duration: number, properties: {[string]: any})
	TweenService:Create(object, TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), properties):Play()
end

local function addGradient(parent: Instance, first: Color3, last: Color3, rotation: number?)
	new("UIGradient", {
		Color = ColorSequence.new(first, last),
		Rotation = rotation or 90,
	}, parent)
end

local function createCard(parent: Instance, titleText: string, subtitle: string, icon: string?)
	local card = new("Frame", {
		BackgroundColor3 = Library.Theme.Panel,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, parent)
	corner(card, 14)
	stroke(card, Library.Theme.Accent, 0.62, 4)
	stroke(card, Library.Theme.Stroke, 0.12, 1.4)
	addGradient(card, Library.Theme.PanelLight, Library.Theme.PanelDeep)
	local iconLabel = text(card, icon or "✦", 22, Library.Theme.Accent, true)
	iconLabel.Position = UDim2.fromOffset(14, 8)
	iconLabel.Size = UDim2.fromOffset(30, 28)
	local title = text(card, titleText, 15, Library.Theme.Text, true)
	title.Position = UDim2.fromOffset(52, 7)
	title.Size = UDim2.new(1, -64, 0, 25)
	local sub = text(card, subtitle, 11, Library.Theme.Muted, false)
	sub.Position = UDim2.fromOffset(52, 30)
	sub.Size = UDim2.new(1, -64, 0, 18)
	local body = new("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 56),
		Size = UDim2.new(1, -24, 1, -66),
	}, card)
	return card, body
end

function Library.new(options: {[string]: any}?)
	local self = setmetatable({}, Library)
	self.Options = options or {}
	self.Name = self.Options.Name or "UNFLOW"
	self.Subtitle = self.Options.Subtitle or "Flow Beyond Limits"
	self.LogoImage = self.Options.LogoImage or ""
	self.HeaderImage = self.Options.HeaderImage or ""
	self.HeroImage = self.Options.HeroImage or ""
	self.AvatarImage = self.Options.AvatarImage or ""
	self.Unloaded = false
	self._connections = {}
	self._tabs = {}
	self._selectedTab = nil

	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local gui = new("ScreenGui", {
		Name = "UnflowUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 30,
	}, playerGui) :: ScreenGui
	self.Gui = gui

	local shell = new("Frame", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.52),
		Size = UDim2.fromScale(0.94, 0.86),
		BackgroundColor3 = Library.Theme.Background,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, gui) :: Frame
	self.Window = shell
	corner(shell, 20)
	stroke(shell, Library.Theme.Accent, 0.58, 6)
	stroke(shell, Library.Theme.Accent, 0.04, 1.5)
	addGradient(shell, Color3.fromRGB(10, 39, 72), Library.Theme.Background)
	new("UISizeConstraint", {MinSize = Vector2.new(320, 120), MaxSize = Vector2.new(1320, 840)}, shell)

	local top = new("Frame", {
		Name = "TopBar",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 78),
	}, shell)
	if self.HeaderImage ~= "" then
		new("ImageLabel", {
			Name = "HeaderArtwork", BackgroundTransparency = 1, Image = self.HeaderImage,
			ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, -5), Size = UDim2.fromOffset(500, 88),
		}, top)
	else
		local brand = text(top, self.Name, 31, Library.Theme.Text, true)
		brand.AnchorPoint = Vector2.new(0.5, 0)
		brand.Position = UDim2.new(0.5, 0, 0, -1)
		brand.Size = UDim2.fromOffset(360, 43)
		brand.TextXAlignment = Enum.TextXAlignment.Center
		brand.TextStrokeColor3 = Library.Theme.AccentDark
		brand.TextStrokeTransparency = 0.35
		local tagline = text(top, self.Subtitle, 10, Library.Theme.Accent, true)
		tagline.AnchorPoint = Vector2.new(0.5, 0)
		tagline.Position = UDim2.new(0.5, 0, 0, 43)
		tagline.Size = UDim2.fromOffset(310, 18)
		tagline.TextXAlignment = Enum.TextXAlignment.Center
	end
	if self.LogoImage ~= "" then
		new("ImageLabel", {Name = "SmallLogo", BackgroundTransparency = 1, Image = self.LogoImage, ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(14, 6), Size = UDim2.fromOffset(62, 62)}, top)
	end
	local controls = new("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12),
		Size = UDim2.fromOffset(126, 38),
	}, top)
	local minimize = button(controls, "Minimize", {Text = "—", TextSize = 18, TextColor3 = Library.Theme.Text, BackgroundColor3 = Library.Theme.PanelLight, Size = UDim2.fromOffset(36, 34), Position = UDim2.fromOffset(0, 0)})
	corner(minimize, 9); stroke(minimize, Library.Theme.Stroke, 0.6)
	local hide = button(controls, "Hide", {Text = "□", TextSize = 16, TextColor3 = Library.Theme.Text, BackgroundColor3 = Library.Theme.PanelLight, Size = UDim2.fromOffset(36, 34), Position = UDim2.fromOffset(44, 0)})
	corner(hide, 9); stroke(hide, Library.Theme.Stroke, 0.6)
	local close = button(controls, "Close", {Text = "×", TextSize = 23, TextColor3 = Library.Theme.Text, BackgroundColor3 = Color3.fromRGB(91, 33, 65), Size = UDim2.fromOffset(36, 34), Position = UDim2.fromOffset(88, 0)})
	corner(close, 9); stroke(close, Library.Theme.Red, 0.3)

	local layout = new("Frame", {
		Name = "Layout",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 78),
		Size = UDim2.new(1, -24, 1, -90),
	}, shell)
	local nav = new("Frame", {
		Name = "Navigation",
		BackgroundColor3 = Library.Theme.PanelDeep,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 172, 1, 0),
	}, layout)
	corner(nav, 16); stroke(nav, Library.Theme.Stroke, 0.5)
	local profile = new("Frame", {BackgroundColor3 = Library.Theme.PanelLight, BorderSizePixel = 0, Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 0, 92)}, nav)
	corner(profile, 12)
	local avatar = new("ImageLabel", {
		Name = "Avatar",
		BackgroundColor3 = Library.Theme.Panel,
		Image = self.AvatarImage ~= "" and self.AvatarImage or "rbxthumb://type=AvatarHeadShot&id=" .. tostring(player.UserId) .. "&w=150&h=150",
		Position = UDim2.fromOffset(10, 11),
		Size = UDim2.fromOffset(66, 66),
		ScaleType = Enum.ScaleType.Crop,
	}, profile)
	corner(avatar, 34); stroke(avatar, Library.Theme.Accent, 0.1, 2)
	local userName = text(profile, player.DisplayName, 11, Library.Theme.Text, true)
	userName.Position = UDim2.fromOffset(84, 17); userName.Size = UDim2.new(1, -89, 0, 20)
	local libraryText = text(profile, "UI Library", 9, Library.Theme.Muted, false)
	libraryText.Position = UDim2.fromOffset(84, 38); libraryText.Size = UDim2.new(1, -89, 0, 16)
	local premium = text(profile, "✦  PREMIUM", 9, Library.Theme.Accent, true)
	premium.Position = UDim2.fromOffset(84, 58); premium.Size = UDim2.new(1, -89, 0, 18)
	local search = new("TextBox", {
		Name = "Search",
		PlaceholderText = "⌕   Search tabs...",
		PlaceholderColor3 = Library.Theme.Muted,
		Text = "",
		TextColor3 = Library.Theme.Text,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		BackgroundColor3 = Library.Theme.Background,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(10, 112),
		Size = UDim2.new(1, -20, 0, 34),
	}, nav) :: TextBox
	corner(search, 10); stroke(search, Library.Theme.Stroke, 0.7)
	local navList = new("ScrollingFrame", {
		Name = "TabList",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(8, 156),
		Size = UDim2.new(1, -16, 1, -216),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Library.Theme.Accent,
	}, nav)
	new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, navList)
	local homeButton = button(navList, "Home", {
		Text = "⌂   Home",
		TextSize = 12,
		TextColor3 = Library.Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundColor3 = Library.Theme.AccentDark,
		Size = UDim2.new(1, -4, 0, 38),
		LayoutOrder = 0,
	})
	corner(homeButton, 10); stroke(homeButton, Library.Theme.Accent, 0.1, 1.4)
	addGradient(homeButton, Color3.fromRGB(29, 208, 245), Color3.fromRGB(0, 122, 204), 0)
	local session = new("Frame", {BackgroundColor3 = Library.Theme.PanelLight, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -10), Size = UDim2.new(1, -20, 0, 48)}, nav)
	corner(session, 11)
	text(session, "◷   SESSION", 9, Library.Theme.Muted, true).Position = UDim2.fromOffset(10, 4)
	local status = text(session, "●  UI Ready", 10, Library.Theme.Green, true)
	status.Position = UDim2.fromOffset(10, 23); status.Size = UDim2.new(1, -20, 0, 18)

	local main = new("Frame", {
		Name = "Content",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(184, 0),
		Size = UDim2.new(1, -184, 1, 0),
	}, layout)
	self._navList = navList
	self._main = main
	self._search = search
	self._status = status
	self._homeButton = homeButton
	table.insert(self._connections, homeButton.Activated:Connect(function()
		self:_setPage(self._home)
		for _, entry in ipairs(self._tabs) do
			tween(entry.Button, 0.14, {BackgroundTransparency = 1, TextColor3 = Library.Theme.Muted})
		end
		tween(homeButton, 0.14, {BackgroundTransparency = 0, TextColor3 = Library.Theme.Text})
	end))
	self._minimized = false
	self._savedSize = shell.Size

	local function setVisible(value: boolean)
		gui.Enabled = value
	end
	table.insert(self._connections, minimize.Activated:Connect(function()
		self._minimized = not self._minimized
		if self._minimized then
			self._savedSize = shell.Size
			tween(shell, 0.22, {Size = UDim2.fromScale(0.34, 0.11)})
			layout.Visible = false
		else
			layout.Visible = true
			tween(shell, 0.22, {Size = self._savedSize})
		end
	end))
	table.insert(self._connections, hide.Activated:Connect(function() setVisible(false) end))
	table.insert(self._connections, close.Activated:Connect(function() self:Destroy() end))

	-- Drag the window from its header, while keeping the hit area away from controls.
	local dragging = false
	local dragInput: InputObject? = nil
	local dragStart: Vector2? = nil
	local startPosition: UDim2? = nil
	table.insert(self._connections, top.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true; dragStart = input.Position; startPosition = shell.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end))
	table.insert(self._connections, top.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
	end))
	table.insert(self._connections, UserInputService.InputChanged:Connect(function(input)
		if dragging and dragInput == input and dragStart and startPosition then
			local delta = input.Position - dragStart
			shell.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
		end
	end))
	table.insert(self._connections, search:GetPropertyChangedSignal("Text"):Connect(function()
		local query = string.lower(search.Text)
		for _, child in ipairs(navList:GetChildren()) do
			if child:IsA("TextButton") then child.Visible = query == "" or string.find(string.lower(child.Name), query, 1, true) ~= nil end
		end
	end))

	self:_makeHome()
	return self
end

function Library:_makeHome()
	local main = self._main :: Frame
	local home = new("Frame", {Name = "Home", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)}, main)
	self._home = home
	local center = new("Frame", {Name = "Dashboard", BackgroundTransparency = 1, Size = UDim2.new(0.73, -7, 1, -68)}, home)
	local hero = new("Frame", {BackgroundColor3 = Library.Theme.PanelLight, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 116), ClipsDescendants = true}, center)
	corner(hero, 16); stroke(hero, Library.Theme.Accent, 0.08, 1.5)
	addGradient(hero, Color3.fromRGB(3, 112, 174), Color3.fromRGB(7, 36, 76), 0)
	if self.HeroImage ~= "" then
		new("ImageLabel", {Name = "HeroArtwork", BackgroundTransparency = 1, Image = self.HeroImage, ScaleType = Enum.ScaleType.Crop, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.new(0.45, 0, 1, -8)}, hero)
	else
		local splash = new("Frame", {BackgroundColor3 = Color3.fromRGB(28, 176, 230), BackgroundTransparency = 0.78, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -22, 0.5, 0), Size = UDim2.new(0.35, 0, 0, 92), Rotation = -12}, hero)
		corner(splash, 42)
		local sparkle = text(hero, "✦", 42, Color3.fromRGB(133, 240, 255), true)
		sparkle.Position = UDim2.new(1, -72, 0, 8); sparkle.Size = UDim2.fromOffset(58, 58)
	end
	local welcome = text(hero, "Welcome back!", 24, Library.Theme.Text, true)
	welcome.Position = UDim2.fromOffset(24, 22); welcome.Size = UDim2.new(0.58, -24, 0, 34)
	local detail = text(hero, "Unlock your full potential with " .. self.Name .. ".", 12, Color3.fromRGB(174, 229, 249), false)
	detail.Position = UDim2.fromOffset(25, 61); detail.Size = UDim2.new(0.6, -25, 0, 22)
	local grid = new("Frame", {BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 127), Size = UDim2.new(1, 0, 1, -127)}, center)
	new("UIGridLayout", {
		CellPadding = UDim2.fromOffset(10, 10),
		CellSize = UDim2.new(0.5, -5, 0.5, -5),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, grid)
	self._homeGrid = grid
	self:_makeFeatureCard(grid)
	self:_makePlayerCard(grid)
	local spacer = new("Frame", {Name = "GridSpacer", BackgroundTransparency = 1, LayoutOrder = 3}, grid)
	local misc = self:_makeMiscCard(grid)
	misc.LayoutOrder = 4
	local rail = new("Frame", {Name = "QuickSettings", BackgroundTransparency = 1, Position = UDim2.new(0.75, 0, 0, 0), Size = UDim2.new(0.25, 0, 1, -68)}, home)
	new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, rail)
	self:_makeAppearanceCard(rail)
	self:_makeKeybindCard(rail)
	self:_makeFooter(home)
	self:_setPage(home)
end

local function homeCard(parent: Instance, name: string, titleText: string, subtitle: string, icon: string, size: UDim2, order: number)
	local card, body = createCard(parent, titleText, subtitle, icon)
	card.Name = name; card.Size = size; card.LayoutOrder = order
	return card, body
end

local function homeRow(parent: Instance, name: string, height: number)
	local row = new("Frame", {Name = name, BackgroundColor3 = Library.Theme.PanelDeep, BackgroundTransparency = 0.1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, height)}, parent)
	corner(row, 9); return row
end

local function homeSwitch(parent: Instance, name: string, position: UDim2, initial: boolean?, callback: ((boolean) -> ())?)
	local on = initial == true
	local control = button(parent, name, {BackgroundColor3 = on and Library.Theme.Accent or Color3.fromRGB(53, 76, 101), Position = position, Size = UDim2.fromOffset(42, 23)})
	corner(control, 12)
	local knob = new("Frame", {BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = on and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(17, 17)}, control)
	corner(knob, 9)
	control.Activated:Connect(function()
		on = not on
		tween(control, 0.14, {BackgroundColor3 = on and Library.Theme.Accent or Color3.fromRGB(53, 76, 101)})
		tween(knob, 0.14, {Position = on and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)})
		if callback then callback(on) end
	end)
	return control
end

local function homeSliderRow(parent: Instance, name: string, labelText: string, valueText: string, fraction: number)
	local row = homeRow(parent, name, 48)
	local label = text(row, labelText, 10, Library.Theme.Text, true)
	label.Position = UDim2.fromOffset(10, 2); label.Size = UDim2.new(0.7, -10, 0, 18)
	local value = text(row, valueText, 10, Library.Theme.Text, true)
	value.TextXAlignment = Enum.TextXAlignment.Right; value.Position = UDim2.new(1, -52, 0, 2); value.Size = UDim2.fromOffset(42, 18)
	local track = new("Frame", {BackgroundColor3 = Color3.fromRGB(75, 104, 132), BorderSizePixel = 0, Position = UDim2.new(0, 10, 1, -13), Size = UDim2.new(1, -20, 0, 5)}, row)
	corner(track, 4)
	local fill = new("Frame", {BackgroundColor3 = Library.Theme.Accent, BorderSizePixel = 0, Size = UDim2.new(fraction, 0, 1, 0)}, track)
	corner(fill, 4)
	local knob = new("Frame", {BackgroundColor3 = Library.Theme.Text, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(fraction, 0, 0.5, 0), Size = UDim2.fromOffset(14, 14)}, track)
	corner(knob, 7); stroke(knob, Library.Theme.Accent, 0, 1.5)
	return row
end

function Library:_makeFeatureCard(parent: Instance)
	local card, body = homeCard(parent, "MainFeatures", "Main Features", "Essential game enhancements", "●", UDim2.new(0.5, -5, 0.5, -5), 1)
	local list = new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, body)
	local features = {
		{"Auto Farm", "Automatically farm items", true, "F"},
		{"Auto Quest", "Complete quests automatically", false, "T"},
		{"Auto Collect", "Collect drops & chests", true, "G"},
		{"Fast Attack", "Reduce attack cooldown", false, "R"},
		{"Inf Stamina", "Unlimited stamina", true, "V"},
	}
	for index, item in ipairs(features) do
		local row = homeRow(body, "Feature" .. index, 42); row.LayoutOrder = index
		local title = text(row, item[1], 10, Library.Theme.Text, true)
		title.Position = UDim2.fromOffset(9, 3); title.Size = UDim2.new(0.5, -8, 0, 16)
		local desc = text(row, item[2], 8, Library.Theme.Muted, false)
		desc.Position = UDim2.fromOffset(9, 20); desc.Size = UDim2.new(0.56, -8, 0, 15)
		homeSwitch(row, "Toggle", UDim2.new(1, -106, 0.5, -11), item[3], function(value)
			self:SetStatus(item[1] .. (value and " enabled" or " disabled"))
		end)
		local key = button(row, "Keybind", {Text = item[4], TextSize = 10, TextColor3 = Library.Theme.Text, BackgroundColor3 = Library.Theme.PanelLight, Position = UDim2.new(1, -55, 0.5, -13), Size = UDim2.fromOffset(31, 26)})
		corner(key, 7); stroke(key, Library.Theme.Stroke, 0.48)
		local gear = text(row, "+", 15, Library.Theme.Muted, true)
		gear.TextXAlignment = Enum.TextXAlignment.Center; gear.Position = UDim2.new(1, -23, 0, 0); gear.Size = UDim2.fromOffset(20, 42)
	end
	return card
end

function Library:_makePlayerCard(parent: Instance)
	local card, body = homeCard(parent, "PlayerSettings", "Player Settings", "Customize your abilities", "P", UDim2.new(0.5, -5, 0.5, -5), 2)
	local list = new("UIListLayout", {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder}, body)
	homeSliderRow(body, "WalkSpeed", "Walk Speed", "120", 0.58).LayoutOrder = 1
	homeSliderRow(body, "JumpPower", "Jump Power", "100", 0.43).LayoutOrder = 2
	homeSliderRow(body, "Gravity", "Gravity", "196", 0.61).LayoutOrder = 3
	return card
end

function Library:_makeMiscCard(parent: Instance)
	local card, body = homeCard(parent, "MiscSettings", "Misc Settings", "Additional customization", "⚙", UDim2.new(0.5, -5, 0.5, -5), 4)
	local list = new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, body)
	homeSliderRow(body, "FOV", "FOV", "90", 0.55).LayoutOrder = 1
	for index, labelText in ipairs({"No Clip", "Fly"}) do
		local row = homeRow(body, "MiscToggle" .. index, 38); row.LayoutOrder = index + 1
		local label = text(row, labelText, 10, Library.Theme.Text, true)
		label.Position = UDim2.fromOffset(9, 0); label.Size = UDim2.new(0.56, -8, 1, 0)
		homeSwitch(row, "Toggle", UDim2.new(1, -55, 0.5, -11), false, function(value)
			self:SetStatus(labelText .. (value and " enabled" or " disabled"))
		end)
		local key = button(row, "Keybind", {Text = index == 1 and "C" or "Z", TextSize = 10, TextColor3 = Library.Theme.Text, BackgroundColor3 = Library.Theme.PanelLight, Position = UDim2.new(1, -103, 0.5, -12), Size = UDim2.fromOffset(34, 24)})
		corner(key, 7)
	end
	return card
end

function Library:_makeAppearanceCard(parent: Instance)
	local card, body = homeCard(parent, "Appearance", "Appearance", "Style & theme", "●", UDim2.new(1, 0, 0.55, -5), 1)
	local list = new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, body)
	local theme = homeRow(body, "Theme", 34); theme.LayoutOrder = 1
	text(theme, "Theme", 10, Library.Theme.Text, true).Position = UDim2.fromOffset(8, 0)
	local themeButton = button(theme, "ThemeSelect", {Text = "UNFLOW (Default)  ▾", TextSize = 9, TextColor3 = Library.Theme.Accent, BackgroundColor3 = Library.Theme.PanelLight, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0), Size = UDim2.new(0.56, 0, 0, 25)})
	corner(themeButton, 7); stroke(themeButton, Library.Theme.Stroke, 0.55)
	local colors = homeRow(body, "AccentColors", 38); colors.LayoutOrder = 2
	text(colors, "Accent Color", 9, Library.Theme.Text, true).Position = UDim2.fromOffset(8, 0)
	local swatches = {Library.Theme.Accent, Color3.fromRGB(208, 75, 228), Color3.fromRGB(0, 211, 222), Color3.fromRGB(0, 163, 224), Color3.fromRGB(245, 250, 255)}
	for index, color in ipairs(swatches) do
		local swatch = button(colors, "Swatch" .. index, {BackgroundColor3 = color, Position = UDim2.new(0.43 + (index - 1) * 0.115, 0, 0.5, -10), Size = UDim2.fromOffset(20, 20)})
		corner(swatch, 12); if index == 1 then stroke(swatch, Library.Theme.Text, 0, 2) end
	end
	for index, labelText in ipairs({"UI Blur", "Animations", "Rainbow Mode"}) do
		local row = homeRow(body, "AppearanceToggle" .. index, 34); row.LayoutOrder = index + 2
		local label = text(row, labelText, 10, Library.Theme.Text, true); label.Position = UDim2.fromOffset(8, 0); label.Size = UDim2.new(0.7, -8, 1, 0)
		homeSwitch(row, "Toggle", UDim2.new(1, -45, 0.5, -11), index < 3)
	end
	return card
end

function Library:_makeKeybindCard(parent: Instance)
	local card, body = homeCard(parent, "Keybinds", "Keybinds", "K", UDim2.new(1, 0, 0.43, -5), 2)
	local list = new("UIListLayout", {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder}, body)
	for index, item in ipairs({{"Open/Close UI", "RightShift"}, {"Toggle Menu", "Insert"}, {"Screenshot", "P"}}) do
		local row = homeRow(body, "Keybind" .. index, 36); row.LayoutOrder = index
		local label = text(row, item[1], 9, Library.Theme.Text, true); label.Position = UDim2.fromOffset(8, 0); label.Size = UDim2.new(0.57, -8, 1, 0)
		local key = button(row, "Key", {Text = item[2], TextSize = 9, TextColor3 = Library.Theme.Accent, BackgroundColor3 = Library.Theme.PanelLight, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0), Size = UDim2.new(0.42, -4, 0, 26)})
		corner(key, 8); stroke(key, Library.Theme.Stroke, 0.55)
		local settings = text(row, "+", 14, Library.Theme.Muted, true); settings.TextXAlignment = Enum.TextXAlignment.Center; settings.Position = UDim2.new(1, -21, 0, 0); settings.Size = UDim2.fromOffset(18, 36)
	end
	return card
end

function Library:_makeFooter(parent: Instance)
	local footer = new("Frame", {Name = "Footer", BackgroundColor3 = Library.Theme.PanelDeep, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 58)}, parent)
	corner(footer, 13); stroke(footer, Library.Theme.Stroke, 0.3, 1.2); addGradient(footer, Library.Theme.PanelLight, Library.Theme.PanelDeep, 0)
	local notice = text(footer, "●   UNFLOW UI Loaded!", 10, Library.Theme.Green, true)
	notice.Position = UDim2.fromOffset(16, 5); notice.Size = UDim2.new(0.45, -16, 0, 20)
	local sub = text(footer, "Enjoy and have fun. Stay safe!", 9, Library.Theme.Muted, false)
	sub.Position = UDim2.fromOffset(17, 25); sub.Size = UDim2.new(0.45, -17, 0, 18)
	local reset = button(footer, "Reset", {Text = "Reset", TextSize = 10, TextColor3 = Library.Theme.Text, BackgroundColor3 = Color3.fromRGB(197, 230, 245), Position = UDim2.new(0.55, 0, 0, 8), Size = UDim2.new(0.16, -5, 0, 40)})
	reset.TextColor3 = Color3.fromRGB(13, 49, 78); corner(reset, 11)
	reset.Activated:Connect(function() self:SetStatus("Settings reset") end)
	local save = button(footer, "Save", {Text = "Save", TextSize = 10, TextColor3 = Library.Theme.Text, BackgroundColor3 = Library.Theme.AccentDark, Position = UDim2.new(0.72, 0, 0, 8), Size = UDim2.new(0.16, -5, 0, 40)})
	corner(save, 11); save.Activated:Connect(function() self:SetStatus("Settings saved") end)
	local unload = button(footer, "Unload", {Text = "Unload", TextSize = 10, TextColor3 = Library.Theme.Text, BackgroundColor3 = Color3.fromRGB(190, 39, 77), Position = UDim2.new(0.89, 0, 0, 8), Size = UDim2.new(0.105, 0, 0, 40)})
	corner(unload, 11); unload.Activated:Connect(function() self:Destroy() end)
	self._footerNotice = notice
end

function Library:_setPage(page: Frame)
	if self._home then self._home.Visible = page == self._home end
	for _, tab in ipairs(self._tabs) do tab.Page.Visible = tab.Page == page end
	self._selectedTab = page
end

function Library:AddTab(name: string, icon: string?)
	assert(not self.Unloaded, "UNFLOW UI has been unloaded")
	local index = #self._tabs + 1
	local navButton = button(self._navList, name, {
		Name = name,
		Text = (icon or "◇") .. "   " .. name,
		TextSize = 12,
		TextColor3 = Library.Theme.Muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundColor3 = Library.Theme.PanelDeep,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -4, 0, 38),
		LayoutOrder = index,
	})
	corner(navButton, 10)
	local page = new("ScrollingFrame", {
		Name = name .. "Page",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Library.Theme.Accent,
		Visible = false,
	}, self._main) :: ScrollingFrame
	local pageList = new("UIListLayout", {Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder}, page)
	new("UIPadding", {PaddingRight = UDim.new(0, 5), PaddingBottom = UDim.new(0, 8)}, page)
	local tab = {Name = name, Button = navButton, Page = page, Layout = pageList, Library = self}
	table.insert(self._tabs, tab)
	navButton.Activated:Connect(function()
		self:_setPage(page)
		tween(self._homeButton, 0.14, {BackgroundTransparency = 1, TextColor3 = Library.Theme.Muted})
		for _, entry in ipairs(self._tabs) do
			local selected = entry.Page == page
			tween(entry.Button, 0.14, {BackgroundTransparency = selected and 0 or 1, BackgroundColor3 = selected and Library.Theme.AccentDark or Library.Theme.PanelDeep, TextColor3 = selected and Library.Theme.Text or Library.Theme.Muted})
		end
		self._home.Visible = false
	end)
	return tab
end

function Library:AddSection(tab, name: string, subtitle: string?)
	local card, body = createCard(tab.Page, name, subtitle or "Customize your settings", "✦")
	card.Size = UDim2.new(1, -4, 0, 0)
	card.AutomaticSize = Enum.AutomaticSize.Y
	body.Size = UDim2.new(1, -24, 0, 0)
	body.AutomaticSize = Enum.AutomaticSize.Y
	local layout = new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, body)
	new("UIPadding", {PaddingBottom = UDim.new(0, 4)}, body)
	local section = {Tab = tab, Card = card, Body = body, Layout = layout, Library = self}
	return section
end

local function createControlRow(section, titleText: string, description: string?)
	local row = new("Frame", {BackgroundColor3 = Library.Theme.PanelDeep, BackgroundTransparency = 0.12, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, description and 48 or 40)}, section.Body)
	corner(row, 9)
	local title = text(row, titleText, 11, Library.Theme.Text, true)
	title.Position = UDim2.fromOffset(11, description and 5 or 0)
	title.Size = UDim2.new(0.62, -10, 1, description and -18 or 0)
	if description then
		local sub = text(row, description, 9, Library.Theme.Muted, false)
		sub.Position = UDim2.fromOffset(11, 25); sub.Size = UDim2.new(0.7, -10, 0, 16)
	end
	return row
end

function Library:AddButton(section, label: string, callback: (() -> ())?)
	local row = createControlRow(section, label)
	local action = button(row, "Action", {Text = "Open  ›", TextSize = 10, TextColor3 = Library.Theme.Text, BackgroundColor3 = Library.Theme.AccentDark, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -7, 0.5, 0), Size = UDim2.fromOffset(90, 28)})
	corner(action, 8)
	action.Activated:Connect(function() if callback then callback() end end)
	return action
end

function Library:AddDropdown(section, label: string, options: {string}, defaultValue: string?, callback: ((string) -> ())?)
	local selected = defaultValue or options[1] or "Select"
	local row = createControlRow(section, label)
	local choice = button(row, "Dropdown", {Text = selected .. "  ▾", TextSize = 10, TextColor3 = Library.Theme.Text, BackgroundColor3 = Library.Theme.PanelLight, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0.42, 0, 0, 28)})
	corner(choice, 8); stroke(choice, Library.Theme.Stroke, 0.55)
	local popup = new("Frame", {Name = "Options", BackgroundColor3 = Library.Theme.PanelDeep, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), Visible = false}, section.Body)
	corner(popup, 9); stroke(popup, Library.Theme.Stroke, 0.4)
	local list = new("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, popup)
	new("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5)}, popup)
	local expanded = false
	local function setExpanded(value: boolean)
		expanded = value; popup.Visible = true
		tween(popup, 0.12, {Size = UDim2.new(1, 0, 0, value and (#options * 30 + 8) or 0)})
		if not value then task.delay(0.13, function() if not expanded then popup.Visible = false end end) end
	end
	choice.Activated:Connect(function() setExpanded(not expanded) end)
	for index, option in ipairs(options) do
		local optionButton = button(popup, "Option" .. index, {Text = option, TextSize = 10, TextColor3 = Library.Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, BackgroundColor3 = Library.Theme.PanelLight, BackgroundTransparency = 0.25, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = index})
		corner(optionButton, 7)
		optionButton.Activated:Connect(function()
			selected = option; choice.Text = selected .. "  ▾"; setExpanded(false)
			if callback then callback(selected) end
		end)
	end
	return {Get = function() return selected end, Set = function(_, value: string)
		if table.find(options, value) then selected = value; choice.Text = selected .. "  ▾"; if callback then callback(selected) end end
	end, Instance = choice}
end

function Library:AddToggle(section, label: string, description: string?, defaultValue: boolean?, callback: ((boolean) -> ())?)
	local row = createControlRow(section, label, description)
	local toggle = button(row, "Toggle", {BackgroundColor3 = defaultValue and Library.Theme.Accent or Color3.fromRGB(60, 83, 108), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(42, 23)})
	corner(toggle, 12)
	local knob = new("Frame", {BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = defaultValue and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(17, 17)}, toggle)
	corner(knob, 9)
	local value = defaultValue == true
	local control = {Value = value, Instance = toggle}
	function control:Set(nextValue: boolean)
		value = nextValue; control.Value = value
		tween(toggle, 0.14, {BackgroundColor3 = value and Library.Theme.Accent or Color3.fromRGB(60, 83, 108)})
		tween(knob, 0.14, {Position = value and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)})
		if callback then callback(value) end
	end
	toggle.Activated:Connect(function() control:Set(not value) end)
	return control
end

function Library:AddSlider(section, label: string, min: number, max: number, defaultValue: number, callback: ((number) -> ())?)
	assert(max > min, "Slider max must be greater than min")
	local row = createControlRow(section, label)
	row.Size = UDim2.new(1, 0, 0, 58)
	local valueLabel = text(row, tostring(defaultValue), 10, Library.Theme.Text, true)
	valueLabel.TextXAlignment = Enum.TextXAlignment.Right
	valueLabel.Position = UDim2.new(0.7, 0, 0, 4); valueLabel.Size = UDim2.new(0.28, -10, 0, 20)
	local track = button(row, "Track", {BackgroundColor3 = Color3.fromRGB(49, 80, 111), Position = UDim2.new(0, 12, 1, -16), Size = UDim2.new(1, -24, 0, 6)})
	corner(track, 4)
	local fill = new("Frame", {BackgroundColor3 = Library.Theme.Accent, BorderSizePixel = 0, Size = UDim2.new(math.clamp((defaultValue - min) / (max - min), 0, 1), 0, 1, 0)}, track)
	corner(fill, 4)
	local knob = new("Frame", {BackgroundColor3 = Library.Theme.Text, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(fill.Size.X.Scale, 0, 0.5, 0), Size = UDim2.fromOffset(14, 14)}, track)
	corner(knob, 8); stroke(knob, Library.Theme.Accent, 0, 1.5)
	local current = defaultValue
	local function setFromX(x: number)
		local alpha = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		current = math.floor((min + (max - min) * alpha) * 10 + 0.5) / 10
		fill.Size = UDim2.new(alpha, 0, 1, 0); knob.Position = UDim2.new(alpha, 0, 0.5, 0)
		valueLabel.Text = tostring(current)
		if callback then callback(current) end
	end
	local held = false
	track.Activated:Connect(function(input) setFromX(input.Position.X) end)
	track.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then held = true; setFromX(input.Position.X) end end)
	track.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then held = false end end)
	table.insert(section.Library._connections, UserInputService.InputChanged:Connect(function(input) if held and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then setFromX(input.Position.X) end end))
	return {Get = function() return current end, Set = function(_, value: number) setFromX(track.AbsolutePosition.X + track.AbsoluteSize.X * math.clamp((value - min) / (max - min), 0, 1)) end, Instance = track}
end

function Library:AddKeybind(section, label: string, defaultKey: Enum.KeyCode, callback: ((Enum.KeyCode) -> ())?)
	local row = createControlRow(section, label)
	local keyButton = button(row, "Keybind", {Text = defaultKey.Name, TextSize = 10, TextColor3 = Library.Theme.Text, BackgroundColor3 = Library.Theme.PanelLight, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -9, 0.5, 0), Size = UDim2.fromOffset(76, 27)})
	corner(keyButton, 8); stroke(keyButton, Library.Theme.Stroke, 0.5)
	local key = defaultKey
	local listening = false
	keyButton.Activated:Connect(function() listening = true; keyButton.Text = "..." end)
	local connection = UserInputService.InputBegan:Connect(function(input, processed)
		if listening and input.UserInputType == Enum.UserInputType.Keyboard then
			key = input.KeyCode; listening = false; keyButton.Text = key.Name
			if callback then callback(key) end
		elseif not processed and input.KeyCode == key then
			if callback then callback(key) end
		end
	end)
	table.insert(self._connections, connection)
	return {Get = function() return key end, Instance = keyButton}
end

function Library:SetStatus(message: string, color: Color3?)
	if self._status then self._status.Text = "●  " .. message; self._status.TextColor3 = color or Library.Theme.Green end
	if self._footerNotice then self._footerNotice.Text = "●   " .. message; self._footerNotice.TextColor3 = color or Library.Theme.Green end
end

function Library:Show()
	if self.Gui then self.Gui.Enabled = true end
end

function Library:Destroy()
	if self.Unloaded then return end
	self.Unloaded = true
	for _, connection in ipairs(self._connections) do connection:Disconnect() end
	if self.Gui then self.Gui:Destroy() end
end

return Library
