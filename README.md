# D.P Sharma & Co. (formely Enalisis)

A read-only trading monitor for **Delta Exchange India (production/mainnet)**.
Connects directly from your phone to `api.india.delta.exchange` using a
request-signed, read-only API key — wallet balance, open positions, trade
logs and full trade history, plus a detailed analytics dashboard (PnL,
per-day/per-week PnL, win rate, avg win/loss, avg holding time, equity
curve) computed on-device.

EnaLisis is a wholly owned subsidiary of D.P. Sharma & Co. (formerly
EnaLisis Co.) — *Trust, Transparency and Growth.*

> **This app never places, edits, or cancels orders.** It only ever issues
> `GET` requests. Create an API key with **Read Data** permission only.

---

## 1. What this app does

| Screen | Data source | What it shows |
|---|---|---|
| **Dashboard** (landing screen) | derived, see below | Total/realized/unrealized PnL, today's PnL, this week's PnL, win rate, avg win/loss per trade, avg holding time, profit factor, best/worst trade, equity curve, daily & weekly PnL bars, win/loss ratio |
| **Positions** | `GET /v2/positions/margined` | Every open position: side, size, entry, mark, liquidation price, margin, unrealized & realized PnL |
| **Trade Logs** | `GET /v2/fills`, `GET /v2/orders/history` | Raw execution-level fills and order-level history |
| **History** | derived from fills | Matched, closed round-trip trades (entry, exit, size, PnL, holding time) |
| **Wallet** | `GET /v2/wallet/balances` | Per-asset balance, available balance, order/position margin, unrealized PnL |

### How the dashboard gets so detailed from so few API calls

Delta's `/v2/fills` endpoint costs 10 rate-limit units per call — the
heaviest read in the API. Rather than calling additional endpoints per
trade, the app fetches fills **once** per session (paginated, capped at
2,000 most recent fills) and runs a client-side **FIFO trade-matching
engine** (`lib/core/analytics/fifo_pnl_engine.dart`) that turns the raw
execution stream into matched, realized closed trades — handling partial
closes and direction flips. Every dashboard statistic (win rate, avg
win/loss, holding time, equity curve, daily/weekly PnL) is then pure
arithmetic over that derived list (`lib/core/analytics/dashboard_metrics.dart`).

Total network calls for a full dashboard refresh: **4** —
`/v2/products` (public, cached for the session), `/v2/wallet/balances`,
`/v2/positions/margined`, and `/v2/fills` (1–10 paginated calls depending
on trade volume).

---

## 2. IP whitelisting — read this first

Delta Exchange validates the **public IP** your request arrives from
against the whitelist configured on your API key — **not** your phone's
local Wi-Fi/carrier IP. Opening **Settings → API & Security** in the app
shows you the exact public IPv4 (and IPv6, if your carrier assigns one)
your phone is currently using, with a copy button.

Steps:
1. Log in to Delta Exchange India (app.india.delta.exchange) on a browser.
2. Go to **Account → API Management** and create a new API key with
   **Read Data** permission only (no trading, no withdrawal).
3. Open the app's onboarding/Settings screen, copy the IP(s) shown, and
   add them to that key's IP whitelist.
4. Paste the API key and secret into the app and tap **Save & Connect** —
   it test-calls `/v2/wallet/balances` before saving, so a typo or a
   missing whitelist entry is caught immediately with a clear error.

If you're on mobile data, your carrier may rotate your public IP
periodically (CGNAT) — if the app suddenly reports
`ip_not_whitelisted_for_api_key`, reopen Settings, check whether the IP
changed, and re-whitelist it. Whitelisting your home/office Wi-Fi's IP is
more stable if you mainly check the app from there.

Credentials are stored only on-device, in Android's encrypted-keystore-backed
secure storage — never sent anywhere except directly to Delta, signed
per-request.

---

## 3. Push to your own GitHub repo

```bash
git init
git add .
git commit -m "Initial commit: EnaLisis Monitor"
git branch -M main
git remote add origin https://github.com/TeamEnalisis/enalisis-monitor.git
git push -u origin main
```

The workflow at `.github/workflows/build-apk.yml` runs automatically on
every push to `main` (and can be triggered manually from the **Actions**
tab via "Run workflow"). It:

1. Installs Flutter (stable channel) and Java 17.
2. Runs `flutter pub get`.
3. Runs `flutter create --platforms=android .` to scaffold a fresh
   `android/` folder (not committed — see "Why `android/` isn't in the
   repo" below) using the org `com.enalisis`, so the app ID is
   `com.enalisis.enalisis_monitor`.
4. Applies EnaLisis branding (`scripts/customize_android.sh` — app label,
   INTERNET permission check).
5. Generates launcher icons from `assets/icon/icon.png` via
   `flutter_launcher_icons`.
6. Builds `flutter build apk --release --split-per-abi`.
7. Uploads the resulting APKs as a workflow artifact named
   **enalisis-monitor-apk**.

Download the artifact from the finished workflow run, unzip it, and
install `app-arm64-v8a-release.apk` on a modern phone (use
`app-armeabi-v7a-release.apk` for older 32-bit devices). You'll need to
allow "Install unknown apps" for whichever app you use to open the file
(Files, Chrome, etc.), since this isn't a Play Store build.

### Why `android/` isn't committed to the repo

Hand-maintaining a Flutter project's native Android scaffolding (Gradle
wrapper jar, AGP/Kotlin versions, `build.gradle`) tends to drift out of
sync with whatever Flutter SDK version you build with later, causing
version-mismatch build failures months down the line. Letting
`flutter create` regenerate it fresh in CI — and locally, see below —
guarantees it always matches the Flutter SDK actually being used.

---

## 4. Run / build locally instead of via CI

```bash
flutter --version   # make sure a recent stable Flutter SDK is installed
flutter pub get
flutter create --platforms=android --org com.enalisis --project-name enalisis_monitor .
bash scripts/customize_android.sh
flutter pub get
dart run flutter_launcher_icons

# Run directly on a connected/USB-debugging phone or emulator:
flutter run --release

# Or just build the APK:
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk
```

---

## 5. Project structure

```
lib/
  core/
    network/        Delta HMAC-SHA256 signed REST client
    storage/         Secure credential storage + public-IP lookup
    models/          Wallet/Position/Fill/Order/Product DTOs
    analytics/        FIFO trade-matching engine + dashboard metrics calculator
    theme/            Brand colors & typography (matched to the D.P. Sharma logo)
    utils/           Formatters
  providers/          Riverpod providers wiring API + analytics together
  features/
    splash/           Animated logo splash
    onboarding/        API key setup / Settings ("API & Security")
    shell/             Bottom pill nav + tab shell
    dashboard/         Main analytics landing screen
    positions/         Open positions
    logs/              Raw fills & order history
    history/           Matched closed trades
    wallet/            Per-asset balances
  widgets/             Shared logo, loading, error widgets
```

---

## 6. Before you rely on the numbers — please read `API_NOTES.md`

The exact JSON field names for `/v2/positions/margined`, `/v2/fills` and
`/v2/wallet/balances` were built from Delta's published API docs and
their reference client, with defensive fallback parsing everywhere. If
your live account's response uses a slightly different field name for
anything, `API_NOTES.md` explains exactly where to look and which single
file to edit — the parsing is isolated to `lib/core/models/*.dart`, so a
mismatched field never requires touching business logic or UI.
