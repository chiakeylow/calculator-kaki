# Kokaki Currency

A simple currency converter. Android now, iOS later, from the same code.

## Run it

You need Flutter 3.47 or newer (3.50 recommended). In this folder:

```sh
flutter create . --platforms android --org dev.kokaki --project-name currency
flutter pub get
flutter analyze
flutter test
flutter run
```

`flutter create .` adds the standard Android build files. It keeps the files
that are already here. The app ID becomes `dev.kokaki.currency`, which cannot
change after you publish, so check that you like it first.

## How it is built

| Folder | What it does |
|---|---|
| `lib/models` | Our own data: currencies, rates and history |
| `lib/data` | Calls the APIs, converts them, saves to the phone |
| `lib/view_models` | State and rules for each page. No UI code |
| `lib/screens`, `lib/widgets` | What people see. No rules |
| `lib/app_theme.dart` | Every colour and text style |

Data moves one way: API -> repository -> view model -> screen.

## Rates

Free, no key and no signup. Tried in this order, 5 seconds each:

1. Frankfurter
2. ExchangeRate-API, open version (needs a visible link, shown automatically)
3. Currency API

If all three fail, the app shows the last saved rates. History comes from
Frankfurter only, and each chart is saved after it loads.

## Build for release

```sh
flutter build apk --release        # to share from your website
flutter build appbundle --release  # for Google Play
```

Before you publish:

- Set up your own signing key: https://docs.flutter.dev/deployment/android
- Google Play needs a privacy policy link in the store listing and in the app.
  The app does not have that link yet.
- `store/icon_512.png` is the store icon.

## iOS later

```sh
flutter create . --platforms ios --org dev.kokaki --project-name currency
```

Then add the iOS app icon and opening screen in Xcode.
