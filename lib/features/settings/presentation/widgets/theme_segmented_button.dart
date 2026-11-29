import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idre/features/settings/cubit/settings_cubit.dart';
import 'package:material_ui/material_ui.dart';

class ThemeSegmentedButton extends StatelessWidget {
  const new({
    super.key,
  });

  ButtonStyle _buttonStyle({
    required bool buttonMatchCurrentThemeMode,
    required ColorScheme colorScheme,
    Color? selectedForeground,
  }) => ButtonStyle(
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
    ),
    backgroundColor: WidgetStatePropertyAll(
      buttonMatchCurrentThemeMode ? colorScheme.secondaryContainer : Colors.transparent,
    ),
    foregroundColor: WidgetStatePropertyAll(
      buttonMatchCurrentThemeMode ? (selectedForeground ?? colorScheme.onSurface) : colorScheme.onSurface,
    ),
    overlayColor: WidgetStatePropertyAll(colorScheme.primary.withAlpha(16)),
  );

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return BlocSelector<SettingsCubit, SettingsState, (ThemeMode, bool)>(
      selector: (state) => (state.themeMode, state.isPureBlack),
      builder: (context, themeSettings) {
        final (ThemeMode stateThemeMode, bool stateIsPureBlack) = themeSettings;
        // The brightness the app is switching to, read from the cubit state. Theme.brightnessOf would return the
        // brightness of the theme being animated, which flips only halfway through the theme animation.
        final bool isDarkTarget = switch (stateThemeMode) {
          .light => false,
          .dark => true,
          .system => MediaQuery.platformBrightnessOf(context) == .dark,
        };

        return Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            border: Border.all(
              color: colorScheme.primary,
              width: 1.5,
            ),
            borderRadius: const BorderRadius.all(Radius.circular(22.5)),
          ),
          child: Row(
            mainAxisSize: .min,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 80, minHeight: 40),
                child: IconButton(
                  onPressed: () => context.read<SettingsCubit>().updateThemeMode(themeMode: .system),
                  icon: const Icon(Icons.app_settings_alt_outlined),
                  style: _buttonStyle(
                    buttonMatchCurrentThemeMode: stateThemeMode.isSystem,
                    colorScheme: colorScheme,
                    selectedForeground: isDarkTarget ? null : Colors.orangeAccent,
                  ),
                ),
              ),
              const SizedBox(
                width: 6,
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 80, minHeight: 40),
                child: IconButton(
                  onPressed: () => context.read<SettingsCubit>().updateThemeMode(themeMode: .light),
                  icon: const Icon(Icons.wb_sunny_outlined),
                  style: _buttonStyle(
                    buttonMatchCurrentThemeMode: stateThemeMode.isLight,
                    colorScheme: colorScheme,
                    selectedForeground: Colors.orangeAccent,
                  ),
                ),
              ),
              const SizedBox(
                width: 6,
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 80, minHeight: 40),
                child: IconButton(
                  onPressed: () => context.read<SettingsCubit>().updateThemeMode(themeMode: .dark),
                  icon: Transform.rotate(
                    angle: -0.6,
                    child: const Icon(Icons.nightlight_outlined),
                  ),
                  style: _buttonStyle(
                    buttonMatchCurrentThemeMode: stateThemeMode.isDark,
                    colorScheme: colorScheme,
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: Durations.medium3,
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => SizeTransition(
                  sizeFactor: animation,
                  axis: .horizontal,
                  alignment: .topStart,
                  child: FadeTransition(
                    opacity: animation,
                    child: AnimatedBuilder(
                      animation: animation,
                      builder: (context, child) => IgnorePointer(
                        ignoring: !animation.isForwardOrCompleted,
                        child: child,
                      ),
                      child: child,
                    ),
                  ),
                ),
                child: isDarkTarget
                    ? IntrinsicHeight(
                        child: Row(
                          mainAxisSize: .min,
                          children: [
                            VerticalDivider(
                              color: colorScheme.primary,
                            ),
                            ConstrainedBox(
                              constraints: const BoxConstraints(minWidth: 80, minHeight: 40),
                              child: IconButton(
                                onPressed: () => context.read<SettingsCubit>().updateIsPureBlack(
                                  isPureBlack: !stateIsPureBlack,
                                ),
                                icon: const Icon(Icons.shield_moon_outlined),
                                style: _buttonStyle(
                                  buttonMatchCurrentThemeMode: stateIsPureBlack,
                                  colorScheme: colorScheme,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      },
    );
  }
}
