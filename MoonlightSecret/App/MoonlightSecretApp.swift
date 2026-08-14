import SwiftUI

@main
struct MoonlightSecretApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .preferredColorScheme(.dark)
        }
    }
}

final class AppState: ObservableObject {
    let dreamRepository = DreamRepository()
    let lineRepository = LineRepository()
    let tojeongRepository = TojeongRepository()

    init() {
        dreamRepository.seedIfNeeded()
    }
}
