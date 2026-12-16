SHELL := /bin/bash
PROFILES ?= core,data,agents,observability
export COMPOSE_PROFILES := $(PROFILES)
COMPOSE := docker compose
TEST_PATH ?= $(if $(filter 1,$(RUN_INTEGRATION)),tests/test_acceptance.py,tests)

.PHONY: help init-env models build up stop status logs verify verify-cp1 verify-cp2 verify-cp3 test clean

help:
	@echo "make init-env | models | up | stop | status | logs S=<service> | verify | test | clean"

init-env:
	@bash scripts/init-env.sh

models:
	@bash scripts/download-model.sh

build: init-env
	$(COMPOSE) build

up: init-env
	@if [[ ",$(PROFILES)," == *,agents,* ]]; then docker image inspect python:3.12-slim >/dev/null 2>&1 || docker pull python:3.12-slim; fi
	@test -s models/paraphrase-multilingual-MiniLM-L12-v2/model.safetensors || bash scripts/download-model.sh
	$(COMPOSE) up -d --build --remove-orphans
	@bash scripts/wait-ready.sh

stop:
	$(COMPOSE) stop

status:
	@$(COMPOSE) ps -a --format 'table {{.Service}}\t{{.State}}\t{{.Health}}\t{{.Ports}}'
	@docker stats --no-stream --format 'table {{.Name}}\t{{.MemUsage}}\t{{.CPUPerc}}' $$($(COMPOSE) ps -q) 2>/dev/null || true

logs:
	$(COMPOSE) logs --tail=200 $(S)

verify: verify-cp1 verify-cp2 verify-cp3

verify-cp1:
	@bash scripts/verify-cp1.sh

verify-cp2:
	@bash scripts/verify-cp2.sh

verify-cp3:
	@bash scripts/verify-cp3.sh

test:
	@test -f tests/test_acceptance.py || { echo "Thiếu tests/test_acceptance.py"; exit 1; }
	PYTEST_DISABLE_PLUGIN_AUTOLOAD=1 python3 -m pytest $(TEST_PATH) -q --tb=line

clean:
	@read -p "Xóa toàn bộ container và volume của vin-day28? [y/N] " a; [[ "$$a" == "y" ]] && $(COMPOSE) down -v --remove-orphans || echo "bỏ qua"
