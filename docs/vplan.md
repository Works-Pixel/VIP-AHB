# Phase 0.3 - Verification Plan

| Feature | Stimulus | Checker | Coverage/Test |
|---|---|---|---|
| Read/write | smoke/random | scoreboard | op x size |
| Wait | all traffic | timeout/SVA | wait bins |
| ERROR | invalid addr/size | scoreboard/SVA | op x response |
| Size/lane | corner/random | mask model | size bins |
| Registers | directed/RAL | model/readback | address bins |
| Reset | reset test | model reset | planned reset scenarios |
| HW status | HW test | predicted model | planned HW bin |

Targets: 100% planned functional bins; line >=95%; branch/condition/toggle
>=90%; all relevant assertions exercised; zero assertion/UVM failure. Targets
are not measured results.

Exit requires all Must features, agreed seeds, reviewed exclusions, no critical
bug and completed verification report/sign-off checklist.

