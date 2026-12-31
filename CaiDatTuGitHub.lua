--[[ CÀI / CẬP NHẬT DrinkHub THẲNG TỪ GITHUB
1. Studio: Home > Game Settings > Security > bật "Allow HTTP Requests".
2. View > Command Bar, dán toàn bộ file này, Enter.
3. Bấm Play. Sau này sửa file trên GitHub thì chạy lại là game được cập nhật.
]]
local BASE = "https://raw.githubusercontent.com/thanh31-king/Dink-hub-v3/refs/heads/main/"
local MODULES = { "Config", "Routes", "Util", "UI" }

local HttpService = game:GetService("HttpService")
local ServerScriptService = game:GetService("ServerScriptService")

local function download(file)
	local ok, body = pcall(function() return HttpService:GetAsync(BASE .. file, true) end)
	if not ok or type(body) ~= "string" or body == "" then
		error("[DrinkHub] Không tải được " .. file .. ": " .. tostring(body), 0)
	end
	print("[DrinkHub] Đã tải " .. file)
	return body
end

-- Tải đủ hết rồi mới cài, lỗi giữa chừng thì bản cũ còn nguyên
local server = download("Server.server.lua")
local gate = download("KeyGate.client.lua")
local mainSource = download("Main.client.lua")
local sources = {}
for _, name in ipairs(MODULES) do sources[name] = download(name .. ".lua") end

-- Đọc bảng điều hướng để biết cần tải những file tính năng nào
local FEATURES = {}
local routes = string.gsub(sources.Routes, "%-%-[^\n]*", "")
for id in string.gmatch(routes, '[{,]%s*id%s*=%s*"([%w_]+)"') do
	FEATURES[#FEATURES + 1] = id
	sources[id] = download(id .. ".lua")
end
assert(#FEATURES > 0, "[DrinkHub] Routes.lua không có mục nào")

local function make(class, name, source, parent)
	local o = Instance.new(class)
	o.Name = name
	if source then o.Source = source end
	o.Parent = parent
	return o
end

local root = make("Script", "DrinkHub", server, nil)
make("LocalScript", "KeyGate", gate, root)
local main = make("LocalScript", "Main", mainSource, root)
for _, name in ipairs(MODULES) do make("ModuleScript", name, sources[name], main) end
local features = make("Folder", "Features", nil, main)
for _, name in ipairs(FEATURES) do make("ModuleScript", name, sources[name], features) end

local old = ServerScriptService:FindFirstChild("DrinkHub")
if old then old:Destroy() end
root.Parent = ServerScriptService
print("[DrinkHub] Cài xong vào ServerScriptService. Bấm Play để dùng.")
