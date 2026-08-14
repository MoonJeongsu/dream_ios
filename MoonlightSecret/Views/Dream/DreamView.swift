import SwiftUI

struct DreamView: View {
    @EnvironmentObject private var appState: AppState
    @State private var query = ""
    @State private var results: [DreamEntry] = []
    @State private var isReady = false

    var body: some View {
        VStack(spacing: 0) {
            MoonlightHeader(
                title: "꿈해몽",
                subtitle: "밤의 기억 속에 숨은 의미를 찾아보세요"
            )

            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(MoonlightTheme.moonGlow)
                TextField("꿈 키워드 검색", text: $query)
                    .foregroundStyle(MoonlightTheme.moonSilver)
                    .onChange(of: query) { newValue in
                        results = appState.dreamRepository.search(newValue)
                    }
            }
            .padding(14)
            .background(MoonlightTheme.glass.opacity(0.72))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(MoonlightTheme.mist.opacity(0.45), lineWidth: 1)
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 8)

            Group {
                if !isReady {
                    ProgressView()
                        .tint(MoonlightTheme.moonGlow)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("검색어를 입력하세요")
                        .foregroundStyle(MoonlightTheme.mist)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if results.isEmpty {
                    Text("검색 결과가 없습니다")
                        .foregroundStyle(MoonlightTheme.mist)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            ForEach(results) { dream in
                                GlassCard {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text(dream.keyword)
                                            .font(.headline)
                                            .foregroundStyle(MoonlightTheme.moonSilver)
                                        if !dream.interpretation.isEmpty {
                                            Text(dream.interpretation)
                                                .font(.body)
                                                .foregroundStyle(MoonlightTheme.mist)
                                        }
                                    }
                                    .padding(16)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                        }
                        .padding(16)
                    }
                }
            }
        }
        .onAppear {
            DispatchQueue.global(qos: .userInitiated).async {
                appState.dreamRepository.seedIfNeeded()
                DispatchQueue.main.async { isReady = true }
            }
        }
    }
}

#Preview {
    DreamView()
        .environmentObject(AppState())
}
