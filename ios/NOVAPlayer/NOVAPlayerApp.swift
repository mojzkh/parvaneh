import SwiftUI

@main
struct NOVAPlayerApp: App {
    @StateObject private var library = AudioLibraryStore()
    @StateObject private var player = AudioPlayerController()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(library)
                .environmentObject(player)
                .preferredColorScheme(.dark)
        }
    }
}