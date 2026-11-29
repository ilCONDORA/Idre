# Animated pure black section in ThemeSegmentedButton

**Date:** 2026-11-25

## Question

Animate the pure black button in `ThemeSegmentedButton` so it expands out to the right of the bordered container when
the brightness is dark. Follow-ups: the `SizeTransition.axisAlignment` deprecation, the animation durations, whether
`AnimatedContainer` was still needed, a `flutter build apk` warning about the CupertinoIcons font, and the button still
reacting to taps while it was animating out.

## Answer (summary)

- `AnimatedOpacity` only hid the section and kept its width in the layout. `AnimatedContainer` does not animate size
  changes driven by its child, so the container never grew.
- The section now sits in an `AnimatedSwitcher` (`Durations.medium3`, `easeOutCubic` in, `easeInCubic` out) whose
  `transitionBuilder` uses `SizeTransition(axis: .horizontal, alignment: .topStart)` + `FadeTransition`. When it is not
  dark, the child is `SizedBox.shrink()`.
- `axisAlignment: -1` became `alignment: .topStart`. It is the exact equivalent of the old internal fallback,
  `AlignmentDirectional(-1, -1)`, and keeps RTL support (`Alignment.topLeft` would lose it).
- `AnimatedContainer` became `Container`: `AnimatedTheme` already animates `colorScheme.primary`, so a second implicit
  animation made the border lag behind the rest of the UI.
- Added `cupertino_icons` to `pubspec.yaml`: `cupertino_ui`, a transitive dependency of `material_ui`, references
  `const CupertinoIcons`, so the icon tree-shaker expected that font.
- The outgoing child is wrapped in `AnimatedBuilder` + `IgnorePointer(ignoring: !animation.isForwardOrCompleted)`, so
  it ignores taps while it animates out.
- The dark check is now `isDarkTarget`, derived from the cubit state (`themeMode`, plus
  `MediaQuery.platformBrightnessOf` for `.system`) instead of `Theme.brightnessOf`, which lagged ~100 ms behind the
  tap. It drives both the pure black section and the orange foreground of the system button.

## Code changes

- `lib/features/settings/presentation/widgets/theme_segmented_button.dart`: changes above. The user wrote them and
  Claude reviewed them. Also removed the old TODO, reused `colorScheme`, and used the `.system`/`.light`/`.dark`
  shorthands. Claude then replaced `isDarkBrightness` with `isDarkTarget`.
- `pubspec.yaml`: added `cupertino_icons` (added by the user).

## Things learned

- `AnimatedSwitcher` keeps the old child *instance* alive during its exit animation. That child keeps the closures from
  the build where it was created, so `onPressed: isDark ? ... : null` does not disable it. Use the per-child
  `animation` (its status is `reverse` while it exits).
- `transitionBuilder` runs once per child, not every frame, so anything that reacts to the animation needs a listening
  widget (`AnimatedBuilder`).
- `AnimatedSwitcher` uses `CurvedAnimation(curve: switchInCurve, reverseCurve: switchOutCurve)`, so the easeOut/easeIn
  pair feels the same in both directions.
- `MaterialApp` with no `themeAnimationDuration` animates theme changes over 200 ms, linear.
- `Theme.brightnessOf` reads the lerped `ThemeData`, and `ColorScheme.lerp` switches `brightness` only at t >= 0.5. A
  widget that reads it during a theme change sees the old brightness for about the first 100 ms.

## Verified

- `analyze_files` on the widget → no errors (after each round of changes).
- `dart format --output=none --set-exit-if-changed` on the widget → 0 changed.
- The user tested on a device: with `IgnorePointer` alone, taps during the exit were ignored, except in the first
  ~100 ms.
- After `isDarkTarget`: `dart format` → 0 changed; `flutter analyze` on the widget → only 2 pre-existing
  `public_member_api_docs` infos (class and constructor).
- The user tested the `isDarkTarget` fix on a device → fast taps on the moon right after choosing light no longer
  toggle pure black.
- The user ran `flutter build apk` after adding `cupertino_icons` → the CupertinoIcons font warning is gone.

## Next steps

- Optional: document the public `ThemeSegmentedButton` class (clears the 2 analyzer infos); rename the inner `child` in
  the `AnimatedBuilder` builder for readability.
