part of 'settings_cubit.dart';

final class SettingsState extends Equatable {
  const new({this.isSplashScreenEnabled = true, this.themeMode = ThemeMode.system, this.isPureBlack = false});

  factory fromJson(Map<String, dynamic> json) {
    return SettingsState(
      isSplashScreenEnabled: json['isSplashScreenEnabled'] as bool? ?? true,
      themeMode: ThemeMode.values.firstWhere(
        (themeMode) => themeMode.name == json['themeMode'] as String?,
        orElse: () => ThemeMode.system,
      ),
      isPureBlack: json['isPureBlack'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isSplashScreenEnabled': isSplashScreenEnabled,
      'themeMode': themeMode.name,
      'isPureBlack': isPureBlack,
    };
  }

  final bool isSplashScreenEnabled;
  final ThemeMode themeMode;
  final bool isPureBlack;

  /// Every field must be listed here: a missing one makes two different states look equal, and the cubit would
  /// silently drop the new one.
  @override
  List<Object> get props => [isSplashScreenEnabled, themeMode, isPureBlack];

  SettingsState copyWith({bool? isSplashScreenEnabled, ThemeMode? themeMode, bool? isPureBlack}) {
    return SettingsState(
      isSplashScreenEnabled: isSplashScreenEnabled ?? this.isSplashScreenEnabled,
      themeMode: themeMode ?? this.themeMode,
      isPureBlack: isPureBlack ?? this.isPureBlack,
    );
  }
}
