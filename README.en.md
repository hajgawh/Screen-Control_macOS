<div align="center">

[中文](README.md) · English

# Mac Screen Control

**Disconnect a built-in or external display from the macOS menu bar. Leave the cable in place.**

![Two displays online and a timed recovery preview in light and dark mode](docs/hero.en.png)

Apple Silicon · macOS 13+ deployment target · SwiftUI · [MIT](LICENSE)

[Install](#install) · [First run](#first-run) · [Recovery](#recovery) · [CLI](#cli) · [Contribute](#contribute)

</div>

Use your MacBook keyboard and trackpad with only the external monitor active, or bring the desktop back to your laptop. ScreenControl asks macOS to remove the selected display from the desktop layout. The panel shows the primary display, logical resolution, HiDPI and refresh rate. It follows system appearance and supports Chinese and English. The previews use the actual panel with sample data.

> [!WARNING]
> **Keep another physical screen visible and eject storage attached to the monitor first.** Private macOS interfaces can change and recovery can fail. The app does not control USB, Power Delivery or monitor power. Standby or automatic KVM switching may still interrupt power, disconnect devices or cause data loss.

## Install

This arm64 preview targets macOS 13 or later. Timed disconnection and recovery of the built-in display were tested on Apple Silicon. Other systems, monitors and docks may behave differently.

**From source** · Install a recent Xcode or Command Line Tools, download the source and run these commands at the repository root. No third-party dependencies are needed.

```sh
make app
open build/ScreenControl.app
```

**From a release** · From the [v0.1.2 release](https://github.com/hajgawh/Screen-Control_macOS/releases/tag/v0.1.2), download the arm64 ZIP and matching `.zip.sha256` file into the same directory. Run the following there, adjusting the version as needed.

```sh
version=0.1.2
shasum -a 256 -c "ScreenControl-${version}-arm64.zip.sha256"
```

After verification, extract the ZIP and move ScreenControl.app to Applications before launching. The checksum checks file integrity only. Preview builds are ad-hoc signed and have not been notarized by Apple. If macOS blocks launch, review the source and build locally. Look for the two-display icon in the menu bar. There is no Dock icon.

## First run

1. Keep the lid open, use an extended desktop and pause other display automation. A second active, awake, non-mirrored display is required. Virtual displays can pass this check too.
2. Select **Test for 10s** under the target. A helper attempts recovery about ten seconds after it starts. Reopen the panel on the other screen and choose **Reconnect now** for early recovery.
3. Check the mode and peripherals before using **Disconnect…**. This action requires confirmation and has no timer. Quitting does not reconnect displays. Sleep, lid changes or hotplug may reset the layout.

**External scaling** · For about 1.5 seconds after switching, the app tries to restore the exact logical size, pixel dimensions and refresh rate of other active, non-mirrored external displays. Expect a possible flicker. There are no persistent overrides, saved window positions or unplugged monitor profiles.

## Recovery

| Symptom | Action |
| --- | --- |
| A display is offline | Choose Reconnect now or Restore all. The latter may reconnect screens disabled by other apps. |
| No picture after a test | Wait about 15 seconds. Close and reopen the lid or replug the external video cable, taking care with shared storage. Log out or restart if necessary. |
| File “screen” does not exist | After moving the app or project, quit the old instance and launch from the new location. Keep the executable inside the app bundle. |
| Scaling changed | Check Displays settings and other utilities. A different connection or mode list can prevent an exact match. |

## CLI

Run `./build/screen list` after building or `/Applications/ScreenControl.app/Contents/MacOS/screen list` after installation. ID 3 is an example. Check IDs again after a restart or hotplug.

| Arguments | Action |
| --- | --- |
| `list` | Inspect displays and modes without changes |
| `test 3` | Disconnect temporarily and wait for recovery |
| `off 3` | Disconnect immediately without confirmation or timer |
| `on 3` | Request connection by ID |
| `restore` | Request connection for all identifiable offline displays |

Offline entries can lose vendor information. Try `on` if the original ID is still enumerated. The optional source script `./usb-check.sh 30` compares USB trees once per second. Unchanged samples cannot prove uninterrupted data or charging.

## Contribute

The app processes display information locally and does not upload device data. The [controller](Sources/Controller.swift) loads private SkyLight functions and applies CoreGraphics session changes. [Mode matching](Sources/ModeMemory.swift) runs only briefly after a switch.

[Contributing](CONTRIBUTING.md) · [Changelog](CHANGELOG.md) · [Release checklist](docs/RELEASE.md) · [Privacy](PRIVACY.md) · [Security](SECURITY.md) · [Notices and sources](NOTICE.md) · [MIT license](LICENSE)
