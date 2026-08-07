# Mini Soria root helper — delegates to infrastructure/ when available.
.PHONY: help docs migrate-check

help:
	@echo "Mini Soria — see README.md and docs/architecture/milestones.md"
	@echo "Phase 0–1: architecture + database migrations"
	@echo "Later: cd infrastructure && make dev"

docs:
	@ls docs/architecture

migrate-check:
	@test -f database/migrations/001_extensions.sql
	@test -f database/migrations/002_schema.sql
	@test -f database/migrations/003_indexes.sql
	@test -f database/migrations/004_authority_seed.sql
	@echo "migration files present"
