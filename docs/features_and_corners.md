# Phase 0.4-0.5 - Features and Corner Cases

## Features

- F01 read, F02 write, F03 wait-state, F04 HRESP ERROR.
- F05 byte/half/word, F06 alignment, F07 RO/RW/W1C.
- F08 hardware status set, F09 reset, F10 RAL frontdoor.
- F11 deterministic random/stress, F12 performance observation.

## Corners

- First/last legal, first illegal and maximum address.
- Every legal size and lane; misaligned halfword/word.
- Unsupported size.
- ID write ignored; W1C zero/all-one.
- Error followed by legal transfer.
- Reset in idle and while transfer is outstanding.
- Wait-state transition and two ERROR cycles.
- Hardware set and software access interaction.
- Seed replay and long stress.

Full INCR/WRAP burst generation, BUSY insertion and true back-to-back pipelined
address phases are planned extensions and are not claimed covered.

