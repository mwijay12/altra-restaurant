# Altra Studio — Flutter admin demo

A standalone Flutter implementation of Altra’s premium restaurant operations dashboard. It lives beside the existing Next.js site; it does not replace or alter the web app. It includes a glass-style email demo sign-in and an admin dashboard with sample TZS data. The sign-in is client-side only—not production authentication—and no restaurant API is connected.

### Demo credentials

- **Email:** `manager@altra.co.tz`
- **Password:** `Altra2026!`

These hard-coded demo credentials are intentionally visible in the app and are not a security boundary.

## Build in five phases

1. **Brand foundation** — warm Altra cream, charcoal and orange palette; compact type hierarchy; reusable surface and status treatments.
2. **First impression** — animated dark splash, soft light blooms and a glass-style email demo sign-in before the workspace; Google sign-in is intentionally deferred.
3. **Operations command centre** — responsive overview, revenue metrics, hand-painted chart, service pulse, recent orders and richer TZS performance reports with copyable CSV.
4. **Restaurant workspaces** — working Overview, Orders, Menu, Customers, Reports and Dispatch navigation; dashboard date-range controls; order filters and status updates; menu add/edit/remove; a real OpenStreetMap basemap with sample-only dispatch pins; global quick-search across sample dishes, guests, orders and zones; notifications and restaurant settings.
5. **Finish & adapt** — generated local food campaign artwork, subtle grain overlay, low-noise motion, adaptive desktop/mobile layouts and device-local demo preferences.

## Run it

Flutter is not installed in the current coding environment, so the Android build cannot be run locally here. A GitHub Actions workflow at `../.github/workflows/flutter-android.yml` now generates the Android runner, resolves packages, generates the launcher icon, runs `flutter analyze` and `flutter test`, builds a release APK, and uploads it as the `altra-studio-demo-apk` workflow artifact. It runs for Flutter-app changes on pushes and pull requests, and can also be started manually from GitHub Actions. Download the generated `altra-studio-demo-apk` artifact from the completed workflow run.

To build locally with Flutter, Android Studio/SDK and Java 17 installed:

```bash
cd flutter_app
flutter create --platforms=android --org tz.co.altra --project-name altra_admin --no-pub .
flutter pub get
dart run flutter_launcher_icons
flutter analyze
flutter test
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. A store-ready release still needs your own Android signing configuration; the demo credentials and local preferences are not production security. Runtime packages include `url_launcher` for the main-site link, `shared_preferences` for local demo settings/menu/order state, `pdf` for sample receipts, and `printing` for the device share/print sheet. Every sample order has a PDF receipt action; these explicitly say sample/demo and are not tax invoices or real financial records. The bundled Altra bowl-and-steam mark is configured as the Android adaptive launcher icon. The food photo is bundled locally. Dispatch uses the native Flutter `flutter_map` widget with OpenStreetMap tiles and visible attribution—no Leaflet JavaScript, Google Maps key, or fabricated street basemap. Map gestures and neighbourhoods use real map geography; order/rider pins remain clearly labelled illustrative sample positions, not live GPS or navigation. Internet access is needed to load the basemap. The report action copies sample CSV to the clipboard.

## Project map

```text
lib/
  main.dart
  app.dart
  data/demo_store.dart
  theme/app_theme.dart
  screens/splash_screen.dart
  screens/login_screen.dart
  screens/dashboard_screen.dart
  widgets/dashboard_panels.dart
  widgets/dispatch_map.dart
assets/images/altra-food-feature.jpg
```

The sample values are illustrative. Order-status changes, added dishes and settings preferences are saved on this device only; they are not synced to a server. The email demo sign-in is not persisted and is not production authentication. Connect a secure admin auth/API and real restaurant data before production use.
