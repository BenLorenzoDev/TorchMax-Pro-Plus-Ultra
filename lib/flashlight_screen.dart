import 'package:flutter/material.dart';

import 'paywall_modal.dart';
import 'torch_controller.dart';

/// The single screen: an elegant centered power button that drives the real
/// torch. Turning ON just works; tapping to turn OFF springs the prank.
class FlashlightScreen extends StatefulWidget {
  const FlashlightScreen({super.key});

  @override
  State<FlashlightScreen> createState() => _FlashlightScreenState();
}

class _FlashlightScreenState extends State<FlashlightScreen>
    with WidgetsBindingObserver {
  final TorchController _torch = TorchController();
  bool _paywallOpen = false;
  bool _busy = false;
  AppLifecycleState _lifecycle = AppLifecycleState.resumed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _torch.addListener(_onTorchChanged);
    _torch.checkAvailability();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _torch.removeListener(_onTorchChanged);
    _torch.dispose();
    super.dispose();
  }

  void _onTorchChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycle = state;
    // Never leave the torch cooking when we're not in the foreground. If the
    // paywall is open, it listens to the torch and dismisses itself once the
    // light goes off (its whole premise is gone).
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _torch.disable();
    }
  }

  Future<void> _onTapToggle() async {
    if (_busy) return;
    if (_torch.isAvailable == false) {
      _showNoTorch();
      return;
    }
    if (_torch.isOn) {
      // The whole joke: you cannot simply turn it off.
      _openPaywall();
      return;
    }
    _busy = true;
    try {
      final ok = await _torch.enable();
      if (!ok) {
        if (mounted) _showNoTorch();
        return;
      }
      // If we were sent to the background mid-enable, don't leave it lit.
      if (_lifecycle != AppLifecycleState.resumed) {
        await _torch.disable();
      }
    } finally {
      _busy = false;
    }
  }

  void _showNoTorch() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No flashlight on this device 🔦')),
    );
  }

  Future<void> _openPaywall() async {
    if (_paywallOpen) return;
    _paywallOpen = true;
    try {
      await showPaywall(context, torch: _torch);
    } finally {
      _paywallOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isOn = _torch.isOn;
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isOn ? 'TAP TO TURN OFF' : 'TAP TO TURN ON',
                style: const TextStyle(
                  color: Color(0x8CFFFFFF),
                  letterSpacing: 3,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 48),
              _PowerButton(isOn: isOn, onTap: _onTapToggle),
              const SizedBox(height: 64),
              const Text(
                'TorchMax Pro+ Ultra™',
                style: TextStyle(
                  color: Color(0x2EFFFFFF),
                  fontSize: 12,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PowerButton extends StatelessWidget {
  const _PowerButton({required this.isOn, required this.onTap});

  final bool isOn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isOn ? const Color(0xFFFFF3C4) : const Color(0xFF14141C),
          border: Border.all(
            color: isOn ? const Color(0xFFFFE082) : const Color(0xFF2A2A38),
            width: 2,
          ),
          boxShadow: [
            if (isOn)
              const BoxShadow(
                color: Color(0xB3FFE082),
                blurRadius: 60,
                spreadRadius: 8,
              ),
          ],
        ),
        child: Icon(
          Icons.power_settings_new_rounded,
          size: 88,
          color: isOn ? const Color(0xFF1A1A00) : const Color(0xFF6A6A7A),
        ),
      ),
    );
  }
}
