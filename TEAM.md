# TEAM

| Họ tên | MSSV | GitHub | Vai chính | Vai phụ |
|---|---|---|---|---|
| Trần Đức Duy |2A202604071 |https://github.com/tran85122-afk | CP1–CP3 · Hạ tầng nền, CDC và lakehouse | |
| Võ Thị Kim Ý |2A202603965 |https://github.com/KimY22-it | CP4–CP5 · Gateway, MCP, A2A và Agent | |
| Phạm Văn Chiêu |2A202604033 |https://github.com/pvchiu | CP6–CP7 · Quan sát và tích hợp | Trưởng nhóm |

## Phạm vi công việc

- **Người 1** phụ trách PostgreSQL, object storage, Qdrant, LiteLLM nền và embedding. Dựng seed data, Debezium/Kafka CDC, pipeline Bronze/Silver/Gold, contract, lineage và Airflow.
- **Người 2** phụ trách JWT/RBAC, LiteLLM MCP gateway, ba MCP server và research agent A2A. Dựng Agent API, bộ nhớ Postgres, luồng duyệt trước khi ghi ERP, idempotency và sandbox.
- **Người 3** phụ trách Prometheus, Grafana, Langfuse và SLO. Chạy acceptance, kiểm tra bộ nhớ qua restart, thu ảnh và log CP6/CP7, tổng hợp báo cáo và chốt hồ sơ nộp.

Vai gợi ý (nhóm 3 người gộp bớt, nhóm 6 người tách riêng):
- **Platform**: compose, mạng, volume, healthcheck, `make up`, secret/env.
- **Data**: Postgres, dữ liệu mẫu, Debezium, Kafka, Airflow, Delta, contract, lineage, Qdrant.
- **Gateway/Tools**: LiteLLM, JWT/RBAC, 3 MCP server, A2A research agent.
- **Agent**: Agent API, bộ nhớ, duyệt người, idempotency, prompt, sandbox-runner.
- **Observability**: Prometheus, SLO, Grafana, Langfuse, bộ test chấp nhận.
- **Tích hợp/Báo cáo** (nhóm lớn): `make up`/`make test`, báo cáo, demo.
