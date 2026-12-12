# SQLite và đồng bộ nội dung

## Đọc và ghi trên thiết bị

[SqliteSnapshotStore](../../mobile/lib/core/storage/snapshot_store.dart) mở `firstaid_v2_content.db` phiên bản 3. Bảng snapshot có một hàng hiện hành, lesson_images giữ BLOB theo mã ảnh, preferences lưu lựa chọn giao diện. [SnapshotRepository](../../mobile/lib/features/settings/data/snapshot_repository.dart) ưu tiên đọc SQLite. Nếu chưa có dữ liệu hợp lệ, ứng dụng kiểm tra thư viện đi kèm và dùng bản này ngay cả khi chưa ghi được database. Có 24 bài, 79 bước, 18 nhóm, 17 nguồn và 26 minh họa đóng gói.

Sau khi chọn **Kiểm tra cập nhật**, ContentUpdateCubit chặn thao tác đồng thời. Màn hình thể hiện đang cập nhật, không đổi, thành công hoặc lỗi. Người dùng vẫn đọc được bản trước đó khi mạng hoặc quá trình ghi gặp lỗi.

| Giai đoạn | Kiểm soát |
|---|---|
| Chọn nguồn | Có cấu hình Supabase thì đọc đúng bảng public qua [PostgREST](../../mobile/lib/features/settings/data/supabase_feed.dart). Nếu chưa cấu hình, dùng API snapshot cũ với If-None-Match. Không chuyển âm thầm sang một nguồn ghi khác khi cloud lỗi. |
| Hạn mạng | Supabase giới hạn chờ 20 giây. Lỗi Dio tạm thời, 429 hoặc 5xx được thử lại tối đa hai lần sau 250 và 500 ms. Không thử lại khi hủy hoặc gặp lỗi HTTP 4xx khác. |
| Kiểm chứng | Cấu trúc, vùng, locale, cấu hình, bài công khai, nguồn, ETag hoặc mã v2 của payload phải khớp. Đối chiếu số revision cloud tăng, thời gian xuất bản và revision từng bài, từng nguồn qua [Catalogue](../../mobile/lib/features/settings/domain/content.dart). Chặn bản cloud cũ ngay từ lần tải đầu. |
| Bảo toàn | Không thay bản đã tải có cùng version. Tải đủ media cần thiết qua backend, kiểm tra định dạng, tối đa 5 MiB mỗi ảnh và 48 MiB tổng. Lỗi giữa chừng giữ nguyên dữ liệu. |
| Commit | Trong một giao dịch SQLite, kiểm lại toàn văn snapshot cũ, thay ảnh và snapshot cùng lúc. Giao dịch đến trễ bị từ chối. Snapshot đầy đủ loại bài đã thu hồi và ảnh không còn dùng. Không đụng bảng tùy chọn. |

Thiết bị không thể biết bài bị thu hồi trong lúc ngoại tuyến. Việc thu hồi có hiệu lực trên máy sau lần đồng bộ thành công tiếp theo. Khi chuyển dự án cloud hoặc khôi phục bản sao lưu, cần duy trì revision tăng dần và xuất bản lại có kiểm soát.

## Bằng chứng

- [Hai schema API thật](evidence/preservation.json), [Android và kiểm thử](evidence/test-results.json), [khởi động offline](evidence/offline-home.png), [thư viện offline](evidence/offline-knowledge.png).
- [Test SQLite](../../mobile/test/cloud_sync_test.dart) mở lại database, kiểm tra xung đột ghi, lỗi giữa transaction, thu hồi và retry. Phần mạng PostgREST của test giao thức dùng dữ liệu thử.
- [Test PostgreSQL](../../backend/tests/integration/cloud.test.js) thực thi SQL và RLS với vai trò tạm, chặn DELETE và truy cập schema riêng, xác nhận rollback, chống tăng phiên bản trùng và gỡ bài.
- **PARTIAL** do chưa có dự án Supabase từ xa. [Quy trình kiểm chứng](CLOUD_BAAS_SETUP.md) yêu cầu dữ liệu tải qua HTTPS thật rồi mở lại SQLite.
