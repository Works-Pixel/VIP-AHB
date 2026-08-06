#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.."&&pwd)";TEST="${TEST:-ahb_smoke_test}";SEED="${SEED:-1}"
mkdir -p "$ROOT/build/vcs" "$ROOT/logs" "$ROOT/coverage";cd "$ROOT"
vcs -full64 -sverilog -ntb_opts uvm-1.2 -timescale=1ns/1ps -f sim/filelist.f -top top \
  -o build/vcs/simv -debug_access+all -kdb -l logs/compile.log \
  -cm line+cond+fsm+tgl+branch+assert -cm_dir coverage/compile.vdb
build/vcs/simv +UVM_TESTNAME="$TEST" +ntb_random_seed="$SEED" +UVM_VERBOSITY=UVM_MEDIUM \
  -assert enable_diag -cm line+cond+fsm+tgl+branch+assert -cm_name "${TEST}_${SEED}" \
  -cm_dir "coverage/${TEST}_${SEED}.vdb" -l "logs/${TEST}_${SEED}.log"
if grep -Eq 'UVM_(ERROR|FATAL) :[[:space:]]*[1-9]' "logs/${TEST}_${SEED}.log";then exit 1;fi
echo "PASS: $TEST seed=$SEED"

