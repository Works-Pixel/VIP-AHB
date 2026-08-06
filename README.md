# AHB-Lite Design & Verification Reference Project

Professional reference project for a 32-bit AMBA AHB-Lite peripheral slave,
targeting Synopsys VCS and UVM 1.2. It follows requirement, environment, test,
execution, coverage and sign-off phases.

> Status: source is prepared but intentionally NOT COMPILED/NOT EXECUTED on
> VCS. No PASS or coverage result is claimed.

## DUT features

- 16-bit address, 32-bit data, single-master AHB-Lite slave.
- Pipelined address/control versus data/response handling.
- `IDLE/NONSEQ/SEQ` recognition through `HTRANS[1]`.
- Byte, halfword and word transfer sizes with alignment checking.
- Configurable wait states.
- Correct two-cycle AHB-Lite ERROR response.
- RO, RW and W1C registers plus hardware status-set input.
- Address/control snapshot and stable read data.
- `HBURST`/`HPROT` transported and monitored; supplied active driver focuses on
  legal non-pipelined SINGLE transfers. Full burst pipelining is future scope.

## Verification environment

```text
sequence -> sequencer -> driver -> AHB interface -> DUT
                                      |
                              pipeline-aware monitor
                         +------------+------------+
                         |            |            |
                     scoreboard    coverage    RAL predictor
```

The interface uses DRIVER, MONITOR, CONTROL and DUT modports with separate
clocking blocks. The monitor stores an accepted address phase and completes the
transaction only when its data/response phase finishes.

## Run with VCS

```bash
cd "/path/to/Design and Verification/AHB"
make vcs TEST=ahb_smoke_test SEED=1
make vcs TEST=ahb_random_test SEED=12345
make regression
```

VCS options include UVM 1.2, KDB/debug access and line/condition/FSM/toggle/
branch/assertion coverage. URG merges regression VDBs.

## Supplied tests

- `ahb_smoke_test`
- `ahb_random_test`
- `ahb_error_test`
- `ahb_corner_test`
- `ahb_stress_test`
- `ahb_reset_test`
- `ahb_hw_status_test`
- `ahb_ral_test`
- `ahb_performance_test`

## Documentation

- [Specification](docs/specification.md)
- [Design review](docs/design_review.md)
- [VPlan](docs/vplan.md)
- [Feature and corner list](docs/features_and_corners.md)
- [Test plan](docs/test_plan.md)
- [Environment](docs/environment.md)
- [Regression and coverage](docs/regression.md)
- [Verification report](docs/verification_report.md)
- [Sign-off checklist](docs/signoff_checklist.md)

## Detailed RTL reference

### Parameters

| Parameter | Default | Description |
|---|---:|---|
| `ADDR_WIDTH` | 16 | Byte-address width |
| `DATA_WIDTH` | 32 | Data width; reference DUT supports 32 bits |
| `WAIT_STATES` | 1 | Data-phase wait cycles |
| `BASE_ADDR` | 0 | Base of the four-register window |

### DUT inputs

| Signal | Width | Meaning |
|---|---:|---|
| `HCLK` | 1 | AHB clock |
| `HRESETn` | 1 | Asynchronous active-low reset |
| `HSEL` | 1 | Selects this slave in the address phase |
| `HREADY` | 1 | Global previous-transfer ready; qualifies address acceptance |
| `HADDR` | 16 | Address belonging to the current address phase |
| `HTRANS` | 2 | IDLE/BUSY/NONSEQ/SEQ transfer type |
| `HWRITE` | 1 | `1` write, `0` read |
| `HSIZE` | 3 | Transfer size: byte, halfword or word |
| `HBURST` | 3 | SINGLE/INCR/WRAP burst metadata |
| `HPROT` | 4 | Protection/cacheability attributes; not enforced by this DUT |
| `HWDATA` | 32 | Write data for the previously accepted address phase |
| `status_set_i` | 32 | Hardware-set vector for STATUS |

### DUT outputs

| Signal | Width | Meaning |
|---|---:|---|
| `HRDATA` | 32 | Read data for the active data phase |
| `HREADYOUT` | 1 | Slave ready; low extends the current data phase |
| `HRESP` | 1 | `0` OKAY, `1` ERROR |
| `control_o` | 32 | CONTROL register state |
| `status_o` | 32 | STATUS register state |
| `scratch_o` | 32 | SCRATCH register state |

The standalone top connects `HREADY` to `HREADYOUT`. In a real interconnect,
`HREADY` is the muxed global ready signal and is not necessarily identical to
one slave's `HREADYOUT`.

### HTRANS encoding

| Encoding | Name | Description |
|---:|---|---|
| `00` | IDLE | No transfer |
| `01` | BUSY | Burst remains active without a data transfer |
| `10` | NONSEQ | Independent or first burst transfer |
| `11` | SEQ | Subsequent burst transfer |

Address/control are accepted only when:

```text
HSEL && HTRANS[1] && HREADY && HREADYOUT
```

### Transfer sizes and lanes

| HSIZE | Bytes | Required alignment | Write effect |
|---:|---:|---|---|
| `0` | 1 | Any byte address | Selected 8-bit lane |
| `1` | 2 | `HADDR[0]=0` | Lower or upper 16-bit lane |
| `2` | 4 | `HADDR[1:0]=00` | All 32 bits |

`HSIZE>2`, misaligned halfword/word and out-of-range addresses return ERROR
without changing register state.

### Address/data pipeline

AHB does not place the address and data of one transfer in the same cycle:

```text
Cycle             N                 N+1                N+2
Address phase     transfer A        transfer B         transfer C
Data phase        previous          transfer A         transfer B
HWDATA/HRDATA     previous data     A data             B data
```

The DUT captures address, direction, size and read snapshot in the accepted
address phase. A write consumes `HWDATA` in its later data phase. The monitor
mirrors this with a pending address transaction and publishes it only when its
data/response phase completes.

The supplied driver deliberately generates legal non-pipelined SINGLE
transfers. A high-performance master VIP would maintain independent address and
data queues to issue the next address while the previous data phase completes.

### Wait-state behavior

- `HREADYOUT=0` extends the active data phase.
- The next address phase is not accepted until global `HREADY=1`.
- Required master signals remain stable while stalled.
- The driver has a configurable timeout to detect deadlock.

### Two-cycle ERROR response

AHB-Lite ERROR must use two cycles:

```text
ERROR cycle 1: HRESP=1, HREADYOUT=0
ERROR cycle 2: HRESP=1, HREADYOUT=1  (completion)
```

The first cycle allows a pipelined master to cancel the following transfer.
SVA checks that the first error cycle is followed by the completing second
cycle.

### Register semantics

| Offset | Register | Reset | Read | Write |
|---:|---|---:|---|---|
| `0x00` | ID | `0x41484234` | Constant | Ignored (RO) |
| `0x04` | CONTROL | `1` | Current value | Size/lane-enabled RW |
| `0x08` | STATUS | `0` | Current value | W1C plus hardware set |
| `0x0C` | SCRATCH | `0` | Current value | Size/lane-enabled RW |

Legal window is `BASE_ADDR+0x00` through `BASE_ADDR+0x0C`.

### Verification architecture details

- `DRIVER`, `MONITOR`, `CONTROL` and `DUT` modports restrict access.
- Driver owns bus drive and response timeout.
- Pipeline-aware monitor correlates address and data phases.
- Scoreboard predicts transfer-size masks, RO/RW/W1C and ERROR independently.
- RAL adapter emits word-sized NONSEQ frontdoor transfers.
- Coverage observes operation, address, size, response, wait and burst metadata.
- SVA checks wait stability and the two-cycle ERROR sequence.

### Debug checklist

1. Reproduce using exact test and seed.
2. Determine whether failure belongs to address, data or response phase.
3. Check `HREADY/HREADYOUT` and the monitor pending item.
4. For writes, confirm `HWDATA` belongs to the previous address phase.
5. For errors, inspect both required ERROR cycles.
6. Compare monitor output against scoreboard prediction and RAL mirror.

### Known limitations

- Source has not yet been compiled or executed with VCS.
- Active driver is a SINGLE-transfer baseline, not a complete AHB master VIP.
- INCR/WRAP generation, BUSY insertion and full pipelined back-to-back traffic
  remain future extensions.
- `HPROT` is not enforced.
- Coverage goals are planned targets, not measured results.
