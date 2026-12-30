# DrinkHub Premium - hướng dẫn

## Cài nhanh
Roblox Studio > chuột phải **ServerScriptService** > **Insert from File** > `DrinkHub.rbxmx` > **Play**.
Nhập key (trong `KEYS_BI_MAT.txt`). Mở/đóng menu: nút VIP hoặc RightShift. Xóa các bản DrinkHub cũ trước.

## File nào đặt ở đâu (nếu tạo tay)
| File | Loại trong Studio | Đặt trong |
|---|---|---|
| Server.server.lua | Script tên `DrinkHub` | ServerScriptService |
| KeyGate.client.lua | LocalScript `KeyGate` | DrinkHub |
| Main.client.lua | LocalScript `Main` | DrinkHub |
| modules/Config, Util, UI | ModuleScript cùng tên | Main |
| (thư mục) | Folder `Features` | Main |
| features/*.lua | ModuleScript cùng tên | Features |

## Cách hoạt động
1. Server hiện bảng key. Key được kiểm tra ở server (chỉ lưu mã băm SHA-256). Sai 5 lần khóa 60 giây.
2. Đúng key thì server mới gửi `Main` xuống cho người chơi.
3. Bật tính năng nào, `Main` mới nạp file đó trong `Features`. Tắt thì gọi `SetEnabled(false)`.

## Thêm tính năng mới
1. Tạo ModuleScript trong `Features`, ví dụ `Zoom`, có hàm `M.SetEnabled(on)` (tùy chọn `M.SetValue`, `M.OnRespawn`).
2. Thêm một dòng vào bảng `MENU` trong `Main`: `{ id = "Zoom", tab = "Zoom", label = "Bật Zoom" },`

## Fix Lag
- Đồ họa xi măng: mọi Part thành nhựa trơn màu xám, địa hình xám (cả băng, tuyết), nước phẳng.
- Xóa texture, decal, quần áo; tắt bóng, trời, hậu kỳ, hạt, đèn; đóng băng hoạt ảnh; ẩn phụ kiện, vật nhỏ.
- Va chạm và map giữ nguyên nên vẫn chơi được. Tắt là khôi phục. Chỉ ảnh hưởng máy người bật.
- Roblox không cho script giảm số tam giác của mesh hay đổi mức đồ họa engine; muốn thêm FPS thì hạ
  Graphics trong menu Roblox, và chủ game có thể bật `Workspace.StreamingEnabled`.

## Key mới
Dán `tao_key_moi.lua` vào Command Bar, rồi thêm dòng in ra vào `KEY_HASHES` trong Script `DrinkHub`.

## Đưa lên GitHub
New repository (chọn **Private**) > uploading an existing file > kéo các file và thư mục vào > Commit.
Không upload `KEYS_BI_MAT.txt`. Mã này chạy bằng cách cài vào game trong Studio, không dùng `loadstring`.

## Gặp lỗi
- Không hiện bảng key: xem Output, kiểm tra cấu trúc như bảng trên.
- Bị kéo về khi chạy/bay: anti-cheat của game, thêm `if shared.DrinkHub and shared.DrinkHub.IsAdmin(player) then return end`.
