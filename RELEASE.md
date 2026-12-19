# Release guide

App ID `com.nrsdev.tondebuibui`, set in `config/app_id.xcconfig`. It can never
change after the first upload. For every upload, raise the number after `+` in
`version:` in `pubspec.yaml`.

## Google Play

Once, make an upload key and back it up outside the repository:

```sh
keytool -genkey -v -keystore ~/buibui-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Then create `android/key.properties`. Git ignores it; never commit it.

```
storeFile=/full/path/to/buibui-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

For each release:

1. `flutter build appbundle --release`
2. Upload `build/app/outputs/bundle/release/app-release.aab` in Play Console.

`tools/make_icons.sh` also writes the 512 px listing icon to `build/store/`.
Play also asks for a 1024 x 500 feature graphic, which has not been made.

## App Store

1. Register the app ID and create the app in App Store Connect.
2. `flutter build ipa --release`
3. Upload the file in `build/ios/ipa/` with Apple's Transporter app.

The app runs on iPad too, so iPad screenshots are needed.

## Both listings

- Privacy policy: https://www.nelsonsamayoa.com/no-collection-policy.html.
  The game also links to it from the credits.
- The game collects no data. Progress stays on the device.
- Category: education or educational game. Both stores have extra rules for
  apps aimed at children, so choose the target age with care.
- Keep E-REX's written permission to use its name and logo, in case a
  reviewer asks.

## Web and LINE

A push to `main` deploys to `development`. For `review` or `production`, run
the Web workflow by hand in GitHub Actions and choose the environment. Each one
needs its own `AZURE_STATIC_WEB_APPS_API_TOKEN` secret and `LIFF_ID` variable.

To change the LIFF ID, edit that variable, run the workflow again, and set the
new LIFF app's endpoint URL to the site's address.
