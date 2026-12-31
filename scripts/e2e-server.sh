#!/bin/bash
# Start the full Pages app locally for Playwright E2E tests

set -euo pipefail

PORT="${PORT:-4173}"
PERSIST_DIR="${WRANGLER_PERSIST_DIR:-.wrangler/state}"
TEST_ADMIN_API_KEY="${TEST_ADMIN_API_KEY:-test-key-for-local-dev-123}"
export ADMIN_API_KEY="${ADMIN_API_KEY:-$TEST_ADMIN_API_KEY}"
# Local D1 state is keyed by database_id, so the dev server must bind the same id
# that "wrangler d1 migrations apply" reads from wrangler.toml.
D1_DATABASE_ID="$(sed -n 's/^database_id = "\(.*\)"/\1/p' wrangler.toml | head -n 1)"
WRANGLER_PID=""
DEV_VARS_FILE="$(mktemp -t my-website-e2e-dev-vars.XXXXXX)"

all_local_d1_dbs_ready() {
  local db_dir="${PERSIST_DIR}/v3/d1/miniflare-D1DatabaseObject"
  [ -d "${db_dir}" ] || return 1

  local saw_db=1
  local db_file=""
  for db_file in "${db_dir}"/*.sqlite; do
    [ -f "${db_file}" ] || continue
    saw_db=0
    if ! sqlite3 "${db_file}" ".tables" | grep -q '\bdestinations\b'; then
      return 1
    fi
  done

  return ${saw_db}
}


cleanup() {
  rm -f "${DEV_VARS_FILE}"

  if [ -n "${WRANGLER_PID}" ]; then
    kill "${WRANGLER_PID}" 2>/dev/null || true
    wait "${WRANGLER_PID}" 2>/dev/null || true
  fi
}
trap cleanup EXIT

echo "Building frontend..."
npm run build

echo "Preparing local D1 database..."
npm run db:migrate:local
npm run db:seed:local

cat > "${DEV_VARS_FILE}" <<EOF
ADMIN_API_KEY=${ADMIN_API_KEY:-$TEST_ADMIN_API_KEY}
EOF

echo "Starting Wrangler Pages dev server on port ${PORT}..."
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

echo "Waiting for server to start..."
ready_checks=0
for i in {1..30}; do

  if curl --max-time 5 -s "http://localhost:${PORT}/api/health" > /dev/null 2>&1 && all_local_d1_dbs_ready; then
    ready_checks=$((ready_checks + 1))
    if [ "${ready_checks}" -ge 2 ]; then
      echo "Server is ready!"
      wait "${WRANGLER_PID}"
      exit $?
    fi
  else
    ready_checks=0
  fi

  if [ "$i" -eq 30 ]; then
    echo "Server failed to start in time"
    exit 1
  fi

  sleep 1
done
