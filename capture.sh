#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
: "${RUNTIME_DIR:?RUNTIME_DIR must point to the worker runtime}"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR outside the source tree}"

timed() { /usr/bin/time -p "$@"; }

# Validate inputs and keep evidence separate from project/source files.
timed node -e 'const u=new URL(process.argv[1]); if (!/^https?:$/.test(u.protocol)) throw new Error("CAPTURE_URL must use HTTP or HTTPS")' "$CAPTURE_URL"
timed mkdir -p "$CAPTURE_DIR"
timed node -e 'const path=require("node:path"); const project=path.resolve(process.argv[1])+path.sep; const output=path.resolve(process.argv[2]); if (output===path.resolve(process.argv[1]) || output.startsWith(project)) throw new Error("CAPTURE_DIR must be outside the project source tree")' "$PROJECT_DIR" "$CAPTURE_DIR"

# The runtime capture owns and closes its browser; strict mode makes page/render
# errors fail the capture while browser and navigation infrastructure stay retryable.
export CAPTURE_STRICT=1
timed node "$RUNTIME_DIR/scripts/default-capture.mjs"
