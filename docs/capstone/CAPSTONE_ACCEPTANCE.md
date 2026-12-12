# Biên bản nghiệm thu FirstAidV2

Ngày 12/12/2026. **3/5 VERIFIED** theo phạm vi kiểm tra dưới đây. [Báo cáo cuối](FINAL_CAPSTONE_REPORT.md) và [hướng dẫn thao tác](USER_GUIDE.md).

| Tiêu chuẩn | Kết luận | Bằng chứng và giới hạn |
|---|---|---|
| 1. Clean Architecture | PASS | [Kiến trúc](ARCHITECTURE.md), [ranh giới](CLEAN_ARCHITECTURE_REPORT.md), [test tĩnh](../../mobile/test/architecture_test.dart) và [log Flutter](evidence/test-results.json). DI, use case và hợp đồng Domain đã được dùng trong luồng thực. |
| 2. AI | PASS | [ML Kit Android](AI_INTEGRATION_REPORT.md) nhận dạng tiêu đề từ ảnh offline bằng model thực. [Nhật ký](evidence/mlkit-device.txt), [hộp chọn](evidence/ocr-release.png), [kết quả](evidence/ocr-result.png). Gemini streaming chưa thử bằng khóa thật. |
| 3. Offline-first và BaaS | PARTIAL | [SQLite](OFFLINE_FIRST_REPORT.md), [projection và RLS](../../backend/tests/integration/cloud.test.js) đạt ở local. Cần [chạy đồng bộ hosted](CLOUD_BAAS_SETUP.md) với project Supabase V2 thật. |
| 4. Material 3, Dark Mode và 60 fps | PASS trên cấu hình đo | [Theme](MATERIAL3_DARK_MODE_REPORT.md), [lưu sau khi mở lại](evidence/dark-reopened.png), [hai lượt profile](PERFORMANCE_REPORT.md) đạt p95 UI và raster trên cả ba luồng máy ảo 60 Hz. 4/663 khung vượt ngưỡng. Chưa đo điện thoại thật. |
| 5. Fastlane CI/CD | PARTIAL | [Fastlane](FASTLANE_SETUP.md) ký và [xác minh cả hai artifact](evidence/signature-report.json) cục bộ. [Workflow](CI_CD_REPORT.md) phát hành Android cần được xác minh trên GitHub Actions. |

## Để xác minh hai tiêu chuẩn còn lại

1. Dùng project Supabase dành riêng cho V2, kiểm chứng truy cập public chỉ đọc và chạy vòng xuất bản, đồng bộ, mở lại offline và thu hồi. Lưu revision, log và bằng chứng SQLite.
2. Cấu hình môi trường firstaid-v2-release và các bí mật dùng để ký. Chạy workflow phát hành Android, lưu mã lần chạy và xác minh các tệp tải từ CI.
