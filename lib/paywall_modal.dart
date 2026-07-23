import 'dart:async';
import 'package:flutter/material.dart';

import 'torch_controller.dart';

/// Shows the satirical, hard-blocking paywall.
///
/// The joke: turning the flashlight OFF is a "premium feature." The dialog is
/// non-dismissible — back button, swipe, and barrier taps all do nothing.
///
/// It listens to [torch] and closes itself the moment the torch turns OFF.
/// That single exit is driven by either the secret escape (press-and-hold the
/// title ~3s → disables the torch) or the app being backgrounded. Everything
/// here is theatre: no billing, no network, no real charge.
Future<void> showPaywall(
  BuildContext context, {
  required TorchController torch,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: const Color(0xE0000000),
    builder: (_) => _PaywallDialog(torch: torch),
  );
}

class _PaywallDialog extends StatefulWidget {
  const _PaywallDialog({required this.torch});

  final TorchController torch;

  @override
  State<_PaywallDialog> createState() => _PaywallDialogState();
}

class _PaywallDialogState extends State<_PaywallDialog> {
  /// Comedic escalating weekly prices — every "decline" bumps it up.
  static const List<String> _weeklyPrices = [
    '\$4.99',
    '\$9.99',
    '\$19.99',
    '\$49.99',
  ];

  int _priceIndex = 0;
  String _status = '';
  bool _processing = false;
  bool _popped = false;
  Timer? _escapeTimer;

  String get _price => _weeklyPrices[_priceIndex.clamp(0, _weeklyPrices.length - 1)];

  @override
  void initState() {
    super.initState();
    // The one and only exit: close as soon as the torch is off.
    widget.torch.addListener(_onTorchChanged);
  }

  @override
  void dispose() {
    widget.torch.removeListener(_onTorchChanged);
    _escapeTimer?.cancel();
    super.dispose();
  }

  void _onTorchChanged() {
    if (!widget.torch.isOn) _dismiss();
  }

  /// Single, idempotent exit. An imperative pop bypasses PopScope(canPop:false).
  void _dismiss() {
    if (_popped || !mounted) return;
    _popped = true;
    Navigator.of(context).pop();
  }

  /// A fake purchase that always "fails" and nudges the price up. No money,
  /// no network, no product IDs — purely for laughs.
  Future<void> _fakePurchase(String label) async {
    if (_processing) return;
    setState(() {
      _processing = true;
      _status = 'Processing $label…';
    });
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    setState(() {
      _processing = false;
      _status = 'Payment declined 😈  Please try again.';
      if (_priceIndex < _weeklyPrices.length - 1) _priceIndex++;
    });
  }

  // --- Secret escape: press and hold the title for ~3 seconds. ---
  // A raw Listener (not a tap recognizer) is used so finger drift during the
  // long hold does NOT cancel the gesture — otherwise the only exit is flaky.
  void _startHold() {
    _escapeTimer?.cancel();
    _escapeTimer = Timer(const Duration(seconds: 3), _escape);
  }

  void _cancelHold() {
    _escapeTimer?.cancel();
    _escapeTimer = null;
  }

  // Turning the torch off notifies the controller → _onTorchChanged → _dismiss,
  // so there is exactly one code path that closes this dialog.
  void _escape() {
    _cancelHold();
    widget.torch.disable();
  }

  @override
  Widget build(BuildContext context) {
    // canPop: false turns the back button / predictive back into a no-op,
    // which is what makes this a genuine hard block.
    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: const Color(0xFF15151F),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_rounded, color: Color(0xFFFFC107), size: 44),
              const SizedBox(height: 16),
              // The secret escape lives on this title — hold ~3s.
              Listener(
                onPointerDown: (_) => _startHold(),
                onPointerUp: (_) => _cancelHold(),
                onPointerCancel: (_) => _cancelHold(),
                child: const Text(
                  'Unlock the OFF switch',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Turning your flashlight OFF is a premium feature. '
                'Subscribe or buy lifetime access to continue.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xB3FFFFFF),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              _PlanButton(
                title: 'Subscribe — $_price / week',
                subtitle: "Auto-renews. Cancel anytime (you can't).",
                filled: true,
                onTap: _processing ? null : () => _fakePurchase('subscription'),
              ),
              const SizedBox(height: 12),
              _PlanButton(
                title: 'One-time unlock — \$199.99',
                subtitle: 'Lifetime access to the OFF button.',
                filled: false,
                onTap: _processing ? null : () => _fakePurchase('one-time unlock'),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 18,
                child: Text(
                  _status,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFFF8A80), fontSize: 12.5),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'No refunds. No exit. No mercy.',
                style: TextStyle(
                  color: Color(0x40FFFFFF),
                  fontSize: 10,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanButton extends StatelessWidget {
  const _PlanButton({
    required this.title,
    required this.subtitle,
    required this.filled,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: filled ? const Color(0xFFFFC107) : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: filled
              ? BorderSide.none
              : const BorderSide(color: Color(0x40FFFFFF)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Column(
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: filled ? const Color(0xFF1A1300) : Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: filled ? const Color(0xB31A1300) : const Color(0x80FFFFFF),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
