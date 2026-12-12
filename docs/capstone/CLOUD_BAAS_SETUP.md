# Cấu hình Supabase riêng cho V2

Supabase PostgreSQL thay vị trí lưu của PostgreSQL nghiệp vụ trong môi trường cloud. Web Admin ghi qua Node. SQLite đọc bản đã xuất bản. Không vận hành hai backend ghi vào hai database rồi hợp nhất. Không chạy các test tạo schema, backup hoặc restore trên database cloud.

## Máy chủ

1. Tạo project Supabase dành riêng cho V2. Dùng tài khoản sở hữu schema chạy [backend/db/supabase.sql](../../backend/db/supabase.sql) trong SQL Editor trước migration. Chỉ expose public qua Data API. Giữ `firstaid_v2` ngoài danh sách schema được expose. Kiểm tra [Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security) bật cho `public.firstaid_v2_feed`. Hai vai trò anon và authenticated chỉ SELECT hàng số 1. Không cấp quyền ghi public.
2. Cấu hình backend bằng biến môi trường của dịch vụ hoặc `backend/.env` từ [.env.example](../../backend/.env.example). Đặt `SUPABASE_SYNC=true`, `DATABASE_URL` là URL PostgreSQL trực tiếp của project với mật khẩu mã hóa URL và `?sslmode=verify-full`. Bỏ DB_USER và DB_PASSWORD nếu URL đã chứa tài khoản. Dùng CA phù hợp với kết nối nếu cần. Không tắt xác minh chứng thư. Backend đặt search_path về firstaid_v2. Role vận hành cần quyền trên schema riêng và quyền cập nhật feed với tư cách chủ sở hữu.
3. Điền SESSION_SECRET ngẫu nhiên tối thiểu 32 ký tự, tài khoản ADMIN_SEED_USERNAME và ADMIN_SEED_PASSWORD riêng, ADMIN_ORIGIN chính xác và SESSION_COOKIE_SECURE=true khi dùng HTTPS. Giữ nguyên locale, vùng và số liên hệ trong mẫu. AI_INTERNAL_TOKEN phải trùng với dịch vụ AI riêng. Bảo vệ FastAPI khỏi truy cập công khai. Để trống AI_BASE_URL nếu chỉ thử đồng bộ.
4. Dừng stack portable nếu chạy trên cùng cổng. Từ `backend/` chạy `npm.cmd ci`, `npm.cmd run seed` và `npm.cmd start`. Lệnh seed chạy migrate và bootstrap trước khi nạp dữ liệu vào database trống. Các lần biên tập cập nhật feed trong cùng giao dịch qua [cloud.js](../../backend/src/modules/snapshot/cloud.js). Vận hành AI và lập lại chỉ mục theo [hướng dẫn AI](../../ai/DEPLOYMENT.md) với cổng của V2. Launcher `-PortableDatabase` chủ động tắt cloud.
5. Kiểm tra `select id, revision, version, jsonb_array_length(payload->'articles') from public.firstaid_v2_feed` ở SQL Editor. Một database V2 mới đã seed có một hàng và 24 bài. Đối chiếu nháp, bài thu hồi, phiên và thông tin quản trị không xuất hiện qua Data API.

## Flutter

Tạo `.local/mobile.json` tại thư mục V2. Thay ba giá trị mẫu bằng địa chỉ thực. Dùng đúng HTTPS origin Supabase, không có dấu gạch chéo cuối. Chỉ dùng khóa công khai có tiền tố sb_publishable_. Không đưa URL database, API key Gemini, service_role hoặc khóa bí mật vào ứng dụng.

```json
{
  "API_BASE_URL": "https://api.example.org/api/v1",
  "SUPABASE_URL": "https://project-ref.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_REPLACE"
}
```

Từ `mobile/` chạy các lệnh dưới đây. Khi build qua Fastlane, truyền cùng ba giá trị bằng biến môi trường.

```powershell
flutter test test/cloud_sync_test.dart --plain-name "Live Supabase to SQLite to offline reopen" --dart-define-from-file=../.local/mobile.json
flutter run --dart-define-from-file=../.local/mobile.json
```

Để nghiệm thu, lưu log kiểm thử và revision trước, sau khi cập nhật một bài trên môi trường thử V2. Kiểm tra đồng bộ lần hai không tạo bản mới. Thử rớt mạng, mở bài và hình đã tải, thu hồi bài trên môi trường thử rồi kết nối lại và cập nhật. Xác nhận nội dung cùng ảnh đã rời SQLite. Không đưa thông tin đăng nhập vào log. **Chưa chạy trên Supabase hosted** vì chưa có project và thông tin truy cập.
