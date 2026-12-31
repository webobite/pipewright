#!/usr/bin/env bash
# Every check for this repo. Exit 0 only when all of them pass.
# Used by you, by Claude's Stop hook and by CI, so keep them all here.
set -euo pipefail
cd "$(dirname "$0")"
step() { printf '\n==> %s\n' "$*"; }

# The fast checks from .github/workflows/rust.yml and ci.yml.
# Tests that need Postgres or NATS skip themselves unless TEST_DATABASE_URL / TEST_NATS_URL are set.
# The end-to-end, load and container jobs stay in CI.
step "Rust format"; cargo fmt --all --check
step "Clippy";      cargo clippy --workspace --all-targets --locked -- -D warnings
step "Rust tests";  cargo test --workspace --locked

step "Python lint and tests (mcp-server-python)"
python3 -c "import fastapi" 2>/dev/null || { echo "Install the Python deps first: pip install -r mcp-server-python/requirements.txt -r mcp-server-python/requirements-dev.txt"; exit 1; }
( cd mcp-server-python && ruff check . && ruff format --check . && pytest -q )

step "TypeScript agent (mcp-agent-typescript)"
( cd mcp-agent-typescript && { [ -d node_modules ] || npm ci --ignore-scripts; } && npm run typecheck && npm run build && npm test )

printf '\nAll checks passed.\n'
