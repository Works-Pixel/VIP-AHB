# Phase 0.2 - Design Review

## Key decisions

- FSM separates IDLE, wait, normal response and both ERROR cycles.
- Address/control and read data are captured at address acceptance.
- HWDATA is consumed in data phase, not address phase.
- Monitor mirrors protocol pipelining using a pending transaction.
- Explicit register semantics allow independent scoreboard/RAL modeling.

## Main risks

| Risk | Mitigation |
|---|---|
| Address/data phase mix-up | pipeline-aware monitor and read/write checks |
| Wait off-by-one | wait coverage, timeout, SVA |
| Incorrect ERROR response | directed error test and two-cycle SVA |
| Size/lane mask error | byte/half/word corner test and model |
| Reset leaves pending transfer | reset test and monitor flush |

Review status remains OPEN until VCS compile and regression evidence exists.

