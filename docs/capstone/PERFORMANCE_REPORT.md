# Đo khung hình Android

**Kết quả** đạt ngưỡng p95 của thiết bị thử 60 Hz trong hai lượt cuối. Tổng cộng 4/663 khung có ít nhất một trong hai thời gian vượt 16,67 ms. Chưa đo trên điện thoại thật. Không suy rộng kết quả sang thiết bị khác hoặc coi đây là cam kết mọi khung đều đạt 60 fps.

## Thiết lập và cách đọc số liệu

Flutter 3.47.6, `flutter drive --profile`, máy ảo FirstAidV2_Test Android x86_64, 1080 × 2400, 420 dpi. Hai lượt cuối dùng GPU máy chủ RTX 4060 Laptop, OpenGL ES, tắt Vulkan trong emulator. [Thông số ADB](evidence/profile-device.txt) xác nhận tần số 60 Hz. [Dữ liệu đo](evidence/profiles.json) lưu cả các lượt không đạt.

[Test profile](../../mobile/integration_test/frame_budget_test.dart) thu FrameTiming của Flutter cho từng hành trình. Chờ SQLite sẵn sàng và tách các lô thời gian khởi động trước khi đo lần chuyển tab đầu tiên. Tính p95 riêng cho build và raster bằng phần tử thứ ceil(0,95 × N) sau khi sắp tăng. Test yêu cầu hơn 10 khung mỗi luồng và cả hai p95 ≤ 16.667 µs. Cột cuối đếm mỗi khung vượt ngưỡng ở một hoặc cả hai luồng một lần. Các số này đo chi phí dựng và vẽ, không đo trực tiếp khoảng thời gian giữa hai lần màn hình hiển thị.

| Lượt | Thao tác | Khung | p95 UI, ms | p95 raster, ms | Vượt |
|---|---|---:|---:|---:|---:|
| 3 | Chuyển bốn lần giữa ba tab | 29 | 9,476 | 12,793 | 1 |
| 3 | Cuộn hai chiều, tìm không dấu | 231 | 1,368 | 4,733 | 0 |
| 3 | Mở bài, cuộn và quay lại | 72 | 2,062 | 5,475 | 1 |
| 4 | Chuyển tab | 29 | 9,685 | 13,572 | 1 |
| 4 | Cuộn và tìm | 231 | 1,367 | 3,835 | 0 |
| 4 | Đọc bài | 71 | 2,149 | 6,269 | 1 |

## Các lượt chưa đạt và thay đổi

- SwiftShader dựng bằng phần mềm có p95 raster chuyển tab 252,084 ms. Lần đầu bật GPU host có p95 UI chuyển tab 27,635 ms. Lượt profile2 có p95 raster 20,232 đến 23,922 ms. Nhật ký emulator ghi nhận lỗi bộ nhớ ảnh với Vulkan.
- V2 dùng ListView.builder và giữ trạng thái tab, tránh dựng lại khi chọn lại cùng tab, thêm RepaintBoundary cho trang và thanh dưới, dùng buildWhen, chỉ mục tìm kiếm theo vòng đời bài và giải mã JSON lớn trên isolate ở release. Ảnh gallery giới hạn chiều rộng giải mã 1.200 pixel. OCR chạy trên hàng đợi nền Android.
- Cấu hình kết xuất và mã ứng dụng cùng thay đổi. Không thể quy toàn bộ cải thiện cho một thay đổi code. Khởi động lạnh, xử lý ảnh, thời gian mạng và độ trễ chạm đến hiển thị cần phép đo riêng.

## Lặp lại

Dùng thiết bị thử riêng không có bản V2 cần giữ vì driver có thể gỡ bản thử. Từ mobile, sau khi cấu hình môi trường Flutter, thay DEVICE_ID bằng giá trị từ `flutter devices`.

```powershell
flutter pub get --enforce-lockfile
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/frame_budget_test.dart --profile -d DEVICE_ID
```

Lưu dòng FIRSTAID_V2_FRAME_TIMINGS cùng thiết bị, tần số và chế độ kết xuất. Không dùng số liệu debug. Lệnh flutter test của SDK này không có tùy chọn --profile.
