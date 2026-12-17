# Subsystem knowledge

Use this proposed directory of entry points to pick the smallest relevant reading set. Each row points to an existing contract, a finding whose evidence class is recorded in [traceability](../planning/REQUIREMENTS_TRACEABILITY.md), and a source or test to inspect at the candidate SHA. Rows describe what to look up. They confer no new verification of the implementation.

## Subsystem entry points

Use the [specification](../planning/V2_PRODUCT_SPECIFICATION.md) for the V2 IDs below, the [strategy matrix](../planning/DEVELOPMENT_STRATEGY.md#subsystem-disposition-matrix) for boundaries and the [roadmap](../planning/DEVELOPMENT_ROADMAP.md#before-refactoring) for pre-change fixtures and repeat gates.

| Proposed subsystem slug and subject | Start in existing records | Inspect at the candidate | Follow the boundary when relevant |
|---|---|---|---|
| `harmony` · Harmony and chord generation | V2-P-01, V2-009/010/011, UF-016 | [Harmony API](../../native/include/chord_lover/harmony.hpp), [native tests](../../native/tests/core_tests.cpp) | Native result → adapter → performed voicing → replay and parsed MIDI. Ask musical QA for the independent oracle. |
| `audio-engine` · Native audio engine | V2-A-01, V2-F-02, V2-D-05, UF-005/008 | [Engine interface](../../native/include/chord_lover/synth_engine.hpp), [architecture audit](../../audit/01_ARCHITECTURE.md) | Producer, render consumer, handover, admission, capture and Android route. Verify actual thread and lane. |
| `synthesis` · Synthesis and voice management | V2-D-01/02/04, V2-014, UF-018/020 | [Renderer](../../native/src/synth_engine.cpp), [DSP audit](../../audit/03_DSP_AUDIO.md) | Voice allocator → note ownership and articulation → patch changes and tail comparisons. |
| `effects` · Effects processing | OD-015, V2-015, V2-D-02/03, UF-024 | [DSP audit](../../audit/03_DSP_AUDIO.md), [sound editor](../../godot/scripts/sound_designer.gd) | Editor setting → patch delivery → individual effect, bypass render and listening comparison. |
| `sequencing` · Performance modes and sequencing | OD-008/025, V2-P-03, V2-A-04, UF-014 | [Pattern grid](../../godot/scripts/pattern_grid.gd), [timing correction](../planning/SPECIFICATION_CORRECTIONS.md#spec-rev2-001) | Test/live, independent arp, both mode transitions, click, capture and export. Check owner policy at M2. |
| `recording` · Recording and playback | OD-007/022/023, V2-P-06/07, UF-003/027/040 | [M1 capture contract](../planning/V2_PRODUCT_SPECIFICATION.md#m1-capture-contract), [recordings suite](../../godot/tests/recordings_test.gd) | Rendered frames → durable take → WAV, event replay, highlights and export. Apply the recording checks in [AGENTS.md](../../AGENTS.md). |
| `presets-samples` · Preset and sample management | OD-013/019/024, V2-P-04/05, UF-011/013 | [Sample reader](../../native/src/sample_data.cpp), [Sound Designer suite](../../godot/tests/sound_designer_test.gd) | Saved identity → drafts, accepted snapshot, decoder and playback. Keep factory pattern and default sound policies distinct. |
| `ui-gestures` · Godot UI and gesture handling | OD-016/017/021, V2-P-02, UF-002/031 | [Performance surface](../../godot/scripts/performance_surface.gd), [gesture suite](../../godot/tests/gesture_test.gd) | Shared touch ownership → mirrored layouts, audition, effective note release and on-device reach. |
| `platform` · Platform integration | OD-001/004, V2-P-08, UF-019/037 | [Android audio driver](../../godot_extension/src/android_audio_driver.cpp), [device guide](../android-device-test.md) | Binding/mixer → route/fallback → recovery, installed build, device/OS and subsequent playback. |
| `build-testing` · Build and testing infrastructure | V2-I-01/02/03/04, V2-T-02, UF-037/038/039 | [Environment requirements](../ENVIRONMENT_REQUIREMENTS.md), [cloud guide](../CLOUD_SETUP.md), [QA audit](../../audit/06_TESTING.md) | Dependency and generated inputs → binary identity → suite, lane and retained evidence. |

## Write a subsystem page

At first reviewed use, create `docs/knowledge/<slug>.md` from the [subsystem template](templates/SUBSYSTEM_KNOWLEDGE.md) and link it from its row above. Name an accountable maintainer and the expertise needed for review. Begin with responsibility, exclusions, architecture and boundaries. List important source paths/symbols and public or persisted interfaces at a verified commit. Identify data owner, writers/readers, lifetime, dependency direction and indirect consumers.

For each behavioral guarantee cite the applicable requirement or accepted ADR and a test or an explicit coverage gap. Distinguish observed implementation and test lane from intended contract. Capture performance conditions, limitations, outstanding findings, verification date and triggers to recheck. Link validated lessons by ID. A page can say “unknown, needs a device trace” with an investigator and gate. Add a page when evidence supports one, without filling all ten from inference.

## What to capture for audio and musical work

| Subject | Technical evidence | Human or owner question |
|---|---|---|
| Music theory, voice leading and articulation | Name key, degree, bank, inversion, ordered intervals and octave. Compare an independent oracle to native/adapter outputs. Trace attacks, shared envelopes/velocity, glide and release under OD-009–011. | Which register bounds, voice pairings and articulation feel are intended? Preserve the approved Add9 formula. |
| Expressive playing and sequence timing | Log gestures, accepted events, tempo, offsets, swing, onsets/releases and beat/frame reference. Exercise mirrored grips, actual touch, stalls and transitions with a negative control. | Capture player descriptions of feel, affordance and timing separately. Owner chooses unresolved OD-008/025 policies. |
| Real-time rendering and device-specific audio | Record actual rate, block size, render thread, allocation, deadline distribution and underruns at a named workload. Pin device/OS, installed build, route, fallback, thermal state and interruption sequence. | Relate an audible symptom to the session. Test additional routes or devices before widening applicability. OD-003 requires baseline measurement before binding budgets. |
| Gain staging, synthesis and effects | Hash patch, stimulus and seed. Record per-channel peaks, clipping, spectrum, envelope, tails and level-match method. Compare dry/wet or bypass, monitor/file and repeated runs. Keep OD-006's +6 dB ceiling and evaluate effects individually under OD-015. | Record a blinded or labeled trial, prompt, listener response and playback chain. Owner judges effect character, sound quality and any change to creative intent. |
| Preset design and listening | Sound Design Specialist curates core and experimental candidates under OD-013. Link reproducible render, resource use, old-tail/new-attack measurements and matched examples under OD-014. | Keep each listener's words and conditions. Owner selects retain/refine/replace/retire. A preferred timbre cannot dispose of a measured failure. |

DSP and musical QA can verify measurements and oracle comparisons. Human listening and device UX establish observations for those participants and conditions. Keep both evidence streams and the owner's disposition visible when choices depend on both. [Owner decisions](../planning/PRODUCT_DECISIONS.md) · [Development strategy](../planning/DEVELOPMENT_STRATEGY.md)
