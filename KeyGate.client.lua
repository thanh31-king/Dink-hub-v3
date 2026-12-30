-- Màn hình nhập key. Việc kiểm tra key nằm hoàn toàn ở server.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local host = script.Parent
local keyFunc = ReplicatedStorage:WaitForChild("DrinkHubKey")

local C = {
	bg = Color3.fromRGB(14, 14, 18), raised = Color3.fromRGB(34, 34, 46), text = Color3.fromRGB(240, 240, 245),
	sub = Color3.fromRGB(140, 140, 160), accent = Color3.fromRGB(235, 55, 75),
	good = Color3.fromRGB(80, 220, 140), bad = Color3.fromRGB(255, 90, 90),
}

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

local panel = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromOffset(340, 210),
	BackgroundColor3 = C.bg, Active = true, Parent = host })
corner(panel, 14)
new("UIStroke", { Color = C.accent, Thickness = 1.5, Parent = panel })

local function label(str, y, size, color)
	return new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(20, y), Size = UDim2.new(1, -40, 0, size + 8),
		Text = str, TextSize = size, TextColor3 = color, Font = Enum.Font.GothamBold, TextWrapped = true, Parent = panel })
end
label("DRINK HUB PREMIUM", 14, 19, C.text)
label("Nhập key để mở menu", 44, 13, C.sub)

local box = new("TextBox", { Position = UDim2.fromOffset(20, 76), Size = UDim2.new(1, -40, 0, 38), BackgroundColor3 = C.raised,
	TextColor3 = C.text, PlaceholderText = "DHP-XXXX-XXXX-XXXX-XXXX", PlaceholderColor3 = C.sub, Text = "", ClearTextOnFocus = false,
	Font = Enum.Font.Code, TextSize = 15, Parent = panel })
corner(box, 8)
local button = new("TextButton", { Position = UDim2.fromOffset(20, 124), Size = UDim2.new(1, -40, 0, 36), BackgroundColor3 = C.accent,
	Text = "MỞ KHÓA", TextColor3 = C.text, Font = Enum.Font.GothamBlack, TextSize = 14, Parent = panel })
corner(button, 8)
local status = label("", 170, 13, C.sub)

local close = new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(26, 26),
	Text = "×", TextSize = 20, TextColor3 = C.sub, BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Parent = panel })
local reopen = new("TextButton", { Position = UDim2.new(0, 20, 0.55, 0), Size = UDim2.fromOffset(54, 36), Text = "KEY", TextSize = 13,
	TextColor3 = C.text, BackgroundColor3 = C.accent, Font = Enum.Font.GothamBlack, Visible = false, Parent = host })
corner(reopen, 10)
close.Activated:Connect(function()
	panel.Visible = false
	reopen.Visible = true
end)
reopen.Activated:Connect(function()
	panel.Visible = true
	reopen.Visible = false
end)

local busy = false
local function show(msg, color)
	status.Text = msg
	status.TextColor3 = color
end

local function submit()
	if busy then return end
	if not string.find(box.Text, "%S") then
		show("Hãy nhập key.", C.bad)
		return
	end
	busy = true
	show("Đang kiểm tra...", C.sub)
	local ok, success, msg = pcall(keyFunc.InvokeServer, keyFunc, box.Text)
	if ok and success then
		show(msg, C.good)
		task.wait(0.7)
		host:Destroy()
		return
	end
	show((ok and msg) or "Lỗi kết nối, hãy thử lại.", C.bad)
	busy = false
end

button.Activated:Connect(submit)
box.FocusLost:Connect(function(enterPressed)
	if enterPressed then submit() end
end)
