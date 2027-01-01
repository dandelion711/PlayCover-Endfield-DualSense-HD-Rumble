# PlayCover DualSense 2.0 · Apple Silicon release

The fork release is 2.0. The app bundle retains its upstream PlayCover 3.1.0 version.

Use **PlayCover DualSense.app** from your Applications folder. This preview uses the same game library, preferences and shared PlayTools path as PlayCover. Quit the stock app first. Keep the two apps in separate locations. The custom build uses manual app updates so an upstream launcher update cannot silently replace the bundled integration.

## Playing

1. Connect one standard DualSense with a USB data cable or pair it over Bluetooth. Launch **PlayCover DualSense**.
2. In **Settings → Install**, leave **Always install PlayTools** enabled for new games and IPA updates. When prompted during installation, choose to include PlayTools. Games installed without PlayTools need it added before forwarding can work.
3. Open a game's **Settings → Haptics**. Ordinary iOS vibration and UIKit feedback forwarding default to on. Enable **Proxy CoreHaptics to Controller** per game if needed. Quit and relaunch the game after changes. A game must actually emit supported events.
4. For **Endfield iOS** (com.gryphline.endfield.ios), read the warning and opt in to **Endfield waveform haptics**. This enables the proxy too. Existing enabled preferences carry over. Use the PlayCover library to start the game. Opening a game alias directly skips the session helper. No Terminal launcher or login item is needed.
5. In controller mode the first effect can use ordinary rumble while capture starts. Later effects use Wwise Motion data when available. Both grips receive the same source signal. The minimum pulse setting applies to ordinary rumble. Intensity also scales the waveform.

The helper detects the transport on connection. For USB, check playback.log for “USB 48000 Hz Float32 channels 3+4”. The helper needs the Sony four-channel USB output at 48 kHz. It keeps the Mac’s default audio output unchanged. On an idle controller it requests a 128-frame buffer and restores the previous size on normal exit. The log counts active source blocks, callback gaps after active samples, expired blocks and full queues. If the output is unavailable, ordinary feedback remains available. When switching between USB and Bluetooth, keep the same controller connected through one transport at a time. Wait a moment after macOS detects it and return to controller input. PlayTools waits for the game to finish switching, then opens a fresh output and retries if the controller engine disappears. Check for “PCM client connected” in playback.log for Bluetooth or the USB line above for wired playback. If the route still fails, relaunch Endfield from the library.

For Bluetooth playback keep Endfield in macOS full screen and in front. Check the Game Mode log after testing. If Bluetooth writes repeatedly exceed the 21.33 ms block duration, some effects can lose detail. The writer targets 2 ms of initial margin, increasing to 6 ms after an empty queue. On repeated slow writes it tries a maximum of two outstanding reports and falls back to synchronous writes if completion latency stays high. The active count includes submissions. Check asyncCompleted and maxCompletionMs for asynchronous results. The first block may take longer to dispatch under load.

When the sole controller is an unassigned DualSense, the Endfield adapter assigns it Player 1 in controller mode. It leaves existing player assignments alone. Connect one standard DualSense for this preview.

## Scope and risks

The Endfield adapter calls the game's own Wwise methods through Unity. Account safety and stability cannot be guaranteed. Every version of the listed iOS bundle can opt in. PlayTools checks for the required audio methods at launch and skips capture if they are missing. Only 1.7.2 has been tested in gameplay. Changes to audio behavior can still break compatibility. Other games get the general forwarding layer only. No game content ships with this project.

A Unity worker has crashed during game shutdown in local tests. The cause remains unresolved. This is a local ad hoc build without Developer ID signing or notarization. Treat it as a preview. Test with a backup of your settings. Do not publish or attach personal logs, account information or game files to bug reports.

## Component checks

At startup and before launching a game, the DualSense build checks the installed PlayTools framework, AKInterface, the bundled Swift compatibility library and the DualSense helper. The Haptics tab shows three status icons. A green check confirms the component passed its file checks. It does not verify a connected controller, account compatibility, or physical playback. If a helper check fails, waveform launch is skipped without an alert.

The Swift compatibility library travels in PlayTools.framework/Versions/A/Frameworks and is reachable through the framework’s existing loader path. A missing installed copy can be repaired from the launcher. For long home paths the helper creates a short, private alias to the game cache. PlayTools checks that the alias identifies the same socket owned by the current user. The helper removes the alias on normal exit.

## Diagnosis and rollback

- Look under `~/Library/Application Support/PlayTools/EndfieldPCM/`. A fresh `playback.log` with “PCM listener ready” confirms the writer started. Check active blocks during gameplay. A successful host write alone cannot confirm physical playback.
- `game-mode.log` records observed Game Mode transitions. Waiting or missing telemetry means unknown. The helper does not force Game Mode on.
- To stop waveform output, turn it off in Haptics and relaunch. The proxy has its own switch. Turn off **Forward Haptics to Controller** to disable the complete haptics integration for that game.
- Quit games and the custom app before returning to stock PlayCover. Opening stock restores its shared framework and can remove custom preferences on the next settings write. To return to the preview, quit stock, open this build and check Haptics. No game reinstall is needed for an existing PlayTools-linked installation.

## Dualsense HD

Enable **Dualsense HD** under Endfield waveform haptics to add short synthesized effects during gaps in Motion on Endfield 1.7.2 build 0. Choose categories, adjust the added effect strength, then relaunch the game. Master intensity applies to both the game and added effects. The first native cue starts capture. The game’s own Motion samples take priority. Turning off Dualsense HD leaves waveform playback available.

Automatic matching uses the event name when available. For unnamed character sounds the active action provides context. Attacks use the attack effect, breaking attacks use impact, and normal skills, combos and ultimates use the skill effect. Dodges are optional. The first eligible sound during each cast can trigger an effect. A sound coinciding with a cast may belong to another action. Explosions, footsteps and interactions require names or explicit assignments.

**Assign event IDs** lets you select a recent character event or enter its decimal ID. Choose an enabled category for a custom effect or **Ignore** to suppress that ID. **Automatic** removes the assignment. IDs and any returned labels are kept in the local haptics log for the recent-event picker. Speaker audio is never recorded.

On macOS 14.2 or later, **Use Endfield audio for texture** replaces generated pulses with a filtered version of the game's bass during matched actions. macOS may request system audio recording access. The helper selects only the launched Endfield process, leaves its playback unmuted and does not save audio. The tap runs for the session. The sample processor reads only while a selected action opens a short window. Any music, dialogue or ambient sounds playing at the same time can contribute. The game’s own strong vibration takes priority.

If you hear game audio but only feel ordinary Motion, check playback.log after closing the game. A positive HD audio mixed count indicates that filtered samples were mixed in software. Zero callbacks or an unavailable status indicates a problem with the tap or permission. Switch off the audio option and relaunch to return to procedural effects.

## Building and checking

Follow the [paired checkout instructions](README.md#build-and-install). The two repositories contain separate licenses and Swift package resolution files. The local build used Xcode 27.2 and Carthage 0.40.0. Install Xcode and Carthage, select the full Xcode toolchain, and allow Swift package downloads on the first build. From the parent directory containing both checkouts run

```sh
PlayCover/Scripts/test-haptics-settings.zsh
PlayCover/Scripts/build-dualsense.zsh
cd dist
shasum -a 256 -c PlayCover-DualSense-arm64.zip.sha256
ditto -x -k PlayCover-DualSense-arm64.zip .
../PlayCover/Scripts/test-dualsense-components.zsh "PlayCover DualSense.app"
../PlayCover/Scripts/test-dualsense-session.zsh "PlayCover DualSense.app"
```

The build script selects local PlayTools, verifies the packaged executable code against the framework it just built, signs the app locally, checks nested signatures and writes an archive. A normal upstream Xcode build can still select the stock Carthage dependency. Use the script for this variant.
