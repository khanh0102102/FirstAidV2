# FirstAidV2

**3/5 tiêu chuẩn được xác minh ngày 12/12/2026.** Clean Architecture, ML Kit Android ngoại tuyến và giao diện Material 3 kèm đo profile trên máy ảo 60 Hz đã có bằng chứng. Đồng bộ Supabase hosted và quy trình ký trên GitHub Actions cần được xác minh riêng. Fastlane đã ký và kiểm chứng cả APK lẫn AAB tại máy.

[Biên bản nghiệm thu](docs/capstone/CAPSTONE_ACCEPTANCE.md) · [Báo cáo cuối](docs/capstone/FINAL_CAPSTONE_REPORT.md) · [Cách sử dụng](docs/capstone/USER_GUIDE.md) · [Kiến trúc V2](docs/capstone/ARCHITECTURE.md) · [Kiểm thử](docs/capstone/TEST_REPORT.md)

Sau khi build và ký tại máy, bản cài trong `artifacts/android/` chạy offline. Cài `app-release.apk` để đọc và quét tiêu đề bài học trên Android. Để hỏi đáp và cập nhật qua máy chủ dùng bản debug hoặc build lại với API HTTPS. [Chữ ký và SHA-256](docs/capstone/evidence/signature-report.json).

FirstAid là ứng dụng học và tra cứu sơ cứu ngoại viện cho cộng đồng. Ứng dụng cung cấp bài hướng dẫn theo từng bước, thư viện ngoại tuyến và phần hỏi đáp tiếng Việt có nguồn. Web Admin giúp nhóm biên tập, kiểm tra và xuất bản nội dung.

Dữ liệu đi kèm gồm **24 bài**, **18 nhóm tình huống** và **17 nguồn tham khảo**. Các bài hướng đến người lớn và trẻ em từ 1 tuổi. Nội dung phục vụ học tập. Khi có tình huống khẩn cấp, hãy liên hệ dịch vụ cấp cứu tại địa phương.

[Demo](#demo) · [Tính năng](#tính-năng) · [Kiến trúc](#kiến-trúc) · [Chạy trên Windows](#phát-triển-local) · [Kiểm thử](#kiểm-thử) · [Tài liệu](#tài-liệu)

## Demo

[Thư viện khi mất mạng](docs/capstone/evidence/offline-knowledge.png) · [Nhận dạng tiêu đề trên Android](docs/capstone/evidence/ocr-release.png)

### Ảnh ứng dụng mobile

| Trang chủ | Danh sách bài hướng dẫn | Bài hướng dẫn | Hỏi đáp |
| --- | --- | --- |--- |
| ![Trang chủ FirstAid trên Android](docs/demo/mobile-home.png) | ![Danh sách các bài hướng dẫn](docs/demo/mobile-list.png)| ![Các bước trong bài hướng dẫn sơ cứu](docs/demo/mobile-lesson.png) | ![Hỏi đáp FirstAid với nguồn tham khảo](docs/demo/mobile-chat.png) |


### Ảnh web Admin

| Đăng nhập | Nhật ký quản trị |
| --- | --- |
| ![Đăng nhập](docs/demo/admin-login.png) | ![Nhật ký quản trị](docs/demo/admin-log.png) |

| Danh sách bài sơ cứu | Biên tập bài và ảnh hướng dẫn |
| --- | --- |
| ![Danh sách bài sơ cứu trong Admin](docs/demo/admin-articles.png) | ![Biên tập bước và xem trước bài trong Admin](docs/demo/admin-editor.png) |

| Xuất bản | Gỡ xuất bản |
| --- | --- |
| ![Xuất bản](docs/demo/admin-publish.png) | ![Gỡ xuất bản](docs/demo/admin-unpublish.png) |



## Tính năng

| Thành phần | Chức năng |
| --- | --- |
| **Mobile** | Tra cứu nhanh, tìm bài và lọc theo đối tượng. Đọc từng bước hoặc toàn bài mà không cần đăng nhập. Bài, nguồn và hình đi kèm đọc được ngoại tuyến. |
| **Web Admin** | Quản lý danh mục, bài và nguồn. Lưu nháp, xuất bản và gỡ bài. Tải ảnh theo bước, chọn bố cục và tái sử dụng ảnh từ thư viện. |
| **Hỏi đáp** | Hỏi bằng văn bản hoặc ảnh học liệu. Văn bản hỗ trợ câu hỏi nối tiếp và hiển thị nguồn tham khảo. Gemini cần được bật để diễn giải câu trả lời và nhận diện chủ đề từ ảnh. |

## Kiến trúc

| Thư mục | Công nghệ và vai trò |
| --- | --- |
| [`mobile/`](mobile/README.md) | Flutter, BLoC và SQLite. Hiển thị bài học, lưu bản nội dung trên thiết bị và gọi API hỏi đáp. |
| [`admin/`](admin/README.md) | React, TypeScript và Vite. Cung cấp trình biên tập và công cụ quản trị nội dung. |
| [`backend/`](backend/README.md) | Node.js, Express và PostgreSQL. Quản lý dữ liệu, phiên Admin, ảnh, bản đồng bộ và kết nối dịch vụ AI. |
| [`ai/`](ai/README.md) | Python, FastAPI, BM25 và Gemini tùy cấu hình. Truy xuất bài đã xuất bản, diễn giải từ bằng chứng và trả trích dẫn. |

**Đồng bộ bài học.** Admin xuất bản bài vào PostgreSQL. Backend cung cấp bản nội dung qua `/api/v1/offline-snapshot`. Mobile tải và kiểm bản mới khi người dùng chọn **Cài đặt → Kiểm tra cập nhật**. Nếu có lỗi, app giữ nội dung đang dùng. Ảnh do Admin tải lên được lấy trong lần đồng bộ và lưu cùng snapshot trong SQLite. [Thiết kế dữ liệu](docs/DATABASE_DESIGN.md)

**Hỏi đáp.** Mobile gửi câu hỏi đến Node.js. FastAPI truy xuất bài phù hợp từ kho nội dung đã xuất bản. Backend đối chiếu nguồn và phiên bản bài trước khi trả kết quả. Dịch vụ dùng nội dung trích xuất khi Gemini tắt hoặc bản diễn giải chưa qua kiểm tra. [Kiến trúc chi tiết](docs/ARCHITECTURE.md)

## Phát triển local

Chạy các lệnh từ thư mục **FirstAidV2**. Dữ liệu, tài khoản và khóa ký được tạo riêng trên máy phát triển.

### 1. Chuẩn bị và chạy dịch vụ

Cấu hình đã thử gồm Windows PowerShell, Node.js 24, Python 3.12, PostgreSQL 16, Flutter 3.47.6, JDK 17, Android SDK 36 với Build Tools 36.0.0, Ruby 3.3 và Bundler. Git trong PATH phục vụ Flutter SDK. Cần Android Emulator hoặc điện thoại Android để chạy ứng dụng. Thư mục `.local-tools` dùng cho Python, PostgreSQL, Android SDK và Ruby portable trên máy phát triển. Các công cụ này được cài riêng. Trên máy mới, cài Node, Python 3.11+, Flutter và Android Studio, đặt JAVA_HOME và ANDROID_HOME, bổ sung Ruby và MSYS2 nếu cần ký release.

```powershell
# Từ thư mục chứa FirstAidV2
Set-Location .\FirstAidV2
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/start-local.ps1 -PortableDatabase
```

Launcher cài các gói Python từ `ai/requirements-lock.txt` và `tools/runtime-requirements.txt`, chạy npm ci khi thiếu dependencies, khởi tạo PostgreSQL ở `.local/postgres-data`, migrate, nạp thư viện vào database trống và khởi chạy Node, FastAPI, Vite. Các lần chạy tiếp theo giữ dữ liệu V2. Để cài lại dependencies Node theo lockfile, dừng dịch vụ rồi chạy `npm.cmd --prefix backend ci` và `npm.cmd --prefix admin ci`. Thêm `-SkipAi` khi chỉ cần API nội dung và Admin.

| Thành phần | Địa chỉ V2 |
|---|---|
| Admin | <http://127.0.0.1:5273> |
| API | <http://127.0.0.1:8280/api/v1/categories> |
| OpenAPI | <http://127.0.0.1:8280/api/v1/openapi.json> |
| FastAPI riêng | `http://127.0.0.1:8201` |
| Database portable | `firstaid_v2` trên 127.0.0.1 cổng 55442 |

Tài khoản Admin ban đầu ở `.local/credentials.json`, mật khẩu đã đổi trong Admin được ưu tiên. Khi dùng PostgreSQL riêng, tạo database V2 trống, sao chép `backend/.env.example` thành `backend/.env`, cấu hình DATABASE_URL, DB_USER, DB_PASSWORD, SESSION_SECRET, ADMIN_SEED_USERNAME và ADMIN_SEED_PASSWORD. Chạy launcher không kèm -PortableDatabase. Có thể khởi chạy riêng backend từ `backend/` bằng `npm.cmd run seed` rồi `npm.cmd start`, và Admin từ `admin/` bằng `npm.cmd run dev -- --host 127.0.0.1`. Khi chạy riêng cần cấu hình kết nối FastAPI như trong [hướng dẫn AI](ai/DEPLOYMENT.md) nếu sử dụng hỏi đáp.

### 2. Chạy Flutter

Mở PowerShell tại thư mục V2. Chính sách dưới đây chỉ có hiệu lực trong phiên hiện tại. Script môi trường đặt cache và cấu hình công cụ trong V2. Tùy chọn tắt plugin desktop dùng khi Windows không cho phép symlink. Chỉ chạy lệnh config sau khi nạp v2-env.ps1.

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
. .\tools\v2-env.ps1
flutter config --no-enable-windows-desktop --no-enable-linux-desktop
flutter config --jdk-dir ($env:JAVA_HOME.TrimEnd('\'))
Push-Location mobile
flutter pub get --enforce-lockfile
flutter devices
flutter run -d ANDROID_DEVICE_ID
Pop-Location
```

Thay ANDROID_DEVICE_ID bằng ID thiết bị đã mở. Bản debug dùng `http://10.0.2.2:8280/api/v1` trên Android Emulator. Với điện thoại, truyền `--dart-define=API_BASE_URL=https://TEN_MIEN/api/v1` mà thiết bị truy cập được. Dùng thiết bị thử riêng nếu cần cài bản ký khác.

### 3. AI và cloud

- ML Kit quét tiêu đề trong tab **Kiến thức** trên Android ngay cả ở lần mở đầu không có mạng. Tìm kiếm bằng tay vẫn hoạt động ở các nền tảng khác.
- Hỏi đáp văn bản mặc định trích từ bài đã xuất bản. Để bật Gemini, sao chép `ai/generation.example.json` vào `.local/generation.json`, chọn mode `grounded`, provider `gemini`, model được cấp quyền, giữ thời hạn tạo 30 giây thấp hơn gateway 35 giây. Đặt khóa trong `.local/gemini-key.txt` trên máy chủ, khởi động lại stack và chạy `node tools/verify-live-stream.cjs`. [Chi tiết và giới hạn kiểm chứng](docs/capstone/AI_INTEGRATION_REPORT.md).
- Với Supabase, dùng PostgreSQL của project V2 làm nơi ghi duy nhất, chạy `backend/db/supabase.sql` trước migration, bật `SUPABASE_SYNC=true` trên backend, cấu hình `.local/mobile.json` chỉ chứa API_BASE_URL, SUPABASE_URL và SUPABASE_PUBLISHABLE_KEY. Chạy `flutter run --dart-define-from-file=../.local/mobile.json` từ mobile. Xem [SQL, RLS và test hosted](docs/capstone/CLOUD_BAAS_SETUP.md). Không dùng -PortableDatabase khi xác minh cloud.

### 4. Dừng dịch vụ

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/start-local.ps1 -Stop
```

## Kiểm thử

Khi stack portable đang chạy, mở PowerShell riêng tại V2. Script test kiểm tra đúng thư mục dữ liệu PostgreSQL và tạo `firstaid_v2_test` nếu thiếu. Chạy backend system trước Flutter để cung cấp snapshot thật. Với Chrome đã cài, dùng PLAYWRIGHT_CHANNEL như bên dưới.

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
. .\tools\v2-test-env.ps1
Push-Location backend
npm.cmd test
npm.cmd run test:integration
npm.cmd run test:system
Pop-Location
& $env:FIRSTAID_PYTHON -m pytest ai/tests tools/tests -p no:cacheprovider -q
& $env:FIRSTAID_PYTHON ai/evaluation/run.py
& $env:FIRSTAID_PYTHON tools/build_app_data.py --check
& $env:FIRSTAID_PYTHON tools/check_project_docs.py
node tools/check-preservation.cjs
Push-Location admin
npm.cmd test
npm.cmd run build
$env:PLAYWRIGHT_CHANNEL = 'chrome'
npm.cmd run test:e2e
$cred = Get-Content ..\.local\credentials.json -Raw | ConvertFrom-Json
$env:FIRSTAID_TEST_ADMIN_USERNAME = $cred.admin_username
$env:FIRSTAID_TEST_ADMIN_PASSWORD = $cred.admin_password
npm.cmd run test:e2e:live
Remove-Item Env:FIRSTAID_TEST_ADMIN_USERNAME,Env:FIRSTAID_TEST_ADMIN_PASSWORD
Remove-Variable cred
Pop-Location
Push-Location mobile
flutter analyze
flutter test
flutter test integration_test/real_data_test.dart -d ANDROID_DEVICE_ID
# Tắt mạng trên thiết bị thử trước khi chạy ca OCR ngoại tuyến
flutter test integration_test/lesson_ocr_test.dart -d ANDROID_DEVICE_ID
Pop-Location
```

Nếu đã đổi mật khẩu, dùng thông tin mới cho test Admin. Kiểm thử tự động Android có thể gỡ gói thử khi kết thúc. [Lệnh đo profile](docs/capstone/PERFORMANCE_REPORT.md) và [ma trận kiểm thử](docs/capstone/TEST_REPORT.md).

## Build APK, AAB và phát hành

Mở phiên PowerShell mới tại V2. Windows cần JDK 17 và Android Build Tools 36.0.0. Trên máy mới cần khôi phục cặp khóa ký và key.properties từ kho bảo mật. Nếu chưa có khóa riêng V2 mới chạy `powershell.exe -ExecutionPolicy Bypass -File tools/setup-android-signing.ps1`. Bản làm việc hiện tại đã có khóa.

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
. .\tools\v2-env.ps1
Push-Location mobile
flutter pub get --enforce-lockfile
bundle.bat install
bundle.bat exec fastlane android release
Pop-Location
```

Fastlane kiểm tra mã, chạy test, build cả hai định dạng, ký số rồi kiểm chứng. File mới ở `mobile/build/app/outputs/flutter-apk/app-release.apk`, `mobile/build/app/outputs/bundle/release/app-release.aab` và `mobile/build/signature-report.json`. `artifacts/android` là nơi lưu bản bàn giao cục bộ. Có thể đặt API_BASE_URL HTTPS và cặp biến Supabase công khai trước khi chạy lane. Để ký bản phát hành trên GitHub Actions, thiết lập environment `firstaid-v2-release` và năm secrets theo [FASTLANE_SETUP](docs/capstone/FASTLANE_SETUP.md), chạy workflow Android release thủ công hoặc bằng tag `v2.*`. [Trạng thái CI](docs/capstone/CI_CD_REPORT.md). Không gửi khóa, thư mục .local hay nội dung database lên Git.

## Tài liệu

Các mục sau là tài liệu kế thừa. Ưu tiên lệnh, cổng và kết quả kiểm thử V2 ở trên và trong [hồ sơ Capstone](docs/capstone/CAPSTONE_ACCEPTANCE.md).

| Chủ đề | Tài liệu |
| --- | --- |
| Phạm vi và nghiệm thu | [PRD](docs/PRD.md) · [Đặc tả hệ thống](docs/baseline-v2/01_SYSTEM_SPEC.md) · [Tiêu chí nghiệm thu](docs/baseline-v2/08_ACCEPTANCE_AND_PLAN.md) |
| Dữ liệu và nguồn | [Dữ liệu tham chiếu](docs/DATA_REFERENCE.md) · [Thiết kế dữ liệu](docs/DATABASE_DESIGN.md) |
| Đánh giá AI | [Minh chứng, kết quả Gemini và cách tái hiện](docs/AI_EVALUATION.md) |
| API và vận hành | [Hợp đồng API](docs/baseline-v2/06_SHARED_CONTRACTS.md) · [Vận hành backend](backend/OPERATIONS.md) · [Bàn giao backend](docs/BACKEND_HANDOFF.md) |
| Phát triển theo thành phần | [Mobile](mobile/README.md) · [Admin](admin/README.md) · [Backend](backend/README.md) · [AI](ai/README.md) |
| Đóng góp | [Quy ước nhánh, commit và kiểm thử](CONTRIBUTING.md) |
