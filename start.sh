#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PORT="${PORT:-3000}"
export PORT
cd "$PROJECT_DIR"

/usr/bin/time -p npm install --no-audit --no-fund
/usr/bin/time -p npm run build

BUILT_DIR="$PROJECT_DIR/dist"
[[ -f "$BUILT_DIR/index.html" ]] || { echo "Build output is missing index.html: $BUILT_DIR" >&2; exit 1; }
DEPLOYMENT_FILE="${RUNNER_TEMP:-/home/runner/work/_temp}/omgithub-web/deployment-output.json"
/usr/bin/time -p mkdir -p "$(dirname "$DEPLOYMENT_FILE")"
/usr/bin/time -p node -e 'const fs=require("node:fs");fs.writeFileSync(process.argv[1],JSON.stringify({project:process.argv[2],directory:process.argv[3]}))' "$DEPLOYMENT_FILE" "$PROJECT_DIR" "$BUILT_DIR"

cd "$BUILT_DIR"
echo "Serving $BUILT_DIR on port $PORT"
exec /usr/bin/time -p node server.js
