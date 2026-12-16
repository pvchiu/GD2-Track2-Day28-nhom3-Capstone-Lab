# Capstone Day 28 · Trợ lý dữ liệu nội bộ · Nhóm 3

Nền tảng trợ lý dữ liệu nội bộ của Nhóm 3 chạy bằng Docker Compose trên laptop.

## Chạy từ máy trống

Chuẩn bị Git, Docker Engine đang chạy, Docker Compose v2, Bash, GNU Make, Python 3.11 có `venv`, `curl` và `jq`. Trên Windows, chạy các lệnh bên dưới trong WSL2 với Docker truy cập được từ WSL. Stack đầy đủ cần khoảng 9 GiB RAM theo đặc tả lab.

```bash
git clone <URL-repo-cua-nhom> day28
cd day28
python3.11 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements-cp45.txt -r tests/requirements.txt
make init-env
cp .llm.env.example .llm.env
# Dừng ở đây để sửa .llm.env trong editor, sau đó chạy hai lệnh tiếp theo.
make up
(set -a && source .env && set +a && RUN_INTEGRATION=1 make test)
```

Điền `LLM_API_KEY` bằng key của bạn và chọn `LLM_MODEL` khớp nhà cung cấp. Ví dụ dùng `openai/gpt-4o-mini` với key OpenAI. `make up` tải mô hình embedding nếu chưa có. Giữ `.env` và `.llm.env` trên máy local.

`make test` chạy kiểm thử cục bộ theo mặc định. Lệnh cuối trong khối trên chạy 10 ca acceptance trên stack đang bật và restart `agent-api` trong bài kiểm tra checkpoint. Xem [log CP7](evidence/cp7-final.txt) để đối chiếu điều kiện đo.

## Cổng mặc định

Các cổng dưới đây được publish trên `127.0.0.1`.

| Cổng | Dịch vụ |
|---|---|
| 28101 | Agent API |
| 28102 | Airflow |
| 28103 / 28104 | SeaweedFS S3 / giao diện SeaweedFS (service `minio`) |
| 28105 / 28106 | Grafana / Prometheus |
| 28107 / 28108 / 28109 | Qdrant / LiteLLM / Langfuse |
| 28111 | Research agent (A2A) |
| 28112 / 28113 / 28114 | MCP Data / Knowledge / Actions |
| 28115 / 28116 | Debezium Connect / Pipeline API |

## Vai trò nhóm

- Trần Đức Duy (CP1–CP3) phụ trách hạ tầng nền, CDC và lakehouse.
- Võ Thị Kim Ý (CP4–CP5) phụ trách phân quyền, MCP, A2A và Agent.
- Phạm Văn Chiêu (CP6–CP7, trưởng nhóm) phụ trách Prometheus, Grafana, Langfuse, SLO, nghiệm thu tích hợp và tổng hợp hồ sơ nộp.

Xem [phân công nhóm](TEAM.md) và [báo cáo](submission/REPORT.md).

## Bài toán

Một nhà phân phối thiết bị văn phòng cần trợ lý trả lời bằng tiếng Việt về khách hàng, đơn hàng, hạn mức tín dụng và chính sách nội bộ; được phép đề xuất **nâng hạn mức** nhưng chỉ ghi vào ERP sau khi người có quyền duyệt. Mọi câu trả lời phải đi qua dữ liệu thật của hệ thống (CRM/ERP -> CDC -> lakehouse Gold), có phân quyền, có vết (trace) và đo được (metrics).

## Tổng quan hệ thống

```
Postgres(CRM,ERP) --Debezium--> Kafka --> Bronze -> Silver -> [contract] -> Gold -> publish   (Delta trên MinIO, Airflow điều phối)
Tài liệu chính sách --> embed (LiteLLM -> TEI embedding) --> Qdrant (lọc theo vai trò)
Agent API (FastAPI + LangChain/LangGraph, nhớ hội thoại trong Postgres, duyệt người trước khi ghi)
   -> LiteLLM gateway (alias `llm` -> nhà cung cấp mô hình của nhóm: OpenRouter, OpenAI, Anthropic...) -> 3 MCP server (data / knowledge / actions) -> Postgres, Gold, Qdrant
   -> sandbox-runner (chạy Python lạ, không mạng) ; research-agent (A2A)
Prometheus + Grafana (SLO) ; Langfuse (+ClickHouse, Redis) trace
```

![Tổng quan kiến trúc](assets/diagrams/overview.png)

## Đọc theo thứ tự

1. [guides/00-SETUP-LAPTOP.md](guides/00-SETUP-LAPTOP.md) : máy, Docker, API key mô hình của nhóm, chia vai
2. [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md), [docs/SERVICES.md](docs/SERVICES.md) : kiến trúc, danh sách service, cổng, phiên bản
3. [docs/DATA-SPEC.md](docs/DATA-SPEC.md), [docs/API-SPEC.md](docs/API-SPEC.md) : dữ liệu và hợp đồng API
4. [guides/PHASES.md](guides/PHASES.md) : 7 chặng với checkpoint tự kiểm
5. [pseudocode/](pseudocode/) : thuật toán từng thành phần (không phải code để chép)
6. [tests/ACCEPTANCE.md](tests/ACCEPTANCE.md) : 10 case chấp nhận + cách giảng viên chấm
7. [RUBRIC.md](RUBRIC.md), [SUBMISSION.md](SUBMISSION.md), [TROUBLESHOOTING.md](TROUBLESHOOTING.md)

## Quy trình làm việc

Một người tạo repo công khai của nhóm từ repo này (Use this template / fork), mời các bạn còn lại. Mỗi vai một nhánh, hợp nhất bằng Pull Request có review chéo (lịch sử commit là bằng chứng đóng góp). Điền [TEAM.md](TEAM.md). Không commit bí mật (`.env`, khóa mô hình): repo công khai, lộ khóa là bị trừ điểm nặng và khóa bị thu hồi.
