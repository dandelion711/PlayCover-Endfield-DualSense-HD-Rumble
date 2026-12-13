# Endfield DualSense verification

These gameplay results describe the earlier local build. The beta adds version-independent eligibility and long-path support. Gameplay on other versions remains unverified.

13 December 2026 · PlayCover 3.1.0 · Endfield iOS 1.7.2 · Apple Silicon

The game loaded the same PlayTools executable as the installed PlayCover DualSense bundle. The bundled writer ran as a single process. The game assigned the sole unassigned DualSense to Player 1, opened the indexed Wwise output and enabled waveform playback. The tester reported more consistent feedback.

| Playback segment | Active blocks written | Burst starts | Mean first block to HID | Peak HID call |
| --- | ---: | ---: | ---: | ---: |
| First | 368 | 12 | 6.909 ms | 0.6 ms |
| Second | 477 | 17 | 6.608 ms | 0.8 ms |
| Third, sampled at 16:51:22 | 396 | 14 | 6.76 ms | 0.7 ms |

Across this sample the writer submitted all 1,241 active blocks with zero lost active blocks, stale blocks or empty fills. The two completed capture segments each logged one capture gap by the time the game went into the background. These are separate from writer losses. Capture resumed after returning to controller gameplay. Game Mode was on at the last sampled foreground transition.

The weighted mean time from a completed first block to dispatch was about 6.74 ms over 43 bursts. This excludes capture, radio transport and actuator response. Host counters do not prove physical delivery of each sample.

Both ZIP checksums, the installed code signature and the bundled framework comparison passed. All 96 regular files checked in the app archive matched the installation. This is a local preview for Endfield 1.7.2. The historical Unity shutdown issue remains unresolved. No changes were made to the running game during verification.

A follow-up check of the third segment showed five upstream capture gaps between packets 1,000 and 1,500. The nonzero count stayed at 396 during that interval. The writer reported no losses, but samples skipped before conversion cannot be evaluated from its counters.
