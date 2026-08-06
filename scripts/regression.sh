#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.."&&pwd)"
TESTS=(ahb_smoke_test ahb_error_test ahb_corner_test ahb_reset_test ahb_hw_status_test ahb_ral_test ahb_performance_test)
for t in "${TESTS[@]}";do TEST="$t" SEED=1 bash "$ROOT/scripts/run_vcs.sh";done
for s in ${RANDOM_SEEDS:-1 2 3 4 5};do TEST=ahb_random_test SEED="$s" bash "$ROOT/scripts/run_vcs.sh";done
TEST=ahb_stress_test SEED=99 bash "$ROOT/scripts/run_vcs.sh"
mkdir -p "$ROOT/coverage/merged";urg -full64 -dir "$ROOT"/coverage/*.vdb \
  -dbname "$ROOT/coverage/merged/regression.vdb" -report "$ROOT/coverage/merged/report"

