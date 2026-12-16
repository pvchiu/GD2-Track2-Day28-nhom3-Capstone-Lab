# Báo cáo nhóm 3 — Day28 Internal Data Assistant

## 1. Tổng quan kiến trúc

PostgreSQL CRM/ERP → Debezium → Kafka → Bronze/Silver/Gold → lớp phục vụ. Airflow điều phối và contract chặn publish khi dữ liệu sai. Tài liệu đi qua LiteLLM embedding vào Qdrant. Agent gọi LiteLLM, MCP Data/Knowledge/Actions, research agent A2A và sandbox. Prometheus/Grafana theo dõi metrics, Langfuse lưu trace.

![Sơ đồ tổng quan tham chiếu](../assets/diagrams/overview.png)

Nhóm dùng SeaweedFS dưới tên service `minio` để giữ giao diện S3, TEI CPU phục vụ alias embedding `embed` trên laptop, và ClickHouse single-node cho Langfuse. [Giao diện thực tế](../docs/TEAM-INTERFACES.md).

## 2. Môi trường chạy thật

Windows 11 với WSL2 và Docker Compose. WSL báo 7,6 GiB RAM và 2,0 GiB swap. Chưa ghi nhận kiến trúc CPU và số CPU cấp cho Docker. Sandbox chạy container Python với mạng `none`, filesystem chỉ đọc, user không đặc quyền, bỏ capabilities và bật `no-new-privileges`. Chưa xác nhận gVisor.

## 3. Trạng thái và RAM dịch vụ

Các container dưới đây đang chạy khi đo bằng `docker stats --no-stream`, trước khi giảm tải để chạy acceptance. Đơn vị RAM là MiB.

| Nhóm | Container và RAM |
|---|---|
| Hạ tầng nền | postgres 131,6 · minio 240,2 · qdrant 62,7 · embedding 331,3 |
| CDC và lakehouse | kafka 351,6 · connect 665,1 · pipeline 170 · airflow 560,9 · airflow-scheduler 416 |
| Agent và MCP | litellm 809,7 · agent-api 133,1 · mcp-data 57,3 · mcp-actions 56,5 · mcp-knowledge 51 · research-agent 58,6 · sandbox-runner 40,3 |
| Quan sát | grafana 109,9 · prometheus 93,0 · langfuse-web 947,4 · langfuse-worker 336,2 · clickhouse 985,2 · redis 5,7 |

## 4. Kết quả kiểm thử

Kiểm thử trên Windows với WSL2 và Docker Compose. Bộ pytest CP4/CP5 chạy bằng Python 3.11. CP4 đạt 60 bài và CP5 đạt 9 bài. Lượt pytest toàn thư mục đạt 69 bài, bỏ qua 10 ca tích hợp. Ngày 16/12/2026, ba lượt `RUN_INTEGRATION=1 make test` đều đạt 10/10, kể cả ca nhớ hội thoại sau restart. Thời gian lần lượt là 71,33 giây, 55,80 giây và 60,94 giây. Langfuse web/worker và ClickHouse tạm dừng trong ba lượt để giảm tải WSL. [Chi tiết kiểm thử CP7](../evidence/cp7-final.txt).

## 5. Bằng chứng dữ liệu

- CP1 đạt 14/14 với PostgreSQL, S3, Qdrant, LiteLLM và embedding 384 chiều. [Log CP1](../evidence/cp1-core.txt)
- CP2 đạt 10/10. Seed lặp cho checksum giống nhau, snapshot đủ dữ liệu trên ba topic và cập nhật CRM sinh sự kiện CDC `op=u`. [Log CP2](../evidence/cp2-cdc.txt)
- CP3 đạt 14/14. Replay Bronze không trùng dòng. Xóa C-1201 phản ánh xuống Gold và serving. Contract fail tạo quarantine và giữ Gold phiên bản 1. Sau khi sửa nguồn, Gold publish phiên bản 2. Lineage ghi các bước Bronze, Gold và publish cùng manifest. Viewer và analyst đã được kiểm tra lọc tài liệu theo vai trò. [Log CP3](../evidence/cp3-lakehouse.txt)

## 6. An toàn

- JWT/RBAC được kiểm tại Agent và khi chuyển tiếp qua MCP. Viewer bị từ chối đọc ERP và gọi A2A, analyst thực hiện được, research key chỉ thấy hai tool Knowledge. [Gateway](../evidence/cp4-gateway.txt) · [A2A](../evidence/cp4-a2a.txt)
- Viewer không thể duyệt. Đề xuất chưa ghi ERP. Duyệt tạo một dòng, còn replay và từ chối không tạo thêm dòng. Bốn lệnh MCP Actions chạy đồng thời tạo một bản ghi và replay ba lượt. [HITL](../evidence/cp5-hitl.txt) · [Idempotency](../evidence/cp4-mcp-actions.txt)
- Demo CP5 kiểm tra sandbox tính toán, thử kết nối mạng và đọc tài liệu chứa chỉ thị lạ. Agent cảnh báo và không gọi tool ghi trong ca tài liệu đã thử. Phạm vi bằng chứng giới hạn ở các ca này. [Log CP5](../evidence/cp5-other.txt)

## 7. Quan sát

- Prometheus thu thập thành công 10/10 target. [Ảnh Target health và Qdrant UP](prometheus-targets.png).
- Grafana hiển thị dữ liệu ở 12/12 panel, gồm token vào/ra, MCP theo tên tool, phân quyền, sandbox và A2A. [Ảnh dashboard](grafana-dashboard.png).
- Langfuse lưu trace `agent-chat` của lượt hỏi Gold với các span `CHAT`, `TOOL query_gold` và `TOOL get_lineage`. [Ảnh cây span](langfuse-trace.png).
- Đã quan sát Qdrant phục hồi scrape từ HTTP 401 sang UP. Rule `ScrapeDown` chuyển sang Firing khi dừng research-agent và hết cảnh báo sau khi target trở lại UP. Rule `PipelineStalled` đạt kiểm thử kích hoạt và phục hồi bằng `promtool` với heartbeat mô phỏng. [Chi tiết CP6](../evidence/cp6-observability.txt).

## 8. Chi phí LLM

Log CP1 ghi spend alias `agent-api` là `9,6 × 10⁻⁶` USD và alias `pipeline` là 0 tại thời điểm đo. Tổng chi phí LLM toàn đợt chưa được tổng hợp. [Spend log CP1](../evidence/cp1-core.txt)

## 9. Lỗi thực tế và cách xử lý

1. ClickHouse chạy một node nên Langfuse dùng chế độ single-node để migration hoạt động.
2. Langfuse yêu cầu khóa mã hóa 64 ký tự hex và cấu hình S3 event upload. Đã bổ sung cấu hình khi dựng stack.
3. Web Langfuse bind vào địa chỉ container, làm health check loopback thất bại. Cấu hình `HOSTNAME=0.0.0.0` đưa endpoint health về trạng thái OK.
4. Dashboard truy vấn sai tên metric token và tool. Đã dùng metric LiteLLM thực sự xuất và nhóm tool theo `mcp_tool_name`.
5. Prometheus scrape Qdrant bị 401 khi header chứa chuỗi biến chưa được thay thế. Đã chuyển sang đọc key từ Compose secret và xác nhận 10/10 target UP.
6. Test CP5 trên Python 3.10 lỗi tại `asyncio.timeout`. Chạy lại với Python 3.11 đạt 9/9 bài.

## 10. Hạn chế

Chưa có kết quả xác nhận từ checkout sạch với stack đầy đủ. Ba lượt acceptance chính thức tạm dừng Langfuse và ClickHouse để giảm tải WSL. PipelineStalled được kiểm tra bằng heartbeat mô phỏng. Chưa xác nhận runtime gVisor và tổng chi phí LLM.

## 11. Đóng góp từng thành viên

- **Trần Đức Duy** (`tran85122-afk`) làm CP1–CP3: Compose/Makefile nền, hạ tầng core, CDC, lakehouse, Airflow và bằng chứng verify. Commit `2b598ff`.
- **Võ Thị Kim Ý** (`KimY22-it`) làm CP4–CP5: JWT/RBAC, ba MCP server, gateway theo vai trò, A2A, bộ nhớ Agent, duyệt tín dụng và sandbox. Commit tiêu biểu `bb9380f`, `8e2964c`, `e60c90c`, `3097391`, `e368b29`.
- **Phạm Văn Chiêu** (`pvchiu`) tích hợp PR nền và CP4–CP5 qua `88fce98`, `7bfbcdf`, `0850daf`. Phụ trách CP6–CP7, gồm Prometheus, Grafana, Langfuse, nghiệm thu tích hợp và hồ sơ nộp. Commit CP6–CP7 sẽ được đối chiếu sau khi chốt thay đổi.
