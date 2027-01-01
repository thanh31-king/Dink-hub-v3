-- DRINKHUB - MAIN (LocalScript "Main"): menu và toàn bộ tính năng
-- Server chỉ clone file này vào PlayerGui SAU KHI Key báo đúng.

-- Cấu hình chung. Sửa tên, màu, độ trong suốt và giới hạn ở đây.
local Config = {
	remote = "DrinkHub",
	title = "DINK",
	orb = "♛",
	accent = Color3.fromRGB(139, 92, 246),
	transparency = 0.3, -- 0 = đặc, 0.8 = rất trong
	speedMax = 2000,
	jumpMax = 2000,
	flyMax = 2000,
	espHealth = true,
}

-- ==================== TIỆN ÍCH ====================
local U = (function()
	-- Tiện ích dùng chung cho các module
	local Players = game:GetService("Players")
	local Util = {}
	Util.player = Players.LocalPlayer

	function Util.char() return Util.player.Character end
	function Util.hum()
		local c = Util.char()
		return c and c:FindFirstChildOfClass("Humanoid")
	end
	function Util.root()
		local c = Util.char()
		return c and c:FindFirstChild("HumanoidRootPart")
	end

	-- Gom kết nối sự kiện để tắt chức năng là dọn sạch 100%
	function Util.bag()
		local list = {}
		return {
			add = function(c) list[#list + 1] = c return c end,
			clean = function()
				for _, c in ipairs(list) do c:Disconnect() end
				list = {}
			end,
		}
	end

	function Util.new(class, props)
		local o = Instance.new(class)
		local parent = props.Parent
		for k, v in pairs(props) do
			if k ~= "Parent" then o[k] = v end
		end
		o.Parent = parent
		return o
	end
	return Util
end)()

-- ==================== GIAO DIỆN ====================
local UI = (function()
	-- Giao diện kính bán trong suốt: thanh tab bên trái, mỗi tính năng một trang.
	local UserInputService = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")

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

		function api.header(list, str)
			local row = U.new("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = -1000, Parent = list })
			local t = text(row, str, 12, C.accent)
			t.Position = UDim2.fromOffset(2, 2)
			return row
		end

		function api.kv(list, k, v)
			local r = row(list, "Frame", 26)
			local kl = text(r, k, 12, C.sub)
			kl.Position = UDim2.fromOffset(10, 4)
			kl.Size = UDim2.new(0.5, -10, 0, 18)
			local vl = text(r, tostring(v), 12, C.text)
			vl.AnchorPoint = Vector2.new(1, 0)
			vl.Position = UDim2.new(1, -10, 0, 4)
			vl.Size = UDim2.new(0.5, -10, 0, 18)
			vl.TextXAlignment = Enum.TextXAlignment.Right
			return { frame = r, key = kl, value = vl,
				set = function(text_) vl.Text = tostring(text_) end,
				setKey = function(text_) kl.Text = tostring(text_) end }
		end

		function api.button(list, str, callback)
			local b = row(list, "TextButton", 32)
			b.Text = str
			b.TextColor3 = C.text
			b.Font = Enum.Font.GothamBold
			b.TextSize = 13
			b.AutoButtonColor = false
			b.Activated:Connect(callback)
			return b
		end

		function api.clear(list)
			for _, child in ipairs(list:GetChildren()) do
				if child:IsA("GuiObject") and child.LayoutOrder ~= -1000 then child:Destroy() end
			end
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
end)()

-- ==================== ESP ====================
local ESP = (function()
	-- ESP: khung đỏ 2D, tên, khoảng cách (không giới hạn thực tế: tới 20.000.000), thanh máu.
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Workspace = game:GetService("Workspace")

	local M = { enabled = false, box = true, name = true, distance = true, health = Config.espHealth, teamCheck = false, maxDistance = 20000000 }
	local bag = U.bag()
	local views, data = {}, {}
	local layer

	function M.Init(gui)
		layer = U.new("Folder", { Name = "ESP", Parent = gui })
	end

	local function view(id)
		if views[id] then return views[id] end
		local box = U.new("Frame", { BackgroundTransparency = 1, Visible = false, Parent = layer })
		local stroke = U.new("UIStroke", { Color = Color3.fromRGB(255, 40, 40), Thickness = 1.6, Parent = box })
		local label = U.new("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -3),
			Size = UDim2.fromOffset(220, 32), Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.new(1, 1, 1),
			TextStrokeTransparency = 0.3, TextYAlignment = Enum.TextYAlignment.Bottom, Parent = box })
		local back = U.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(20, 20, 20), Position = UDim2.fromOffset(-7, 0),
			Size = UDim2.new(0, 4, 1, 0), Parent = box })
		local fill = U.new("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Parent = back })
		views[id] = { box = box, stroke = stroke, label = label, back = back, fill = fill }
		return views[id]
	end

	local function drop(id)
		if views[id] then views[id].box:Destroy() views[id] = nil end
	end

	local function render()
		local cam = Workspace.CurrentCamera
		local me = U.root()
		local seen = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= U.player and not (M.teamCheck and p.Team and p.Team == U.player.Team) then
				local c = p.Character
				local root = c and c:FindFirstChild("HumanoidRootPart")
				local hum = c and c:FindFirstChildOfClass("Humanoid")
				local info = data[p.UserId]
				local position = root and root.Position or (info and info.pos)
				if position then
					seen[p.UserId] = true
					local v = view(p.UserId)
					local dist = (position - (me and me.Position or cam.CFrame.Position)).Magnitude
					local top, onTop = cam:WorldToViewportPoint(position + Vector3.new(0, 3, 0))
					local bottom = cam:WorldToViewportPoint(position - Vector3.new(0, 3.2, 0))
					local show = onTop and top.Z > 0 and dist <= M.maxDistance
					v.box.Visible = show
					if show then
						local h = math.max(math.abs(bottom.Y - top.Y), 6)
						local w = h * 0.6
						v.box.Position = UDim2.fromOffset(top.X - w / 2, top.Y)
						v.box.Size = UDim2.fromOffset(w, h)
						v.stroke.Enabled = M.box
						local hp = hum and hum.Health or (info and info.hp) or 0
						local max = hum and hum.MaxHealth or (info and info.max) or 100
						local text = M.name and p.DisplayName or ""
						local bits = {}
						if M.distance then bits[#bits + 1] = math.floor(dist) .. " m" end
						if M.health then bits[#bits + 1] = math.floor(hp) .. " HP" end
						v.label.Text = text .. "\n" .. table.concat(bits, " | ")
						local ratio = math.clamp(hp / math.max(max, 1), 0, 1)
						v.back.Visible = M.health
						v.fill.Size = UDim2.fromScale(1, ratio)
						v.fill.BackgroundColor3 = Color3.fromRGB(255, 50, 50):Lerp(Color3.fromRGB(60, 230, 110), ratio)
					end
				end
			end
		end
		for id in pairs(views) do
			if not seen[id] then drop(id) end
		end
	end

	function M.SetEnabled(on)
		bag.clean()
		M.enabled = on
		if not on then
			for id in pairs(views) do drop(id) end
			data = {}
			return
		end
		local push = ReplicatedStorage:WaitForChild("DrinkHubPush")
		bag.add(push.OnClientEvent:Connect(function(kind, list)
			if kind ~= "esp" then return end
			data = {}
			for _, info in ipairs(list) do data[info.id] = info end
		end))
		bag.add(RunService.RenderStepped:Connect(render))
	end

	function M.OnRespawn() end
	function M.SetOption(key, v) M[key] = v end
	return M
end)()

-- ==================== SPEED ====================
local Speed = (function()
	-- SPEED 1..2000. Chống xuyên tường/văng map khi chạy nhanh (khi NoClip đang tắt).
	local RunService = game:GetService("RunService")
	local Workspace = game:GetService("Workspace")

	local M = { enabled = false, value = 50, noclipOn = function() return false end }
	local bag = U.bag()
	local original

	function M.SetValue(v) M.value = math.clamp(math.floor(v), 1, Config.speedMax) end

	function M.SetEnabled(on)
		bag.clean()
		M.enabled = on
		local hum = U.hum()
		if not on then
			if hum and original then hum.WalkSpeed = original end
			original = nil
			return
		end
		original = original or (hum and hum.WalkSpeed) or 16
		bag.add(RunService.Heartbeat:Connect(function(dt)
			local h, root = U.hum(), U.root()
			if not (h and root) then return end
			if h.WalkSpeed ~= M.value then h.WalkSpeed = M.value end
			-- Phanh trước tường: tốc độ cao có thể đi xuyên tường trong một khung hình
			local move = h.MoveDirection
			if M.value > 100 and move.Magnitude > 0 and not M.noclipOn() then
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { U.char() }
				params.RespectCanCollide = true
				local hit = Workspace:Raycast(root.Position, move.Unit * (M.value * dt * 2 + 2), params)
				if hit and math.abs(hit.Normal.Y) < 0.5 then
					local v = root.AssemblyLinearVelocity
					root.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
					h.WalkSpeed = math.max(16, (hit.Distance - 2) / math.max(dt, 1 / 60) * 0.5)
				end
			end
		end))
	end

	function M.OnRespawn()
		if M.enabled then
			original = nil
			M.SetEnabled(true)
		end
	end
	return M
end)()

-- ==================== JUMP ====================
local Jump = (function()
	-- JUMP 1..2000 (JumpPower). Giới hạn tốc độ rơi để đáp đất không xuyên sàn.
	local RunService = game:GetService("RunService")

	local M = { enabled = false, value = 100 }
	local bag = U.bag()
	local saved
	local MAX_FALL = 250

	function M.SetValue(v) M.value = math.clamp(math.floor(v), 1, Config.jumpMax) end

	function M.SetEnabled(on)
		bag.clean()
		M.enabled = on
		local hum = U.hum()
		if not on then
			if hum and saved then
				hum.UseJumpPower, hum.JumpPower = saved.use, saved.power
			end
			saved = nil
			return
		end
		if hum then saved = saved or { use = hum.UseJumpPower, power = hum.JumpPower } end
		bag.add(RunService.Heartbeat:Connect(function()
			local h, root = U.hum(), U.root()
			if not (h and root) then return end
			h.UseJumpPower = true
			local power = math.min(M.value, 1000) -- Roblox giới hạn JumpPower tối đa 1000
			if h.JumpPower ~= power then h.JumpPower = power end
			local v = root.AssemblyLinearVelocity
			if v.Y < -MAX_FALL then root.AssemblyLinearVelocity = Vector3.new(v.X, -MAX_FALL, v.Z) end
		end))
		-- Trên 1000: đặt thẳng vận tốc đi lên tại thời điểm nhảy
		if hum then
			bag.add(hum.StateChanged:Connect(function(_, state)
				local root = U.root()
				if state == Enum.HumanoidStateType.Jumping and M.value > 1000 and root then
					task.defer(function()
						local v = root.AssemblyLinearVelocity
						root.AssemblyLinearVelocity = Vector3.new(v.X, M.value, v.Z)
					end)
				end
			end))
		end
	end

	function M.OnRespawn()
		if M.enabled then
			saved = nil
			M.SetEnabled(true)
		end
	end
	return M
end)()

-- ==================== NOCLIP ====================
local NoClip = (function()
	-- NOCLIP: đi xuyên vật cản. Khi tắt, nếu đang kẹt trong khối thì tự đẩy lên chỗ trống.
	local RunService = game:GetService("RunService")
	local Workspace = game:GetService("Workspace")

	local M = { enabled = false }
	local bag = U.bag()
	local changed = {}

	local function stuck(cf)
		local params = OverlapParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { U.char() }
		params.RespectCanCollide = true
		return #Workspace:GetPartBoundsInBox(cf, Vector3.new(1.6, 2, 0.8), params) > 0
	end

	local function unstick()
		local root = U.root()
		if not (root and stuck(root.CFrame)) then return end
		for step = 1, 200 do
			local cf = root.CFrame + Vector3.new(0, step * 2, 0)
			if not stuck(cf) then
				U.char():PivotTo(cf)
				root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
				return
			end
		end
	end

	function M.SetEnabled(on)
		bag.clean()
		local was = M.enabled
		M.enabled = on
		if not on then
			for part in pairs(changed) do
				if part.Parent then part.CanCollide = true end
			end
			changed = {}
			if was then unstick() end
			return
		end
		bag.add(RunService.Stepped:Connect(function()
			local c = U.char()
			if not c then return end
			for _, p in ipairs(c:GetDescendants()) do
				if p:IsA("BasePart") and p.CanCollide then
					changed[p] = true
					p.CanCollide = false
				end
			end
		end))
	end

	function M.OnRespawn()
		changed = {}
		if M.enabled then M.SetEnabled(true) end
	end
	return M
end)()

-- ==================== FLY ====================
local Fly = (function()
	-- FLY 1..2000. Tăng/giảm tốc mượt, phanh trước tường khi NoClip tắt.
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local Workspace = game:GetService("Workspace")

	local M = { enabled = false, value = 100, padUp = false, padDown = false, noclipOn = function() return false end }
	local bag = U.bag()
	local parts = {}
	local velocity = Vector3.new(0, 0, 0)

	function M.SetValue(v) M.value = math.clamp(math.floor(v), 1, Config.flyMax) end

	local function destroy()
		for _, o in ipairs(parts) do o:Destroy() end
		parts = {}
		velocity = Vector3.new(0, 0, 0)
		local h, root = U.hum(), U.root()
		if h then h.PlatformStand = false end
		if root then root.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end
	end

	local function key(k)
		return not UserInputService:GetFocusedTextBox() and UserInputService:IsKeyDown(k)
	end

	function M.SetEnabled(on)
		bag.clean()
		destroy()
		M.enabled = on
		if not on then return end
		local root, hum = U.root(), U.hum()
		if not (root and hum) then return end
		local att = U.new("Attachment", { Parent = root })
		local lv = U.new("LinearVelocity", { Attachment0 = att, MaxForce = math.huge, RelativeTo = Enum.ActuatorRelativeTo.World,
			VectorVelocity = Vector3.new(0, 0, 0), Parent = root })
		local ao = U.new("AlignOrientation", { Attachment0 = att, Mode = Enum.OrientationAlignmentMode.OneAttachment,
			MaxTorque = math.huge, Responsiveness = 40, CFrame = root.CFrame, Parent = root })
		parts = { lv, ao, att }
		hum.PlatformStand = true
		bag.add(RunService.RenderStepped:Connect(function(dt)
			local cam = Workspace.CurrentCamera.CFrame
			local move = cam:VectorToObjectSpace(hum.MoveDirection)
			local dir = cam.LookVector * -move.Z + cam.RightVector * move.X
			if M.padUp or key(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
			if M.padDown or key(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end
			if dir.Magnitude > 1 then dir = dir.Unit end
			velocity = velocity:Lerp(dir * M.value, math.min(1, dt * 8))
			if not M.noclipOn() and velocity.Magnitude > 60 then
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { U.char() }
				params.RespectCanCollide = true
				local hit = Workspace:Raycast(root.Position, velocity * dt * 2 + velocity.Unit * 3, params)
				if hit then velocity = velocity.Unit * math.min(velocity.Magnitude, hit.Distance * 8) end
			end
			lv.VectorVelocity = velocity
			local look = Vector3.new(cam.LookVector.X, 0, cam.LookVector.Z)
			if look.Magnitude > 0.01 then ao.CFrame = CFrame.lookAt(Vector3.new(0, 0, 0), look) end
		end))
	end

	function M.OnRespawn()
		if M.enabled then M.SetEnabled(true) end
	end
	return M
end)()

-- ==================== FREECAM ====================
local FreeCam = (function()
	-- FREECAM 1..100: nhân vật đứng yên tại chỗ, chỉ camera di chuyển.
	-- PC: WASD, E lên, Q xuống, giữ chuột phải để xoay. Mobile: cần gạt để đi, vuốt để xoay.
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local Workspace = game:GetService("Workspace")

	local M = { enabled = false, value = 30, padUp = false, padDown = false }
	local bag = U.bag()
	local pos, yaw, pitch
	local saved
	local controls

	function M.SetValue(v) M.value = math.clamp(math.floor(v), 1, 100) end

	local function getControls()
		if not controls then
			local ok, module = pcall(function()
				return require(U.player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 5))
			end)
			if ok and module then controls = module:GetControls() end
		end
		return controls
	end

	local function key(k)
		return not UserInputService:GetFocusedTextBox() and UserInputService:IsKeyDown(k)
	end

	local function restore()
		if not saved then return end
		local cam = Workspace.CurrentCamera
		cam.CameraType = saved.type
		cam.CameraSubject = U.hum()
		cam.FieldOfView = saved.fov
		if saved.root and saved.root.Parent then saved.root.Anchored = saved.anchored end
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		saved = nil
	end

	function M.SetEnabled(on)
		bag.clean()
		restore()
		M.enabled = on
		if not on then return end
		local cam = Workspace.CurrentCamera
		local root = U.root()
		saved = { type = cam.CameraType, fov = cam.FieldOfView, root = root, anchored = root and root.Anchored }
		if root then
			root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			root.Anchored = true
		end
		pos = cam.CFrame.Position
		pitch, yaw = cam.CFrame:ToEulerAnglesYXZ()
		cam.CameraType = Enum.CameraType.Scriptable
		local function turn(dx, dy)
			yaw = yaw - dx * 0.004
			pitch = math.clamp(pitch - dy * 0.004, -1.5, 1.5)
		end
		bag.add(UserInputService.InputChanged:Connect(function(input, processed)
			if input.UserInputType == Enum.UserInputType.MouseMovement
				and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
				turn(input.Delta.X, input.Delta.Y)
			elseif input.UserInputType == Enum.UserInputType.Touch and not processed then
				turn(input.Delta.X, input.Delta.Y)
			end
		end))
		bag.add(RunService.RenderStepped:Connect(function(dt)
			UserInputService.MouseBehavior = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
				and Enum.MouseBehavior.LockCurrentPosition or Enum.MouseBehavior.Default
			local rot = CFrame.fromEulerAnglesYXZ(pitch, yaw, 0)
			local c = getControls()
			local move = c and c:GetMoveVector() or Vector3.new(0, 0, 0)
			local up = 0
			if M.padUp or key(Enum.KeyCode.E) then up = up + 1 end
			if M.padDown or key(Enum.KeyCode.Q) then up = up - 1 end
			local boost = key(Enum.KeyCode.LeftShift) and 3 or 1
			pos = pos + (rot:VectorToWorldSpace(move) + Vector3.new(0, up, 0)) * M.value * 2 * boost * dt
			cam.CameraType = Enum.CameraType.Scriptable
			cam.CFrame = CFrame.new(pos) * rot
		end))
	end

	function M.OnRespawn()
		if M.enabled then
			saved = nil
			M.SetEnabled(true)
		end
	end
	return M
end)()

-- ==================== FIXLAG ====================
local FixLag = (function()
	-- FIX LAG SIÊU NHẸ. Mọi thay đổi đều ghi sổ để khôi phục đúng. Chỉ ảnh hưởng máy người bật.
	local Lighting = game:GetService("Lighting")
	local Workspace = game:GetService("Workspace")
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")

	local M = { distance = 300, active = {}, auto = false }
	local ORDER = { "lighting", "effects", "textures", "cement", "decor", "culling", "accessories", "animations" }
	local BUDGET = 0.004 -- tối đa 4 ms mỗi khung hình để không giật khi bật

	-- ---------- Sổ ghi: nhiều mục cùng đổi một thuộc tính vẫn khôi phục đúng ----------
	local ledger = setmetatable({}, { __mode = "k" })
	local detached = {}
	local function hold(key, inst, prop, value)
		local ok, current = pcall(function() return inst[prop] end)
		if not ok then return end
		local props = ledger[inst]
		if not props then
			props = {}
			ledger[inst] = props
		end
		local e = props[prop]
		if not e then
			e = { orig = current, holders = {} }
			props[prop] = e
		end
		e.holders[key] = value
		pcall(function() inst[prop] = value end)
	end
	local function release(key, inst, prop)
		local props = ledger[inst]
		local e = props and props[prop]
		if not e or e.holders[key] == nil then return end
		e.holders[key] = nil
		local _, other = next(e.holders)
		if other ~= nil then
			pcall(function() inst[prop] = other end)
		else
			pcall(function() inst[prop] = e.orig end)
			props[prop] = nil
		end
	end
	local function releaseAll(key)
		for inst, props in pairs(ledger) do
			for prop in pairs(props) do release(key, inst, prop) end
		end
		for _, d in ipairs(detached[key] or {}) do
			pcall(function() d[1].Parent = d[2] end)
		end
		detached[key] = nil
	end
	local function detach(key, inst) -- gỡ tạm đối tượng, giữ tham chiếu để gắn lại
		detached[key] = detached[key] or {}
		table.insert(detached[key], { inst, inst.Parent })
		inst.Parent = nil
	end

	local function characterOf(inst)
		local model = inst:FindFirstAncestorOfClass("Model")
		while model do
			if model:FindFirstChildOfClass("Humanoid") then return model end
			model = model:FindFirstAncestorOfClass("Model")
		end
		return nil
	end
	local function isMine(model)
		return model ~= nil and Players.LocalPlayer ~= nil and model == Players.LocalPlayer.Character
	end
	local function isPart(o) return o:IsA("BasePart") and not o:IsA("Terrain") end
	local function gray(c)
		local g = math.clamp(c.R * 0.3 + c.G * 0.59 + c.B * 0.11, 0.3, 0.72)
		return Color3.new(g, g, g)
	end

	-- ---------- Địa hình thành màu xi măng ----------
	local TERRAIN = { "Asphalt", "Basalt", "Brick", "Cobblestone", "Concrete", "CrackedLava", "Glacier", "Grass", "Ground", "Ice",
		"LeafyGrass", "Limestone", "Mud", "Pavement", "Rock", "Salt", "Sand", "Sandstone", "Slate", "Snow", "WoodPlanks" }
	local terrainColors = {}
	local function terrainCement(on)
		local t = Workspace:FindFirstChildOfClass("Terrain")
		if not t then return end
		for _, name in ipairs(TERRAIN) do
			pcall(function()
				local material = Enum.Material[name]
				if on then
					terrainColors[name] = terrainColors[name] or t:GetMaterialColor(material)
					t:SetMaterialColor(material, gray(terrainColors[name]))
				elseif terrainColors[name] then
					t:SetMaterialColor(material, terrainColors[name])
					terrainColors[name] = nil
				end
			end)
		end
		if on then
			hold("cement", t, "WaterColor", Color3.fromRGB(120, 120, 125))
			hold("cement", t, "WaterWaveSize", 0)
			hold("cement", t, "WaterWaveSpeed", 0)
			hold("cement", t, "WaterReflectance", 0)
		end
	end

	-- ---------- Từng mục ----------
	local EFFECTS = { ParticleEmitter = true, Trail = true, Beam = true, Smoke = true, Fire = true, Sparkles = true,
		PointLight = true, SpotLight = true, SurfaceLight = true }
	local tracks = setmetatable({}, { __mode = "k" })
	local animatorConns = {}
	local far = setmetatable({}, { __mode = "k" })
	local handlers = {}

	function handlers.cement(o)
		if isPart(o) and not characterOf(o) then
			hold("cement", o, "Material", Enum.Material.SmoothPlastic)
			hold("cement", o, "Color", gray(o.Color))
			hold("cement", o, "Reflectance", 0)
			hold("cement", o, "CastShadow", false)
		end
	end
	function handlers.textures(o)
		if o:IsA("Decal") then hold("textures", o, "Transparency", 1)
		elseif o:IsA("MeshPart") then hold("textures", o, "TextureID", "")
		elseif o:IsA("SpecialMesh") then hold("textures", o, "TextureId", "")
		elseif o:IsA("SurfaceAppearance") then detach("textures", o)
		elseif o:IsA("Shirt") then hold("textures", o, "ShirtTemplate", "")
		elseif o:IsA("Pants") then hold("textures", o, "PantsTemplate", "")
		elseif o:IsA("ShirtGraphic") then hold("textures", o, "Graphic", "")
		end
	end
	function handlers.lighting(o)
		if o == Lighting then
			hold("lighting", o, "GlobalShadows", false)
			hold("lighting", o, "FogEnd", 1000000)
			hold("lighting", o, "EnvironmentDiffuseScale", 0)
			hold("lighting", o, "EnvironmentSpecularScale", 0)
			hold("lighting", o, "OutdoorAmbient", Color3.fromRGB(150, 150, 150))
		elseif o:IsA("PostEffect") or o:IsA("Clouds") then
			hold("lighting", o, "Enabled", false)
		elseif o:IsA("Atmosphere") then
			hold("lighting", o, "Density", 0)
			hold("lighting", o, "Haze", 0)
			hold("lighting", o, "Glare", 0)
		elseif o:IsA("Sky") then
			detach("lighting", o)
		end
	end
	function handlers.effects(o)
		if EFFECTS[o.ClassName] then hold("effects", o, "Enabled", false)
		elseif o:IsA("Explosion") or o:IsA("ForceField") then hold("effects", o, "Visible", false)
		end
	end
	function handlers.animations(o)
		if not o:IsA("Animator") or isMine(characterOf(o)) then return end
		local function freeze(track)
			if tracks[track] == nil then tracks[track] = track.Speed end
			track:AdjustSpeed(0)
		end
		for _, t in ipairs(o:GetPlayingAnimationTracks()) do freeze(t) end
		animatorConns[#animatorConns + 1] = o.AnimationPlayed:Connect(function(t)
			task.defer(function()
				if M.active.animations then freeze(t) end
			end)
		end)
	end
	function handlers.accessories(o)
		if isPart(o) and o:FindFirstAncestorOfClass("Accessory") then
			local model = characterOf(o)
			if model and not isMine(model) then hold("accessories", o, "LocalTransparencyModifier", 1) end
		end
	end
	local function smallPart(o, limit)
		if not isPart(o) or characterOf(o) then return false end
		local s = o.Size
		return math.max(s.X, s.Y, s.Z) <= limit
	end
	function handlers.decor(o)
		if smallPart(o, 4) and not o.CanCollide then hold("decor", o, "LocalTransparencyModifier", 1) end
	end
	function handlers.culling(o)
		if smallPart(o, 12) then far[o] = true end
	end

	-- ---------- Bộ máy chung: quét theo ngân sách thời gian, gom đối tượng mới ----------
	local tokens, queue, head = {}, {}, 1
	local engine = {}

	local function anyActive() return next(M.active) ~= nil end

	local function startEngine()
		if #engine > 0 then return end
		for _, root in ipairs({ Workspace, Lighting }) do
			engine[#engine + 1] = root.DescendantAdded:Connect(function(o) queue[#queue + 1] = o end)
		end
		local cursor, list, last = 1, {}, 0
		engine[#engine + 1] = RunService.Heartbeat:Connect(function()
			local start = os.clock()
			while head <= #queue and os.clock() - start < BUDGET do
				local o = queue[head]
				queue[head] = false
				head = head + 1
				if o and o.Parent then
					for key in pairs(M.active) do pcall(handlers[key], o) end
				end
			end
			if head > #queue then queue, head = {}, 1 end
			-- Ẩn/hiện vật nhỏ theo khoảng cách, chia nhiều khung hình
			if M.active.culling then
				local cam = Workspace.CurrentCamera
				if cursor > #list and os.clock() - last > 0.5 then
					list, cursor, last = {}, 1, os.clock()
					for part in pairs(far) do list[#list + 1] = part end
				end
				local position = cam.CFrame.Position
				while cursor <= #list and os.clock() - start < BUDGET do
					local part = list[cursor]
					cursor = cursor + 1
					if part.Parent then
						if (part.Position - position).Magnitude > M.distance then
							hold("culling", part, "LocalTransparencyModifier", 1)
						else
							release("culling", part, "LocalTransparencyModifier")
						end
					end
				end
			end
		end)
	end

	local function stopEngine()
		for _, c in ipairs(engine) do c:Disconnect() end
		engine, queue, head = {}, {}, 1
	end

	local function setBoost(key, on)
		if (M.active[key] == true) == on then return end
		tokens[key] = (tokens[key] or 0) + 1
		if on then
			M.active[key] = true
			startEngine()
			if key == "cement" then terrainCement(true) end
			local token = tokens[key]
			task.spawn(function()
				local start = os.clock()
				pcall(handlers[key], Lighting)
				for _, root in ipairs({ Lighting, Workspace }) do
					for _, o in ipairs(root:GetDescendants()) do
						if tokens[key] ~= token then return end
						pcall(handlers[key], o)
						if os.clock() - start > BUDGET then
							task.wait()
							start = os.clock()
						end
					end
				end
			end)
		else
			M.active[key] = nil
			if key == "cement" then terrainCement(false) end
			if key == "animations" then
				for _, c in ipairs(animatorConns) do c:Disconnect() end
				animatorConns = {}
				for track, speed in pairs(tracks) do pcall(function() track:AdjustSpeed(speed) end) end
				tracks = setmetatable({}, { __mode = "k" })
			end
			if key == "culling" then far = setmetatable({}, { __mode = "k" }) end
			releaseAll(key)
			if not anyActive() then stopEngine() end
		end
	end

	-- ---------- Tự động: FPS thấp thì bật thêm từng mục ----------
	local autoConn
	local function setAuto(on)
		M.auto = on
		if autoConn then
			autoConn:Disconnect()
			autoConn = nil
		end
		if not on then return end
		local frames, elapsed = 0, 0
		autoConn = RunService.RenderStepped:Connect(function(dt)
			frames, elapsed = frames + 1, elapsed + dt
			if elapsed < 4 then return end
			local fps = frames / elapsed
			frames, elapsed = 0, 0
			if fps >= 35 then return end
			for _, key in ipairs(ORDER) do
				if not M.active[key] then
					setBoost(key, true)
					if M.onChange then M.onChange(key, true) end
					break
				end
			end
		end)
	end

	function M.SetOption(key, on)
		if key == "auto" then setAuto(on) else setBoost(key, on) end
	end
	function M.SetEnabled(on)
		if not on then
			setAuto(false)
			if M.onChange then M.onChange("auto", false) end
		end
		for _, key in ipairs(ORDER) do setBoost(key, on) end
	end
	function M.SetValue(v) M.distance = v end
	return M
end)()

local FEATURES = { ESP = ESP, Speed = Speed, Jump = Jump, NoClip = NoClip, Fly = Fly, FreeCam = FreeCam, FixLag = FixLag }

-- ==================== BẢNG MENU ====================
local MENU = {
	{ id = "ESP", tab = "ESP", label = "Bật ESP", options = {
		{ "box", "Khung đỏ", true }, { "name", "Tên", true }, { "distance", "Khoảng cách", true },
		{ "health", "Máu", true }, { "teamCheck", "Bỏ qua đồng đội", false } } },
	{ id = "Speed", tab = "Speed", label = "Bật Speed", slider = { "Tốc độ", 1, "speedMax", 50 } },
	{ id = "Jump", tab = "Jump", label = "Bật Jump", slider = { "Lực nhảy", 1, "jumpMax", 100 } },
	{ id = "NoClip", tab = "NoClip", label = "Bật NoClip", note = "Tắt khi đang kẹt trong tường sẽ tự đẩy lên chỗ trống." },
	{ id = "Fly", tab = "Fly", label = "Bật Fly", slider = { "Tốc độ bay", 1, "flyMax", 100 }, conflicts = { "FreeCam" },
		note = "PC: Space lên, Ctrl xuống. Mobile: nút mũi tên." },
	{ id = "FreeCam", tab = "Free Cam", label = "Bật Free Cam", slider = { "Tốc độ camera", 1, 100, 30 }, conflicts = { "Fly" },
		note = "WASD để đi, Q/E xuống/lên, giữ chuột phải để xoay." },
	{ id = "FixLag", tab = "Fix Lag", label = "SIÊU NHẸ (bật tất cả)", master = true, showFps = true,
		slider = { "Khoảng cách ẩn vật nhỏ", 50, 2000, 300 },
		options = {
			{ "cement", "Đồ họa xi măng", false }, { "textures", "Xóa toàn bộ texture", false },
			{ "lighting", "Tắt bóng, trời, hậu kỳ", false }, { "effects", "Tắt hạt, lửa, khói, đèn", false },
			{ "animations", "Đóng băng hoạt ảnh", false }, { "accessories", "Ẩn phụ kiện", false },
			{ "decor", "Ẩn vật trang trí nhỏ", false }, { "culling", "Ẩn vật nhỏ ở xa", false },
			{ "auto", "Tự bật khi FPS dưới 35", false } },
		note = "Tắt công tắc là khôi phục nguyên trạng. Va chạm của map giữ nguyên." },
}

-- ==================== ĐIỀU KHIỂN MENU ====================
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local request = ReplicatedStorage:WaitForChild("DrinkHubRequest")
local push = ReplicatedStorage:WaitForChild("DrinkHubPush")

local function ask(...)
	local ok, success, data = pcall(request.InvokeServer, request, ...)
	if not ok then return false, "Mất kết nối máy chủ." end
	return success, data
end

-- Server quyết định quyền, giới hạn và tính năng nào được dùng
local allowed, hello = ask("hello")
if not allowed then
	warn("[DrinkHub] Server từ chối: " .. tostring(hello))
	return
end
for name, value in pairs(hello.limits) do Config[name] = value end

local ui = UI.create(U.player:WaitForChild("PlayerGui"))
ESP.Init(ui.gui)

local defs, state, values, choices, toggles, optionToggles = {}, {}, {}, {}, {}, {}
local noclipOn = function() return state.NoClip == true end
Speed.noclipOn, Fly.noclipOn = noclipOn, noclipOn

local up = ui.hold("▲", -60, function(v) Fly.padUp, FreeCam.padUp = v, v end)
local down = ui.hold("▼", 0, function(v) Fly.padDown, FreeCam.padDown = v, v end)
local function refreshPads()
	local show = UserInputService.TouchEnabled and (state.Fly == true or state.FreeCam == true)
	up.Visible, down.Visible = show, show
end

local function syncOptions(id, on)
	for key, t in pairs(optionToggles[id]) do
		if key ~= "auto" then t.set(on) end
	end
end

local function setFeature(id, on)
	if on then
		for _, other in ipairs(defs[id].conflicts or {}) do
			if state[other] then setFeature(other, false) end
		end
	end
	local granted, reason = ask("toggle", id, on)
	if on and not granted then
		ui.toast(tostring(reason))
		toggles[id].set(false)
		return
	end
	local ok, err = pcall(FEATURES[id].SetEnabled, on)
	if not ok then
		warn("[DrinkHub] " .. id .. ": " .. tostring(err))
		ui.toast("Không bật được " .. id)
		on = false
	end
	state[id] = on
	toggles[id].set(on)
	if defs[id].master then syncOptions(id, on) end
	refreshPads()
end

local fpsLabel
for _, def in ipairs(MENU) do
	local id, module = def.id, FEATURES[def.id]
	defs[id], choices[id], optionToggles[id] = def, {}, {}
	local card = ui.tab(def.tab)
	if def.showFps then fpsLabel = ui.note(card, "FPS: --") end
	toggles[id] = ui.toggle(card, def.label, false, function(v) setFeature(id, v) end)
	for _, option in ipairs(def.options or {}) do
		local key, label, initial = option[1], option[2], option[3]
		if not def.master and module.SetOption then module.SetOption(key, initial) end
		optionToggles[id][key] = ui.toggle(card, label, initial, function(v)
			if def.master and v then
				local granted, reason = ask("toggle", id, true)
				if not granted then
					ui.toast(tostring(reason))
					optionToggles[id][key].set(false)
					return
				end
			end
			module.SetOption(key, v)
			if def.master and not v and key ~= "auto" then
				state[id] = false
				toggles[id].set(false)
			end
		end)
	end
	if def.master then
		module.onChange = function(key, v)
			if optionToggles[id][key] then optionToggles[id][key].set(v) end
		end
	end
	if def.slider then
		local s = def.slider
		local max = type(s[3]) == "string" and Config[s[3]] or s[3]
		ui.slider(card, s[1], s[2], max, s[4], function(v)
			if module.SetValue then module.SetValue(v) end
		end)
	end
	if def.note then ui.note(card, def.note) end
end

-- ==================== TAB STATUS ====================
local statusTab = ui.tab("Status")
ui.header(statusTab, "DASHBOARD")
local vServer = ui.kv(statusTab, "Trạng thái Server", "--")
local vVersion = ui.kv(statusTab, "Phiên bản HUB", "--")
local vMotd = ui.kv(statusTab, "Thông báo", "--")
local vPing = ui.kv(statusTab, "Độ trễ (ping)", "--")

ui.header(statusTab, "KEY")
local vKeyStatus = ui.kv(statusTab, "Trạng thái Key", "--")
local vKeyExpire = ui.kv(statusTab, "Thời hạn Key", "--")
local vKeyDevice = ui.kv(statusTab, "Thiết bị đã gắn (User Binding)", "--")
local vKeyOwner = ui.kv(statusTab, "Tài khoản kích hoạt đầu tiên", "--")

ui.header(statusTab, "LỊCH SỬ KEY (10 lần gần nhất)")
local historyRows = {}
for i = 1, 10 do historyRows[i] = ui.kv(statusTab, "-", "") end

local startAsk = os.clock()
local function paintStatus(data)
	local srv = data.server
	vServer.set((srv.dataStoreOk and "Đang hoạt động" or "Đang hoạt động (chế độ dự phòng)") .. " · " .. srv.players .. " người · " .. srv.uptime .. "s")
	vVersion.set(data.version)
	vMotd.set(data.motd)
	vKeyStatus.set("#" .. tostring(data.key.index) .. " · " .. data.key.status)
	vKeyExpire.set(data.key.daysLeft and ("còn " .. data.key.daysLeft .. " ngày (hết hạn " .. data.key.expiresAt .. ")") or "chưa kích hoạt")
	vKeyDevice.set(data.key.device)
	vKeyOwner.set(tostring(data.key.boundTo))
	for i, row in ipairs(historyRows) do
		local h = data.key.history[i]
		if h then
			row.frame.Visible = true
			row.setKey(h.time .. "  " .. (h.ok and "Thành công" or "Thất bại") .. " (" .. h.reason .. ")")
			row.set(h.device)
		else
			row.frame.Visible = false
		end
	end
end

local function refreshStatus()
	local t0 = os.clock()
	local ok, data = ask("status")
	vPing.set(math.floor((os.clock() - t0) * 1000) .. " ms")
	if ok then paintStatus(data) else ui.toast(tostring(data)) end
end
ui.button(statusTab, "↻  Làm mới", refreshStatus)

-- ==================== TAB CONFIG ====================
local configTab = ui.tab("Config")
ui.header(configTab, "GIAO DIỆN")
ui.slider(configTab, "Độ trong suốt (%)", 0, 80, math.floor(Config.transparency * 100), ui.setTransparency)
ui.header(configTab, "TÙY CHỌN")
ui.button(configTab, "Tắt tất cả tính năng", function()
	for _, def in ipairs(MENU) do
		if state[def.id] then setFeature(def.id, false) end
	end
	ui.toast("Đã tắt tất cả.")
end)
ui.note(configTab, "Mở/đóng menu: nút ♛ hoặc phím RightShift.")

local function shutdown()
	for _, def in ipairs(MENU) do
		pcall(FEATURES[def.id].SetEnabled, false)
	end
	ui.gui:Destroy()
end

push.OnClientEvent:Connect(function(kind, data)
	if kind == "revoke" then
		shutdown()
	elseif kind == "disable" and FEATURES[data] then
		setFeature(data, false)
		ui.toast(data .. " đã bị chủ game tắt")
	elseif kind == "notice" then
		ui.toast(tostring(data))
	elseif kind == "motd" then
		vMotd.set(tostring(data))
		ui.toast("Thông báo mới: " .. tostring(data))
	end
end)

local frames, elapsed = 0, 0
RunService.RenderStepped:Connect(function(dt)
	frames, elapsed = frames + 1, elapsed + dt
	if elapsed >= 1 then
		if fpsLabel then fpsLabel.Text = "FPS: " .. math.floor(frames / elapsed + 0.5) end
		frames, elapsed = 0, 0
	end
end)

U.player.CharacterAdded:Connect(function(c)
	c:WaitForChild("HumanoidRootPart", 10)
	c:WaitForChild("Humanoid", 10)
	task.wait(0.2)
	for _, def in ipairs(MENU) do
		local module = FEATURES[def.id]
		if module.OnRespawn then pcall(module.OnRespawn) end
	end
end)

refreshStatus()
