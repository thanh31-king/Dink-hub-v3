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
