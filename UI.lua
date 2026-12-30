-- Thư viện giao diện tối: cửa sổ kéo thả, nút tròn bật/tắt, công tắc, thanh trượt, ô nhập số.
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local U = require(script.Parent.Util)
local Config = require(script.Parent.Config)

local UI = {}
local C = {
	bg = Color3.fromRGB(14, 14, 18), card = Color3.fromRGB(23, 23, 30), raised = Color3.fromRGB(38, 38, 50),
	text = Color3.fromRGB(240, 240, 245), sub = Color3.fromRGB(140, 140, 160), accent = Config.accent,
}

local function corner(o, r) U.new("UICorner", { CornerRadius = UDim.new(0, r), Parent = o }) end
local function tween(o, props) TweenService:Create(o, TweenInfo.new(0.15), props):Play() end
local function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function text(parent, str, size, color)
	return U.new("TextLabel", { BackgroundTransparency = 1, Text = str, TextSize = size, TextColor3 = color or C.text,
		Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, size + 6), Parent = parent })
end

-- Kéo thả; nếu chỉ chạm không kéo thì gọi onTap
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
	local cam = workspace.CurrentCamera
	local height = math.min(340, cam.ViewportSize.Y - 30)
	local win = U.new("Frame", { Size = UDim2.fromOffset(460, height), Position = UDim2.new(0.5, -230, 0.5, -height / 2),
		BackgroundColor3 = C.bg, Active = true, Parent = gui })
	corner(win, 14)
	U.new("UIStroke", { Color = C.accent, Thickness = 1.4, Transparency = 0.4, Parent = win })
	local head = U.new("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, Active = true, Parent = win })
	local title = text(head, Config.title, 18)
	title.Position = UDim2.fromOffset(16, 11)
	draggable(head, win)
	local bar = U.new("ScrollingFrame", { Position = UDim2.fromOffset(10, 48), Size = UDim2.new(0, 116, 1, -58), BackgroundTransparency = 1,
		BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = win })
	U.new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = bar })
	local holder = U.new("Frame", { Position = UDim2.fromOffset(134, 48), Size = UDim2.new(1, -142, 1, -58), BackgroundTransparency = 1, Parent = win })

	local orb = U.new("TextButton", { Size = UDim2.fromOffset(50, 50), Position = UDim2.new(0, 20, 0.35, 0), Text = Config.orb,
		Font = Enum.Font.GothamBlack, TextSize = 15, TextColor3 = C.text, BackgroundColor3 = C.accent, AutoButtonColor = false, Parent = gui })
	corner(orb, 25)
	local function toggle() win.Visible = not win.Visible end
	draggable(orb, orb, toggle)
	UserInputService.InputBegan:Connect(function(i, processed)
		if not processed and i.KeyCode == Enum.KeyCode.RightShift then toggle() end
	end)

	local api = { gui = gui }
	local order = 0
	local tabs = {}
	local function select(index)
		for i, t in ipairs(tabs) do
			t.page.Visible = (i == index)
			t.button.BackgroundColor3 = (i == index) and C.accent or C.card
		end
	end
	-- Mỗi tính năng một tab; trả về khung nội dung của tab
	function api.tab(name)
		order = order + 1
		local index = order
		local button = U.new("TextButton", { Size = UDim2.new(1, 0, 0, 32), Text = name, TextSize = 13, Font = Enum.Font.GothamBold,
			TextColor3 = C.text, BackgroundColor3 = C.card, AutoButtonColor = false, LayoutOrder = index, Parent = bar })
		corner(button, 8)
		local page = U.new("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
			ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, Parent = holder })
		local card = U.new("Frame", { Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.card, Parent = page })
		corner(card, 10)
		U.new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 10), Parent = card })
		U.new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = card })
		text(card, name, 14, C.accent)
		tabs[index] = { button = button, page = page }
		button.Activated:Connect(function() select(index) end)
		if index == 1 then select(1) end
		return card
	end

	function api.note(card, str)
		local t = text(card, str, 12, C.sub)
		t.TextWrapped = true
		t.AutomaticSize = Enum.AutomaticSize.Y
		return t
	end

	function api.toast(msg)
		local t = U.new("TextLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 40), Size = UDim2.fromOffset(320, 34),
			BackgroundColor3 = C.card, TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 14, Text = msg, Parent = gui })
		corner(t, 8)
		task.delay(3, function() t:Destroy() end)
	end

	function api.toggle(card, name, initial, callback)
		local row = U.new("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = "", Parent = card })
		text(row, name, 14).Position = UDim2.fromOffset(0, 5)
		local track = U.new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(44, 24), Parent = row })
		corner(track, 12)
		local knob = U.new("Frame", { Size = UDim2.fromOffset(18, 18), BackgroundColor3 = C.text, Parent = track })
		corner(knob, 9)
		local on = initial
		local function paint()
			tween(track, { BackgroundColor3 = on and C.accent or C.raised })
			tween(knob, { Position = UDim2.fromOffset(on and 23 or 3, 3) })
		end
		paint()
		row.Activated:Connect(function()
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

	function api.slider(card, name, min, max, initial, callback)
		local row = U.new("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, Parent = card })
		text(row, name .. "  (" .. min .. " - " .. max .. ")", 12, C.sub)
		local box = U.new("TextBox", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(64, 20),
			BackgroundColor3 = C.raised, TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 13, ClearTextOnFocus = false, Parent = row })
		corner(box, 5)
		local bar = U.new("TextButton", { Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1,
			Text = "", Parent = row })
		local track = U.new("Frame", { Position = UDim2.new(0, 0, 0.5, -3), Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = C.raised, Parent = bar })
		corner(track, 3)
		local fill = U.new("Frame", { BackgroundColor3 = C.accent, Parent = track })
		corner(fill, 3)
		local function set(v)
			v = math.clamp(math.floor(v + 0.5), min, max)
			fill.Size = UDim2.fromScale((v - min) / (max - min), 1)
			box.Text = tostring(v)
			callback(v)
		end
		local function fromX(x)
			set(min + math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1) * (max - min))
		end
		bar.InputBegan:Connect(function(input)
			if not isPress(input) then return end
			local scroller = row:FindFirstAncestorOfClass("ScrollingFrame")
			if scroller then scroller.ScrollingEnabled = false end
			fromX(input.Position.X)
			local move, done
			move = UserInputService.InputChanged:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseMovement or i == input then fromX(i.Position.X) end
			end)
			done = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					move:Disconnect()
					done:Disconnect()
					if scroller then scroller.ScrollingEnabled = true end
				end
			end)
		end)
		box.FocusLost:Connect(function() set(tonumber(box.Text) or initial) end)
		set(initial)
	end

	-- Nút giữ (lên/xuống cho mobile)
	function api.hold(label, y, callback)
		local b = U.new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -110, 0.45, y), Size = UDim2.fromOffset(52, 52),
			Text = label, TextSize = 20, TextColor3 = C.text, BackgroundColor3 = C.card, Visible = false, Parent = gui })
		corner(b, 26)
		b.InputBegan:Connect(function(input)
			if not isPress(input) then return end
			callback(true)
			local c
			c = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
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
