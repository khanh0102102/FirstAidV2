# Giao diện và khả năng tiếp cận

[AppTheme](../../mobile/lib/core/theme/app_theme.dart) dùng Material 3, ColorScheme theo độ sáng, Be Vietnam Pro, màu nhận diện và các thành phần dùng chung cho nút, thẻ, trường nhập, dialog và AppBar. [Bảng màu](../../mobile/lib/core/theme/app_colors.dart) phân biệt nền, chữ phụ, viền, thao tác và cảnh báo. Một số màu thương hiệu cố định trên nền thanh điều hướng riêng. Thẻ bài dùng cặp màu theo nhóm ở chế độ sáng và chuyển theo độ sáng ở chế độ tối.

Trong **Cài đặt và dữ liệu → Giao diện**, Hệ thống là mặc định. Sáng và Tối ghi đè lựa chọn hệ thống. AppearanceCubit lưu qua [SqliteAppearance](../../mobile/lib/features/settings/data/sqlite_appearance.dart), khôi phục từ bảng preferences và báo lỗi nếu không thể lưu. Đồng bộ nội dung không ghi đè lựa chọn.

- [Kiểm thử giao diện](../../mobile/test/appearance_test.dart) đổi ba chế độ, mô phỏng hệ thống tối, chuyển ba tab và đóng, mở lại SQLite.
- Các bộ test màn hình kiểm tra tra cứu, chi tiết, 24 bài theo độ sáng, nguồn, hội thoại, phóng chữ và bố cục hẹp. Thanh điều hướng dùng Semantics và đổi bố cục khi chữ lớn. Chuyển trạng thái có xét tùy chọn giảm chuyển động.
- Ảnh chụp APK thực tế trên máy ảo khi mất mạng gồm [trang chủ](evidence/offline-home.png) và [thư viện](evidence/offline-knowledge.png). Kết quả [đo khung hình](PERFORMANCE_REPORT.md) chỉ áp dụng cho cấu hình thử.
- Chưa có kiểm định WCAG hoặc rà soát thủ công mọi tổ hợp font, trình đọc màn hình, ngôn ngữ bàn phím và hộp thoại hệ thống của các hãng.

**Thử lưu giao diện trên APK đã ký.** Hệ điều hành đang sáng. Từ [Hệ thống](evidence/system-settings.png), chọn [Tối](evidence/dark-settings.png), dừng hẳn tiến trình V2 và mở lại. [Ảnh sau khi khởi động lại](evidence/dark-reopened.png) vẫn là giao diện tối.
