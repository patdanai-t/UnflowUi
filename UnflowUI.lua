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

local BASE = "https://raw.githubusercontent.com/patdanai-t/UnflowUi/refs/heads/main/"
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

function Library:SetVisible(v)
	self.Root.Visible = v
	self.Blur.Size = (v and self.BlurOn) and 14 or 0
end

function Library:SetBlur(v) self.BlurOn = v self:SetVisible(self.Root.Visible) end

function Library:SelectTab(tab)
	for _, t in ipairs(self.Tabs) do
		local on = t == tab
		t.Page.Visible = on
		t.Button.ImageTransparency = on and 0 or 1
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

function Library:AddTab(name)
	for _, t in ipairs(self.Tabs) do
		if t.Name == name then return t end
	end
	error("UNFLOW: ไม่มีแท็บ " .. tostring(name))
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

local NAV = {"Home","Combat","Visuals","Player","World","Utility","Settings"}
local NAVY = {469,531,588,644,705,765,825}
local FILES = {L = "unflow_skin_L.png", R = "unflow_skin_R.png", Nav = "unflow_nav.png"}

local function image(cfg, key)
	if cfg.Images and cfg.Images[key] then return asset(cfg.Images[key]) end
	local file = FILES[key]
	assert(getcustomasset and writefile and isfile, "UNFLOW: ไม่มี getcustomasset ให้ส่ง Images = {L=, R=, Nav=} เป็น asset id")
	if not isfile(file) then
		local data = game:HttpGet((cfg.BaseUrl or BASE) .. file)
		assert(data:sub(2, 4) == "PNG", "UNFLOW: โหลด " .. file .. " ไม่ได้")
		writefile(file, data)
	end
	return getcustomasset(file)
end

local function hit(lib, parent, x, y, w, h, fn)
	local b = new("TextButton", {Position = off(x,y), Size = off(w,h), BackgroundTransparency = 1, ZIndex = 5}, parent)
	lib:Connect(b.Activated, fn)
	return b
end

local function isPointer(t)
	return t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch
end

function Library:On(flag, fn)
	self.Handlers[flag] = fn
	if self.Flags[flag] then task.spawn(fn, self.Flags[flag].Value) end
end

function Library:Emit(flag, v)
	if self.Flags[flag] then self.Flags[flag].Value = v end
	if self.Handlers[flag] then task.spawn(self.Handlers[flag], v) end
end

---------------------------------------------------------------- Home (ตำแหน่งพิกเซลตาม mockup)
local function homeToggle(lib, page, flag, x, y, default, key, keyX, keyW, gearX)
	local sw = button(page, "", x,y, 51,31, OFF, 16)
	local knob = box(sw, 3,3, 25,25, WHITE, 13)
	local value = false
	local function paint(a)
		sw.BackgroundColor3 = value and a or OFF
		lib:Tween(knob, {Position = off(value and 23 or 3, 3)})
	end
	lib:Paint(paint)
	local function set(v)
		if v == value then return end
		value = v
		paint(lib.Accent)
		lib:Emit(flag, v)
	end
	lib:Flag(flag, false, set)
	lib.Flags[flag].Default = default
	lib:Connect(sw.Activated, function() set(not value) end)
	if key then
		local b
		local rebind = keyBox(lib, page, keyX,y, keyW, key, flag .. "_key", function() set(not value) end)
		for _, c in ipairs(page:GetChildren()) do
			if c:IsA("TextButton") and c.Position == off(keyX,y) then b = c end
		end
		b.BackgroundTransparency = 1
		b:FindFirstChildOfClass("UIStroke").Transparency = 1
		hit(lib, page, gearX,y+1, 28,29, rebind)
	end
	set(default)
end

local function homeSlider(lib, page, flag, y, min, max, default, valueY)
	local bar = button(page, "", 806,y-4, 207,8, rgb(95,140,183), 4)
	local fill = box(bar, 0,0, 0,8, WHITE, 4)
	local knob = box(bar, 0,-6, 20,20, WHITE, 10)
	local ring = stroke(knob, lib.Accent, 3)
	local grab = new("TextButton", {Position = off(796,y-14), Size = off(227,28), BackgroundTransparency = 1, ZIndex = 5}, page)
	local num = label(page, "", 1052,valueY, 50,18, 13, WHITE, true)
	num.TextXAlignment = Enum.TextXAlignment.Center
	lib:Paint(function(a) fill.BackgroundColor3, ring.Color = a, a end)
	local value
	local function set(v)
		v = math.clamp(math.floor(v + .5), min, max)
		if v == value then return end
		value = v
		local p = (v - min) / (max - min)
		fill.Size, knob.Position, num.Text = sc(p,1), UDim2.new(p,-10,0,-6), tostring(v)
		lib:Emit(flag, v)
	end
	lib:Flag(flag, default, set)
	local drag = false
	local function at(i) set(min + math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1) * (max - min)) end
	lib:Connect(grab.InputBegan, function(i) if isPointer(i.UserInputType) then drag = true at(i) end end)
	lib:Connect(UIS.InputEnded, function(i) if isPointer(i.UserInputType) then drag = false end end)
	lib:Connect(UIS.InputChanged, function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then at(i) end
	end)
	hit(lib, page, 1031,y-13, 26,26, function() set(value - 1) end)
	hit(lib, page, 1099,y-13, 26,26, function() set(value + 1) end)
	set(default)
end

local function buildHome(lib, page)
	local K = Enum.KeyCode
	for _, d in ipairs({{"Auto Farm",510,true,K.F}, {"Auto Quest",584,false,K.T}, {"Auto Collect",657,true,K.G},
		{"Fast Attack",731,false,K.R}, {"Inf Stamina",807,true,K.V}}) do
		homeToggle(lib, page, d[1], 557,d[2], d[3], d[4], 627,37, 673)
	end
	homeSlider(lib, page, "Walk Speed", 519, 0,200, 120, 485)
	homeSlider(lib, page, "Jump Power", 573, 0,225, 100, 539)
	homeSlider(lib, page, "Gravity", 628, 0,350, 196, 594)
	homeSlider(lib, page, "FOV", 771, 30,142, 90, 735)
	homeToggle(lib, page, "No Clip", 975,791, false, K.C, 1042,43, 1096)
	homeToggle(lib, page, "Fly", 975,831, false, K.Z, 1042,43, 1096)

	homeToggle(lib, page, "UI Blur", 1385,469, true)
	homeToggle(lib, page, "Animations", 1385,510, true)
	homeToggle(lib, page, "Rainbow Mode", 1385,549, false)
	lib.Handlers["UI Blur"] = function(v) lib:SetBlur(v) end
	lib.Handlers["Animations"] = function(v) lib.Animations = v end
	lib.Handlers["Rainbow Mode"] = function(v)
		lib.Rainbow = v
		if not v then lib:SetAccent(lib.Flags.Accent.Value) end
	end
	lib:SetBlur(true)

	-- accent swatches
	local colors = {rgb(1,165,253), rgb(205,80,255), rgb(0,230,250), rgb(20,185,245), rgb(255,255,255)}
	local rings = {}
	local function setAccent(c)
		for col, ring in pairs(rings) do ring.Transparency = col == c and 0 or 1 end
		lib:SetAccent(c == colors[5] and rgb(150,200,235) or c)
		lib:Emit("Accent", c)
	end
	lib:Flag("Accent", colors[1], setAccent)
	for i, x in ipairs({1211,1265,1317,1370,1422}) do
		local o = round(new("Frame", {Position = off(x-21,412), Size = off(42,42), BackgroundTransparency = 1}, page), 21)
		rings[colors[i]] = stroke(o, WHITE, 2, i == 1 and 0 or 1)
		box(o, 4,4, 34,34, colors[i], 17)
		hit(lib, page, x-21,412, 42,42, function() setAccent(colors[i]) end)
	end

	-- theme dropdown
	local themes = {"UNFLOW (Default)", "Violet", "Aqua"}
	local main = label(page, "♛   " .. themes[1], 1207,339, 200,34, 13, WHITE, true)
	local list = box(page, 1192,377, 248,100, DEEP, 8)
	list.Visible, list.ZIndex = false, 10
	stroke(list)
	local function setTheme(name)
		main.Text, list.Visible = "♛   " .. name, false
		setAccent(colors[table.find(themes, name) or 1])
		lib:Emit("Theme", name)
	end
	lib:Flag("Theme", themes[1], setTheme)
	for i, name in ipairs(themes) do
		local b = button(list, name, 4, 4 + (i-1)*31, 240,29, PANEL2, 6)
		lib:Connect(b.Activated, function() setTheme(name) end)
	end
	hit(lib, page, 1192,339, 248,34, function() list.Visible = not list.Visible end)

	-- keybinds ด้านขวา
	for i, d in ipairs({{"Open/Close UI",K.RightShift,699}, {"Toggle Menu",K.Insert,748}, {"Screenshot",K.P,799}}) do
		local press = i == 3 and function()
			pcall(function()
				game:GetService("CaptureService"):CaptureScreenshot(function() lib:Notify("Screenshot", "Captured") end)
			end)
		end or nil
		local rebind = keyBox(lib, page, 1302,d[3], 95, d[2], d[1], press,
			i < 3 and function(k) lib.ToggleKeys[i] = k end or nil)
		for _, c in ipairs(page:GetChildren()) do
			if c:IsA("TextButton") and c.Position == off(1302,d[3]) then
				c.BackgroundTransparency = 1
				c:FindFirstChildOfClass("UIStroke").Transparency = 1
			end
		end
		hit(lib, page, 1408,d[3]+1, 28,29, rebind)
	end
end

function Library.CreateWindow(cfg)
	cfg = cfg or {}
	local imgL, imgR, imgNav = image(cfg, "L"), image(cfg, "R"), image(cfg, "Nav")
	local self = setmetatable({Connections = {}, Painters = {}, Flags = {}, Handlers = {}, Tabs = {}, Rows = {},
		Accent = rgb(1,165,253), Animations = true, Config = cfg.ConfigFile or "unflow_config.json",
		OnUnload = cfg.OnUnload, ToggleKeys = {Enum.KeyCode.RightShift, Enum.KeyCode.Insert}}, Library)

	local gui = new("ScreenGui", {Name = "UnflowUI", ResetOnSpawn = false, IgnoreGuiInset = true,
		DisplayOrder = 50, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
	gui.Parent = (gethui and gethui()) or Players.LocalPlayer:WaitForChild("PlayerGui")
	self.Gui = gui
	local root = new("Frame", {AnchorPoint = Vector2.new(.5,.5), Position = sc(.5,.5),
		Size = off(1536,1024), BackgroundTransparency = 1}, gui)
	local scale = new("UIScale", {}, root)
	self.Root = root
	self.Blur = new("BlurEffect", {Size = 0, Name = "UnflowBlur"}, Lighting)
	self.BlurOn = false
	local zoom = 0.85
	local function fit()
		local v = workspace.CurrentCamera.ViewportSize
		scale.Scale = math.min(v.X / 1536, v.Y / 1024) * zoom
	end
	fit()
	self:Connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), fit)

	for i, id in ipairs({imgL, imgR}) do
		new("ImageLabel", {Image = id, Position = off((i-1)*768, 0), Size = off(768,1024),
			BackgroundTransparency = 1, ZIndex = 0}, root)
	end

	-- เมนูซ้าย
	for i, name in ipairs(NAV) do
		local pill = new("ImageButton", {Image = imgNav, ImageRectSize = Vector2.new(206,56), Position = off(61,NAVY[i]-28),
			Size = off(206,56), BackgroundTransparency = 1, ImageTransparency = 1, ZIndex = 3, AutoButtonColor = false}, root)
		new("ImageLabel", {Image = imgNav, ImageRectOffset = Vector2.new(0, 56*i), ImageRectSize = Vector2.new(140,48),
			Position = off(14,4), Size = off(140,48), BackgroundTransparency = 1}, pill)
		local page = new("Frame", {Size = off(1536,1024), BackgroundTransparency = 1, Visible = false, ZIndex = 2}, root)
		local tab = setmetatable({Lib = self, Name = name, Button = pill, Page = page, Columns = {}}, Tab)
		if i > 1 then
			local cover = box(page, 291,227, 1173,653, DEEP, 20)
			cover.Active = true
			for key, d in pairs({Left = {305,418}, Middle = {739,411}, Right = {1170,290}}) do
				local col = new("ScrollingFrame", {Position = off(d[1],237), Size = off(d[2],636), BackgroundTransparency = 1,
					BorderSizePixel = 0, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = off(0,0)}, page)
				new("UIListLayout", {Padding = UDim.new(0,14), SortOrder = Enum.SortOrder.LayoutOrder}, col)
				tab.Columns[key] = col
			end
		end
		self.Tabs[i] = tab
		self:Connect(pill.Activated, function() self:SelectTab(tab) end)
	end
	local home = self.Tabs[1].Page

	-- ข้อความที่เปลี่ยนค่าได้
	self.NoteTitle = label(root, "UNFLOW UI Loaded!", 405,911, 310,18, 14, WHITE, true)
	self.NoteText = label(root, "Enjoy and have fun. Stay safe!", 405,933, 310,18, 13, rgb(190,220,255))
	local clock = label(root, "00:00:00", 127,903, 60,18, 13)
	self.NoteTitle.ZIndex, self.NoteText.ZIndex, clock.ZIndex = 2, 2, 2
	local search = new("TextBox", {Position = off(112,383), Size = off(142,37), BackgroundTransparency = 1, ZIndex = 4,
		PlaceholderText = "Search...", TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false}, root)

	buildHome(self, home)

	-- search: หรี่แถวที่ไม่ตรง
	local shades = {}
	for _, d in ipairs({{"Auto Farm",321,493,389,64}, {"Auto Quest",321,567,389,64}, {"Auto Collect",321,641,389,64},
		{"Fast Attack",321,715,389,64}, {"Inf Stamina",321,790,389,66}, {"Walk Speed",755,484,382,50},
		{"Jump Power",755,538,382,50}, {"Gravity",755,593,382,50}, {"FOV",755,735,382,50},
		{"No Clip",755,787,382,38}, {"Fly",755,827,382,38}}) do
		local f = box(home, d[2],d[3], d[4],d[5], DEEP, 11, .25)
		f.ZIndex, f.Visible = 8, false
		shades[d[1]] = f
	end
	self:Connect(search:GetPropertyChangedSignal("Text"), function()
		local q = search.Text:lower()
		for name, f in pairs(shades) do f.Visible = q ~= "" and not name:lower():find(q, 1, true) end
		for _, r in ipairs(self.Rows) do r.Frame.Visible = q == "" or r.Name:lower():find(q, 1, true) ~= nil end
	end)

	-- ปุ่มบนภาพ
	hit(self, root, 1271,140, 55,47, function() self:SetVisible(false) end)
	hit(self, root, 1339,140, 55,47, function() zoom = zoom == 0.85 and 1 or 0.85 fit() end)
	hit(self, root, 1405,140, 55,47, function() self:SetVisible(false) end)
	hit(self, root, 901,908, 165,53, function() self:Save() end)
	hit(self, root, 1082,908, 168,53, function() self:Reset() end)
	hit(self, root, 1266,908, 170,53, function() self:Destroy() end)

	-- ลากจากโลโก้
	local handle = new("TextButton", {Position = off(390,20), Size = off(690,165), BackgroundTransparency = 1, ZIndex = 5}, root)
	local drag, from, start
	self:Connect(handle.InputBegan, function(i)
		if isPointer(i.UserInputType) then drag, from, start = true, i.Position, root.Position end
	end)
	self:Connect(UIS.InputChanged, function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - from
			root.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
		end
	end)
	self:Connect(UIS.InputEnded, function(i) if isPointer(i.UserInputType) then drag = false end end)

	local t0, last = os.clock(), -1
	self:Connect(RunService.Heartbeat, function()
		local s = math.floor(os.clock() - t0)
		if s ~= last then
			last = s
			clock.Text = ("%02d:%02d:%02d"):format(s // 3600, s // 60 % 60, s % 60)
		end
		if self.Rainbow then self:SetAccent(Color3.fromHSV(os.clock() * .12 % 1, .8, 1)) end
	end)
	self:Connect(UIS.InputBegan, function(i, processed)
		if not processed and table.find(self.ToggleKeys, i.KeyCode) then self:SetVisible(not root.Visible) end
	end)
	self:SelectTab(self.Tabs[1])
	self:SetBlur(self.BlurOn)
	return self
end

return Library
