import SwiftUI

struct LineListView: View {
    @EnvironmentObject private var appState: AppState
    private var lines: [LineItem] { appState.lineRepository.getLines() }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                MoonlightHeader(
                    title: "손금",
                    subtitle: "손바닥에 새겨진 삶의 이야기를 읽어보세요"
                )

                ScrollView {
                    LazyVStack(spacing: 9) {
                        ForEach(lines) { line in
                            NavigationLink(value: line.id) {
                                GlassCard {
                                    Text(line.title)
                                        .font(.body)
                                        .foregroundStyle(MoonlightTheme.moonSilver)
                                        .padding(.horizontal, 18)
                                        .padding(.vertical, 15)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16)
                }
            }
            .navigationDestination(for: Int.self) { lineId in
                LineDetailView(lineId: lineId)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

struct LineDetailView: View {
    @EnvironmentObject private var appState: AppState
    let lineId: Int

    private var line: LineItem? { appState.lineRepository.getLine(id: lineId) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let line {
                    Text(line.title)
                        .font(.title2.bold())
                        .foregroundStyle(MoonlightTheme.moonSilver)

                    if let imageRes = line.imageRes,
                       let url = appState.lineRepository.imageURL(for: imageRes),
                       let uiImage = UIImage(contentsOfFile: url.path) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }

                    Text(line.body)
                        .font(.body)
                        .foregroundStyle(MoonlightTheme.mist)
                } else {
                    Text("검색 결과가 없습니다")
                        .foregroundStyle(MoonlightTheme.mist)
                }
            }
            .padding(16)
        }
        .background(MoonlightTheme.midnight.ignoresSafeArea())
        .navigationTitle(line?.title ?? "손금 상세")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

#Preview {
    LineListView()
        .environmentObject(AppState())
}
