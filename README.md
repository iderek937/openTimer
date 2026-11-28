# OpenTimer App

> A small, beautiful, open-source countdown timer with many swappable visual styles. Runs on Android, desktop, and more.

## Why this exists

Great countdown timers with expressive designs exist, but some are locked to a single platform. This project brings that experience to **every device**: Android, Windows, macOS, Linux, iOS, and the web. It does one thing, a countdown timer, and aims to do it with style and a tiny install size.

## Features

- **Many UI styles**, switchable at any time:
  - 3D Numbers countdown
  - Flip-calendar countdown (3D fold animation)
  - StandBy-style floating digits (large rounded digits, soft glow, smooth morphing)
  - Ring and minimal styles
  - More coming, and adding your own is easy (see [CONTRIBUTING.md](CONTRIBUTING.md))
- **Accurate timing.** Remaining time is computed from a target timestamp, so timers stay correct when the app is backgrounded or the device sleeps.
- **Reliable alerts** on Android using exact alarms and notifications.
- **StandBy / bedside mode** with a full-screen display, screen kept awake, and dimmed UI.
- **Desktop-friendly:** always-on-top window and system tray / menu bar support.
- **Small and fast.** Styles are drawn in code, with no bundled images or videos. The Android build targets roughly 6-8 MB.
- **Private by design.** Local-first storage, no account, no ads, no tracking.

## Platforms

| Platform | Status |
|---|---|
| Android | Primary target |
| Windows | Planned |
| Linux | Planned |
| macOS | Planned |
| iOS | Planned |
| Web | Planned |

> Update this table as platforms are tested and released.

## Getting started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel)
- For Android: Android Studio (SDK and emulator) or a physical device
- For desktop builds:
  - **Windows:** Visual Studio with the "Desktop development with C++" workload
  - **macOS:** Xcode
  - **Linux:** GTK 3 development libraries and standard build tools

Run `flutter doctor` to confirm your setup.

### Run from source

```bash
git clone https://github.com/<your-username>/<repo-name>.git
cd <repo-name>
flutter pub get
flutter run
```

Pick a device with `flutter devices` and `flutter run -d <device-id>`.

## Roadmap

- [ ] Timer engine and minimal style
- [ ] Android exact alarms and notifications
- [ ] 3D Number style
- [ ] Flip-calendar style
- [ ] Floating-digits (StandBy) style
- [ ] Style picker, saved timers, and settings
- [ ] Desktop polish (tray, always-on-top)
- [ ] Android home screen widget
- [ ] Store releases (F-Droid, Google Play, GitHub Releases, others)

Have an idea? Open an issue.

## Contributing

Contributions are welcome, especially **new styles**. Please read [CONTRIBUTING.md](CONTRIBUTING.md) for the setup, workflow, and a step-by-step guide to adding a style.

## Acknowledgments

- Inspired by the idea of expressive, design-first countdown timers such as Not Boring Timer on iOS. This project is independent and is **not affiliated with or endorsed by** its makers, and it uses its own name, branding, and assets.
- Built with [Flutter](https://flutter.dev).
