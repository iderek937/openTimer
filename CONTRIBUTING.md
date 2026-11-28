# Contributing

Thanks for your interest in improving this project! Contributions of all kinds are welcome: new visual styles, bug fixes, platform polish, documentation, translations, and ideas.

By participating, you agree to be respectful and constructive. Please be kind to other contributors and users.

## Ways to contribute

- **Add a new style.** This is the easiest and most welcome contribution.
- **Report a bug** or **suggest a feature** by opening an issue.
- **Improve platform support** (Android alarms, desktop tray, window behavior, and so on).
- **Improve docs**, screenshots, or translations.
- **Test on devices** we don't have and report what you find.

For anything larger than a small fix, please open an issue first so we can agree on the approach before you invest time.

## Development setup

1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel) and run `flutter doctor`.
2. Fork the repository and clone your fork:
   ```bash
   git clone https://github.com/<your-username>/<repo-name>.git
   cd <repo-name>
   flutter pub get
   ```
3. Run the app:
   ```bash
   flutter run
   ```

## Workflow

1. Create a branch from `main`: `git checkout -b feat/my-new-style`
2. Make your changes in small, focused commits.
3. Before pushing, run:
   ```bash
   dart format .
   flutter analyze
   flutter test
   ```
4. Push to your fork and open a pull request against `main`.
5. Describe what changed and why. For visual changes, include a screenshot or short screen recording.

### Branch and commit naming

Use short, clear prefixes:

- `feat/` new feature or style
- `fix/` bug fix
- `docs/` documentation
- `refactor/` code change with no behavior change
- `chore/` tooling, dependencies, CI

Commit messages should be in the imperative mood, for example `Add flip style digit animation`.

### Style guidelines

- **Keep it small.** Draw with `CustomPainter`, shaders, gradients, and built-in widgets. Avoid bundling images, videos, or large fonts. Install size matters for this app.
- **Be efficient.** Rebuild only what changes. Prefer `AnimatedBuilder`, `AnimatedSwitcher`, and `RepaintBoundary` over redrawing the whole screen each frame. Aim for smooth 60 fps on a low-end phone.
- **Derive from the arguments.** Compute everything from `remaining` and `total`. Never keep your own countdown or timers inside a style.
- **Be responsive.** Scale with the available space (`LayoutBuilder`, `FittedBox`) rather than using fixed pixel sizes.
- **Be accessible.** Keep sufficient contrast and provide semantic labels where it makes sense, such as the remaining time read aloud.
- **No side effects.** A style should only render. Don't play sounds, schedule notifications, or touch storage.

## Code guidelines

- Follow the [Effective Dart](https://dart.dev/effective-dart) style. `dart format` and `flutter analyze` must pass.
- Prefer small, composable widgets over very long `build` methods.
- Keep platform-specific code behind clear interfaces so other platforms keep working.
- Be selective with new dependencies. Each one adds size and maintenance. If you need one, explain why in your pull request.
- Add or update tests for logic changes, especially anything in `core/` such as timer calculations.

## Assets and licensing

- Only contribute fonts, sounds, icons, and other assets that you created or that have a license compatible with this project (for example OFL, Apache-2.0, MIT, or CC0).
- Add attribution for third-party assets in the repository's credits or licenses file.
- **Do not copy** branding, artwork, sounds, or code from other timer apps. Inspiration is fine, copying is not.
- By submitting a pull request, you agree that your contribution will be licensed under the same license as this project.

## Pull request checklist

- [ ] `dart format .` has been run
- [ ] `flutter analyze` reports no issues
- [ ] `flutter test` passes
- [ ] Tested on at least one platform (state which one)
- [ ] Screenshot or recording included for visual changes
- [ ] No unnecessary dependencies or large assets added
- [ ] Asset licenses are compatible and credited

## Reporting bugs

Please include:

- What you expected to happen and what actually happened
- Steps to reproduce
- Device or OS and version, and app version
- Screenshots or logs, if available

For Android alarm or notification problems, please also mention your Android version and device manufacturer, since battery optimization behavior varies a lot.

## Questions

Not sure where to start? Open an issue with your question or look for ones labeled `good first issue`. We're happy to help.
