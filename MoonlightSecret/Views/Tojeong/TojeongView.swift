import SwiftUI

struct TojeongView: View {
    @EnvironmentObject private var appState: AppState

    @State private var yearText = ""
    @State private var monthText = ""
    @State private var dayText = ""
    @State private var fortuneText: String?
    @State private var errorMessage: String?

    private var currentYear: Int {
        Calendar.current.component(.year, from: Date())
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                MoonlightHeader(
                    title: "토정비결",
                    subtitle: "달의 흐름으로 한 해의 운세를 비춰봅니다"
                )

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("\(currentYear)년 운세")
                            .font(.title2.bold())
                            .foregroundStyle(MoonlightTheme.moonGlow)
                        Text("음력 생년월일을 입력해 주세요")
                            .font(.subheadline)
                            .foregroundStyle(MoonlightTheme.mist)
                            .padding(.bottom, 4)

                        MoonlightTextField(label: "태어난 연도 (예: 1990)", text: $yearText, keyboardType: .numberPad)
                        MoonlightTextField(label: "월 (1–12, 윤4월=31)", text: $monthText, keyboardType: .numberPad)
                        MoonlightTextField(label: "일 (1–31)", text: $dayText, keyboardType: .numberPad)

                        Button(action: submit) {
                            Text("운세 보기")
                                .font(.headline)
                                .foregroundStyle(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(MoonlightTheme.moonGlow)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .padding(.top, 8)
                    }
                    .padding(18)
                }
                .padding(.horizontal, 16)

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red.opacity(0.85))
                        .padding(.top, 12)
                }

                if let fortuneText {
                    GlassCard {
                        Text(fortuneText)
                            .font(.body)
                            .foregroundStyle(MoonlightTheme.mist)
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 24)
                }
            }
        }
    }

    private func submit() {
        errorMessage = nil
        fortuneText = nil

        guard let year = Int(yearText),
              let month = Int(monthText),
              let day = Int(dayText) else {
            errorMessage = "입력값을 확인해 주세요"
            return
        }

        guard let code = appState.tojeongRepository.calculate(birthYear: year, month: month, day: day) else {
            errorMessage = "입력값을 확인해 주세요"
            return
        }

        fortuneText = appState.tojeongRepository.getFortune(code: code) ?? "해당 코드의 운세를 찾을 수 없습니다"
    }
}

#Preview {
    TojeongView()
        .environmentObject(AppState())
}
