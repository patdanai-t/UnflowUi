--!strict
-- UNFLOW UI | A reusable, client-side Roblox UI library.
-- Place this ModuleScript in ReplicatedStorage and require it from a LocalScript.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Library = {}
Library.__index = Library

Library.Theme = {
	Background = Color3.fromRGB(5, 17, 37),
	Panel = Color3.fromRGB(9, 31, 58),
	PanelLight = Color3.fromRGB(12, 44, 76),
	PanelDeep = Color3.fromRGB(7, 24, 47),
	Stroke = Color3.fromRGB(39, 180, 237),
	Accent = Color3.fromRGB(24, 205, 246),
	AccentDark = Color3.fromRGB(0, 129, 205),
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
	stroke(card, Library.Theme.Stroke, 0.25, 1.2)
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
		Size = UDim2.fromScale(0.88, 0.82),
		BackgroundColor3 = Library.Theme.Background,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, gui) :: Frame
	self.Window = shell
	corner(shell, 20)
	stroke(shell, Library.Theme.Accent, 0.08, 2)
	addGradient(shell, Color3.fromRGB(8, 38, 72), Library.Theme.Background)
	new("UISizeConstraint", {MinSize = Vector2.new(320, 120), MaxSize = Vector2.new(1320, 840)}, shell)

	local top = new("Frame", {
		Name = "TopBar",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 68),
	}, shell)
	local logo = new("ImageLabel", {
		Name = "Logo",
		BackgroundTransparency = 1,
		Image = self.LogoImage,
		ImageTransparency = self.LogoImage == "" and 1 or 0,
		ScaleType = Enum.ScaleType.Fit,
		Position = UDim2.fromOffset(18, 8),
		Size = UDim2.fromOffset(54, 50),
	}, top)
	if self.LogoImage == "" then
		local brand = text(top, self.Name, 29, Library.Theme.Text, true)
		brand.Position = UDim2.fromOffset(24, 4)
		brand.Size = UDim2.fromOffset(250, 38)
		local tagline = text(top, self.Subtitle, 10, Library.Theme.Accent, false)
		tagline.Position = UDim2.fromOffset(27, 37)
		tagline.Size = UDim2.fromOffset(250, 18)
	else
		local tagline = text(top, self.Subtitle, 10, Library.Theme.Accent, false)
		tagline.Position = UDim2.fromOffset(76, 40)
		tagline.Size = UDim2.fromOffset(250, 18)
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
		Position = UDim2.fromOffset(12, 70),
		Size = UDim2.new(1, -24, 1, -82),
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
		Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(player.UserId) .. "&w=150&h=150",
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
	corner(homeButton, 10)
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
	local center = new("Frame", {Name = "Dashboard", BackgroundTransparency = 1, Size = UDim2.new(0.73, -6, 1, 0)}, home)
	local hero = new("Frame", {BackgroundColor3 = Library.Theme.PanelLight, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 108), ClipsDescendants = true}, center)
	corner(hero, 15); stroke(hero, Library.Theme.Accent, 0.15, 1.5)
	addGradient(hero, Color3.fromRGB(5, 100, 163), Color3.fromRGB(10, 32, 69), 0)
	local sparkle = text(hero, "✧", 48, Color3.fromRGB(117, 238, 255), true)
	sparkle.Position = UDim2.new(1, -76, 0, 2); sparkle.Size = UDim2.fromOffset(70, 70)
	local welcome = text(hero, "Welcome back!", 24, Library.Theme.Text, true)
	welcome.Position = UDim2.fromOffset(24, 22); welcome.Size = UDim2.new(0.66, -24, 0, 34)
	local detail = text(hero, "Unlock your full potential with " .. self.Name .. ".", 12, Color3.fromRGB(174, 229, 249), false)
	detail.Position = UDim2.fromOffset(25, 59); detail.Size = UDim2.new(0.68, -25, 0, 24)
	local grid = new("Frame", {BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 120), Size = UDim2.new(1, 0, 1, -120)}, center)
	new("UIGridLayout", {
		CellPadding = UDim2.fromOffset(10, 10),
		CellSize = UDim2.new(0.5, -5, 0.5, -5),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, grid)
	self._homeGrid = grid
	self:_homeCard(grid, "Main Features", "Essential game enhancements", "✦", "Auto Farm|Automatically farm items|Auto Quest|Complete quests automatically|Auto Collect|Collect drops & chests|Fast Attack|Reduce attack cooldown|Inf Stamina|Unlimited stamina")
	self:_homeCard(grid, "Player Settings", "Customize your abilities", "♟", "Walk Speed|120|Jump Power|100|Gravity|196")
	self:_homeCard(grid, "Misc Settings", "Additional customization", "⚙", "FOV|90|No Clip|Toggle|Fly|Toggle")
	local rail = new("Frame", {Name = "QuickSettings", BackgroundTransparency = 1, Position = UDim2.new(0.75, 0, 0, 0), Size = UDim2.new(0.25, 0, 1, 0)}, home)
	new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, rail)
	local appearance = self:_homeCard(rail, "Appearance", "Style & theme", "◉", "Theme|UNFLOW Default|Accent Color|Cyan|UI Blur|ON|Animations|ON")
	appearance.Size = UDim2.new(1, 0, 0.54, -5)
	appearance.LayoutOrder = 1
	local keybinds = self:_homeCard(rail, "Keybinds", "Quick controls", "⌨", "Open / Close|RightShift|Toggle Menu|Insert|Screenshot|P")
	keybinds.Size = UDim2.new(1, 0, 0.43, -5)
	keybinds.LayoutOrder = 2
	self:_setPage(home)
end

function Library:_homeCard(parent: Instance, titleText: string, subtitle: string, icon: string, rows: string)
	local card, body = createCard(parent, titleText, subtitle, icon)
	local rowData = string.split(rows, "|")
	local list = new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, body)
	for i = 1, #rowData, 2 do
		local labelText = rowData[i]
		local valueText = rowData[i + 1] or ""
		local row = new("Frame", {BackgroundColor3 = Library.Theme.PanelDeep, BackgroundTransparency = 0.16, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 28)}, body)
		corner(row, 8)
		local label = text(row, "  " .. labelText, 10, Library.Theme.Text, true)
		label.Size = UDim2.new(0.66, -4, 1, 0)
		local right = button(row, "Value", {Text = valueText == "Toggle" and "●" or valueText, TextSize = 10, TextColor3 = Library.Theme.Accent, BackgroundColor3 = Library.Theme.PanelLight, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0), Size = UDim2.new(0.32, -2, 0, 22)})
		corner(right, 7)
		if valueText == "Toggle" then
			local on = false
			right.Activated:Connect(function()
				on = not on
				tween(right, 0.15, {BackgroundColor3 = on and Library.Theme.AccentDark or Library.Theme.PanelLight, TextColor3 = on and Library.Theme.Text or Library.Theme.Muted})
				right.Text = on and "ON" or "OFF"
			end)
		end
	end
	return card, list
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
