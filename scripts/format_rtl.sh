# SPDX-License-Identifier: GPL-2.0-only

#!/usr/bin/env bash
set -euo pipefail

RTL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../rtl" && pwd)"

verible-verilog-format --inplace \
    --indentation_spaces=4 \
    --column_limit=100 \
    "$RTL_DIR"/*.sv "$RTL_DIR"/*.v
