import SwiftUI

@main
struct NetMirrorPrototypeApp: App {
    var body: some Scene {
        WindowGroup {
            LibraryView()
                .preferredColorScheme(.dark)
        }
    }
}
