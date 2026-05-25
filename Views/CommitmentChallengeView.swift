import SwiftUI

struct CommitmentChallengeView: View {
    let onAccept: () -> Void
    let onDecline: () -> Void

    @State private var appeared = false
    @State private var flameScale: CGFloat = 1.0

    var body: some View {
        ZStack {
            Color.black.opacity(0.72)
                .ignoresSafeArea()

            VStack(spacing: 28) {
                // 炎アニメーション＋タイトル
                VStack(spacing: 14) {
                    Text("🔥")
                        .font(.system(size: 64))
                        .scaleEffect(flameScale)
                        .animation(
                            .easeInOut(duration: 0.5).repeatForever(autoreverses: true),
                            value: flameScale
                        )

                    Text("コミット問題！！！")
                        .font(.system(size: 28, weight: .black))
                        .foregroundStyle(.orange)
                        .shadow(color: .orange.opacity(0.6), radius: 8)
                }

                // リスク・リワード
                VStack(spacing: 14) {
                    HStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.system(size: 22))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("正解した場合")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("ポイント × 5 獲得！！")
                                .font(.system(size: 16, weight: .bold))
                        }
                        Spacer()
                    }

                    Divider()

                    HStack(spacing: 12) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.red)
                            .font(.system(size: 22))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("不正解の場合")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("ポイント × 5 マイナス！！")
                                .font(.system(size: 16, weight: .bold))
                        }
                        Spacer()
                    }
                }
                .padding(16)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 14))

                Text("チャレンジしますか！？")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                // ボタン
                VStack(spacing: 12) {
                    Button(action: onAccept) {
                        HStack(spacing: 8) {
                            Text("🔥")
                            Text("受けて立つ！")
                        }
                        .font(.system(size: 18, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.orange)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    Button(action: onDecline) {
                        Text("スキップ")
                            .font(.system(size: 16))
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color(.systemGray5))
                            .foregroundStyle(.primary)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
            }
            .padding(24)
            .background(.background)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .padding(24)
            .scaleEffect(appeared ? 1.0 : 0.8)
            .opacity(appeared ? 1.0 : 0)
            .shadow(color: .orange.opacity(0.3), radius: 24, y: 8)
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.65)) {
                appeared = true
            }
            flameScale = 1.15
        }
    }
}

// コミット問題バナー（QuizView・ResultViewで共用）
struct CommitmentBanner: View {
    var body: some View {
        HStack(spacing: 6) {
            Text("🔥")
                .font(.system(size: 14))
            Text("COMMITMENT")
                .font(.system(size: 12, weight: .black))
                .tracking(1)
            Text("🔥")
                .font(.system(size: 14))
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 9)
        .background(
            LinearGradient(
                colors: [Color.red, Color.orange],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
    }
}
