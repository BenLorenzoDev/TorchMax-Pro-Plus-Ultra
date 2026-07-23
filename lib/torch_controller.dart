import 'package:flutter/foundation.dart';
import 'package:torch_light/torch_light.dart';

/// A thin seam over the real torch hardware so it can be faked in tests.
///
/// Production code uses [TorchLightBackend]; unit tests inject a fake.
abstract class TorchBackend {
  Future<bool> isAvailable();
  Future<void> enable();
  Future<void> disable();
}

/// Default backend, backed by the `torch_light` plugin (real device torch).
class TorchLightBackend implements TorchBackend {
  const TorchLightBackend();

  @override
  Future<bool> isAvailable() => TorchLight.isTorchAvailable();

  @override
  Future<void> enable() => TorchLight.enableTorch();

  @override
  Future<void> disable() => TorchLight.disableTorch();
}

/// Single source of truth for the torch's on/off state.
///
/// The UI listens to this ([ChangeNotifier]) and never touches the plugin
/// directly. Every method keeps [isOn] consistent even if the hardware call
/// throws, so the app can always reflect a sane state — and never leaves the
/// user stuck "on".
class TorchController extends ChangeNotifier {
  TorchController({TorchBackend backend = const TorchLightBackend()})
      : _backend = backend;

  final TorchBackend _backend;

  bool _isOn = false;
  bool get isOn => _isOn;

  /// Whether this device has a torch. Null until [checkAvailability] runs.
  bool? _isAvailable;
  bool? get isAvailable => _isAvailable;

  bool _disposed = false;

  /// Guarded notify: an async hardware call can resolve after the owning
  /// widget is gone, so never notify a disposed notifier.
  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  /// Detects whether the device exposes a torch. Safe to call repeatedly.
  Future<bool> checkAvailability() async {
    try {
      _isAvailable = await _backend.isAvailable();
    } catch (_) {
      // Catch everything (not just Exception): treat any failure as "no torch".
      _isAvailable = false;
    }
    _safeNotify();
    return _isAvailable ?? false;
  }

  /// Turns the real torch ON. Returns true on success, false if it failed
  /// (e.g. the device has no torch).
  Future<bool> enable() async {
    try {
      await _backend.enable();
      _isOn = true;
      _safeNotify();
      return true;
    } catch (_) {
      _isOn = false;
      _safeNotify();
      return false;
    }
  }

  /// Turns the real torch OFF. Always ends in the OFF state, even if the
  /// hardware call throws — we never want to leave the user stuck "on".
  Future<void> disable() async {
    try {
      await _backend.disable();
    } catch (_) {
      // Best-effort: we still report OFF below.
    }
    _isOn = false;
    _safeNotify();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
