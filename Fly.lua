-- FLY 1..2000. Tăng/giảm tốc mượt, phanh trước tường khi NoClip tắt.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local U = require(script.Parent.Parent.Util)
local Config = require(script.Parent.Parent.Config)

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
