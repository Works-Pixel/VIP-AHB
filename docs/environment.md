# Phase 1 - Verification Environment

| Component | Implementation |
|---|---|
| DUT | `rtl/ahb_lite_peripheral.sv` |
| Interface/modports | `tb/ahb_if.sv` |
| Transaction/config | `ahb_item.sv`, `ahb_config.sv` |
| Sequencer/driver | non-pipelined SINGLE master behavior |
| Monitor | address/data phase correlation |
| Agent | active/passive configurable |
| Scoreboard | independent four-register model |
| Coverage | operation/address/size/response/wait crosses |
| SVA | wait stability and two-cycle ERROR |
| RAL | block, adapter and predictor |
| Tests | base plus derived tests |

`DRIVER` can access only the driver clocking block; `MONITOR` is read-only;
`CONTROL` owns reset/hardware-input tasks; `DUT` documents slave pin direction.

To extend for full bursts, add burst-level sequence intent, a pipelined driver
with outstanding address/data queues, BUSY handling, boundary/wrap calculation,
and burst-oriented coverage before claiming burst support.

