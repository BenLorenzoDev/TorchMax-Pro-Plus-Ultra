import 'package:flutter_test/flutter_test.dart';
import 'package:flashonsale/torch_controller.dart';

/// A fake torch backend so we can test state logic without real hardware.
class _FakeBackend implements TorchBackend {
  _FakeBackend({
    this.available = true,
    this.failEnable = false,
    this.failDisable = false,
  });

  final bool available;
  final bool failEnable;
  final bool failDisable;
  bool enabled = false;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> enable() async {
    if (failEnable) throw Exception('no torch');
    enabled = true;
  }

  @override
  Future<void> disable() async {
    if (failDisable) throw Exception('cannot disable');
    enabled = false;
  }
}

void main() {
  group('TorchController', () {
    test('starts in the OFF state', () {
      final controller = TorchController(backend: _FakeBackend());
      expect(controller.isOn, isFalse);
    });

    test('enable() turns the torch on', () async {
      final backend = _FakeBackend();
      final controller = TorchController(backend: backend);

      final ok = await controller.enable();

      expect(ok, isTrue);
      expect(controller.isOn, isTrue);
      expect(backend.enabled, isTrue);
    });

    test('disable() turns the torch off', () async {
      final backend = _FakeBackend();
      final controller = TorchController(backend: backend);
      await controller.enable();

      await controller.disable();

      expect(controller.isOn, isFalse);
      expect(backend.enabled, isFalse);
    });

    test('checkAvailability() reports a device without a torch', () async {
      final controller = TorchController(backend: _FakeBackend(available: false));

      final available = await controller.checkAvailability();

      expect(available, isFalse);
      expect(controller.isAvailable, isFalse);
    });

    test('enable() failure keeps the torch off and returns false', () async {
      final controller = TorchController(backend: _FakeBackend(failEnable: true));

      final ok = await controller.enable();

      expect(ok, isFalse);
      expect(controller.isOn, isFalse);
    });

    test('disable() still ends OFF even if the hardware throws', () async {
      final controller = TorchController(backend: _FakeBackend(failDisable: true));
      await controller.enable();

      // Must not throw, and must leave the UI state OFF so the user is never
      // stuck "on".
      await controller.disable();

      expect(controller.isOn, isFalse);
    });

    test('notifies listeners on state changes', () async {
      final controller = TorchController(backend: _FakeBackend());
      var notifications = 0;
      controller.addListener(() => notifications++);

      await controller.enable();
      await controller.disable();

      expect(notifications, greaterThanOrEqualTo(2));
    });
  });
}
