# Deferred Work — FlashOnSale

Collected during quick-dev review (step-04). Not blocking; revisit when convenient.

## From spec-flashlight-app.md review — 2026-07-23

- [ ] **Widget/integration tests for the paywall + lifecycle.** The unit tests
  cover `TorchController` (on/off, no-torch, enable-failure, disable-throws,
  notifications), but these behaviors are currently verified only by inspection,
  not by automated tests (they need a machine with the Flutter SDK to run):
  - Attempt-off shows the paywall and the torch stays on.
  - Back button / swipe / barrier tap do not close the paywall
    (`PopScope(canPop:false)` + `barrierDismissible:false`).
  - Secret ~3s press-and-hold closes the paywall and turns the torch off.
  - Backgrounding (paused / hidden / detached) turns the torch off and
    auto-dismisses an open paywall.

- [ ] **Optional:** if `flutter analyze` on a very new SDK flags anything, or you
  later target Flutter ≥ 3.27 exclusively, the baked-alpha `Color(0x........)`
  values could be swapped for `.withValues(alpha:)`. Left as literal ARGB for
  now so the code compiles on all Flutter ≥ 3.16.
