# Trace checklist

- [ ] Mỗi `POST /chat` tạo đúng một trace `agent-chat`.
- [ ] `session_id` có dạng `<user>:<thread>`.
- [ ] Có span CHAT.
- [ ] Có span cho từng tool MCP, sandbox và A2A.
- [ ] LiteLLM trace xuất hiện.
- [ ] Trace không chứa JWT, API key, password hoặc system secret.
- [ ] Sau restart agent-api, trace dùng đúng session/thread.
