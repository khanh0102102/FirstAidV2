# Hướng dẫn dùng FirstAidV2

## Trên Android

1. Cài `artifacts/android/app-release.apk` vào máy thử. Mã gói V2 độc lập với bản cũ. AAB dành cho quy trình phân phối Android. Bản APK bàn giao dùng thư viện offline và quét tiêu đề. Để thử hỏi đáp và cập nhật, dùng bản debug nối stack V2 hoặc build lại với endpoint HTTPS.
2. Tắt mạng, mở **Trang chủ**. Chọn nhóm tình huống, đối tượng và bài. Có thể đọc từng bước, xem hình và chuyển sang toàn văn. Liên kết đến tài liệu ngoài có thể cần mạng.
3. Chọn **Kiến thức**, thử tìm `cho can` và lọc theo nhóm tuổi. Xóa tìm kiếm để xem lại danh sách. Ở Android, nhấn biểu tượng quét cuối ô trống, chọn ảnh chụp rõ tiêu đề có trong thư viện, chờ đề xuất rồi chọn tên bài. Có thể hủy hoặc tự gõ. Chỉ dùng ảnh học liệu không có dữ liệu cá nhân.
4. Mở biểu tượng bánh răng, chọn **Giao diện → Tối**, đóng hẳn và mở lại. Có thể đổi về Sáng hoặc Hệ thống. Vào **Kiểm tra cập nhật** khi có máy chủ. Kiểm tra ngày tải và số bài. Nếu thất bại, đọc tiếp bản đang có rồi thử lại.
5. Với bản đã kết nối, **Hỏi đáp** cho phép nhập câu hỏi học tập, chọn đối tượng, gửi, hủy, hỏi tiếp, thử lại, mở nguồn và bắt đầu cuộc trò chuyện mới. Chức năng gửi ảnh sang dịch vụ hỏi đáp khác với quét tiêu đề cục bộ. Chỉ dùng ảnh đã có quyền chia sẻ, không chứa dữ liệu nhận dạng. Gemini cần cấu hình máy chủ riêng.

## Cho biên tập viên

Chạy [stack V2](../../README.md) và mở [Admin local](http://127.0.0.1:5273). Tài khoản khởi tạo nằm trong `.local/credentials.json` trên máy chủ. Đổi mật khẩu riêng, đăng xuất sau khi sử dụng. Thử nghiệp vụ xuất bản trên cơ sở dữ liệu thử riêng. Chọn danh mục và nguồn, nhập nội dung, thêm các bước, bố cục và ảnh, lưu nháp, xem trước rồi thực hiện quy trình kiểm tra trước khi xuất bản. Đối chiếu nhật ký và bản cập nhật trên mobile. Gỡ xuất bản, cập nhật lại và kiểm tra bài đã rời thư viện. Khi nội dung thay đổi cần cập nhật chỉ mục AI theo hướng dẫn vận hành.

Phạm vi ứng dụng là học và tra cứu. Kho nội dung có kiểm tra biên tập và chưa xác nhận thẩm định lâm sàng. Khi demo không thực hiện cuộc gọi khẩn cấp thật.
