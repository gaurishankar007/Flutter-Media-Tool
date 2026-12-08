import 'package:injectable/injectable.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Keeps the screen from turning off (and the device from sleeping) while
/// jobs run. On iOS a locked screen would stop them after about 30 s.
@lazySingleton
final class ScreenAwakeService {
  Future<void> keepAwake({required bool awake}) => WakelockPlus.toggle(enable: awake);
}
