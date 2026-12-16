# Acceptance tests

Các test ở đây gọi API thật sau khi nhóm hoàn thành CP5.

## Chạy

```bash
python -m pytest tests -q
```

## Nguyên tắc

- Không hardcode kết quả nghiệp vụ.
- Dùng `/tools/call` hoặc SQL độc lập để lấy sự thật đối chiếu.
- Mỗi test kiểm tra `tool_calls`, câu trả lời và tác dụng phụ.
- Không ghi token hoặc secret vào output/evidence.
