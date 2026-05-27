.PHONY: help build run test clean migrate-up migrate-down

help: ## Display this help screen
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

build: ## Build the application
	go build -o bin/main cmd/api/main.go

run: ## Run the application
	go run cmd/api/main.go

test: ## Run tests
	go test -v ./...

qa: test ## Step 8 — run backend test suite for QA sign-off

qa-verify: ## Step 8 — tests + optional live API smoke (./scripts/qa-verify.sh)
	@chmod +x scripts/qa-verify.sh 2>/dev/null || true
	@./scripts/qa-verify.sh

clean: ## Clean build artifacts
	rm -rf bin/
	go clean

migrate-up: ## Run database migrations up
	go run cmd/migrate/main.go up

migrate-down: ## Run database migrations down
	go run cmd/migrate/main.go down

migrate-create: ## Create a new migration file (usage: make migrate-create name=create_users_table)
	migrate create -ext sql -dir internal/database/migrations -seq $(name)

deps: ## Download dependencies
	go mod download
	go mod tidy

dev: ## Run in development mode with hot reload (requires air)
	air

install-tools: ## Install development tools
	go install github.com/cosmtrek/air@latest
	go install -tags 'postgres' github.com/golang-migrate/migrate/v4/cmd/migrate@latest

kill:
	kill $(lsof -t -i:8080) || true