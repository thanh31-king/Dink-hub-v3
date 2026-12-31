-- BẢNG ĐIỀU HƯỚNG FILE: mỗi mục trỏ tới file cùng tên trong Features.
-- Thêm tính năng: up file <id>.lua lên GitHub, thêm một mục ở đây, chạy lại CaiDatTuGitHub.lua.
-- slider = { tên, min, max (số hoặc tên khóa trong Config), mặc định }
return {
	{ id = "ESP", tab = "ESP", label = "Bật ESP", options = {
		{ "box", "Khung đỏ", true }, { "name", "Tên", true }, { "distance", "Khoảng cách", true },
		{ "health", "Máu", true }, { "teamCheck", "Bỏ qua đồng đội", false } } },
	{ id = "Speed", tab = "Speed", label = "Bật Speed", slider = { "Tốc độ", 1, "speedMax", 50 } },
	{ id = "Jump", tab = "Jump", label = "Bật Jump", slider = { "Lực nhảy", 1, "jumpMax", 100 } },
	{ id = "NoClip", tab = "NoClip", label = "Bật NoClip", note = "Tắt khi đang kẹt trong tường sẽ tự đẩy lên chỗ trống." },
	{ id = "Fly", tab = "Fly", label = "Bật Fly", slider = { "Tốc độ bay", 1, "flyMax", 100 }, conflicts = { "FreeCam" },
		note = "PC: Space lên, Ctrl xuống. Mobile: nút mũi tên." },
	{ id = "FreeCam", tab = "Free Cam", label = "Bật Free Cam", slider = { "Tốc độ camera", 1, 100, 30 }, conflicts = { "Fly" },
		note = "WASD để đi, Q/E xuống/lên, giữ chuột phải để xoay." },
	{ id = "FixLag", tab = "Fix Lag", label = "SIÊU NHẸ (bật tất cả)", master = true, showFps = true,
		slider = { "Khoảng cách ẩn vật nhỏ", 50, 2000, 300 },
		options = {
			{ "cement", "Đồ họa xi măng", false }, { "textures", "Xóa toàn bộ texture", false },
			{ "lighting", "Tắt bóng, trời, hậu kỳ", false }, { "effects", "Tắt hạt, lửa, khói, đèn", false },
			{ "animations", "Đóng băng hoạt ảnh", false }, { "accessories", "Ẩn phụ kiện", false },
			{ "decor", "Ẩn vật trang trí nhỏ", false }, { "culling", "Ẩn vật nhỏ ở xa", false },
			{ "auto", "Tự bật khi FPS dưới 35", false } },
		note = "Tắt công tắc là khôi phục nguyên trạng. Va chạm của map giữ nguyên." },
}
