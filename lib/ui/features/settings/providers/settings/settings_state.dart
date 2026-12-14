part of 'settings_notifier.dart';

final class const SettingsState({
  required final AppSettings settings,

  /// iOS / macOS: iPhone-compatible is on by default and the preview shows its full switch.
  final bool iphoneByDefault = true,
  super.status,
  super.message,
}) extends BaseState {
  SettingsState copyWith({AppSettings? settings, StateStatus? status, StateMessage? message}) => SettingsState(
    settings: settings ?? this.settings,
    iphoneByDefault: iphoneByDefault,
    status: status ?? this.status,
    message: message,
  );

  @override
  List<Object?> get props => [settings, iphoneByDefault, ...super.props];
}
