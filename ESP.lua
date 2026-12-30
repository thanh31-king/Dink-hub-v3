-- ESP: khung đỏ 2D, tên, khoảng cách (không giới hạn thực tế: tới 20.000.000), thanh máu.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local U = require(script.Parent.Parent.Util)
local Config = require(script.Parent.Parent.Config)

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
	local remote = ReplicatedStorage:WaitForChild(Config.remote)
	remote:FireServer("esp", on)
	if not on then
		for id in pairs(views) do drop(id) end
		data = {}
		return
	end
	bag.add(remote.OnClientEvent:Connect(function(list)
		data = {}
		for _, info in ipairs(list) do data[info.id] = info end
	end))
	bag.add(RunService.RenderStepped:Connect(render))
end

function M.OnRespawn() end
function M.SetOption(key, v) M[key] = v end
return M
