# Fix: pure black dark theme did not change the background

**Date:** 2026-11-24

## Question

The pure black switch in the settings screen updated the cubit, but the UI did not turn black. Why, and fix it.
While at it: remove the now useless `ThemeBrightness` extension, make `SettingsState` extend `Equatable`, and
replace the `BlocBuilder` + `buildWhen` around `MaterialApp` with a `BlocSelector` on a record.

## Answer (summary)

- Cause: `main.dart` built the pure black theme with `IdreThemes.dark.copyWith(colorScheme: ...)`. `copyWith`
  replaces only the color scheme; `scaffoldBackgroundColor` and `appBarTheme.backgroundColor`, which
  `_buildThemeData` derives from `surface`, kept the old grey.
- Fix: a separate `IdreThemes.darkPureBlack`, built with `_buildThemeData(IdreColorSchemes.dark.copyWith(surface:
  Colors.black))`, so every derived value follows. Built once as `static final`.
- Only `surface` is blackened (user's choice): `surfaceContainer*` stay grey so cards, sheets and dialogs remain
  visible on the black page.
- `ThemeBrightness.getAppropiateThemeData` was removed: its only caller read `onSurface`, which is the same as
  `Theme.of(context).colorScheme.onSurface` (the active theme already).
- `MaterialApp` now sits in a `BlocSelector<SettingsCubit, SettingsState, (ThemeMode, bool)>`: records compare by
  value, and the builder cannot use a field that is not selected (no forgotten `buildWhen` condition).
- `SettingsState` extends `Equatable`: identical states are no longer emitted (no needless rebuilds or hydrated
  writes). `buildWhen`/selector is still needed, because Equatable lets through states that differ in other fields.

## Code changes

- `lib/theme/idre_themes.dart`: added `darkPureBlack` with doc comment; removed the `ThemeBrightness` extension.
- `lib/main.dart`: `BlocSelector` with a `(ThemeMode, bool)` record; `darkTheme` picks `dark` or `darkPureBlack`.
- `lib/features/settings/presentation/widgets/theme_segmented_button.dart`: unselected foreground uses
  `colorScheme.onSurface`; removed the `idre_themes.dart` import.
- `lib/features/settings/cubit/settings_cubit.dart`: imports `package:equatable/equatable.dart`.
- `lib/features/settings/cubit/settings_state.dart`: extends `Equatable` with `props`; `@immutable` removed
  (inherited from `Equatable`).
- `pubspec.yaml`: added `equatable: ^3.0.0` to the base packages section (`pubspec.lock` updated).

## Things learned

- `ThemeData.copyWith` never recomputes values that a builder function derived from the color scheme: build theme
  variants by calling the builder again with a different `ColorScheme`.
- Rebuilding `MaterialApp` on a theme change is safe only because `IdreRouter.router` is static: a router created
  inside `build` would reset navigation.

## Verified

- `dart format` on the 5 changed Dart files → 1 file reformatted.
- `flutter analyze` → no errors or warnings; only pre-existing `public_member_api_docs` and `cascade_invocations`
  infos.
- Hot restart of the running web app → succeeded; only the known web hot-restart assertion
  "Trying to render a disposed EngineFlutterView" appeared.
- Not verified: the black background on screen (no visual check by Claude); no tests written (not requested).

## Next steps

- Check visually that toggling pure black turns Scaffold and AppBar black, also after an app restart.
- Pre-existing: missing doc comments on `SettingsState`, `SettingsScreen` and `ThemeSegmentedButton`.
