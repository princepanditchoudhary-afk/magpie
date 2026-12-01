<p align="center">
  <img src="assets/logo/logo.svg" alt="VORTX Logo" width="112" height="112" />
</p>

# VORTX — Premium Fintech Wallet App

A clean, premium iOS-styled fintech wallet app built with Flutter. Manage multiple cards, track expenses, and add new cards — all with a calm, minimal design.

---

## 📲 Download

Get the latest Android app from the [Releases page](https://github.com/princepanditchoudhary-afk/magpie/releases). Download `app-release.apk`, open it on your phone and allow installing from this source when Android asks.

---

## ✨ Features

- **Minimal Brand Identity** — Matte black (`#0A0A0A`) splash screen with custom vector `LogoMark` painter and `VORTX` wordmark.
- **Stacked Card Wallet** — Overlapping cards (teal VISA, amber Mastercard, purple VISA). Tap a background card to bring it to front.
- **Quick Actions** — Send, Request, TopUp, More with scale haptic feedback.
- **Expense Tracker** — Colour-coded expense tiles with categories, dates & amounts.
- **Add Card Sheet** — Bottom sheet with auto-formatted card number (4-4-4-4), MM/YY expiry, CVV. Button stays grey until all fields are valid, then turns purple. New card slides into the stack.
- **Seed Vault** — Keep multiple wallet seed phrases and passwords in one PIN-protected vault, stored with the Android Keystore.
- **App Lock** — 4-digit PIN with a wait time after wrong attempts, plus fingerprint unlock.
- **Dark Mode** — Full dark theme that keeps the brand colours.
- **Photos** — Set your own profile photo on the home screen and add a photo to any card.
- **iOS-style motion** — Cupertino icons, smooth entrance animations, fade page transitions and haptic feedback.

## 🎨 Design

- Splash: Matte black (`#0A0A0A`), crisp white geometry, Inter bold wordmark
- Wallet Surface: `#F2F2F7` (iOS system grey), white cards, big rounded corners (22–26 dp)
- Font: **Inter** via `google_fonts`
- Accent: `#5B3FD9` Purple, `#1F7A6B` Teal, `#C77A1F` Amber
- iOS feel: `BouncingScrollPhysics`, `HapticFeedback`, subtle shadows

---

## 🚀 How to Run

```bash
# 1. Get dependencies
flutter pub get

# 2. Generate launcher icons (optional, if icon.png generated from SVG)
rsvg-convert -w 1024 -h 1024 assets/logo/logo.svg -o assets/logo/icon.png
dart run flutter_launcher_icons

# 3. Run on a connected device or emulator
flutter run

# 4. Build release APK (Android)
flutter build apk --release

# 5. Build for iOS
flutter build ios --release
```

**Requirements:** Flutter ≥ 3.0, Dart ≥ 3.0

---

## 📁 Project Structure

```
assets/
└── logo/
    └── logo.svg               # Minimal geometric VORTX brand mark
lib/
├── main.dart                  # App entry point (title: VORTX)
├── core/
│   ├── app_colors.dart        # Brand colours & shadow constants
│   └── app_text.dart          # Inter text styles
├── screens/
│   ├── splash_screen.dart     # Matte black splash → Home navigation
│   └── home_screen.dart       # Main wallet dashboard
└── widgets/
    ├── logo_mark.dart         # CustomPainter geometric VORTX logo
    ├── card_stack.dart        # Stacked wallet card UI
    ├── quick_actions.dart     # Action buttons row
    ├── expense_tile.dart      # Individual expense row
    └── add_card_sheet.dart    # Add card bottom sheet form
```

---

## 🔒 Privacy & Security

- Your cards and transactions are stored locally on your device.
- Seed phrases, wallet passwords and your app PIN are kept in secure storage backed by the Android Keystore.
- Screenshots and screen recording are blocked inside the app, and Android backup is turned off.
- Uninstalling the app removes its data from the phone, so always keep your own written copy of your seed phrase.

---

Made with ❤️ using Flutter & Google Fonts.
