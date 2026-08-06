# Coding Guidelines

- RTL uses explicit sequential ownership, reset and priority.
- Virtual interfaces use narrow DRIVER/MONITOR/CONTROL modports.
- Driver drives; monitor observes; scoreboard predicts/checks.
- Address phase and data phase must never be conflated.
- Factory construction and config DB are mandatory for reusable components.
- New features update stimulus, monitor, model, coverage, VPlan and regression.
- Reproduction requires test plus seed; no waveform-only checking.

