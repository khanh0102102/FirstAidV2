# Ranh giới kiến trúc Flutter

Mốc Phase 2 đạt 55 test Flutter gồm 2 test kiến trúc và vòng đời xuất bản lấy từ PostgreSQL. dart analyze không còn cảnh báo. Chạy lại bằng flutter test test/architecture_test.dart từ mobile.

- first_aid/domain/library.dart chứa thực thể và điều kiện công khai. search.dart giữ chuẩn hóa tiếng Việt, nhóm tuổi, thứ tự và từ khóa dùng chung. LibraryMapper kiểm cấu trúc và tham chiếu tại biên dữ liệu.
- settings/domain/content.dart cung cấp Catalogue, ContentRepository, LoadContent và SyncContent. SnapshotRepository chịu trách nhiệm I/O. ContentUpdateCubit quản lý vòng đời tải và hiển thị.
- assistant/domain/assistant.dart đặt quy tắc tuổi, lịch sử hội thoại, Question và lỗi ChatFailure. RemoteAssistant, ChatMapper, dịch vụ nguồn và trình chọn ảnh nằm trong data. AssistantCubit và các màn hình chỉ dùng hợp đồng Domain.
- app.dart lắp ghép các phụ thuộc. core/network và core/storage thuộc Data. core/theme và core/widgets thuộc Presentation. Các màn hình home và knowledge dùng chung nghiệp vụ first_aid.
- Test quét tệp Dart sản phẩm, phân loại đường dẫn, kiểm tra import, export và part bao gồm package:mobile. Test âm bắt các lối tắt qua Dio, storage, Flutter và tầng khác. Đây là kiểm tra tĩnh theo chỉ thị Dart, không thay thế đánh giá thủ công logic.

Giữ lại một số trường JSON của thực thể để bảo toàn tương thích schema và metadata biên tập. Không có phụ thuộc framework trong Domain.

## Sau kiểm thử tích hợp

Tính năng quét tiêu đề bổ sung hợp đồng LessonScanner và use case ScanLessonTitles trong knowledge/domain. AndroidLessonScanner gọi nền tảng từ data. ScanButton trong presentation nhận hợp đồng, chỉ hiển thị tên từ thư viện và yêu cầu xác nhận. app.dart kết nối qua RepositoryProvider. Bộ phân tích không phát hiện lỗi và [65 test Flutter đã đạt](evidence/test-results.json), trong đó có hai test ranh giới kiến trúc.
