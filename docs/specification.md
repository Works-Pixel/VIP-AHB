# Phase 0.1 - Specification

## Scope

AHB-Lite slave, one clock/reset, 32-bit data and 16-bit byte address. The
verification configuration uses one wait state. The reference active master
agent generates SINGLE transfers; slave-side handling accepts valid NONSEQ/SEQ
beats independently as required by AHB-Lite.

## Interface

Inputs: `HSEL`, `HREADY`, `HADDR`, `HTRANS`, `HWRITE`, `HSIZE`, `HBURST`,
`HPROT`, `HWDATA`, `status_set_i`. Outputs: `HRDATA`, `HREADYOUT`, `HRESP`.

Address/control are accepted when `HSEL && HTRANS[1] && HREADY`. Write data is
sampled in the corresponding data phase. An ERROR is a two-cycle response:
first cycle `HRESP=1/HREADYOUT=0`, second `HRESP=1/HREADYOUT=1`.

## Register map

| Offset | Register | Access | Reset |
|---:|---|---|---:|
| `0x00` | ID | RO | `0x41484234` |
| `0x04` | CONTROL | RW | `1` |
| `0x08` | STATUS | R/W1C + HW set | `0` |
| `0x0C` | SCRATCH | RW | `0` |

Byte, halfword and word writes affect only addressed lanes. Unsupported size,
misalignment and address `>=0x10` return ERROR without state modification.

Reset assertion is asynchronous active-low. Reset deassertion must be
synchronized by integration logic.

## Out of scope

Multi-layer AHB, SPLIT/RETRY, exclusive access, locked transfer, full burst
master pipelining, CDC, security enforcement and low-power intent.

