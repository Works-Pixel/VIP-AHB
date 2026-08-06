# Phase 0.6 and Phase 2 - Test Plan

| Test | Purpose |
|---|---|
| smoke | ID/CONTROL/SCRATCH sanity |
| random | 500 constrained legal transfers |
| error | range, alignment, unsupported size |
| corner | RO, W1C, byte/half/word |
| stress | 5000 randomized transfers |
| reset | reset then model/RAL resynchronization |
| HW status | peripheral status set/readback |
| RAL | frontdoor register access/prediction |
| performance | elapsed time for 1000 transfers |

Every failure must preserve test name, seed, VCS/UVM version and source revision.

