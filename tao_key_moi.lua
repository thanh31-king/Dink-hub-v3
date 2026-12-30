-- Tạo key mới. Dán toàn bộ vào Command Bar của Studio rồi Enter.
local SALT = "69c190eba798b694de49d0f77b47a27d"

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

local ALL = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
local rng = Random.new()
local function group()
	while true do
		local g = ""
		for _ = 1, 4 do
			local i = rng:NextInteger(1, #ALL)
			g = g .. string.sub(ALL, i, i)
		end
		if string.find(g, "%a") and string.find(g, "%d") then return g end
	end
end
local key = "DHP-" .. group() .. "-" .. group() .. "-" .. group() .. "-" .. group()
print("KEY MỚI: " .. key)
print("Dán dòng này vào KEY_HASHES:")
print('\t["' .. sha256(SALT .. key) .. '"] = true,')
