-- DRINKHUB - FILE CHÍNH (MAIN)
-- Dựng menu theo Routes. Bật tính năng nào thì mới require file tính năng đó trong Features.
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Config = require(script.Config)
local U = require(script.Util)
local UI = require(script.UI)
local Features = script:WaitForChild("Features")

local MENU = require(script.Routes) -- bảng điều hướng file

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
	local file = Features:WaitForChild(id, 5)
	assert(file, "thiếu file " .. id .. ".lua trong Features")
	local m = require(file)
	if m.Init then m.Init(ui.gui) end
	m.noclipOn = function() return state.NoClip == true end
	if values[id] and m.SetValue then m.SetValue(values[id]) end
	if not defs[id].master and m.SetOption then
		for key, v in pairs(choices[id]) do m.SetOption(key, v) end
	end
	m.onChange = function(key, v) -- tính năng tự đổi công tắc con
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
	if def.showFps then fpsLabel = ui.note(card, "FPS: --") end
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
		local max = type(s[3]) == "string" and Config[s[3]] or s[3]
		ui.slider(card, s[1], s[2], max, s[4], function(v)
			values[id] = v
			if loaded[id] and loaded[id].SetValue then loaded[id].SetValue(v) end
		end)
	end
	if def.note then ui.note(card, def.note) end
end

local look = ui.tab("Giao diện")
ui.slider(look, "Độ trong suốt (%)", 0, 80, math.floor(Config.transparency * 100), ui.setTransparency)
ui.note(look, "Kéo thanh trên để chỉnh độ trong suốt của menu.")

local frames, elapsed = 0, 0
RunService.RenderStepped:Connect(function(dt)
	frames, elapsed = frames + 1, elapsed + dt
	if elapsed >= 1 then
		if fpsLabel then fpsLabel.Text = "FPS: " .. math.floor(frames / elapsed + 0.5) end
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
