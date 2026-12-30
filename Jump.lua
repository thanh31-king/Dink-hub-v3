-- JUMP 1..2000 (JumpPower). Giới hạn tốc độ rơi để đáp đất không xuyên sàn.
local RunService = game:GetService("RunService")
local U = require(script.Parent.Parent.Util)
local Config = require(script.Parent.Parent.Config)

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
