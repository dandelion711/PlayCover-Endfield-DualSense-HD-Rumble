# PlayCover Endfield DualSense HD Rumble

Play **Arknights: Endfield** on an Apple Silicon Mac with **PS5 DualSense USB and Bluetooth haptics**. This unofficial PlayCover fork restores the iOS game's Wwise Motion feedback in controller mode. It sends the vibration waveform to both grips, preserving changes in texture and intensity through an impact.

**[Download the 2.0 Apple Silicon app](https://github.com/dandelion711/PlayCover-Endfield-DualSense-HD-Rumble/releases/download/v2.0.0/PlayCover-DualSense-arm64.zip)** · [Release notes, source and checksums](https://github.com/dandelion711/PlayCover-Endfield-DualSense-HD-Rumble/releases/tag/v2.0.0)

Quit stock PlayCover and running games, back up settings, extract the ZIP and move **PlayCover DualSense.app** into Applications. The release is ad hoc signed and unnotarized. It includes PlayTools and the USB and Bluetooth helper. [Enable haptics](#enable-haptics) after installation.

**[Build and install](#build-and-install)** · [Fix missing rumble](#no-rumble-or-muffled-feedback) · [Test results](VERIFICATION.md) · [PlayTools source](https://github.com/dandelion711/PlayTools-Endfield-DualSense-HD-Rumble)

**明日方舟：终末地** · Apple 芯片 Mac 上的 DualSense USB 和蓝牙高清震动支持。仅测试过 iOS 版 1.7.2。请从 PlayCover 游戏库启动游戏。

## Check compatibility first

| Component | Tested configuration |
| --- | --- |
| Game | Arknights: Endfield iOS (tested on 1.7.2), `com.gryphline.endfield.ios` |
| Controller | One standard Sony DualSense over USB or Bluetooth, both tested in gameplay |
| Mac | Apple Silicon, PlayCover 3.1.0 with the paired PlayTools fork |
| Feedback | Wwise Motion at 48 kHz on USB or 3 kHz on Bluetooth, duplicated to both grips |
| Dualsense HD | Optional character effects and audio texture in Endfield 1.7.2 build 0. Audio texture requires macOS 14.2 or later. |
| Distribution | Apple Silicon ZIP or paired source archive. |

**The adapter is experimental and opt-in.** It calls the game's Wwise audio methods through Unity. There is a risk of account action or instability. A Unity worker has occasionally crashed while quitting. Every version of the listed bundle can opt in. PlayTools checks for required audio methods at launch. Game updates can still break playback. No game files are included.

“HD Rumble” describes waveform playback in this project. The tested game provides one motion channel. Both grips receive the same signal. Independent left/right effects, adaptive triggers and DualSense Edge support are outside this preview.

## Build and install

Use a new folder on your Mac. Install full Xcode and Carthage first. The tested build used Xcode 27.2 and Carthage 0.40.0. The two checkout names below matter because the build script looks for a sibling folder named `PlayTools`.

```sh
mkdir EndfieldHD && cd EndfieldHD
git clone --branch v2.0.0 https://github.com/dandelion711/PlayCover-Endfield-DualSense-HD-Rumble.git PlayCover
git clone --branch v2.0.0 https://github.com/dandelion711/PlayTools-Endfield-DualSense-HD-Rumble.git PlayTools
PlayCover/Scripts/build-dualsense.zsh
cd dist
shasum -a 256 -c PlayCover-DualSense-arm64.zip.sha256
ditto -x -k PlayCover-DualSense-arm64.zip .
open .
```

Quit stock PlayCover and any running games. Back up your game settings, then move **PlayCover DualSense.app** into your Applications folder. Keep your stock app separate. Both builds use the same shared framework and settings. Opening stock PlayCover can replace the custom framework. This build is signed locally and uses manual updates.

## Enable haptics

1. Connect one DualSense with a USB data cable or over Bluetooth. Open **PlayCover DualSense**.
2. In **Settings → Install**, keep **Always install PlayTools** enabled. Endfield must have PlayTools installed.
3. Open **Endfield → Settings → Haptics**. Enable **Forward Haptics to Controller** and **Endfield waveform haptics**. The required Core Haptics proxy turns on with waveform playback. For additional character effects, see [Dualsense HD](DUALSENSE.md#dualsense-hd).
4. Launch Endfield from the **PlayCover App Library** so the DualSense helper starts. Switch to controller mode, enable vibration in the game and try several impacts. The first cue can use ordinary rumble while capture starts.

## No rumble or muffled feedback?

| Symptom | What to check |
| --- | --- |
| Waveform option missing | Check the bundle ID, custom launcher and PlayTools installation. |
| No vibration | Connect one DualSense and use the controller UI. An unassigned single DualSense is automatically assigned Player 1. |
| Only the first impact works | Quit the game and reopen it from the PlayCover library. Launching a Finder alias directly skips the helper. |
| Effects feel cut short | Keep Endfield in the foreground in macOS full screen. Verify Game Mode is on and check the writer's `lostActive` and `slowWrites` counters. |

[Detailed diagnostics and rollback](DUALSENSE.md) · [Signal path and tests](https://github.com/dandelion711/PlayTools-Endfield-DualSense-HD-Rumble#readme)

## About this fork

Built on [PlayCover](https://github.com/PlayCover/PlayCover) and [PlayTools](https://github.com/PlayCover/PlayTools). The Bluetooth packet layout was cross-checked against [MacGameFix](https://github.com/MathiasKowoll/MacGameFix). This is an independent community project. See the [upstream README](UPSTREAM.md) and [GPLv3 license](LICENSE).
