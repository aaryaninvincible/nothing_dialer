# NOTHING DIALER — Nothing-Inspired Custom Android Dialer

**Developer:** `aaryaninvincible`  
**License / Testing Version:** `v1.0.0-test`

A production-oriented Android phone dialer application combining the minimalist design language of Nothing OS with the usability of Google Phone.

Built with **Flutter**, **Clean Architecture + MVVM**, **Riverpod**, and **Android Telecom APIs**.

---

## Where to start

Build the test version and review its requested permissions before assigning the default phone role. Use a test device and confirm you can restore the previous dialer.

## 📱 AMOLED Dot-Matrix Interface Preview

<p align="center">
  <img src="screenshot.png" width="45%" alt="Nothing Dialer AMOLED Dot-Matrix UI" />
</p>

---

## 1. Key Features

### Pure AMOLED Black & Glassmorphism Design System
- **Pure AMOLED Black Palette:** Primary background `#000000`, secondary `#080808`, elevated `#101010`, with zero unnecessary colored tints.
- **Refined Glassmorphism:** Controlled backdrop blur (`BackdropFilter`), translucent dark glass panels, soft white edge highlights, and realistic depth.
- **Dot-Matrix Typography:** Authentic dotted display lettering inspired by Nothing OS alongside 12 selectable typographic categories.

### Main Navigation & Shell
- Floating frosted glass bottom navigation bar featuring 5 primary destinations:
  1. **Favourites** — Pinned contacts with quick one-tap calling.
  2. **Recents** — Grouped call history with filter pills (`All`, `Missed`, `Incoming`, `Outgoing`, `Rejected`) and swipe-to-delete.
  3. **Dialer** — Numeric keypad (0–9, *, #), phone number input, long-press backspace clear, real-time T9 contact search, and Dual-SIM selection.
  4. **Contacts** — Real device contacts sync, search, new contact creation, contact details, and per-contact styling.
  5. **More** — Studios, Call Recordings Library, Customization Dashboard, and System Settings.

### Advanced Incoming Call Studio
- **Live Interactive Preview:** Real-time preview of the incoming call screen directly inside the studio.
- **Background Customization:** Choose any photo from gallery or reset to pure AMOLED black; adjust wallpaper blur (0–20px) and darkening overlays (0–80%).
- **Caller Name Typography:** 12 font styles, size slider, weight, letter spacing, and contrast-safe text color presets.
- **Profile Avatar Styling:** Circular, squircle, or full-image layout presentation.
- **Live Test Simulation:** Trigger a simulated incoming call to test full-screen calling flows instantly.
- **Per-Contact Assignment:** Customize wallpapers and typography for specific individual contacts.

### Active Calling Window
- Live animated call duration timer (`mm:ss`).
- Dual-SIM badge and HD call indicator.
- Frosted-glass in-call control grid:
  - **Mute / Unmute** (with active glowing indicator)
  - **Keypad** (slides up interactive DTMF keypad sheet)
  - **Speakerphone** (toggles earpiece / speaker audio routing)
  - **Hold / Resume**
  - **Record Note** (creates localized voice memos for the call)
  - **Add Call**
- Call-ending trigger in Nothing call-red (`#EF4444`).

### Call Recordings & Voice Notes Library
- Dark audio player with seek bar, timestamps, and waveform display.
- Playback speed adjustment (`0.5x`, `1.0x`, `1.25x`, `1.5x`, `2.0x`).
- Quick 10-second skip forward / backward.
- Voice memo recorder with authentic Nothing Red live recording dot indicator.
- Import audio files (`.m4a`, `.mp3`, `.wav`, `.aac`, `.ogg`).
- Share recordings via Android share sheet.
- **Android Platform Transparency:** Clear documentation and in-app diagnostics explaining Android 10+ / 14+ scoped storage and hardware 2-way cellular audio recording restrictions.

### Native Android Telecom Integration
- **`NothingInCallService`:** Implements `android.telecom.InCallService` to handle incoming calls, state updates, and audio routing.
- **`CallManager`:** Dispatches call lifecycle events (`RINGING`, `DIALING`, `ACTIVE`, `HOLDING`, `DISCONNECTED`) to Flutter via `EventChannel`.
- **Default Dialer Role:** Prompts Android `RoleManager.ROLE_DIALER` / `TelecomManager.ACTION_CHANGE_DEFAULT_DIALER`.
- **Dual-SIM Support:** Queries `SubscriptionManager.activeSubscriptionInfoList`.

---

## 2. Architecture & Directory Structure

```
nothing_dialer/
├── android/
│   └── app/src/main/
│       ├── AndroidManifest.xml          # Dialer permissions, intent-filters, InCallService
│       └── kotlin/com/nothing/dialer/nothing_dialer/
│           ├── MainActivity.kt          # MethodChannel & EventChannel implementation
│           └── telecom/
│               ├── CallManager.kt       # Telecom Call controller
│               └── NothingInCallService.kt # Android InCallService
├── lib/
│   ├── core/
│   │   ├── platform/                    # TelecomBridge, CallStateModel
│   │   ├── providers/                   # Riverpod global dependency injection
│   │   ├── router/                      # GoRouter navigation & ShellRoute
│   │   ├── theme/                       # NothingColors, NothingTypography, NothingTheme
│   │   ├── utils/                       # T9Search, PhoneFormatter
│   │   └── widgets/                     # GlassContainer, GlassButton, DotMatrixText, FrostedNavBar
│   ├── data/
│   │   ├── local/                       # AppDatabase (SQLite)
│   │   ├── models/                      # ContactModel, CallLogModel, CallRecordModel, CustomizationModel
│   │   └── repositories/                # ContactsRepository, CallLogRepository, RecordingsRepository
│   ├── features/
│   │   ├── call_screen/                 # IncomingCallScreen, ActiveCallScreen
│   │   ├── contacts/                    # ContactsScreen, ContactDetailScreen
│   │   ├── customization/               # CustomizationDashboardScreen
│   │   ├── dialer/                      # DialerScreen, KeypadButton
│   │   ├── favourites/                  # FavouritesScreen
│   │   ├── more/                        # MoreScreen
│   │   ├── recents/                     # RecentsScreen
│   │   ├── recordings/                  # RecordingsScreen
│   │   ├── settings/                    # SettingsScreen
│   │   └── studio/                      # IncomingCallStudioScreen, FontStudioScreen
│   └── main.dart
└── test/
    └── widget_test.dart                 # Automated test suite
```

---

## 3. Getting Started

### Prerequisites
- Flutter SDK (3.47+ recommended)
- Android SDK (API 26+ / Android 8.0 Oreo minimum)

### Running the App
```bash
cd nothing_dialer
flutter pub get
flutter run
```

### Running Tests
```bash
flutter test
```
All unit tests and widget initialization tests run and pass cleanly.

---

## 4. Default Dialer Setup on Android

1. Open **Nothing Dialer**.
2. Navigate to **More** -> **Default Dialer & Permissions**.
3. Tap **SET AS DEFAULT DIALER**.
4. Confirm the system prompt granting Nothing Dialer the default phone role.
