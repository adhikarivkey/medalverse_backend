#!/usr/bin/env bash
# Step 8 — backend automated checks (run from backend repo root)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKEND_URL="${BACKEND_URL:-http://localhost:8080}"
FAILURES=0

red() { printf '\033[31m%s\033[0m\n' "$*"; }
green() { printf '\033[32m%s\033[0m\n' "$*"; }
section() { printf '\n\033[1m== %s ==\033[0m\n' "$*"; }

fail() {
  red "FAIL: $*"
  FAILURES=$((FAILURES + 1))
}

pass() {
  green "PASS: $*"
}

section "Backend unit tests"
if (cd "$ROOT" && go test ./...); then
  pass "go test ./..."
else
  fail "go test ./..."
fi

section "Live API smoke (optional — requires running API: make run)"
if curl -sf "${BACKEND_URL}/health" >/dev/null 2>&1; then
  pass "GET ${BACKEND_URL}/health"

  STATUS_NO_AUTH=$(curl -s -o /dev/null -w '%{http_code}' "${BACKEND_URL}/api/v1/credentials?page=1&page_size=1" || true)
  if [[ "$STATUS_NO_AUTH" == "401" ]]; then
    pass "Protected credentials list returns 401 without token"
  else
    fail "Expected 401 without token on /api/v1/credentials, got ${STATUS_NO_AUTH}"
  fi

  LOGIN_JSON=$(curl -sf -X POST "${BACKEND_URL}/api/v1/auth/login" \
    -H 'Content-Type: application/json' \
    -d '{"email":"admin@medalverse.io","password":"P@ssword123"}' || true)

  if [[ -n "$LOGIN_JSON" ]]; then
    TOKEN=$(printf '%s' "$LOGIN_JSON" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("token",""))' 2>/dev/null || true)
    if [[ -n "$TOKEN" ]]; then
      pass "POST /api/v1/auth/login returns token"
      STATUS_AUTH=$(curl -s -o /dev/null -w '%{http_code}' \
        -H "Authorization: Bearer ${TOKEN}" \
        "${BACKEND_URL}/api/v1/credentials?page=1&page_size=1" || true)
      if [[ "$STATUS_AUTH" == "200" ]]; then
        pass "GET /api/v1/credentials with token returns 200"
      else
        fail "Expected 200 with token, got ${STATUS_AUTH}"
      fi
    else
      fail "Login response missing token"
    fi
  else
    fail "POST /api/v1/auth/login failed"
  fi
else
  printf 'SKIP: API not reachable at %s (run: make run)\n' "$BACKEND_URL"
fi

section "Summary"
if [[ "$FAILURES" -eq 0 ]]; then
  green "Backend automated checks passed."
  printf 'For frontend build/lint, run ./scripts/qa-verify.sh in the frontend repo.\n'
  exit 0
fi

red "${FAILURES} check(s) failed."
exit 1
