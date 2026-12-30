-- DRINKHUB - FILE CHÍNH (MAIN)
-- Chứa menu. Bật tính năng nào thì mới require file tính năng đó trong thư mục Features.
-- Thêm tính năng mới: tạo ModuleScript trong Features (có SetEnabled) rồi thêm 1 mục vào MENU.
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Config = require(script.Config)
local U = require(script.Util)
local UI = require(script.UI)
local Features = script:WaitForChild("Features")

local MENU = {
	{ id = "ESP", tab = "ESP", label = "Bật ESP", options = {
		{ "box", "Khung đỏ", true }, { "name", "Tên", true }, { "distance", "Khoảng cách", true },
		{ "health", "Máu", true }, { "teamCheck", "Bỏ qua đồng đội", false } } },
	{ id = "Speed", tab = "Speed", label = "Bật Speed", slider = { "Tốc độ", 1, Config.speedMax, 50 } },
	{ id = "Jump", tab = "Jump", label = "Bật Jump", slider = { "Lực nhảy", 1, Config.jumpMax, 100 } },
	{ id = "NoClip", tab = "NoClip", label = "Bật NoClip", note = "Tắt khi đang kẹt trong tường sẽ tự đẩy lên chỗ trống." },
	{ id = "Fly", tab = "Fly", label = "Bật Fly", slider = { "Tốc độ bay", 1, Config.flyMax, 100 }, conflicts = { "FreeCam" },
		note = "PC: Space lên, Ctrl xuống. Mobile: nút mũi tên." },
	{ id = "FreeCam", tab = "Free Cam", label = "Bật Free Cam", slider = { "Tốc độ camera", 1, 100, 30 }, conflicts = { "Fly" },
		note = "WASD để đi, Q/E xuống/lên, giữ chuột phải để xoay." },
	{ id = "FixLag", tab = "Fix Lag", label = "SIÊU NHẸ (bật tất cả)", master = true, slider = { "Khoảng cách ẩn vật nhỏ", 50, 2000, 300 },
		options = {
			{ "cement", "Đồ họa xi măng", false }, { "textures", "Xóa toàn bộ texture", false },
			{ "lighting", "Tắt bóng, trời, hậu kỳ", false }, { "effects", "Tắt hạt, lửa, khói, đèn", false },
			{ "animations", "Đóng băng hoạt ảnh", false }, { "accessories", "Ẩn phụ kiện", false },
			{ "decor", "Ẩn vật trang trí nhỏ", false }, { "culling", "Ẩn vật nhỏ ở xa", false },
			{ "auto", "Tự bật khi FPS dưới 35", false } } },
}

local ui = UI.create(U.player:WaitForChild("PlayerGui"))
local defs, loaded, state, values, choices, toggles, optionToggles = {}, {}, {}, {}, {}, {}, {}

local function padButton(glyph, y, field)
	return ui.hold(glyph, y, function(v)
		for _, m in pairs(loaded) do m[field] = v end
	end)
end
local up, down = padButton("▲", -60, "padUp"), padButton("▼", 0, "padDown")
local function refreshPads()
	local show = UserInputService.TouchEnabled and (state.Fly == true or state.FreeCam == true)
	up.Visible, down.Visible = show, show
end

-- Nạp file tính năng khi cần (chỉ một lần)
local function load(id)
	if loaded[id] then return loaded[id] end
	local m = require(Features:WaitForChild(id))
	if m.Init then m.Init(ui.gui) end
	m.noclipOn = function() return state.NoClip == true end
	if values[id] then m.SetValue(values[id]) end
	if not defs[id].master then
		for key, v in pairs(choices[id]) do m.SetOption(key, v) end
	end
	m.onChange = function(key, v)
		local t = optionToggles[id][key]
		if t then t.set(v) end
	end
	loaded[id] = m
	return m
end

local function setFeature(id, on)
	if on then
		for _, other in ipairs(defs[id].conflicts or {}) do
			if state[other] then setFeature(other, false) end
		end
	end
	local ok, err = pcall(function() load(id).SetEnabled(on) end)
	if not ok then
		warn("[DrinkHub] " .. id .. ": " .. tostring(err))
		ui.toast("Không bật được " .. id)
		on = false
	end
	state[id] = on
	toggles[id].set(on)
	if defs[id].master then
		for key, t in pairs(optionToggles[id]) do
			if key ~= "auto" then t.set(on) end
		end
	end
	refreshPads()
end

local fpsLabel
for _, def in ipairs(MENU) do
	local id = def.id
	defs[id], choices[id], optionToggles[id] = def, {}, {}
	local card = ui.tab(def.tab)
	if id == "FixLag" then fpsLabel = ui.note(card, "FPS: --") end
	toggles[id] = ui.toggle(card, def.label, false, function(v) setFeature(id, v) end)
	for _, option in ipairs(def.options or {}) do
		local key, label, initial = option[1], option[2], option[3]
		if not def.master then choices[id][key] = initial end
		optionToggles[id][key] = ui.toggle(card, label, initial, function(v)
			if def.master then
				load(id).SetOption(key, v)
				if not v and key ~= "auto" then
					state[id] = false
					toggles[id].set(false)
				end
			else
				choices[id][key] = v
				if loaded[id] then loaded[id].SetOption(key, v) end
			end
		end)
	end
	if def.slider then
		local s = def.slider
		ui.slider(card, s[1], s[2], s[3], s[4], function(v)
			values[id] = v
			if loaded[id] then loaded[id].SetValue(v) end
		end)
	end
	if def.note then ui.note(card, def.note) end
	if id == "FixLag" then ui.note(card, "Tắt công tắc là khôi phục nguyên trạng. Va chạm của map giữ nguyên.") end
end

local frames, elapsed = 0, 0
RunService.RenderStepped:Connect(function(dt)
	frames, elapsed = frames + 1, elapsed + dt
	if elapsed >= 1 then
		fpsLabel.Text = "FPS: " .. math.floor(frames / elapsed + 0.5)
		frames, elapsed = 0, 0
	end
end)

U.player.CharacterAdded:Connect(function(c)
	c:WaitForChild("HumanoidRootPart", 10)
	c:WaitForChild("Humanoid", 10)
	task.wait(0.2)
	for _, m in pairs(loaded) do
		if m.OnRespawn then pcall(m.OnRespawn) end
	end
end)
