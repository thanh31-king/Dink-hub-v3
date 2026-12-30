-- Tiện ích dùng chung cho các module
local Players = game:GetService("Players")
local Util = {}
Util.player = Players.LocalPlayer

function Util.char() return Util.player.Character end
function Util.hum()
	local c = Util.char()
	return c and c:FindFirstChildOfClass("Humanoid")
end
function Util.root()
	local c = Util.char()
	return c and c:FindFirstChild("HumanoidRootPart")
end

-- Gom kết nối sự kiện để tắt chức năng là dọn sạch 100%
function Util.bag()
	local list = {}
	return {
		add = function(c) list[#list + 1] = c return c end,
		clean = function()
			for _, c in ipairs(list) do c:Disconnect() end
			list = {}
		end,
	}
end

function Util.new(class, props)
	local o = Instance.new(class)
	local parent = props.Parent
	for k, v in pairs(props) do
		if k ~= "Parent" then o[k] = v end
	end
	o.Parent = parent
	return o
end
return Util
