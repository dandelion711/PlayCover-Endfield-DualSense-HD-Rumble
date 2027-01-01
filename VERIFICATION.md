# Endfield DualSense verification

## Release 2.0

Tested Endfield iOS 1.7.2 build 0 on Apple Silicon with a standard DualSense. The release ZIP contains the same app bundle used in the gameplay session. The archive checksum, nested app signature, bundled component installation and helper startup and cleanup checks passed.

- **USB.** The first long segment received 214,891 blocks with zero socket backpressure, queue overflow or expired blocks. The callback recorded 28 gaps after active samples. It skipped 212,817 idle blocks and filled those periods with silence.
- **Bluetooth.** In the final segment the helper submitted 5,824 active reports without an active drop. The first completed block reached its HID write in 5.20 ms on average across 214 starts, with an 11.21 ms maximum. This measures host dispatch.
- **Audio texture.** The helper logged 7,001 blocks mixed above its reporting threshold across the session. The tester confirmed a felt improvement over standard waveform feedback.
- **Menu latency.** The tester confirmed the USB change felt better. Two taps matched by packet number reached the Core Audio callback about 4.8 ms after their capture block timestamps. The game supplied the first Motion samples about 224 ms and 488 ms after the sampled press for these two taps. The timing probe did not establish end-to-end physical response or identify which in-game step accounted for the earlier delay.

## Earlier Bluetooth beta

These gameplay results describe the local build leading up to the Bluetooth beta.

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
