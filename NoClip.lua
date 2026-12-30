-- NOCLIP: đi xuyên vật cản. Khi tắt, nếu đang kẹt trong khối thì tự đẩy lên chỗ trống.
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local U = require(script.Parent.Parent.Util)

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
