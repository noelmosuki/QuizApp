import SwiftUI

struct EnglishQuizView: View {
    let item: QuizItem
    let index: Int
    let total: Int
    let isBonus: Bool
    var isCommitment: Bool = false
    let onAnswer: (String) -> Void

    @State private var input: String = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 0) {
            if isCommitment {
                CommitmentBanner()
            } else if isBonus {
                BonusBanner()
            }
            ProgressHeader(index: index, total: total)

            Spacer()

            // 単語表示
            Text(item.word)
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.2)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.horizontal, 24)

            Spacer()

            // 入力エリア
            VStack(spacing: 16) {
                TextField("日本語で入力", text: $input)
                    .font(.system(size: 22))
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 16)
                    .padding(.horizontal, 20)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .focused($focused)
                    .submitLabel(.done)
                    .onSubmit { submitIfNotEmpty() }

                Button {
                    submitIfNotEmpty()
                } label: {
                    Text("答える")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(input.trimmingCharacters(in: .whitespaces).isEmpty ? Color.gray.opacity(0.3) : Color.blue)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .disabled(input.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .onAppear { focused = true }
    }

    private func submitIfNotEmpty() {
        let trimmed = input.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        onAnswer(trimmed)
    }
}
