# NetMirror iOS prototype

A native SwiftUI UI-only prototype with local sample cards. No network, stream extraction, verification bypass, or third-party service integration is included.

## Build and sideload plan

1. Build the iOS app on a hosted macOS/Xcode runner and export an unsigned IPA artifact.
2. Install and sign the IPA from a Windows PC using a sideloading tool and the user's Apple ID.
3. Free Apple ID sideload builds generally expire after seven days and have app limits; refresh/reinstall with the same Apple ID.

A real device build still needs to be tried on the target iPhone. The prototype currently contains Swift source only; an Xcode project and cloud workflow are the next setup step.
