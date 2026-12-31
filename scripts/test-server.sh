#!/bin/bash
# Start a local Pages dev server for API integration tests.
# This script is wired to `npm run test:api` and reused by CI.

set -euo pipefail

PORT="${PORT:-${TEST_API_PORT:-8788}}"
PERSIST_DIR="${WRANGLER_PERSIST_DIR:-.wrangler/state}"
TEST_ADMIN_API_KEY="${TEST_ADMIN_API_KEY:-test-key-for-local-dev-123}"
export ADMIN_API_KEY="${ADMIN_API_KEY:-$TEST_ADMIN_API_KEY}"
# Local D1 state is keyed by database_id, so the dev server must bind the same id
# that "wrangler d1 migrations apply" reads from wrangler.toml.
D1_DATABASE_ID="$(sed -n 's/^database_id = "\(.*\)"/\1/p' wrangler.toml | head -n 1)"
WRANGLER_PID=""
DEV_VARS_FILE="$(mktemp -t my-website-dev-vars.XXXXXX)"

cleanup() {
  rm -f "${DEV_VARS_FILE}"

  if [ -n "${WRANGLER_PID}" ]; then
    echo "Stopping server..."
    kill "${WRANGLER_PID}" 2>/dev/null || true
    wait "${WRANGLER_PID}" 2>/dev/null || true
  fi
}
trap cleanup EXIT

# Build frontend first
# TODO: if this gets too slow, split out a lighter-weight server path for API-only tests.
echo "Building frontend..."
npm run build

# Apply migrations to the same persisted local state that wrangler pages dev will use.
echo "Setting up test database..."
npm run db:migrate:local

echo "Seeding test database..."
npm run db:seed:local

cat > "${DEV_VARS_FILE}" <<EOF
ADMIN_API_KEY=${ADMIN_API_KEY:-$TEST_ADMIN_API_KEY}
EOF

# Start wrangler dev in background
echo "Starting Wrangler dev server on port ${PORT} with test ADMIN_API_KEY..."
npx wrangler pages dev dist \
  --d1 "DB=${D1_DATABASE_ID}" \
  --r2 PHOTOS=my-website-photos \
  --binding "ADMIN_API_KEY=${ADMIN_API_KEY:-$TEST_ADMIN_API_KEY}" \
  --port "${PORT}" \
  --persist-to "${PERSIST_DIR}" \
  --local \
  --env-file "${DEV_VARS_FILE}" \
  &

WRANGLER_PID=$!

# Wait for server to be ready
echo "Waiting for server to start..."
for i in {1..30}; do
  if curl --max-time 5 -s "http://localhost:${PORT}/api/health" > /dev/null 2>&1; then
    echo "Server is ready!"
    break
  fi

  if [ "$i" -eq 30 ]; then
    echo "Server failed to start in time"
    exit 1
  fi

  sleep 1
done

# Run tests
TEST_COMMAND="${TEST_COMMAND:-npm run test:api:only}"
echo "Running tests: ${TEST_COMMAND}"
TEST_API_URL="http://localhost:${PORT}" TEST_ADMIN_API_KEY="${TEST_ADMIN_API_KEY}" bash -lc "${TEST_COMMAND}"

echo "Done!"
