import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        MoonlightBackground {
            TabView(selection: $selectedTab) {
                DreamView()
                    .tabItem {
                        Label("꿈해몽", systemImage: "book.closed")
                    }
                    .tag(0)

                LineListView()
                    .tabItem {
                        Label("손금", systemImage: "hand.raised")
                    }
                    .tag(1)

                TojeongView()
                    .tabItem {
                        Label("토정비결", systemImage: "calendar")
                    }
                    .tag(2)
            }
            .tint(MoonlightTheme.moonGlow)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
}
