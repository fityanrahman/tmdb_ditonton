# Ditonton — Flutter Expert Project

[![Codemagic build status](https://api.codemagic.io/apps/6b2fde92542dcb5162db67e2/6b2fde92542dcb5162db67e1/status_badge.svg)](https://codemagic.io/app/6b2fde92542dcb5162db67e2/6b2fde92542dcb5162db67e1/latest_build)

<!-- [![Codemagic Android build status](https://api.codemagic.io/apps/6b2fde92542dcb5162db67e2/android-release/status_badge.svg)](https://codemagic.io/app/6b2fde92542dcb5162db67e2/android-release/latest_build)
[![Codemagic iOS build status](https://api.codemagic.io/apps/6b2fde92542dcb5162db67e2/ios-release/status_badge.svg)](https://codemagic.io/app/6b2fde92542dcb5162db67e2/ios-release/latest_build) -->

A modular Flutter application for browsing movies and TV series, built as a Dicoding Flutter Expert submission project.

## Features

- Movies: now playing, popular, and top rated lists.
- TV series: airing today, popular, and top rated lists.
- Search movies and TV series by title.
- Detail pages with recommendations, genres, runtime, and TV seasons.
- Offline watchlist backed by SQLite.
- Firebase Analytics screen tracking and Crashlytics error reporting.

## Network security

TMDB API requests use SSL certificate pinning via `createPinnedHttpClient` in `packages/core/lib/network/pinned_http_client.dart`. The pinned certificate is `certificates/themoviedb_org.pem`, loaded at startup from Flutter assets and injected into the root `http.Client`.

- The certificate is a leaf certificate for `*.themoviedb.org` valid until May 2027; replace the asset before certificate expiry or rotation.
- Image requests to `image.tmdb.org` use `CachedNetworkImage` and are not covered by this API certificate pin.

## Architecture

The project is split into independent Dart/Flutter packages:

| Package | Name | Responsibility |
| --- | --- | --- |
| Root app | `ditonton` | Entry point, DI wiring, routes, shared shell pages (`HomePage`, `SearchPage`, `WatchlistPage`, `AboutPage`), Firebase initialization |
| `packages/core` | `ditonton_core` | Shared constants, exceptions, failure types, entities/models, database helper, shared widgets, analytics/crashlytics interfaces, TMDB config |
| `packages/movie` | `ditonton_movie` | Movie data, domain, presentation, blocs/cubits |
| `packages/tv_series` | `ditonton_tv_series` | TV series data, domain, presentation, blocs/cubits |
| `packages/analytics` | `ditonton_analytics` | Firebase Analytics and Crashlytics implementations |

Dependency direction:

```
main → core, movie, tv_series, analytics
movie → core
tv_series → core
analytics → core
```

`movie` and `tv_series` never import each other. Firebase SDK dependencies live only in `packages/analytics` and the root app's Firebase initialization.

### State management

- `flutter_bloc` is used throughout:
  - **Blocs** for `MovieDetail`, `MovieSearch`, `TvSeriesDetail`, and `TvSeriesSearch`.
  - **Cubits** for fetch-and-display screens: home lists, popular, top rated, and watchlist (movie and TV).
- Dependency injection uses `get_it`, registered per module and composed in the root `lib/injection.dart`.
- Widget/page tests use `bloc_test` and Mockito.

## Getting started

### Prerequisites

- Flutter SDK (FVM is configured via `.fvmrc` with Flutter `stable`).
- Android SDK for Android builds; Xcode + CocoaPods for iOS builds on macOS.
- `lcov` (optional, for HTML coverage reports).

### 1. Install dependencies

```bash
fvm flutter pub get
```

If you do not use FVM, replace `fvm flutter` with `flutter`.

### 2. Configure TMDB API key

The app requires a TMDB API key at runtime. Do not hardcode API keys in source files or commit them to the repository.

Copy the example config:

```bash
cp config/tmdb.example.json config/tmdb.json
```

Then fill in your key:

```json
{
  "TMDB_API_KEY": "your_tmdb_api_key_here"
}
```

`config/tmdb.json` is ignored by Git. At startup, `lib/injection.dart` validates that `TMDB_API_KEY` is present and throws a clear error if it is missing.

### 3. Run the app

```bash
fvm flutter run --dart-define-from-file=config/tmdb.json
```

Or build an APK:

```bash
fvm flutter build apk --dart-define-from-file=config/tmdb.json
```

Without a config file, you can pass the key directly:

```bash
fvm flutter run --dart-define=TMDB_API_KEY=your_key
```

## Firebase setup

Firebase is configured for Android and iOS using the `com.dicoding.ditonton` application ID. Generated files:

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`

Android includes the Google Services and Crashlytics Gradle plugins. iOS deployment target is set to 15.0.

### Crashlytics and Analytics behavior

- Uncaught Flutter errors are sent to Crashlytics via `FlutterError.onError`.
- Uncaught asynchronous errors are sent via `PlatformDispatcher.instance.onError`.
- Screen views are logged automatically by `AnalyticsRouteObserver` from named routes.
- Crashlytics collection is enabled in release builds and disabled in debug builds by default.

To test Crashlytics in a debug build, enable collection with:

```bash
fvm flutter run --dart-define-from-file=config/tmdb.json \
  --dart-define=ENABLE_CRASHLYTICS_IN_DEBUG=true
```

Trigger a crash/error, then close and reopen the app so Crashlytics can upload the report.

### Using your own Firebase project

Install the Firebase CLI and FlutterFire CLI, log in, then run from the repository root:

```bash
fvm dart pub global activate flutterfire_cli
firebase login
flutterfire configure --platforms android,ios
```

On macOS, run `pod install` in `ios/` after configuring Firebase. If you need Crashlytics dSYM upload for iOS release builds, run `flutterfire configure` on macOS to add the symbol-upload build phase.

## CI/CD with Codemagic

`codemagic.yaml` defines two workflows:

- **Android Release** (`mac_mini_m2`, Java 21): installs lcov, runs `bash test.sh`, and builds a release APK.
- **iOS Release** (`mac_mini_m2`): runs tests, installs CocoaPods, sets up code signing, and builds a release IPA.

### Required Codemagic setup

1. Create an environment variable group named **`tmdb`** in Codemagic UI and add `TMDB_API_KEY` marked as **Secure**. Do not put the key in `codemagic.yaml`.
2. For iOS signing, create an **App Store Connect** integration named **`app_store_connect`** (or update the integration name in `codemagic.yaml`).
3. Make sure the app bundle ID is `com.dicoding.ditonton` in App Store Connect and that the Firebase config files (`lib/firebase_options.dart`, `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`) are present in the repository.
4. Trigger the workflows manually in Codemagic, or add a `triggering` block in `codemagic.yaml` for push/tag builds.

The TMDB key is passed to the build through `--dart-define=TMDB_API_KEY="$TMDB_API_KEY"`. Codemagic masks secure values in logs, but remember the key is still embedded in the compiled app binary. Integration tests are not part of the default CI workflows because they require an emulator/device; run them locally with the command in the Integration tests section.

Note: the Android release build currently uses the signing configuration in `android/app/build.gradle` (debug signing). Configure a release keystore in Codemagic before publishing to Google Play. iOS signing requires an Apple Developer account and App Store Connect API key.

## Testing

Unit and widget tests do not require a TMDB API key or Firebase initialization; remote data source tests use a dummy `TmdbConfig`, and analytics tests avoid Firebase runtime setup.

### Install lcov (optional, for HTML coverage)

**Linux:**

```bash
sudo apt-get update -qq -y
sudo apt-get install lcov -y
```

**macOS:**

```bash
brew install lcov
```

**Windows:** install [lcov via Chocolatey](https://community.chocolatey.org/packages/lcov):

```powershell
choco install lcov
```

Make sure `genhtml` is available in your `PATH` (or configure the `GENHTML` / `LCOV_HOME` environment variables as needed).

### Run all tests

```bash
./test.sh
```

The script discovers the root app and every package under `packages/*`, runs `flutter pub get` and `flutter test --coverage` per module, and generates reports.

For focused runs:

```bash
./test.sh packages/movie
```

To open the combined HTML coverage report automatically after testing:

```bash
OPEN_REPORT=1 ./test.sh
```

### Generated reports

Each module keeps its own artifacts:

- `packages/<module>/coverage/lcov.info`
- `packages/<module>/coverage/html/index.html`
- `packages/<module>/coverage/summary.txt`
- `packages/<module>/coverage/test-results.json`
- `packages/<module>/coverage/test.log`

The root app module stores its own artifacts under `coverage/app/`.

Combined output:

- `coverage/summary.txt` — overall test summary table
- `coverage/lcov.info` — merged coverage from all modules
- `coverage/html/index.html` — combined HTML coverage report

### Integration tests

The deterministic integration test runs the full app flow on a device/emulator using a fake TMDB client, no-op analytics/crashlytics, and real SQLite storage.

It needs an Android emulator/device or iOS simulator/device (not run by `./test.sh`). List devices first:

```bash
fvm flutter devices
```

Run the integration test:

```bash
fvm flutter test integration_test/app_flow_test.dart -d <device-id>
```

Or run all integration tests:

```bash
fvm flutter test integration_test -d <device-id>
```

Integration tests do not require `TMDB_API_KEY` or Firebase runtime configuration. The test flow covers home movie sections, TV series switching, movie search, detail page, add/remove watchlist, and SQLite persistence.

## Project structure

```
.
├── lib/
│   ├── main.dart
│   ├── injection.dart
│   ├── firebase_options.dart
│   └── presentation/pages/
├── packages/
│   ├── core/
│   │   ├── lib/
│   │   └── test/
│   ├── movie/
│   │   ├── lib/
│   │   └── test/
│   ├── tv_series/
│   │   ├── lib/
│   │   └── test/
│   └── analytics/
│       ├── lib/
│       └── test/
├── test/                 # root app unit and widget tests
├── integration_test/     # device/emulator integration tests
├── config/
│   └── tmdb.example.json
├── certificates/
│   └── themoviedb_org.pem
├── android/
├── ios/
├── assets/
├── test.sh
├── codemagic.yaml
└── pubspec.yaml
```
