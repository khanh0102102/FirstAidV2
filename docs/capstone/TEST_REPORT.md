# Kiểm thử và bảo toàn nghiệp vụ

Ngày 12/12/2026. [Tóm tắt trích từ log thực thi](evidence/test-results.json), [hồi quy AI](evidence/rag-regression.json), [kiểm tra máy chủ](evidence/launcher.json), [đo frame](evidence/profiles.json). Log thô cục bộ ở `.local/logs/`, không đưa tệp chứa cấu hình vận hành vào bộ minh chứng.

| Nhóm | Đạt | Kết quả lượt cuối |
|---|---:|---|
| Backend unit | 12 | Đầu vào, giới hạn, phân loại tình huống, ảnh, quyền truy cập |
| PostgreSQL và API integration | 27 | Migration, seed, RLS, khóa phiên, CSRF, biên tập, media, rollback, thu hồi |
| Node và FastAPI system | 1 | Server thật, ETag, xuất bản và gỡ bài, kiểm thử ảnh nội bộ |
| Admin Vitest | 23 | 8 tệp kiểm thử, build production thành công |
| Playwright | 7 + 1 | 7 ca giao diện demo, 1 đăng nhập, tra cứu danh mục, nguồn và đăng xuất qua backend thật |
| Python AI và công cụ | 113 | Thêm 1 test ảnh được gọi bởi backend system, bỏ qua khi chạy pytest độc lập |
| Flutter | 65 | Kiến trúc, Domain, widget, stream, SQLite, theme, OCR và cập nhật từ các snapshot xuất bản. Bỏ qua 1 ca cần Supabase thật |
| Android integration | 3 | 2 ca dữ liệu thật, 1 ca ML Kit ngoại tuyến |
| **Tổng** | **252** | Không cộng lần chạy lặp, các bước teardown, profiling hoặc bộ hồi quy riêng |

Chạy lại theo [README](../../README.md). Các lệnh chính gồm `npm.cmd test` ở backend và admin, `npm.cmd run test:integration` và `npm.cmd run test:system` ở backend, `npm.cmd run test:e2e` và `npm.cmd run test:e2e:live` ở admin, pytest cho ai/tests và tools/tests, `flutter analyze`, `flutter test` và hai tệp tích hợp Android. Fastlane chạy lại phân tích và kiểm thử trước khi tạo artifact.

## Những lỗi đã phát hiện

- Quyền Windows chặn tạo symlink desktop khiến tệp đăng ký plugin Android bị thiếu. Lần đầu debug gặp lỗi native khi lấy thư mục tạm. Tắt tạo plugin desktop trong cấu hình V2, chạy lại pub get và kiểm tra đủ plugin. Đồng nhất namespace Kotlin và applicationId để driver nhận đúng gói V2 trên máy ảo thử.
- Bản release phải tái tạo plugin theo build mode. Fastlane cho Flutter tự chạy bước này, kiểm tra có SqflitePlugin và không có IntegrationTestPlugin. Cấu hình JDK 17 riêng, bỏ dấu gạch chéo cuối biến JAVA_HOME trước khi chuyển cho Flutter trên Windows.
- OCR khởi tạo inSampleSize bằng 1, dừng hoạt ảnh tải trước hộp thoại và chờ kết quả bất đồng bộ trong test. Kiểm tra lại với ảnh chụp thật khi tắt mạng. Thêm test ngăn lần đồng bộ cloud đầu chép bản cũ hơn thư viện đi kèm.
- Lệnh flutter test không nhận --profile. Đổi sang flutter drive. Ba lần đo đầu vượt ngưỡng. Hai lần cuối đạt trên máy ảo GPU sau điều chỉnh mã và cấu hình kết xuất. [Báo cáo hiệu năng](PERFORMANCE_REPORT.md) giữ nguyên số đo thất bại.
- Bộ pytest được chạy lại với database riêng và tắt cache pytest sau lỗi quyền thư mục tạm. Còn cảnh báo tương thích AnyIO của Starlette. Gradle, Kotlin, Android Gradle Plugin và Ruby có thông báo về hỗ trợ trong tương lai.

## Phạm vi xác nhận

[Đối chiếu dữ liệu](evidence/preservation.json) xác nhận 47 tệp giữ nguyên, hai schema trả 24 bài, 79 bước, 18 danh mục, 17 nguồn, ETag và 304. Kiểm tra gói nội dung xác nhận 26 minh họa. Ứng dụng, quản trị, API, xác thực, dữ liệu và luồng RAG đã được thử theo phạm vi vừa nêu. Không có lỗi còn mở trong bộ 252 ca đã chạy đến cuối. Hai lần skip độc lập nêu trong bảng. Chưa xác nhận Gemini thật, Supabase hosted, GitHub Actions, iOS hoặc điện thoại thật. Chưa có bằng chứng triển khai production hoặc thẩm định y khoa.
