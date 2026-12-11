--!nocheck
-- UNFLOW UI Library | ผังอ้างอิงจาก mockup 1536x1024
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")

local rgb, off, sc = Color3.fromRGB, UDim2.fromOffset, UDim2.fromScale
local WHITE, SUB = rgb(255,255,255), rgb(90,200,255)
local PANEL, PANEL2, DEEP = rgb(8,38,82), rgb(11,50,104), rgb(5,24,56)
local LINE, OFF = rgb(40,150,235), rgb(92,108,135)

local Library = {}
Library.__index = Library

local function new(class, props, parent)
	local o = Instance.new(class)
	if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
	if o:IsA("GuiButton") then o.AutoButtonColor = false end
	if o:IsA("TextButton") or o:IsA("TextLabel") or o:IsA("TextBox") then
		o.Text, o.TextColor3, o.Font, o.TextSize = "", WHITE, Enum.Font.GothamMedium, 14
	end
	for k, v in pairs(props or {}) do o[k] = v end
	o.Parent = parent
	return o
end

local function round(o, r) new("UICorner", {CornerRadius = UDim.new(0, r or 10)}, o) return o end
local function stroke(o, color, thick, trans)
	return new("UIStroke", {Color = color or LINE, Thickness = thick or 1,
		Transparency = trans or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o)
end

local function box(parent, x, y, w, h, color, r, trans)
	return round(new("Frame", {Position = off(x,y), Size = off(w,h),
		BackgroundColor3 = color or PANEL, BackgroundTransparency = trans or 0}, parent), r)
end

local function label(parent, text, x, y, w, h, size, color, bold)
	return new("TextLabel", {Text = text, Position = off(x,y), Size = off(w,h), BackgroundTransparency = 1,
		TextSize = size or 14, TextColor3 = color or WHITE, TextXAlignment = Enum.TextXAlignment.Left,
		Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium}, parent)
end

local function button(parent, text, x, y, w, h, color, r)
	return round(new("TextButton", {Text = text, Position = off(x,y), Size = off(w,h),
		BackgroundColor3 = color or PANEL2, Font = Enum.Font.GothamBold}, parent), r)
end

-- รับ rbxassetid, เลข id หรือชื่อไฟล์ใน workspace ของ executor
local function asset(src)
	if not src or src == "" then return "" end
	if type(src) == "number" then return "rbxassetid://" .. src end
	if src:match("^rbx") then return src end
	if getcustomasset and isfile and isfile(src) then return getcustomasset(src) end
	return ""
end

-- icon: ใช้รูปถ้าให้ asset มา ไม่งั้นใช้ตัวอักษร
local function icon(parent, src, x, y, s)
	local id = asset(src)
	if id ~= "" then
		return new("ImageLabel", {Image = id, Position = off(x,y), Size = off(s,s), BackgroundTransparency = 1}, parent)
	end
	local l = label(parent, tostring(src or "◆"), x, y, s, s, s - 2, WHITE, true)
	l.TextXAlignment = Enum.TextXAlignment.Center
	return l
end

function Library:Tween(o, props, t)
	if not self.Animations then
		for k, v in pairs(props) do o[k] = v end
		return
	end
	TweenService:Create(o, TweenInfo.new(t or 0.18, Enum.EasingStyle.Quad), props):Play()
end

function Library:Connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(self.Connections, c)
	return c
end

function Library:Paint(fn)
	table.insert(self.Painters, fn)
	fn(self.Accent)
end

function Library:SetAccent(color)
	self.Accent = color
	for _, fn in ipairs(self.Painters) do fn(color) end
end

function Library:Flag(flag, default, apply)
	if not flag then return end
	self.Flags[flag] = {Value = default, Default = default, Set = apply}
end

function Library:Notify(title, text)
	self.NoteTitle.Text, self.NoteText.Text = title, text or ""
end

function Library.CreateWindow(cfg)
	cfg = cfg or {}
	local self = setmetatable({Connections = {}, Painters = {}, Flags = {}, Tabs = {}, Rows = {},
		Accent = rgb(0,170,255), Animations = true, Config = cfg.ConfigFile or "unflow_config.json",
		OnUnload = cfg.OnUnload, ToggleKeys = {Enum.KeyCode.RightShift, Enum.KeyCode.Insert}}, Library)

	local gui = new("ScreenGui", {Name = "UnflowUI", ResetOnSpawn = false, IgnoreGuiInset = true,
		DisplayOrder = 50, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
	gui.Parent = (gethui and gethui()) or Players.LocalPlayer:WaitForChild("PlayerGui")
	self.Gui = gui

	local root = new("Frame", {AnchorPoint = Vector2.new(.5,.5), Position = sc(.5,.5),
		Size = off(1536,1024), BackgroundTransparency = 1}, gui)
	local scale = new("UIScale", {}, root)
	self.Root = root
	local zoom = 0.82
	local function fit()
		local v = workspace.CurrentCamera.ViewportSize
		scale.Scale = math.min(v.X / 1536, v.Y / 1024) * zoom
	end
	fit()
	self:Connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), fit)

	-- ตัวหน้าต่าง + กรอบน้ำ
	local body = box(root, 40,145, 1460,830, WHITE, 34)
	new("UIGradient", {Rotation = 90, Color = ColorSequence.new(rgb(10,62,130), DEEP)}, body)
	local edge = stroke(body, SUB, 6)
	self:Paint(function(a) edge.Color = a end)
	if asset(cfg.FrameImage) ~= "" then
		new("ImageLabel", {Image = asset(cfg.FrameImage), Size = sc(1,1), BackgroundTransparency = 1, ZIndex = 5}, root)
	end
	local inner = box(root, 286,220, 1190,668, DEEP, 22, .1)
	stroke(inner, SUB, 2)

	-- logo + tagline (ลากหน้าต่างจากตรงนี้)
	local logo = new("ImageButton", {Image = asset(cfg.Logo), Position = off(378,5), Size = off(710,190),
		BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, ZIndex = 6}, root)
	if logo.Image == "" then
		local t = label(logo, cfg.Title or "UNFLOW", 0,20, 710,150, 110, rgb(120,215,255), true)
		t.Font, t.TextXAlignment = Enum.Font.FredokaOne, Enum.TextXAlignment.Center
		new("UIStroke", {Color = rgb(0,90,200), Thickness = 5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual}, t)
	end
	local tag = button(root, "✦   " .. (cfg.Tagline or "Flow Beyond Limits") .. "   ✦", 627,187, 276,32, DEEP, 16)
	tag.ZIndex = 7
	stroke(tag)

	local drag, from, start
	self:Connect(logo.InputBegan, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag, from, start = true, i.Position, root.Position
		end
	end)
	self:Connect(UIS.InputChanged, function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - from
			root.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
		end
	end)
	self:Connect(UIS.InputEnded, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
	end)

	-- ปุ่ม - □ X
	for i, s in ipairs({"—", "□", "✕"}) do
		local b = button(root, s, ({1271,1339,1405})[i], 140, 55, 47, PANEL, 10)
		b.TextSize, b.ZIndex = 22, 7
		stroke(b)
		self:Connect(b.Activated, function()
			if i == 2 then zoom = zoom == 0.82 and 0.98 or 0.82 fit() else self:SetVisible(false) end
		end)
	end

	-- โปรไฟล์
	local card = box(root, 62,202, 206,162, PANEL, 26)
	stroke(card, SUB, 2)
	local av = round(new("ImageLabel", {Image = asset(cfg.Avatar), Position = off(18,22), Size = off(108,108),
		BackgroundColor3 = DEEP}, card), 54)
	stroke(av, SUB, 3)
	label(card, cfg.Title or "UNFLOW", 135,76, 70,18, 14, WHITE, true)
	label(card, "UI Library", 135,95, 70,16, 12, rgb(170,225,255))
	local badge = button(card, cfg.Badge or "Premium", 114,122, 82,26, WHITE, 13)
	self:Paint(function(a) badge.BackgroundColor3 = a end)

	-- search
	local sb = box(root, 68,383, 193,37, DEEP, 18)
	stroke(sb, LINE, 1, .3)
	label(sb, "⌕", 16,0, 20,34, 22)
	local search = new("TextBox", {Position = off(46,0), Size = off(135,37), BackgroundTransparency = 1,
		PlaceholderText = "Search...", TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false}, sb)
	self:Connect(search:GetPropertyChangedSignal("Text"), function()
		local q = search.Text:lower()
		for _, r in ipairs(self.Rows) do
			r.Frame.Visible = q == "" or r.Name:lower():find(q, 1, true) ~= nil
		end
	end)

	self.Nav = new("ScrollingFrame", {Position = off(62,440), Size = off(210,420), BackgroundTransparency = 1,
		BorderSizePixel = 0, ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = off(0,0)}, root)
	new("UIListLayout", {Padding = UDim.new(0,5), SortOrder = Enum.SortOrder.LayoutOrder}, self.Nav)

	-- session
	local ses = box(root, 66,869, 201,64, PANEL, 16)
	stroke(ses)
	label(ses, "◷", 16,15, 34,34, 34)
	label(ses, "Session", 62,12, 80,18, 14)
	local clock = label(ses, "00:00:00", 62,34, 70,18, 12)
	label(ses, "●", 130,34, 14,18, 14, rgb(50,235,110))
	label(ses, "Active", 147,34, 50,18, 13, WHITE, true)
	local t0, last = os.clock(), -1
	self:Connect(RunService.Heartbeat, function()
		local s = math.floor(os.clock() - t0)
		if s ~= last then
			last = s
			clock.Text = ("%02d:%02d:%02d"):format(s // 3600, s // 60 % 60, s % 60)
		end
		if self.Rainbow then self:SetAccent(Color3.fromHSV(os.clock() * .12 % 1, .8, 1)) end
	end)

	-- footer
	local note = box(root, 305,897, 420,67, PANEL, 14)
	stroke(note, LINE, 1, .4)
	label(note, "🔔", 18,16, 34,34, 26)
	label(note, "●", 66,13, 16,20, 18, rgb(50,235,110))
	self.NoteTitle = label(note, "UNFLOW UI Loaded!", 100,14, 310,18, 14, WHITE, true)
	self.NoteText = label(note, "Enjoy and have fun. Stay safe!", 100,36, 310,18, 13, rgb(190,220,255))

	local function action(text, x, w, color, fg, fn)
		local b = button(root, text, x,908, w,53, color, 12)
		b.TextColor3, b.TextSize = fg or WHITE, 16
		stroke(b, SUB, 2)
		self:Connect(b.Activated, fn)
	end
	action("💾  Save", 901,165, rgb(10,105,200), nil, function() self:Save() end)
	action("⟳  Reset", 1082,168, rgb(200,235,255), DEEP, function() self:Reset() end)
	action("⏻  Unload", 1266,170, rgb(215,30,60), nil, function() self:Destroy() end)

	self:Connect(UIS.InputBegan, function(i, processed)
		if not processed and table.find(self.ToggleKeys, i.KeyCode) then self:SetVisible(not root.Visible) end
	end)
	self.Blur = new("BlurEffect", {Size = 0, Name = "UnflowBlur"}, Lighting)
	self.BlurOn = false
	return self
end

function Library:SetVisible(v)
	self.Root.Visible = v
	self.Blur.Size = (v and self.BlurOn) and 14 or 0
end

function Library:SetBlur(v) self.BlurOn = v self:SetVisible(self.Root.Visible) end

function Library:SelectTab(tab)
	for _, t in ipairs(self.Tabs) do
		local on = t == tab
		t.Page.Visible = on
		t.Button.BackgroundTransparency = on and 0 or 1
	end
end

function Library:Save()
	if not writefile then return self:Notify("Save failed", "writefile ไม่รองรับในสภาพแวดล้อมนี้") end
	local data = {}
	for k, f in pairs(self.Flags) do
		local v = f.Value
		if typeof(v) == "EnumItem" then v = {key = v.Name}
		elseif typeof(v) == "Color3" then v = {hex = v:ToHex()} end
		data[k] = v
	end
	writefile(self.Config, HttpService:JSONEncode(data))
	self:Notify("Config saved", self.Config)
end

function Library:Load()
	if not (isfile and readfile and isfile(self.Config)) then return end
	local ok, data = pcall(HttpService.JSONDecode, HttpService, readfile(self.Config))
	if not ok then return self:Notify("Load failed", "ไฟล์ config เสีย") end
	for k, v in pairs(data) do
		local f = self.Flags[k]
		if f then
			if type(v) == "table" then v = v.key and Enum.KeyCode[v.key] or Color3.fromHex(v.hex) end
			f.Set(v)
		end
	end
end

function Library:Reset()
	for _, f in pairs(self.Flags) do f.Set(f.Default) end
	self:Notify("Reset", "คืนค่าเริ่มต้นแล้ว")
end

function Library:Destroy()
	for _, f in pairs(self.Flags) do
		if f.Value == true then f.Set(false) end
	end
	for _, c in ipairs(self.Connections) do c:Disconnect() end
	if self.OnUnload then task.spawn(self.OnUnload) end
	self.Blur:Destroy()
	self.Gui:Destroy()
end

---------------------------------------------------------------- Tab / Section
local Tab, Section = {}, {}
Tab.__index, Section.__index = Tab, Section

function Library:AddTab(name, ic)
	local lib = self
	local b = button(self.Nav, "", 0,0, 206,53, WHITE, 18)
	b.LayoutOrder = #self.Tabs
	self:Paint(function(a) b.BackgroundColor3 = a end)
	icon(b, ic, 20,13, 28)
	label(b, name, 74,0, 120,53, 16, WHITE, true)

	local page = new("Frame", {Size = off(1536,1024), BackgroundTransparency = 1, Visible = false}, self.Root)
	local tab = setmetatable({Lib = lib, Button = b, Page = page, Columns = {}}, Tab)
	for key, d in pairs({Left = {305,418}, Middle = {739,411}, Right = {1170,290}}) do
		local col = new("ScrollingFrame", {Position = off(d[1],237), Size = off(d[2],640), BackgroundTransparency = 1,
			BorderSizePixel = 0, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = off(0,0)}, page)
		new("UIListLayout", {Padding = UDim.new(0,14), SortOrder = Enum.SortOrder.LayoutOrder}, col)
		tab.Columns[key] = col
	end
	table.insert(self.Tabs, tab)
	self:Connect(b.Activated, function() lib:SelectTab(tab) end)
	if #self.Tabs == 1 then self:SelectTab(tab) end
	return tab
end

function Tab:AddBanner(o)
	local f = round(new("ImageLabel", {Position = off(305,237), Size = off(845,158), Image = asset(o.Image),
		BackgroundColor3 = rgb(10,100,190), ScaleType = Enum.ScaleType.Crop}, self.Page), 18)
	stroke(f, SUB, 3)
	label(f, "✦", 14,28, 30,40, 34)
	local t = label(f, o.Title or "Welcome back!", 53,44, 500,40, 33, WHITE, true)
	t.Font = Enum.Font.BuilderSansExtraBold
	label(f, o.Subtitle or "", 53,92, 500,20, 15, rgb(170,235,255))
	for _, k in ipairs({"Left", "Middle"}) do
		local c = self.Columns[k]
		c.Position, c.Size = off(c.Position.X.Offset, 412), off(c.Size.X.Offset, 465)
	end
end

function Tab:AddSection(o)
	local col = self.Columns[o.Column or "Left"]
	local f = round(new("Frame", {Size = UDim2.new(1,-4,0,0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = PANEL, LayoutOrder = #col:GetChildren()}, col), 16)
	stroke(f, SUB, 2, .25)
	new("UIListLayout", {Padding = UDim.new(0,5), SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center}, f)
	new("UIPadding", {PaddingBottom = UDim.new(0,10)}, f)
	local head = new("Frame", {Size = UDim2.new(1,0,0,64), BackgroundTransparency = 1}, f)
	icon(head, o.Icon or "★", 18,16, 34)
	label(head, o.Title, 70,14, 220,20, 17, WHITE, true)
	label(head, o.Subtitle or "", 70,38, 260,16, 12, SUB)
	return setmetatable({Lib = self.Lib, Frame = f, Width = col.Size.X.Offset - 36, Count = 1}, Section)
end

function Section:Row(name, h, boxed)
	local r = round(new("Frame", {Size = off(self.Width, h), BackgroundColor3 = PANEL2,
		BackgroundTransparency = boxed and .35 or 1, LayoutOrder = self.Count}, self.Frame), 11)
	if boxed then stroke(r, LINE, 1, .6) end
	self.Count += 1
	table.insert(self.Lib.Rows, {Name = name, Frame = r})
	return r
end

local function keyBox(lib, parent, x, y, w, key, flag, onPress, onChange)
	local b = button(parent, key and key.Name or "None", x,y, w,31, DEEP, 7)
	b.TextSize = 13
	stroke(b)
	local current, listening = key, false
	local function set(k)
		if type(k) == "string" then k = Enum.KeyCode[k] end
		current, b.Text = k, k and k.Name or "None"
		if flag and lib.Flags[flag] then lib.Flags[flag].Value = k end
		if onChange then onChange(k) end
	end
	lib:Flag(flag, key, set)
	lib:Connect(b.Activated, function() listening, b.Text = true, "..." end)
	lib:Connect(UIS.InputBegan, function(i, processed)
		if listening and i.UserInputType == Enum.UserInputType.Keyboard then
			listening = false
			set(i.KeyCode ~= Enum.KeyCode.Escape and i.KeyCode or current)
		elseif not processed and current and i.KeyCode == current and onPress then
			onPress()
		end
	end)
	return function() listening, b.Text = true, "..." end
end

local function gear(lib, parent, x, y, fn)
	local g = button(parent, "⚙", x,y, 28,29, DEEP, 8)
	g.TextSize = 16
	lib:Connect(g.Activated, fn)
end

function Section:AddToggle(o)
	local lib, w = self.Lib, self.Width
	local h = o.Compact and 32 or 65
	local r = self:Row(o.Title, h, not o.Compact)
	local mid = h // 2
	icon(r, o.Icon or "◈", 12, mid - 15, 30)
	label(r, o.Title, 56, o.Compact and 7 or 13, 170,18, 14, WHITE, true)
	if not o.Compact then label(r, o.Description or "", 56,36, 180,16, 12, SUB) end
	local x = o.Keybind and w - 151 or w - 62
	local sw = button(r, "", x, mid - 15, 50,31, OFF, 16)
	local knob = box(sw, 3,3, 25,25, WHITE, 13)
	local value = false
	local function paint(a)
		sw.BackgroundColor3 = value and a or OFF
		lib:Tween(knob, {Position = off(value and 22 or 3, 3)})
	end
	lib:Paint(paint)
	local function set(v)
		if v == value then return end
		value = v
		if o.Flag then lib.Flags[o.Flag].Value = v end
		paint(lib.Accent)
		if o.Callback then task.spawn(o.Callback, v) end
	end
	lib:Flag(o.Flag, false, set)
	if o.Flag then lib.Flags[o.Flag].Default = o.Default or false end
	lib:Connect(sw.Activated, function() set(not value) end)
	if o.Keybind then
		local rebind = keyBox(lib, r, w - 89, mid - 15, 37, o.Keybind, o.Flag and o.Flag .. "_key",
			function() set(not value) end)
		gear(lib, r, w - 40, mid - 14, o.OnSettings or rebind)
	end
	set(o.Default or false)
	return {Set = set, Get = function() return value end}
end

function Section:AddSlider(o)
	local lib, w = self.Lib, self.Width
	local r = self:Row(o.Title, 52)
	local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
	icon(r, o.Icon or "◈", 6,10, 28)
	label(r, o.Title, 50,4, 150,16, 12, WHITE, true)
	local num = label(r, "", w - 135,2, 50,16, 12, WHITE, true)
	local bar = button(r, "", 50,30, w - 195,8, OFF, 4)
	local fill = box(bar, 0,0, 0,8, WHITE, 4)
	local knob = box(bar, 0,-5, 18,18, WHITE, 9)
	local ks = stroke(knob, lib.Accent, 3)
	lib:Paint(function(a) fill.BackgroundColor3, ks.Color = a, a end)
	local value
	local function set(v)
		v = math.clamp(math.floor((v - min) / step + .5) * step + min, min, max)
		if v == value then return end
		value = v
		local p = (v - min) / (max - min)
		fill.Size, knob.Position, num.Text = sc(p, 1), UDim2.new(p, -9, 0, -5), tostring(v)
		if o.Flag and lib.Flags[o.Flag] then lib.Flags[o.Flag].Value = v end
		if o.Callback then task.spawn(o.Callback, v) end
	end
	lib:Flag(o.Flag, o.Default or min, set)
	local dragging = false
	local function at(i) set(min + math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1) * (max - min)) end
	local function isPointer(t) return t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch end
	lib:Connect(bar.InputBegan, function(i) if isPointer(i.UserInputType) then dragging = true at(i) end end)
	lib:Connect(UIS.InputEnded, function(i) if isPointer(i.UserInputType) then dragging = false end end)
	lib:Connect(UIS.InputChanged, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then at(i) end
	end)
	for _, d in ipairs({{"−", w - 70, -step}, {"+", w - 32, step}}) do
		local b = button(r, d[1], d[2],21, 26,26, PANEL2, 13)
		b.TextSize = 18
		lib:Connect(b.Activated, function() set(value + d[3]) end)
	end
	set(o.Default or min)
	return {Set = set, Get = function() return value end}
end

function Section:AddDropdown(o)
	local lib, w = self.Lib, self.Width
	local r = self:Row(o.Title, 58)
	r.ClipsDescendants = true
	label(r, o.Title, 6,0, 200,18, 13, WHITE, true)
	local main = button(r, "", 4,22, w - 8,35, DEEP, 8)
	stroke(main)
	local value, open = o.Default or o.Options[1], false
	local function resize() r.Size = off(w, open and 62 + #o.Options * 32 or 58) end
	local function set(v)
		value, open = v, false
		main.Text = "♛   " .. v .. "   ⌄"
		resize()
		if o.Flag and lib.Flags[o.Flag] then lib.Flags[o.Flag].Value = v end
		if o.Callback then task.spawn(o.Callback, v) end
	end
	lib:Flag(o.Flag, value, set)
	lib:Connect(main.Activated, function() open = not open resize() end)
	for i, name in ipairs(o.Options) do
		local b = button(r, name, 4, 28 + i * 32, w - 8,30, PANEL2, 7)
		lib:Connect(b.Activated, function() set(name) end)
	end
	set(value)
	return {Set = set, Get = function() return value end}
end

function Section:AddSwatches(o)
	local lib = self.Lib
	local r = self:Row(o.Title, 66)
	label(r, o.Title, 6,0, 200,18, 13, WHITE, true)
	local rings = {}
	local function set(c)
		for col, ring in pairs(rings) do ring.Transparency = col == c and 0 or 1 end
		if o.Flag and lib.Flags[o.Flag] then lib.Flags[o.Flag].Value = c end
		lib:SetAccent(c)
		if o.Callback then task.spawn(o.Callback, c) end
	end
	lib:Flag(o.Flag, o.Colors[1], set)
	for i, c in ipairs(o.Colors) do
		local b = button(r, "", 8 + (i - 1) * 51, 27, 33,33, c, 17)
		rings[c] = stroke(b, WHITE, 3, 1)
		lib:Connect(b.Activated, function() set(c) end)
	end
	set(o.Colors[1])
	return {Set = set}
end

function Section:AddKeybind(o)
	local lib, w = self.Lib, self.Width
	local r = self:Row(o.Title, 43)
	label(r, o.Title, 6,6, 110,31, 13)
	local rebind = keyBox(lib, r, w - 141,6, 95, o.Default, o.Flag, o.Callback, o.OnChanged)
	gear(lib, r, w - 34,7, rebind)
end

return Library
