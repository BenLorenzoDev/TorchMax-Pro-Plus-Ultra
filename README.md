# TorchMax Pro+ Ultra 🔦

> A **satirical** flashlight app that holds your torch hostage behind a fake paywall.

Turn the flashlight **on** → it works. Try to turn it **off** → an un-closable
"pay or subscribe" wall demands money, with prices that escalate every time you're
"declined". It's a parody of predatory freemium / dark-pattern apps.

**It's a joke.** The paywall is 100% theatre — no billing, no network, no payment
SDK. Nothing is ever charged. The only way out is a secret gesture (below).

Built with Flutter · verified on a real Android device.

## The prank, in pictures

| On tap | Torch on | The paywall |
|---|---|---|
| ![idle](docs/demo/01-idle-off.png) | ![on](docs/demo/02-torch-on.png) | ![paywall](docs/demo/03-paywall-4-99.png) |

Every "purchase" fake-processes, then **declines 😈** and bumps the price:
**$4.99 → $9.99 → $49.99**.

More shots + the full flow: [`docs/demo/DEMO.md`](docs/demo/DEMO.md).

## How it works

- **Real torch** via the [`torch_light`](https://pub.dev/packages/torch_light) plugin.
- **Hard-block paywall** — `showDialog(barrierDismissible: false)` wrapped in
  `PopScope(canPop: false)`, so back / swipe / outside-tap do nothing.
- **Escalating fake purchase** — pure UI state; no real transaction anywhere.
- **Secret escape** — press-and-hold the **"Unlock the OFF switch"** title for ~3
  seconds → the paywall closes and the torch turns off. (Also auto-off when the
  app is backgrounded, so it can never cook your battery.)

Source of note:
- [`lib/flashlight_screen.dart`](lib/flashlight_screen.dart) — the interaction
- [`lib/paywall_modal.dart`](lib/paywall_modal.dart) — the hard-block gag + secret escape
- [`lib/torch_controller.dart`](lib/torch_controller.dart) — torch state (unit-tested)

## Run it

Full instructions in [`SETUP.md`](SETUP.md). Quick version (needs the Flutter SDK
and a **real Android device** — emulators can't drive the torch):

```bash
flutter pub get
flutter run          # on a connected phone
```

Checks: `flutter analyze` (clean) · `flutter test` (7/7 passing).

## Disclaimer

This is satire / a prank for fun. It does not process payments and is not intended
for the app stores. Don't use it to actually extract money from anyone.

---

<sub>Planned, built, adversarially reviewed, and hardened via the `bmad-quick-dev`
workflow — see [`docs/spec-flashlight-app.md`](docs/spec-flashlight-app.md) for the
full spec and review trail.</sub>
