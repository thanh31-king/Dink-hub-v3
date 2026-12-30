-- FREECAM 1..100: nhân vật đứng yên tại chỗ, chỉ camera di chuyển.
-- PC: WASD, E lên, Q xuống, giữ chuột phải để xoay. Mobile: cần gạt để đi, vuốt để xoay.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local U = require(script.Parent.Parent.Util)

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
