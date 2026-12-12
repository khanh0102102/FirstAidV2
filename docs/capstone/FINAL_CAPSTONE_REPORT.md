# FIRSTAIDV2 – FINAL CAPSTONE REPORT

```text
PHẠM VI KIỂM TRA FIRSTAIDV2
Đã đối chiếu 24 bài, 79 bước, 18 nhóm, 17 nguồn, 26 minh họa.
Giữ tra cứu offline, tìm kiếm, đọc bài, gallery, nguồn, hỏi đáp,
ảnh học liệu, API, quản trị, xác thực, xuất bản, thu hồi và đồng bộ.
Giới hạn kiểm chứng chi tiết trong TEST_REPORT.md.

CAPSTONE 1 – CLEAN ARCHITECTURE:
PASS

CAPSTONE 2 – AI:
PASS. ML Kit Android đã chạy offline. Chưa xác minh Gemini live.

CAPSTONE 3 – OFFLINE-FIRST:
PARTIAL. SQLite và PostgreSQL đạt local, chưa có Supabase hosted.

CAPSTONE 4 – MATERIAL 3, DARK MODE, 60FPS:
PASS trên máy ảo 60 Hz. Hai lượt profile đạt p95 ở ba luồng.
4/663 khung vượt 16,67 ms. Chưa đo trên điện thoại thật.

CAPSTONE 5 – FASTLANE CI/CD:
PARTIAL. Fastlane local thành công, Chưa xác minh workflow ký trên GitHub Actions.

OVERALL CAPSTONE:
3/5 VERIFIED

TESTS PASSED:
252 ca gồm backend 40, Admin 31, Python 113, Flutter 65 và Android 3.
Ngoài tổng này có 120/120 tình huống RAG và 2 lượt profile cuối.

TESTS FAILED:
0 trong các bộ chạy đến cuối ở lần xác nhận cuối cùng.
Ba lượt đo đầu vượt ngưỡng. Đã giữ số liệu và lịch sử lỗi đã sửa.
Flutter bỏ qua test Supabase. Test ảnh Python được chạy trong backend
system và bị bỏ qua khi chạy pytest độc lập.

SIGNED APK:
artifacts/android/app-release.apk
SHA-256 443fcdfa253ee3de9f39391149e90a4b2544b90e4cde5bb33e66445610df8f9a

SIGNED AAB:
artifacts/android/app-release.aab
SHA-256 c4a451af6fb065b55cd4dbff13a3e2ad25959a17fd6071be0cbf8ce775316467

REMAINING BLOCKERS:
Thiếu project Supabase V2 và thông tin kết nối để chạy đồng bộ hosted.
Cần cấu hình khóa ký và chạy workflow phát hành Android trên GitHub Actions.
Gemini cần khóa phía server nếu muốn xác minh thêm luồng streaming.
Chưa có số đo trên điện thoại thật hoặc bản build iOS.

HOW TO RUN:
Mở PowerShell trong FirstAidV2.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/start-local.ps1 -PortableDatabase
Mở http://127.0.0.1:5273 và dùng tài khoản V2.
Chạy flutter run trong mobile sau khi nạp môi trường theo README.
APK bàn giao chạy offline. Build lại với API HTTPS để dùng mạng.
```

Báo cáo ghi nhận kết quả kiểm thử cục bộ. APK, AAB và khóa ký được lưu ngoài Git.

[Hướng dẫn chạy](../../README.md) · [Bảng nghiệm thu](CAPSTONE_ACCEPTANCE.md) · [Báo cáo thử](TEST_REPORT.md) · [Chữ ký](evidence/signature-report.json) · [Đo hiệu năng](PERFORMANCE_REPORT.md)
