# NetMirror iOS

Native SwiftUI app for a personal video library. It imports video files the user selects in Files, keeps an app-managed copy on the iPhone, and plays that copy with AVKit. The library supports search, saved videos, recently played items, and removal with a confirmation step.

## Scope

The checked-in Android project is a decompiled APK, not the original editable source. It does not provide a documented catalog API or a licensed video service integration. This iOS app therefore does not scrape streaming sites, extract hidden playback URLs, or automate ad/verification bypasses. Online catalog and playback features need an authorized API and content source.

## Build and sideload

1. Codemagic generates an Xcode project from `project.yml`, builds the app, and packages an unsigned IPA.
2. Sign and install the IPA with a sideloading tool and the user's Apple ID.
3. With a free Apple ID, the signed app normally needs refreshing every seven days.

The app targets iOS 16 and later. A target-device build and playback check should be done after the next Codemagic run.
