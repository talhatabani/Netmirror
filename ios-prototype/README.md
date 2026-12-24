# NetMirror iOS

Native iOS wrapper for the public NetMirror website, plus a personal video library. The React Native bundle in the Android APK shows that Android wraps the remote web experience in a WebView; the iOS app does the same with `WKWebView` and the public `https://netmirror.app` entrypoint. It also imports video files the user selects in Files, keeps an app-managed copy on the iPhone, and plays that copy with AVKit. The personal library supports search, saved videos, recently played items, and removal with a confirmation step.

## Scope

The checked-in Android project is a decompiled APK, not the original editable source. Its bundle shows a remote WebView and additional network bootstrap logic. This iOS version uses the public website entrypoint and does not reproduce hidden domain/token bootstrap, stream extraction, or ad/verification bypass code. Website availability, sign-in, catalog and playback are controlled by the website. The personal video library works with files selected by the user.

## Build and sideload

1. Codemagic generates an Xcode project from `project.yml`, builds the app, and packages an unsigned IPA.
2. Sign and install the IPA with a sideloading tool and the user's Apple ID.
3. With a free Apple ID, the signed app normally needs refreshing every seven days.

The app targets iOS 16 and later. A target-device build and playback check should be done after the next Codemagic run.
