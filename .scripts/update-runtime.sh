#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Tool update runtime
# ============================================================
#
# Purpose:
#   Apply managed updates without installing absent or unrelated tools.
#
# Notes:
#   Exit status 3 means a tool was safely skipped rather than updated.
# ============================================================

UPDATE_TOOLS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULES_DIR="$(cd "$UPDATE_TOOLS_DIR/../.modules" && pwd)"
source "$MODULES_DIR/catalog.sh"
source "$MODULES_DIR/state.sh"
