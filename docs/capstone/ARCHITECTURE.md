# Kiến trúc FirstAidV2

Ứng dụng học và tra cứu sử dụng chung một thư viện đã xuất bản. Người dùng mobile không cần tài khoản. Quyền biên tập chỉ có ở Web Admin thông qua API Node.

```mermaid
flowchart TB
  Admin[React Admin] -->|phiên và CSRF| Node[Express]
  Node -->|giao dịch| DB[(PostgreSQL riêng)]
  DB -->|khi bật Supabase| Feed[PostgREST chỉ đọc]
  Node -->|token nội bộ| RAG[FastAPI và BM25]
  RAG -->|nếu cấu hình| Gemini[Gemini SSE]
  Feed --> Repo[SnapshotRepository]
  Node -->|API snapshot hoặc media| Repo
  Bundle[JSON và minh họa đóng gói] --> Repo
  Repo <--> SQLite[(SQLite trên máy)]
  Repo --> Domain[Domain]
  Domain --> UI[Flutter và Cubit]
  UI -->|câu hỏi| Chat[RemoteAssistant qua hợp đồng Domain]
  Chat --> Node
  OCR[ML Kit Android] -->|khớp tiêu đề cục bộ| Domain
```

Các mũi tên diễn tả luồng dữ liệu. Chiều phụ thuộc mã nguồn được kiểm tra riêng trong [báo cáo Clean Architecture](CLEAN_ARCHITECTURE_REPORT.md).

## Điểm tích hợp

- [app.dart](../../mobile/lib/app.dart) tạo client, kho nội dung, kho giao diện, trình đọc ảnh và trợ lý. Các màn hình nhận hợp đồng Domain. Native Android chỉ xử lý ảnh người dùng chủ động chọn.
- [Giao dịch ghi](../../backend/src/app.js) gọi [refreshFeed](../../backend/src/modules/snapshot/cloud.js) trước khi commit trong chế độ Supabase. Chỉ dùng một database nghiệp vụ cho mỗi môi trường. SQLite và bảng public là bản sao chỉ đọc đối với người dùng.
- [Gateway](../../backend/src/modules/assistant/assistant.service.js) xác minh từng liên kết nguồn với cùng một phiên bản dữ liệu công khai. Nếu chỉ mục AI cũ, kết quả không đủ bằng chứng bị chặn. Cần cập nhật lại chỉ mục khi nội dung đổi.
- Giữ API JSON, upload multipart, ETag và cả hai schema snapshot. Streaming là đường dẫn bổ sung. [Bằng chứng tương thích](evidence/preservation.json) bao gồm tiêu đề, các bước, nguồn và phản hồi 304.

## Cô lập

| Tài nguyên | Giá trị V2 |
|---|---|
| Android | `vn.firstaid.community.v2` cho applicationId và namespace |
| Dữ liệu ứng dụng | `firstaid_v2_content.db`, schema 3 |
| PostgreSQL portable | `127.0.0.1:55442`, `firstaid_v2`, `firstaid_v2_test` |
| API, AI nội bộ, giao diện quản trị | 8280, 8201, 5273 |
| Phiên quản trị | `FIRSTAIDV2_SESSION` |
| Công cụ và dữ liệu tạm | `.local-tools/` và `.local/` trong V2 |

Không đặt token AI, thông tin database, mật khẩu hoặc khóa ký vào tệp cấu hình Flutter. Chi tiết vận hành ở [README](../../README.md).
