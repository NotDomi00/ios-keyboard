import SwiftUI

@main
struct GlassKeysApp: App {
    @StateObject private var model = LibraryModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
                .preferredColorScheme(.dark)
        }
    }
}
