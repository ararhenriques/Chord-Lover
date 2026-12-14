# Decision status and evidence queue

All 27 historical questions are addressed. [Direct choices](PRODUCT_DECISIONS.md) replace the earlier ballot. Each row names the lead and checkpoint. Specialists resolve routine details. The owner decides material musical, scope, accessibility, budget and workflow tradeoffs before the affected gate. Missing evidence stays pending.

## Approved directions and technical implementation questions

The choice column records the original ballot, including qualifications. OD-005 approves deferral only. See the linked direct record for all modifications.

| Addressed | Topic | Choice | Responsible · due | Evidence or remaining question |
|---|---|---|---|---|
| OD-001 | Development platforms | A initially, progressing toward B when beneficial. | Platform · M0 | Build logs identify supported devices, routes and Linux gaps |
| OD-002 | Legacy compatibility | D. | Storage · M1 | Verify isolated writes and untouched originals |
| OD-003 | Performance targets | A progressing to B. | Performance QA · M1 | Propose budgets at M1 and obtain owner limits from controlled reruns by M4 |
| OD-004 | Audio interruption and recovery | A. | Audio platform · M1 | Trace retry exhaustion and in-app recovery per route |
| OD-005 | Recording overload behavior | D, with A as the provisional preferred approach. | Recorder · M1 | Owner selects overload policy from drift and usability comparison |
| OD-006 | Gain staging and output ceiling | D. | DSP · M4 | Owner reviews matched listening and monitor versus file protection |
| OD-007 | Recorded musical events | A. | Recorder · M1 | Audio, recorder and storage agree on V2-A-04 clock mapping, ownership and snapshot representation before integrating take writes. Trace held, delayed, cancelled, rejected, stolen and interrupted notes against PCM, then reopen and compare |
| OD-008 | Pattern length and timing | D. | Timing · M2 | Before timing acceptance, owner reviews Pattern maximum and gates and the late-step rules and phase tolerances for Pattern and arp from separate stalled traces. Arp coverage derives from FEAT-05 |
| OD-009 | Musical register and pitch limits | D. | Harmony · M2 | Owner approves playable bounds and voice priority from sweeps and listening |
| OD-010 | Ninth chord terminology | D. | Harmony · M2 | Review formula fixtures and minor spelling |
| OD-011 | Chord transition articulation | D. | Harmony · M2 | Owner reviews control prototypes and ambiguous voice pairings |
| OD-012 | MIDI export fidelity | C. | MIDI · M2 | Owner approves tolerance and glide representation from tick and player comparisons |
| OD-013 | Preset library direction | A. | Sound Design Specialist · M4 | Owner signs reference set and final library |
| OD-014 | Preset transitions | A, with D as a stretch direction. | DSP · M4 | Measure CPU and memory and escalate any carryover tradeoff to owner |
| OD-015 | Effects development | D. | DSP · M4 | Owner reviews each disposition after artifact reproduction attempts |
| OD-016 | Multitouch and off-pad behavior | C. | Interaction · M3 | Device playtest multiple remaining fingers and cancellation priority |
| OD-017 | Effects audition behavior | A, with explicit owner instructions. | Interaction · M3 | Review grip tests and mirroring exceptions |
| OD-018 | Undo and redo | B. | Editor · M3 | Trace save and restart to agree history lifetime |
| OD-019 | Preset editing and saving | A, modified by explicit owner instructions. | Editor · M3 | Owner reviews default deletion, dirty draft lifetime and library update conflicts |
| OD-020 | Workspace recall and navigation | A, with C as a future preference. | UX · M3 | Owner selects remembered fields and reviews Sound and Play Type swipe and settings proposals after trials with visible alternatives |
| OD-021 | Accessibility and device adaptability | D. | Accessibility · M3 | Check mirrored index reach with both thumbs occupied and Active comprehension. Approve sizing and assistive paths from compact and wide phone trials |
| OD-022 | Partial recording saves | A. | Storage · M1 | Fault matrix includes missing, corrupt and shared files and interrupted repair |
| OD-023 | Event-based playback fidelity | C. | Playback · M2 | Check unavailable samples and fallback labels against replay fixtures |
| OD-024 | Sample formats, library access and playback | D. | Samples · M3 | Test Android grants, bounded imports, licenses and decoding before owner selects codecs |
| OD-025 | Chord offset range | D. | Timing · M2 | Owner chooses maximum, anchor, distribution and tempo rule from musical trials |
| OD-026 | Creative expansion and V2 scope | E. | Coordinator · M1 | Review risks at M1 and owner cutoff after M4 before release candidacy |
| OD-027 | Release quality gates | D. | Release QA · M6 | Assemble candidate evidence and exception log before distribution |

## Conditional decisions awaiting evidence

- OD-005 · Recorder and owner at M1. Compare marked gaps or silence with early stop under forced overload. Preferred gap handling remains provisional.
- OD-003 and OD-001 · Performance QA and Platform by M4. Approve critical targets from matched baseline runs. Review Linux coverage and cost separately. Linux expansion is optional.
- OD-006 · DSP after M4 and before any ceiling change. Require stable headroom traces, matched listening and owner approval. Otherwise retain +6 dB.
- OD-024 · Samples and owner before M3 acceptance. Approve only the codec and permission matrix demonstrated by device and failure tests.

## Future scope decisions

Product owner and Coordinator after M4, before M6 nomination, record selected or deferred V2-039 candidates against readiness, regression cost and creative value. DSP submits V2-036 only with measured tail costs. Architecture and UX review V2-037 and V2-038 at the next post-V2 planning checkpoint using timeline, storage, accessibility and prototype evidence. No future implementation blocks release.

## Proposals requiring owner approval

Editor and UX leads bring V2-040 and V2-041 to M3 design review with cancellation, recovery and seeded edit trials. UX and Sound Design bring remaining proposed FR rows in [traceability](REQUIREMENTS_TRACEABILITY.md) to M3 interaction or M4 sonic review with task observations or matched audio respectively. Unselected proposals stay deferred. Architecture reviews optional O-series items at M5 with the source triggers before seeking owner scope approval.
