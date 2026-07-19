# Jira and AI Chatbot MVP

## Goal
Hoàn thiện trải nghiệm Jira cho Student/Team Leader và đưa chatbot từ web sang Flutter với lịch sử, trạng thái lỗi và retry.

## Tasks
- [x] Đối chiếu payload Jira/chat với web và thử API live → Verify: contract khớp web; tài khoản test hiện trả 401 và đã được ghi nhận.
- [x] Hoàn thiện màn Jira, trạng thái sync, chi tiết issue và thao tác leader → Verify: widget/API states có loading, empty, error, retry.
- [x] Thêm repository, provider và model cho chatbot → Verify: parse được response chat và history của API.
- [x] Thêm màn chatbot toàn màn hình, định dạng nội dung và xóa phiên hiện tại → Verify: gửi/retry/xem lịch sử hoạt động bằng widget tests.
- [x] Tích hợp chatbot vào navigation hiện tại → Verify: mở được từ AppBar sau đăng nhập.
- [x] Chạy format, analyze, test và Chrome smoke test → Verify: analyzer sạch, 10 test pass, Chrome khởi động thành công.

## Done When
- [x] Jira và chatbot đã nối đúng contract API production được cung cấp.
- [x] Các luồng mạng chậm/lỗi đều có phản hồi và cách thử lại.

## Notes
- Online-only; không cache hội thoại offline.
- Giữ nguyên Riverpod, secure token storage và navigation drawer/rail hiện tại.
- Kiểm thử API live đang chờ tài khoản kiểm thử đăng nhập được trở lại.
