-- SPEED 1..2000. Chống xuyên tường/văng map khi chạy nhanh (khi NoClip đang tắt).
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local U = require(script.Parent.Parent.Util)
local Config = require(script.Parent.Parent.Config)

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
