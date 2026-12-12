# Ký Android cho FirstAidV2

Mã gói vn.firstaid.community.v2. Dùng JDK 17, Android Build Tools 36.0.0, Flutter 3.47.6, Node 24, Ruby 3.3 và Bundler. Gemfile.lock khóa Fastlane 2.243.0 cho Windows và Linux. Cần compiler MSYS2 UCRT64 nếu cài gem native trên Windows. [Hướng dẫn Fastlane Android](https://docs.fastlane.tools/getting-started/android/setup/).

## Chuẩn bị trên Windows

Từ thư mục V2 chạy các lệnh trong cùng một phiên PowerShell. Script v2-env.ps1 chỉ thiết lập biến cho phiên đang chạy. Nếu không có SDK portable đi kèm, cài SDK và đặt ANDROID_HOME, JAVA_HOME cùng PATH trước khi bắt đầu.

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
. .\tools\v2-env.ps1
flutter config --no-enable-windows-desktop --no-enable-linux-desktop
flutter config --jdk-dir ($env:JAVA_HOME.TrimEnd('\'))
# Chỉ chạy trên bản sao mới chưa có khóa
powershell -ExecutionPolicy Bypass -File tools/setup-android-signing.ps1
Set-Location mobile
flutter pub get --enforce-lockfile
bundle.bat install
bundle.bat exec fastlane android test
bundle.bat exec fastlane android release
```

Khóa ký nằm trên máy phát triển. Script từ chối ghi đè khóa đã có. Sao lưu riêng .local/android-signing/firstaid-v2-upload.p12 và mobile/android/key.properties trong kho bí mật. Không đưa chúng vào Git, báo cáo hoặc artifact. Đổi khóa có thể làm mất khả năng cập nhật bản đã cài.

Lane test chạy phân tích và kiểm thử. Build tạo cả APK và AAB. Verify so sánh chứng thư với keystore, xác minh đúng applicationId, từ chối APK debuggable và kiểm JAR ở chế độ strict. Release gọi đủ ba lane. Có thể chạy lại node fastlane/verify.cjs từ mobile để kiểm tra tệp. Kết quả nằm tại mobile/build/signature-report.json.

## GitHub Actions

Trên repository V2 độc lập, cấu hình Environment có tên firstaid-v2-release, giới hạn tag, bảo vệ nhánh và quyền duyệt phát hành.

| Secret | Giá trị cần lấy từ kho bí mật |
|---|---|
| V2_KEYSTORE_BASE64 | Nội dung nhị phân PKCS12 mã hóa base64 một dòng |
| V2_STORE_PASSWORD | storePassword |
| V2_KEY_ALIAS | keyAlias |
| V2_KEY_PASSWORD | keyPassword |
| V2_CERT_SHA256 | SHA-256 chứng thư ký đã đối chiếu độc lập với keytool |

Có thể chép base64 vào clipboard cục bộ bằng PowerShell rồi dán trực tiếp vào Secret. Xóa clipboard ngay sau đó. Không lưu vào tệp trong repository.

```powershell
Set-Clipboard -Value ([Convert]::ToBase64String([IO.File]::ReadAllBytes((Resolve-Path .local/android-signing/firstaid-v2-upload.p12))))
```

Các biến công khai tùy chọn API_BASE_URL (HTTPS kèm /api/v1), SUPABASE_URL và SUPABASE_PUBLISHABLE_KEY được chuyển thành dart-define. Không dùng key máy chủ. Nếu để trống cả ba, bản release chỉ có bộ nội dung offline. Chạy workflow Android release thủ công hoặc bằng tag v2.* sau khi tự cấu hình repository. Artifact có APK, AAB, báo cáo hash và XML Fastlane. Workflow không gửi lên Play Store.
