# AI trên thiết bị và hỏi đáp có kiểm chứng

## Chức năng đã kiểm chứng trên Android

Trong Kiến thức, biểu tượng quét ở ô tìm kiếm trống cho phép chọn ảnh có tiêu đề bài học. [ML Kit Text Recognition cho Android](https://developers.google.com/ml-kit/vision/text-recognition/v2/android) được tích hợp theo phương án đóng gói model Latin `com.google.mlkit:text-recognition:16.0.1`. Không cần khóa Gemini để sử dụng chức năng này.

1. [AndroidLessonScanner](../../mobile/lib/features/knowledge/data/android_lesson_scanner.dart) dùng lại trình chọn ảnh. Ảnh JPEG hoặc PNG giới hạn 5 MiB và 16 triệu điểm ảnh. Xóa bản tạm thuộc cache ứng dụng sau khi đọc, giữ nguyên ảnh gốc.
2. [MainActivity](../../mobile/android/app/src/main/kotlin/vn/firstaid/community/v2/MainActivity.kt) giải mã ảnh trên hàng đợi nền, giảm kích thước khi cần, chờ model tối đa 10 giây và đóng recognizer. Dart giới hạn 12 giây cho lời gọi native. Ứng dụng không tải ảnh quét lên backend.
3. [ScanLessonTitles](../../mobile/lib/features/knowledge/domain/lesson_scan.dart) chuẩn hóa dấu, chữ hoa và dấu câu, chỉ trả về tên bài khớp trọn cụm từ trong danh mục. [ScanButton](../../mobile/lib/features/knowledge/presentation/scan_button.dart) yêu cầu chọn tên bài, cho hủy, chặn kết quả trễ và giữ tìm kiếm thủ công khi lỗi. Hủy bỏ kết quả trên UI, công việc native đã bắt đầu có thể chạy tới khi hoàn tất hoặc hết hạn.
4. OCR phục vụ tra cứu tiêu đề. Ảnh mờ, xoay hoặc tiêu đề khác cách viết có thể không khớp. Không hiển thị hướng dẫn đọc từ ảnh, không phân tích thương tích.

**Kiểm chứng thật.** [Test Android](../../mobile/integration_test/lesson_ocr_test.dart) dùng ảnh PNG chụp từ màn hình đang hiển thị thẻ bài, thay bước chọn ảnh hệ điều hành bằng truyền trực tiếp các byte chụp. Thử nghiệm chỉ nhập từ “cam” trước khi chụp, xóa bộ lọc và xác nhận lại 24 bài. Model trong ứng dụng đọc đúng “Chảy máu cam”. Chọn tiêu đề trả đúng một bài. [Log thiết bị](evidence/mlkit-device.txt) xác nhận bật chế độ máy bay, Wi-Fi và dữ liệu di động đã tắt, model Latin cục bộ và TensorFlow Lite đã khởi tạo. [Kết quả test](evidence/test-results.json) ghi kích thước ảnh và kết quả chọn. [Test giới hạn](../../mobile/test/lesson_scan_test.dart) kiểm tra văn bản lạ, khớp nguyên từ, hủy và lỗi.

**Kiểm chứng trên APK ký số.** Khi đang ở chế độ máy bay, chọn [ảnh thư viện](evidence/offline-knowledge.png) từ [bộ chọn ảnh Android](evidence/ocr-picker.png) trong bản release. Ứng dụng [đề xuất tiêu đề có trong ảnh](evidence/ocr-release.png) và [lọc còn một bài](evidence/ocr-result.png) sau khi người dùng xác nhận. Hash APK có trong [log thiết bị](evidence/mlkit-device.txt).

## Gemini streaming và lớp kiểm chứng

- [Python](../../ai/firstaid_rag/streaming.py) đọc SSE từ [Gemini streamGenerateContent](https://ai.google.dev/api/generate-content) bằng HTTP streaming, giới hạn kích thước và thời gian. Loại phản hồi bị chặn, thiếu STOP, không hợp lệ hoặc bị cắt. Nội dung ứng viên nằm ở máy chủ cho tới khi kiểm tra xong.
- [Node](../../backend/src/modules/assistant/assistant.routes.js) thêm `POST /api/v1/assistant/query-stream`. NDJSON có từng dòng trạng thái thuộc danh sách cho phép và một kết quả cuối. Trước khi gửi, Node kiểm tra ID, phiên bản, đối tượng, trang, liên kết bài với nguồn và trạng thái xuất bản trong PostgreSQL. Chặn trích dẫn cũ hoặc thiếu bằng chứng. Chính sách khẩn cấp, xác minh nguồn, hỏi lại, ảnh và JSON cũ được giữ.
- [RemoteAssistant](../../mobile/lib/features/assistant/data/assistant_repository.dart) và Cubit hiển thị tiến trình, giới hạn mặc định 40 giây, dùng CancelToken và bỏ phản hồi trễ. Node ngắt HTTP phía AI khi client đóng. Luồng Python kiểm tra hủy tại lần nhận dữ liệu kế tiếp hoặc hết thời gian chờ.
- Khi không có khóa, máy chủ dùng trích xuất BM25. [Kiểm tra liên tầng](evidence/preservation.json) ghi hai trạng thái và ba trích dẫn. [Hồi quy](evidence/rag-regression.json) đạt 40/40 ca hiệu chỉnh, 80/80 ca kiểm thử. Đây là bộ câu hỏi do dự án biên soạn, chưa đánh giá lâm sàng độc lập.
- **Gemini live còn BLOCKED.** Không có khóa trong V2. Đặt khóa vào `.local/gemini-key.txt` ở máy chủ, sao chép `ai/generation.example.json` thành `.local/generation.json`, chọn `grounded`, `gemini` và model được cấp quyền. Khởi động lại dịch vụ rồi chạy `node tools/verify-live-stream.cjs`. Script yêu cầu đủ sự kiện generating, receiving, verifying, kiểm chứng nguồn, kết quả grounded và trích dẫn. Các test giao thức chỉ kiểm tra cách đọc SSE. Không dùng chúng để chứng minh Gemini hoạt động.

Giữ nguyên nội dung và cờ `clinical_expert_review=false`. Cần quy trình thẩm định riêng trước khi cân nhắc phát hành cho mục đích y tế.
