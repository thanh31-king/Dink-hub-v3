-- Giao diện kính bán trong suốt: thanh tab bên trái, mỗi tính năng một trang.
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Config = require(script.Parent.Config)
local U = require(script.Parent.Util)

local UI = {}
local C = {
	glass = Color3.fromRGB(20, 20, 28), white = Color3.new(1, 1, 1), text = Color3.fromRGB(245, 245, 250),
	sub = Color3.fromRGB(175, 175, 190), off = Color3.fromRGB(95, 95, 110), accent = Config.accent,
}

local function corner(o, r) U.new("UICorner", { CornerRadius = UDim.new(0, r), Parent = o }) end
local function tween(o, props) TweenService:Create(o, TweenInfo.new(0.16), props):Play() end
local function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function text(parent, str, size, color)
	return U.new("TextLabel", { BackgroundTransparency = 1, Text = str, TextSize = size, TextColor3 = color or C.text,
		Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, size + 6), Parent = parent })
end
local function line(parent, pos, size)
	U.new("Frame", { Position = pos, Size = size, BackgroundColor3 = C.white, BackgroundTransparency = 0.85, BorderSizePixel = 0, Parent = parent })
end

-- Kéo thả; chạm mà không kéo thì gọi onTap
local function draggable(handle, target, onTap)
	handle.InputBegan:Connect(function(input)
		if not isPress(input) then return end
		local start, origin, moved = input.Position, target.Position, false
		local move, done
		move = UserInputService.InputChanged:Connect(function(i)
			if i.UserInputType ~= Enum.UserInputType.MouseMovement and i ~= input then return end
			local d = i.Position - start
			if d.Magnitude > 6 then moved = true end
			if moved then
				target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
			end
		end)
		done = input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				move:Disconnect()
				done:Disconnect()
				if not moved and onTap then onTap() end
			end
		end)
	end)
end

function UI.create(playerGui)
	local gui = U.new("ScreenGui", { Name = Config.remote .. "UI", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 100, Parent = playerGui })
	local view = workspace.CurrentCamera.ViewportSize
	local height = math.min(330, view.Y - 30)
	local win = U.new("Frame", { Size = UDim2.fromOffset(490, height), Position = UDim2.new(0.5, -245, 0.5, -height / 2),
		BackgroundColor3 = C.glass, BackgroundTransparency = Config.transparency, Active = true, ClipsDescendants = true, Parent = gui })
	corner(win, 14)
	U.new("UIStroke", { Color = C.white, Thickness = 1, Transparency = 0.75, Parent = win })

	local head = U.new("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Active = true, Parent = win })
	local title = text(head, "♛  " .. Config.title .. ' HUB  <font color="#afafbe">Premium</font>', 15)
	title.RichText = true
	title.Position = UDim2.fromOffset(14, 10)
	title.Size = UDim2.new(1, -100, 0, 20)
	draggable(head, win)
	local function headButton(glyph, x)
		return U.new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, x, 0, 6), Size = UDim2.fromOffset(28, 28),
			Text = glyph, TextSize = 20, Font = Enum.Font.GothamBold, TextColor3 = C.text, BackgroundTransparency = 1, Parent = head })
	end
	local closeButton, miniButton = headButton("×", -8), headButton("–", -40)
	line(win, UDim2.fromOffset(0, 40), UDim2.new(1, 0, 0, 1))

	local bar = U.new("ScrollingFrame", { Position = UDim2.fromOffset(8, 48), Size = UDim2.new(0, 126, 1, -56), BackgroundTransparency = 1,
		BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = win })
	U.new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = bar })
	line(win, UDim2.fromOffset(140, 41), UDim2.new(0, 1, 1, -41))
	local holder = U.new("Frame", { Position = UDim2.fromOffset(150, 46), Size = UDim2.new(1, -156, 1, -52), BackgroundTransparency = 1, Parent = win })

	local minimized = false
	miniButton.Activated:Connect(function()
		minimized = not minimized
		tween(win, { Size = UDim2.fromOffset(490, minimized and 40 or height) })
	end)
	closeButton.Activated:Connect(function() win.Visible = false end)

	local orb = U.new("TextButton", { Size = UDim2.fromOffset(50, 50), Position = UDim2.new(0, 20, 0.35, 0), Text = Config.orb,
		Font = Enum.Font.GothamBlack, TextSize = 28, TextColor3 = C.text, BackgroundColor3 = C.accent, BackgroundTransparency = 0.15,
		AutoButtonColor = false, Parent = gui })
	corner(orb, 25)
	U.new("UIStroke", { Color = C.white, Thickness = 1.5, Transparency = 0.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = orb })
	local function toggle() win.Visible = not win.Visible end
	draggable(orb, orb, toggle)
	UserInputService.InputBegan:Connect(function(i, processed)
		if not processed and i.KeyCode == Enum.KeyCode.RightShift then toggle() end
	end)

	local api = { gui = gui }
	local tabs, order = {}, 0
	local function select(index)
		for i, t in ipairs(tabs) do
			local on = (i == index)
			t.page.Visible = on
			t.mark.Visible = on
			t.button.BackgroundTransparency = on and 0.86 or 1
			t.button.TextColor3 = on and C.text or C.sub
		end
	end

	-- Mỗi tính năng một tab; trả về khung chứa các dòng của tab
	function api.tab(name)
		order = order + 1
		local index = order
		local button = U.new("TextButton", { Size = UDim2.new(1, 0, 0, 30), Text = "   " .. name, TextSize = 13, Font = Enum.Font.GothamBold,
			TextColor3 = C.sub, BackgroundColor3 = C.white, BackgroundTransparency = 1, AutoButtonColor = false,
			TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = index, Parent = bar })
		corner(button, 7)
		local mark = U.new("Frame", { Position = UDim2.new(0, 2, 0.5, -8), Size = UDim2.fromOffset(3, 16), BackgroundColor3 = C.accent,
			BorderSizePixel = 0, Visible = false, Parent = button })
		corner(mark, 2)
		local page = U.new("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
			ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, Parent = holder })
		local list = U.new("Frame", { Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = page })
		U.new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })
		text(list, name, 20)
		tabs[index] = { button = button, page = page, mark = mark }
		button.Activated:Connect(function() select(index) end)
		if index == 1 then select(1) end
		return list
	end

	local function row(list, class, h)
		local r = U.new(class, { Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = C.white, BackgroundTransparency = 0.91, BorderSizePixel = 0, Parent = list })
		corner(r, 9)
		return r
	end

	function api.toggle(list, name, initial, callback)
		local r = row(list, "TextButton", 38)
		r.Text = ""
		r.AutoButtonColor = false
		local label = text(r, name, 13)
		label.Position = UDim2.fromOffset(12, 9)
		label.Size = UDim2.new(1, -70, 0, 20)
		local track = U.new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(40, 22), Parent = r })
		corner(track, 11)
		local knob = U.new("Frame", { Size = UDim2.fromOffset(16, 16), BackgroundColor3 = C.white, Parent = track })
		corner(knob, 8)
		local on = initial
		local function paint()
			tween(track, { BackgroundColor3 = on and C.accent or C.off })
			tween(knob, { Position = UDim2.fromOffset(on and 21 or 3, 3) })
		end
		paint()
		r.Activated:Connect(function()
			on = not on
			paint()
			local ok, err = pcall(callback, on)
			if not ok then
				warn("[DrinkHub] " .. name .. ": " .. tostring(err))
				on = not on
				paint()
			end
		end)
		return { set = function(v) on = v paint() end }
	end

	function api.slider(list, name, min, max, initial, callback)
		local r = row(list, "Frame", 54)
		local label = text(r, name, 12, C.sub)
		label.Position = UDim2.fromOffset(12, 6)
		label.Size = UDim2.new(1, -90, 0, 18)
		local input = U.new("TextBox", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 6), Size = UDim2.fromOffset(62, 20),
			BackgroundColor3 = C.glass, BackgroundTransparency = 0.3, TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12,
			ClearTextOnFocus = false, Parent = r })
		corner(input, 5)
		local hit = U.new("TextButton", { Position = UDim2.fromOffset(12, 30), Size = UDim2.new(1, -24, 0, 18), BackgroundTransparency = 1, Text = "", Parent = r })
		local track = U.new("Frame", { Position = UDim2.new(0, 0, 0.5, -3), Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = C.off, Parent = hit })
		corner(track, 3)
		local fill = U.new("Frame", { BackgroundColor3 = C.accent, Parent = track })
		corner(fill, 3)
		local function set(v)
			v = math.clamp(math.floor(v + 0.5), min, max)
			fill.Size = UDim2.fromScale((v - min) / (max - min), 1)
			input.Text = tostring(v)
			callback(v)
		end
		local function fromX(x)
			set(min + math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1) * (max - min))
		end
		hit.InputBegan:Connect(function(press)
			if not isPress(press) then return end
			local scroller = r:FindFirstAncestorOfClass("ScrollingFrame")
			if scroller then scroller.ScrollingEnabled = false end
			fromX(press.Position.X)
			local move, done
			move = UserInputService.InputChanged:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseMovement or i == press then fromX(i.Position.X) end
			end)
			done = press.Changed:Connect(function()
				if press.UserInputState == Enum.UserInputState.End then
					move:Disconnect()
					done:Disconnect()
					if scroller then scroller.ScrollingEnabled = true end
				end
			end)
		end)
		input.FocusLost:Connect(function() set(tonumber(input.Text) or initial) end)
		set(initial)
	end

	function api.note(list, str)
		local t = text(list, str, 12, C.sub)
		t.TextWrapped = true
		t.AutomaticSize = Enum.AutomaticSize.Y
		return t
	end

	function api.toast(msg)
		local t = U.new("TextLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 40), Size = UDim2.fromOffset(320, 34),
			BackgroundColor3 = C.glass, BackgroundTransparency = 0.2, TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 14, Text = msg, Parent = gui })
		corner(t, 8)
		task.delay(3, function() t:Destroy() end)
	end

	-- percent: 0 (đặc) đến 80 (rất trong)
	function api.setTransparency(percent)
		win.BackgroundTransparency = math.clamp(percent / 100, 0, 0.8)
	end

	-- Nút giữ (lên/xuống cho mobile)
	function api.hold(glyph, y, callback)
		local b = U.new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -110, 0.45, y), Size = UDim2.fromOffset(52, 52),
			Text = glyph, TextSize = 20, TextColor3 = C.text, BackgroundColor3 = C.glass, BackgroundTransparency = 0.3, Visible = false, Parent = gui })
		corner(b, 26)
		b.InputBegan:Connect(function(press)
			if not isPress(press) then return end
			callback(true)
			local c
			c = press.Changed:Connect(function()
				if press.UserInputState == Enum.UserInputState.End then
					callback(false)
					c:Disconnect()
				end
			end)
		end)
		return b
	end
	return api
end
return UI
