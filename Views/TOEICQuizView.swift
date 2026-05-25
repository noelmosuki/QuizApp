import SwiftUI

struct TOEICQuizView: View {
    let item: QuizItem
    let index: Int
    let total: Int
    let isBonus: Bool
    var isCommitment: Bool = false
    let onAnswer: (String) -> Void

    var body: some View {
        let parsed = item.parseTOEIC()

        VStack(spacing: 0) {
            if isCommitment {
                CommitmentBanner()
            } else if isBonus {
                BonusBanner()
            }
            // プログレス
            ProgressHeader(index: index, total: total)

            // 問題文（スクロール）
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if !parsed.body.isEmpty {
                        Text(parsed.body)
                            .font(.system(size: 15))
                            .lineSpacing(4)
                            .padding(.horizontal, 20)
                            .padding(.top, 16)
                    }

                    if !parsed.question.isEmpty {
                        Text(parsed.question)
                            .font(.system(size: 16, weight: .semibold))
                            .padding(.horizontal, 20)
                    }
                }
                .padding(.bottom, 8)
            }

            Divider()

            // 選択肢（画面下部固定）
            VStack(spacing: 10) {
                if parsed.choices.isEmpty {
                    ForEach(["A", "B", "C", "D"], id: \.self) { key in
                        ChoiceButton(text: "(\(key))", key: key) { onAnswer(key) }
                    }
                } else {
                    ForEach(Array(zip(["A","B","C","D"], parsed.choices)), id: \.0) { key, text in
                        ChoiceButton(text: text, key: key) { onAnswer(key) }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(.background)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

struct ChoiceButton: View {
    let text: String
    let key: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 12) {
                Text(key)
                    .font(.system(size: 15, weight: .bold))
                    .frame(width: 24, height: 24)
                    .background(Color.blue.opacity(0.12))
                    .clipShape(Circle())
                    .foregroundStyle(.blue)
                Text(text.replacingOccurrences(of: "^\\([A-D]\\)\\s*", with: "", options: .regularExpression))
                    .font(.system(size: 15))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}
