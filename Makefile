# Mini Soria root helper — delegates to infrastructure/
.PHONY: help docs dev postgres test lint seed migrate clean api-run worker-run agent-run web-run ingestion-run

help:
	@echo "Mini Soria — AI-native financial research terminal (educational)"
	@echo "  make dev | postgres | test | lint | seed | clean"
	@echo "  make api-run | worker-run | agent-run | web-run | ingestion-run"
	@echo "See README.md and docs/demo.md"

docs:
	@ls docs/architecture docs/demo.md 2>/dev/null || true

dev postgres test lint seed migrate clean api-run worker-run agent-run web-run ingestion-run:
	$(MAKE) -C infrastructure $@
