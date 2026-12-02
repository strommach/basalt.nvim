#!/usr/bin/env bash
# Benchmark Basalt startup time (hyperfine + nvim --startuptime) and enforce budget.
# Usage: ./bench/startup.sh [budget_ms]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUDGET_MS="${1:-${BASALT_BUDGET_MS:-30}}"
LOG="${ROOT}/bench/startuptime.log"

# Isolate config to this repo while preserving installed plugins in XDG_DATA_HOME.
TMP_CFG="$(mktemp -d)"
trap 'rm -rf "$TMP_CFG"' EXIT
ln -s "$ROOT" "${TMP_CFG}/nvim"

export XDG_CONFIG_HOME="$TMP_CFG"
export NVIM_APPNAME="nvim"

# Warm bytecode cache once (vim.loader).
nvim --headless +qa

# Capture per-file startuptime breakdown.
rm -f "$LOG"
nvim --headless --startuptime "$LOG" +qa

echo "=== Top 15 startup steps (self+sourced ms) ==="
awk '
  /^[0-9]+\.[0-9]+[[:space:]]+[0-9]+\.[0-9]+/ {
    # Columns: clock  self+sourced  self:  rest...
    if ($0 ~ /NVIM STARTED/) { total = $1; next }
    if ($3 ~ /:$/) {
      ms = $2 + 0
      desc = substr($0, index($0, $3) + length($3) + 1)
    } else {
      ms = $2 + 0
      desc = substr($0, index($0, $2) + length($2) + 1)
    }
    printf "%7.3f ms  %s\n", ms, desc
  }
  END {
    if (total != "") printf "\nTotal (single run --startuptime): %s ms\n", total
  }
' "$LOG" | sort -rn | head -n 15

TOTAL_ST="$(awk '/NVIM STARTED/ { print $1 }' "$LOG")"
echo ""
echo "Single-run --startuptime: ${TOTAL_ST} ms"

if command -v hyperfine >/dev/null 2>&1; then
  echo ""
  echo "=== Hyperfine (warmup 3, runs 20) ==="
  JSON="${TMP_CFG}/hyperfine.json"
  hyperfine --warmup 3 --runs 20 --export-json "$JSON" 'nvim --headless +qa'
  MEAN_MS="$(nvim --headless -u NONE --clean -l - "$JSON" <<'LUA'
local fd = assert(io.open(arg[1], 'r'))
local data = vim.json.decode(fd:read('*a'))
fd:close()
local res = data.results[1]
local mean = res.mean or (res.summary and res.summary.time_wall_clock and res.summary.time_wall_clock.mean)
assert(mean, 'could not find mean in hyperfine JSON')
io.write(string.format('%.2f', mean * 1000))
LUA
)"
  echo ""
  echo "Mean startup: ${MEAN_MS} ms (budget: ${BUDGET_MS} ms)"
  PASS="$(awk -v m="$MEAN_MS" -v b="$BUDGET_MS" 'BEGIN { print (m <= b) ? "yes" : "no" }')"
else
  echo "(hyperfine not installed; checking --startuptime against budget ${BUDGET_MS} ms)"
  PASS="$(awk -v m="$TOTAL_ST" -v b="$BUDGET_MS" 'BEGIN { print (m <= b) ? "yes" : "no" }')"
fi

if [[ "$PASS" != "yes" ]]; then
  echo "FAIL: startup exceeded budget of ${BUDGET_MS} ms" >&2
  exit 1
fi
echo "PASS: startup within ${BUDGET_MS} ms budget"
