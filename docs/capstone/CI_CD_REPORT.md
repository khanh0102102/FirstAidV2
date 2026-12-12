# Tự động hóa phát hành Android

**PARTIAL.** Đã chạy Fastlane cục bộ trên Windows. Chưa xác minh bản ký trên GitHub Actions.

| Giai đoạn | Triển khai | Kết quả |
|---|---|---|
| Kiểm tra dự án | [ci.yml](../../.github/workflows/ci.yml) | Kết quả local có trong [báo cáo kiểm thử](TEST_REPORT.md). Theo dõi [các lần chạy CI](https://github.com/khanh0102102/FirstAidV2/actions/workflows/ci.yml) trên GitHub. |
| Checkout và cài đặt | [android-release.yml](../../.github/workflows/android-release.yml) | Mô tả runner Ubuntu, Java 17, Node 24, Flutter 3.47.6, Ruby 3.3, Bundler và Android SDK |
| Analyze và test | [Fastfile](../../mobile/fastlane/Fastfile) | Không có lỗi phân tích. 65 test Flutter đạt, 1 bỏ qua |
| Tạo APK, AAB và ký | [Gradle](../../mobile/android/app/build.gradle.kts) | Dùng chứng thư V2, bản release không dùng khóa debug |
| Kiểm tra | [verify.cjs](../../mobile/fastlane/verify.cjs) | apksigner, aapt, jarsigner -strict và keytool đối chiếu chứng thư |
| Xuất kết quả | [Báo cáo chữ ký](evidence/signature-report.json) và [Fastlane XML](evidence/fastlane-local.xml) | Artifact local ở `artifacts/android/`. Chưa upload CI hay Play Store |

Chạy từ mobile bằng `bundle.bat exec fastlane android release`. Lần build bàn giao không đặt biến endpoint. Bản APK dùng được offline. Khi cần cập nhật và hỏi đáp, truyền endpoint API HTTPS rồi phát hành lại. Chỉ truyền URL Supabase và publishable key theo cặp.

Workflow chạy thủ công hoặc khi có tag `v2.*`. Quyền đọc contents, không giữ credential checkout. Khóa CI được giải mã tạm, tạo file độc quyền, thu hồi tệp do lane tạo khi kết thúc. Dùng environment được bảo vệ và hạn chế quyền chạy với mã chưa duyệt. Xem [cách chuẩn bị secrets](FASTLANE_SETUP.md). Để chuyển trạng thái sang PASS cần lưu run ID, log thành công, tải cả hai artifact từ runner và đối chiếu SHA-256, chứng thư với báo cáo của chính lượt CI.
