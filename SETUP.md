# FlashOnSale — Setup & Run

A satirical Flutter flashlight **prank** app: turning the light *off* springs a fake,
un-closable "pay or subscribe" paywall. It's a parody of predatory freemium apps —
**no real payments, billing, or network calls exist anywhere in the code.**

## What's already in this repo

```
pubspec.yaml                     # deps (torch_light)
analysis_options.yaml            # lints
lib/main.dart                    # app shell + dark theme
lib/torch_controller.dart        # real torch on/off (torch_light) + state
lib/flashlight_screen.dart       # centered power button + prank trigger
lib/paywall_modal.dart           # the fake hard-block paywall + secret escape
test/torch_controller_test.dart  # unit tests (run without a device)
```

The Dart code is complete. What's **not** here yet is the generated Android/iOS
project scaffolding (the `android/`, `ios/`, etc. folders) — that needs the Flutter
SDK, which produces those folders on your machine.

## One-time scaffold

You need Flutter installed: <https://docs.flutter.dev/get-started/install>

> ⚠️ Recommended first: `git init && git add -A && git commit -m "prank app source"`
> so you can restore these files if `flutter create` overwrites any of them.

From the project root (`C:\dev\BenDev\FlashOnSale`):

```bash
# Generate the android/ + ios/ platform folders around the existing code.
flutter create --project-name flashonsale --org com.example .

# If flutter create replaced lib/main.dart or pubspec.yaml with its sample app,
# restore ours:  git checkout -- lib/ pubspec.yaml analysis_options.yaml

flutter pub get
```

## Run it

```bash
flutter devices          # confirm a REAL phone is connected
flutter run              # emulators usually can't drive the torch — use a real device
```

## Verify (matches the spec)

```bash
flutter analyze          # expected: no errors
flutter test             # expected: torch_controller tests pass
```

Manual check on a physical phone:

- Tap the button → the real flashlight turns **on**.
- Tap again → the flashlight stays on and the **paywall blocks** the screen.
- Back button / swipe → nothing closes it.
- Subscribe / one-time buttons → fake "processing → declined", price climbs. Never charges.
- **Secret escape:** press-and-hold the "Unlock the OFF switch" title for ~3 seconds
  → paywall closes **and** the torch turns off. (This is how you end the prank.)

## Permissions

The `torch_light` plugin drives the torch via the camera hardware manager and
**requires no special permissions** on Android or iOS — there is nothing to add to
`AndroidManifest.xml` or `Info.plist` for the torch to work.

## Reminder

This is a joke/satire app. Keep the paywall obviously fake — don't wire in
RevenueCat, `in_app_purchase`, or any real billing. If you ever want a *real*
monetization model later, the honest pattern is: keep the core flashlight free and
paywall genuine premium features (strobe, SOS, screen light, color modes).
