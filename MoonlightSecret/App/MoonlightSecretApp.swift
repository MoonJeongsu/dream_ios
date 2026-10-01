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
    @Published private(set) var isDreamReady = false

    init() {
        let repository = dreamRepository
        DispatchQueue.global(qos: .userInitiated).async {
            repository.seedIfNeeded()
            DispatchQueue.main.async { [weak self] in
                self?.isDreamReady = true
            }
        }
    }
}
