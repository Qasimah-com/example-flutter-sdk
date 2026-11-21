# qasimha_checkout example

New to Qasimha? Start with [Getting started](../../../docs/getting-started.md).

Paste a `paymentUrl` that your server obtained from the Qasimha API, tap **Pay with Qasimha**,
and the app shows the typed result. No API key lives in this app: the checkout session is created
server-side, and the promo badge takes a publishable `pk_test_` key from a text field.

The return scheme is `qasimha-example` (Android `manifestPlaceholders["qasimhaReturnScheme"]`
in `android/app/build.gradle.kts`, iOS `CFBundleURLTypes` in `ios/Runner/Info.plist`), so the
session's `merchantUrl` must be created with `qasimha-example://checkout/return` (or the URLs
you type in the form). Create the session with your sandbox secret key (`sk_test_…`); see
[Configuration](../../../docs/configuration.md).

The app depends on the plugin one folder up (`path: ../` in `pubspec.yaml`).

```
flutter pub get
flutter run
```
