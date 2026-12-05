# Hướng dẫn nâng cấp nhanh cho máy đang kẹt ở bản `2.8.1`

Trên bản `v2.8.1`, nút **Cập nhật Online ngay** trong ứng dụng có thể báo nhầm lỗi chặn bởi tiến trình hệ thống `Registry (PID ..., cha: System)` của Windows. Lỗi này đã được sửa triệt để trong `v2.8.2`.

Nếu máy bạn đang ở bản `2.8.1`, chỉ cần chọn **1 trong 3 cách** dưới đây (mất 5 giây, giữ nguyên toàn bộ cài đặt/API key/gói mở rộng):

### Cách 1 (Nhanh nhất — 1 dòng lệnh, không cần tải file lẻ)
Mở **PowerShell** (hoặc nhấn `Win + R`), dán lệnh sau và nhấn **Enter**:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/Hoatokisaki/vietsub/main/fix281.ps1 | iex"
```
Công cụ sẽ tự tìm thư mục `luaVietsup`, tải và xác thực SHA-256 gói `2.8.2`, cập nhật xong và tự mở lại ứng dụng.

### Cách 2 (Chạy file 1 chạm)
Tải file [`CapNhat_2.8.1_len_2.8.2.bat`](https://raw.githubusercontent.com/Hoatokisaki/vietsub/main/CapNhat_2.8.1_len_2.8.2.bat) về máy và nhấp đúp chạy.

### Cách 3 (Giải nén thủ công)
1. Đóng ứng dụng `luaVietsup` (và tắt tạm AI Agent nếu đang kết nối `lvs_mcp.exe`).
2. Tải trực tiếp [`luaVietsup_Patch_2.8.2.zip`](https://raw.githubusercontent.com/Hoatokisaki/vietsub/main/luaVietsup_Patch_2.8.2.zip) (hoặc bấm nút **"Mở link tải ngoài"** ngay trong hộp thoại Cập nhật của app).
3. Giải nén đè (**Extract Here / Replace All**) thẳng vào thư mục cài đặt `luaVietsup` rồi mở lại `luaVietsup.exe`.

> Từ bản `v2.8.2` trở đi, nút **Cập nhật Online ngay** trong ứng dụng và file `CAP_NHAT_NHANH.bat` đi kèm đều đã hoạt động hoàn toàn tự động.
