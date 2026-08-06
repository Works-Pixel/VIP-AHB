# Phase 3 - Execution, Regression and Coverage

Single test:

```bash
TEST=ahb_random_test SEED=42 bash scripts/run_vcs.sh
```

Regression:

```bash
RANDOM_SEEDS="1 2 3 4 5 100 999" bash scripts/regression.sh
```

The script enables VCS line, condition, FSM, toggle, branch and assertion
coverage. URG merges per-test VDBs into `coverage/merged/report`.

Coverage closure procedure:

1. Classify each hole as test gap, design bug, unreachable or out-of-scope.
2. Add targeted tests for real gaps.
3. Review exclusions with owner and reason.
4. Re-run impacted seeds and full regression.
5. Update VPlan and verification report.

Any scoreboard mismatch, timeout, SVA failure, UVM_ERROR/FATAL or nonzero exit
is a failure. Functional pass without coverage target is not sign-off.

