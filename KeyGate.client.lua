-- Bảng nhập key phong cách tím. Key được kiểm tra hoàn toàn ở server.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local NAME = "DINK" -- đổi tên hiển thị ở đây
local host = script.Parent
local keyFunc = ReplicatedStorage:WaitForChild("DrinkHubKey")

local rgb = Color3.fromRGB
local ACCENT, DEEP, TEXT, SUB = rgb(168, 85, 247), rgb(109, 40, 217), rgb(245, 243, 255), rgb(170, 158, 200)
local GOOD, BAD = rgb(80, 230, 150), rgb(255, 100, 120)

local function new(class, props)
	local o = Instance.new(class)
	local parent = props.Parent
	for k, v in pairs(props) do
		if k ~= "Parent" then o[k] = v end
	end
	o.Parent = parent
	return o
end
local function corner(o, r) new("UICorner", { CornerRadius = UDim.new(0, r), Parent = o }) end
local function stroke(o, color, thick, transp)
	return new("UIStroke", { Color = color, Thickness = thick, Transparency = transp, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = o })
end
local function label(parent, str, x, y, w, h, size, color, font)
	return new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Text = str,
		TextSize = size, TextColor3 = color, Font = font or Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, Parent = parent })
end

local HOME = UDim2.fromScale(0.5, 0.45)
local panel = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = HOME, Size = UDim2.fromOffset(360, 236),
	BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.04, Active = true, Parent = host })
corner(panel, 18)
new("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(36, 15, 68), rgb(14, 8, 30)), Parent = panel })
stroke(panel, ACCENT, 2, 0.15)
local scale = new("UIScale", { Parent = panel })
scale.Scale = math.min(1, (workspace.CurrentCamera.ViewportSize.Y - 30) / 250)

local halo = new("Frame", { Position = UDim2.fromOffset(18, 18), Size = UDim2.fromOffset(62, 62), BackgroundColor3 = ACCENT,
	BackgroundTransparency = 0.86, Parent = panel })
corner(halo, 31)
local crown = label(halo, "♛", 0, -2, 62, 62, 48, ACCENT, Enum.Font.GothamBlack)
crown.TextXAlignment = Enum.TextXAlignment.Center
local title = label(panel, NAME .. ' <font color="#a855f7">HUB</font>', 94, 24, 220, 30, 25, TEXT, Enum.Font.GothamBlack)
title.RichText = true
label(panel, "Nhập key để tiếp tục", 94, 56, 230, 18, 14, SUB)

-- Ô nhập key có biểu tượng chìa khóa
local field = new("Frame", { Position = UDim2.fromOffset(22, 96), Size = UDim2.new(1, -44, 0, 42), BackgroundColor3 = rgb(22, 11, 44), Parent = panel })
corner(field, 11)
local fieldStroke = stroke(field, DEEP, 1.4, 0.2)
local ring = new("Frame", { Position = UDim2.fromOffset(13, 15), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1, Parent = field })
corner(ring, 5)
stroke(ring, ACCENT, 2, 0)
for _, part in ipairs({ { 24, 19, 12, 2 }, { 31, 21, 2, 5 }, { 35, 21, 2, 4 } }) do
	new("Frame", { Position = UDim2.fromOffset(part[1], part[2]), Size = UDim2.fromOffset(part[3], part[4]), BackgroundColor3 = ACCENT,
		BorderSizePixel = 0, Parent = field })
end
local box = new("TextBox", { Position = UDim2.fromOffset(48, 0), Size = UDim2.new(1, -56, 1, 0), BackgroundTransparency = 1,
	PlaceholderText = "Nhập key của bạn...", PlaceholderColor3 = SUB, Text = "", TextColor3 = TEXT, Font = Enum.Font.GothamMedium,
	TextSize = 14, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true, Parent = field })
box.Focused:Connect(function() fieldStroke.Color = ACCENT end)

local button = new("TextButton", { Position = UDim2.fromOffset(62, 150), Size = UDim2.new(1, -124, 0, 40), BackgroundColor3 = Color3.new(1, 1, 1),
	Text = "Xác Nhận  →", TextColor3 = TEXT, Font = Enum.Font.GothamBold, TextSize = 15, AutoButtonColor = false, Parent = panel })
corner(button, 11)
new("UIGradient", { Color = ColorSequence.new(rgb(147, 51, 234), rgb(99, 40, 200)), Parent = button })
local glow = stroke(button, ACCENT, 1.5, 0.45)
button.MouseEnter:Connect(function() glow.Transparency = 0 end)
button.MouseLeave:Connect(function() glow.Transparency = 0.45 end)

local status = label(panel, "Key hợp lệ sẽ mở khóa toàn bộ tính năng!", 16, 202, 328, 22, 12, SUB)
status.TextXAlignment = Enum.TextXAlignment.Center

local close = new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.fromOffset(28, 28),
	Text = "×", TextSize = 24, TextColor3 = TEXT, BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Parent = panel })
local reopen = new("TextButton", { Position = UDim2.new(0, 20, 0.5, 0), Size = UDim2.fromOffset(48, 48), Text = "♛", TextSize = 28,
	TextColor3 = TEXT, BackgroundColor3 = DEEP, Font = Enum.Font.GothamBlack, Visible = false, Parent = host })
corner(reopen, 24)
close.Activated:Connect(function() panel.Visible = false reopen.Visible = true end)
reopen.Activated:Connect(function() panel.Visible = true reopen.Visible = false end)

-- Kéo thả bảng
panel.InputBegan:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
	local start, origin = input.Position, panel.Position
	local move, done
	move = UserInputService.InputChanged:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseMovement and i ~= input then return end
		local d = i.Position - start
		panel.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
	end)
	done = input.Changed:Connect(function()
		if input.UserInputState == Enum.UserInputState.End then
			move:Disconnect()
			done:Disconnect()
		end
	end)
end)

local function show(msg, color)
	status.Text = msg
	status.TextColor3 = color
end
local function shake()
	local base = panel.Position
	for _, dx in ipairs({ -10, 10, -7, 7, -3, 3, 0 }) do
		panel.Position = base + UDim2.fromOffset(dx, 0)
		task.wait(0.03)
	end
end

local busy = false
local function submit()
	if busy then return end
	if not string.find(box.Text, "%S") then
		show("Hãy nhập key.", BAD)
		return
	end
	busy = true
	show("Đang kiểm tra...", SUB)
	local ok, success, msg = pcall(keyFunc.InvokeServer, keyFunc, box.Text)
	if ok and success then
		show(msg, GOOD)
		TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0 }):Play()
		task.wait(0.4)
		host:Destroy()
		return
	end
	show((ok and msg) or "Lỗi kết nối, hãy thử lại.", BAD)
	fieldStroke.Color = BAD
	shake()
	busy = false
end

button.Activated:Connect(submit)
box.FocusLost:Connect(function(enterPressed)
	if enterPressed then submit() end
end)
