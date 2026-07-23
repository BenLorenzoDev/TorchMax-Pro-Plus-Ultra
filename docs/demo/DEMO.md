# FlashOnSale — On-Device Demo (Evidence)

Satirical flashlight **prank** app, verified running on real hardware.

- **Device:** Huawei YAL-L21 · Android 10 (API 29) · android-arm64
- **Build:** Flutter 3.44.7 (stable) · debug APK · installed via ADB
- **Date:** 2026-07-23
- **Result:** ✅ real torch control + hard-block fake paywall + escalating price gag, all working. No real billing anywhere.

> Reminder: this is a **joke / satire** app. The paywall is 100% theatre — no billing, no network, no payment SDK. The only way to close it is the secret 3-second press-and-hold on the "Unlock the OFF switch" title (which turns the torch off).

## The flow

### 1. Idle — torch off
"TAP TO TURN ON", dim power button.

![Idle, torch off](01-idle-off.png)

### 2. Torch ON (real flashlight lit)
Tap → the phone's real flash turns on; button glows; label flips to "TAP TO TURN OFF".

![Torch on](02-torch-on.png)

### 3. The hard-block paywall
Tap to turn off → 🔒 **"Unlock the OFF switch"** slams up. Torch stays on. Back button does nothing. Subscribe $4.99/wk or one-time $199.99. *"No refunds. No exit. No mercy."*

![Paywall $4.99](03-paywall-4-99.png)

### 4–6. The escalation gag
Every "purchase" fake-processes, then **declines 😈** and bumps the price: **$4.99 → $9.99 → $49.99**, for both Subscribe and One-time. Nothing is ever charged.

![Declined, $9.99](04-declined-9-99.png)

![Processing subscription](05-processing-subscription.png)

![Declined, $49.99](06-declined-49-99.png)

![Processing one-time unlock](07-processing-one-time.png)

### Ending the prank
Press-and-hold **"Unlock the OFF switch"** for ~3 seconds → paywall closes and the torch turns off.

## How this was built

Planned → implemented → adversarially reviewed (3 subagents) → hardened → verified:
- `flutter analyze` → no issues · `flutter test` → 7/7 passing
- See [`../spec-flashlight-app.md`](../spec-flashlight-app.md) for the full spec + Suggested Review Order.
- See [`../../SETUP.md`](../../SETUP.md) to build/run it yourself.
