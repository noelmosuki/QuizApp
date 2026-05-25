import SwiftUI

struct SessionResultView: View {
    let correct: Int
    let total: Int
    let onRetry: () -> Void
    let onHome: () -> Void

    private var rate: Double {
        total > 0 ? min(1.0, Double(correct) / Double(total)) : 0
    }

    private var stars: Int {
        switch rate {
        case 0.9...: return 5
        case 0.7...: return 4
        case 0.5...: return 3
        case 0.3...: return 2
        default:     return 1
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // スコア
            VStack(spacing: 12) {
                Text("\(correct) / \(total)")
                    .font(.system(size: 64, weight: .bold, design: .rounded))

                Text(String(format: "正解率 %.0f%%", rate * 100))
                    .font(.title3)
                    .foregroundStyle(.secondary)

                HStack(spacing: 4) {
                    ForEach(1...5, id: \.self) { i in
                        Image(systemName: i <= stars ? "star.fill" : "star")
                            .font(.title)
                            .foregroundStyle(i <= stars ? .yellow : .gray.opacity(0.3))
                    }
                }
                .padding(.top, 4)
            }

            Spacer()

            // ボタン
            VStack(spacing: 14) {
                Button(action: onRetry) {
                    Text("もう一度")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.blue)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                Button(action: onHome) {
                    Text("ホームへ戻る")
                        .font(.system(size: 16))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color(.systemGray5))
                        .foregroundStyle(.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 48)
        }
        .navigationBarBackButtonHidden(true)
    }
}
