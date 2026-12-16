# Langfuse setup

Langfuse dùng để lưu trace của agent và LiteLLM. Các giá trị bên dưới chỉ là
placeholder; secret thật phải nằm trong `.env` hoặc `.llm.env`, không commit.

## Thành phần

```text
clickhouse
redis
langfuse-web
langfuse-worker
```

## Trace contract

Agent API phải tạo một trace cho mỗi lượt chat:

```text
name: agent-chat
session_id: <sub>:<thread_id>
metadata: role, model
```

Mỗi lần gọi tool tạo một span con. Không ghi password, JWT, API key hoặc nội
dung secret vào input/output của trace.

LiteLLM cần gửi trace riêng với tên dạng `litellm-acompletion`. Nếu làm được,
dùng `traceparent` để nối trace agent và LiteLLM.

## Kiểm tra CP6

1. Langfuse health trả OK.
2. Gửi một request `/chat`.
3. Tìm trace theo `session_id`.
4. Xác nhận có span CHAT và span từng tool.
5. Xác nhận trace không chứa secret.
