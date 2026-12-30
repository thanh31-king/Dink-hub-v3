-- DrinkHub PREMIUM - SERVER
-- Key được kiểm tra Ở SERVER. Mã menu chỉ được gửi cho người chơi SAU KHI nhập đúng key.
-- File này chỉ chứa mã băm SHA-256 của key, nên đưa lên GitHub không làm lộ key.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local REMOTE = "DrinkHub"
local SALT = "69c190eba798b694de49d0f77b47a27d"
local KEY_HASHES = {
	["4c75d6a24e7052a152dd28bf61fc5973c2b4457266e89cd8075c8d3263ea0b70"] = true,
	["6e72f9aa9c529139891df63c20c45bdc6f8a416010c224c08cc148e7460d9835"] = true,
}
local MAX_TRIES, LOCK_SECONDS = 5, 60

-- ---------- SHA-256 ----------
local K = {
	0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
	0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
	0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
	0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
	0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
	0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
	0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
	0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
}

local function sha256(msg)
	local band, bxor, bnot, rshift, rrot = bit32.band, bit32.bxor, bit32.bnot, bit32.rshift, bit32.rrotate
	local H = { 0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19 }
	local len = #msg
	local tail = {}
	for i = 7, 0, -1 do
		tail[#tail + 1] = string.char(math.floor(len * 8 / 256 ^ i) % 256)
	end
	msg = msg .. "\128" .. string.rep("\0", (55 - len) % 64) .. table.concat(tail)
	local W = {}
	for chunk = 1, #msg, 64 do
		for i = 0, 15 do
			local a, b, c, d = string.byte(msg, chunk + i * 4, chunk + i * 4 + 3)
			W[i] = a * 16777216 + b * 65536 + c * 256 + d
		end
		for i = 16, 63 do
			local s0 = bxor(rrot(W[i - 15], 7), rrot(W[i - 15], 18), rshift(W[i - 15], 3))
			local s1 = bxor(rrot(W[i - 2], 17), rrot(W[i - 2], 19), rshift(W[i - 2], 10))
			W[i] = (W[i - 16] + s0 + W[i - 7] + s1) % 4294967296
		end
		local a, b, c, d, e, f, g, h = table.unpack(H)
		for i = 0, 63 do
			local S1 = bxor(rrot(e, 6), rrot(e, 11), rrot(e, 25))
			local ch = bxor(band(e, f), band(bnot(e), g))
			local t1 = (h + S1 + ch + K[i + 1] + W[i]) % 4294967296
			local S0 = bxor(rrot(a, 2), rrot(a, 13), rrot(a, 22))
			local maj = bxor(band(a, b), band(a, c), band(b, c))
			local t2 = (S0 + maj) % 4294967296
			h, g, f, e, d, c, b, a = g, f, e, (d + t1) % 4294967296, c, b, a, (t1 + t2) % 4294967296
		end
		local v = { a, b, c, d, e, f, g, h }
		for i = 1, 8 do H[i] = (H[i] + v[i]) % 4294967296 end
	end
	return string.format(string.rep("%08x", 8), table.unpack(H))
end

-- ---------- Remote ----------
local keyFunc = Instance.new("RemoteFunction")
keyFunc.Name = REMOTE .. "Key"
keyFunc.Parent = ReplicatedStorage
local feed = Instance.new("RemoteEvent")
feed.Name = REMOTE
feed.Parent = ReplicatedStorage

local unlocked, watching, tries = {}, {}, {}
-- Anti-cheat của game có thể gọi: shared.DrinkHub.IsAdmin(player)
shared.DrinkHubUsers = shared.DrinkHubUsers or {}
shared.DrinkHub = { IsAdmin = function(plr) return shared.DrinkHubUsers[plr] == true end }

local gateScript = script:WaitForChild("KeyGate")
local menuScript = script:WaitForChild("Main")

-- LocalScript đặt trong ScreenGui ResetOnSpawn=false để không mất khi hồi sinh
local function give(plr, template, name)
	local playerGui = plr:FindFirstChildOfClass("PlayerGui") or plr:WaitForChild("PlayerGui", 15)
	if not playerGui then return false end
	if playerGui:FindFirstChild(name) then return true end
	local host = Instance.new("ScreenGui")
	host.Name = name
	host.ResetOnSpawn = false
	host.IgnoreGuiInset = true
	host.DisplayOrder = 200
	template:Clone().Parent = host
	host.Parent = playerGui
	return true
end

keyFunc.OnServerInvoke = function(plr, key)
	if unlocked[plr] then return true, "Đã mở khóa." end
	local now = os.clock()
	local t = tries[plr.UserId]
	if not t or now - t.start >= LOCK_SECONDS then
		t = { start = now, n = 0 }
		tries[plr.UserId] = t
	end
	if t.n >= MAX_TRIES then
		return false, "Sai quá nhiều lần. Thử lại sau " .. math.ceil(LOCK_SECONDS - (now - t.start)) .. " giây."
	end
	local clean = ""
	if type(key) == "string" and #key <= 64 then
		clean = string.upper((string.gsub(key, "%s+", "")))
	end
	if not KEY_HASHES[sha256(SALT .. clean)] then
		t.n = t.n + 1
		return false, "Key sai! Còn " .. (MAX_TRIES - t.n) .. " lần thử."
	end
	if not give(plr, menuScript, REMOTE .. "Menu") then
		return false, "Game chưa tải xong, hãy bấm lại."
	end
	unlocked[plr] = true
	shared.DrinkHubUsers[plr] = true
	return true, "Key đúng! Đang mở menu..."
end

feed.OnServerEvent:Connect(function(plr, action, value)
	if unlocked[plr] and action == "esp" then watching[plr] = (value == true) or nil end
end)

local function onPlayer(plr)
	give(plr, gateScript, REMOTE .. "Gate")
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(onPlayer, p) end
Players.PlayerRemoving:Connect(function(p)
	unlocked[p], watching[p], shared.DrinkHubUsers[p] = nil, nil, nil
end)

-- Dữ liệu ESP chỉ gửi cho người đã mở khóa và đang bật ESP
task.spawn(function()
	while true do
		task.wait(0.2)
		if next(watching) then
			local list = {}
			for _, p in ipairs(Players:GetPlayers()) do
				local c = p.Character
				local root = c and c:FindFirstChild("HumanoidRootPart")
				local hum = c and c:FindFirstChildOfClass("Humanoid")
				if root and hum then
					list[#list + 1] = { id = p.UserId, pos = root.Position, hp = hum.Health, max = hum.MaxHealth }
				end
			end
			for plr in pairs(watching) do feed:FireClient(plr, list) end
		end
	end
end)
