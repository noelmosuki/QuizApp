import SwiftUI

// 紙吹雪1枚
private struct ConfettiParticle: Identifiable {
    let id = UUID()
    let x: CGFloat
    let color: Color
    let size: CGFloat
    let rotationSpeed: Double
    let delay: Double
}

// ファンファーレオーバーレイ（正解時）
private struct FanfareOverlay: View {
    let isBonus: Bool
    let isCommitment: Bool

    @State private var particles: [ConfettiParticle] = []
    @State private var show = false
    @State private var xpOffset: CGFloat = 0
    @State private var xpOpacity: Double = 0

    private let colors: [Color] = [.yellow, .orange, .green, .blue, .pink, .purple, .red]

    private var label: String {
        if isCommitment { return "経験値 × 5 UP！！" }
        if isBonus      { return "経験値 × 2 UP！" }
        return "経験値 UP！"
    }

    private var labelColor: Color {
        if isCommitment { return .red }
        if isBonus      { return .orange }
        return .green
    }

    private var particleCount: Int {
        isCommitment ? 40 : 28
    }

    var body: some View {
        ZStack {
            ForEach(particles) { p in
                ConfettiView(particle: p, show: show)
            }

            HStack(spacing: 6) {
                Image(systemName: "star.fill").foregroundStyle(.yellow)
                Text(label)
                    .font(.system(size: isCommitment ? 22 : 18, weight: .black))
                    .foregroundStyle(labelColor)
                Image(systemName: "star.fill").foregroundStyle(.yellow)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
            .offset(y: xpOffset)
            .opacity(xpOpacity)
            .frame(maxHeight: .infinity, alignment: .center)
        }
        .allowsHitTesting(false)
        .onAppear {
            particles = (0..<particleCount).map { i in
                ConfettiParticle(
                    x: CGFloat.random(in: 0...1),
                    color: colors[i % colors.count],
                    size: CGFloat.random(in: 7...14),
                    rotationSpeed: Double.random(in: 180...540),
                    delay: Double.random(in: 0...0.4)
                )
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeOut(duration: 0.25)) {
                    show = true
                    xpOffset = -40
                    xpOpacity = 1
                }
                withAnimation(.easeIn(duration: 0.5).delay(1.4)) {
                    xpOffset = -90
                    xpOpacity = 0
                }
            }
        }
    }
}

private struct ConfettiView: View {
    let particle: ConfettiParticle
    let show: Bool

    @State private var yOffset: CGFloat = -30
    @State private var rotation: Double = 0
    @State private var opacity: Double = 1

    var body: some View {
        GeometryReader { geo in
            RoundedRectangle(cornerRadius: 2)
                .fill(particle.color)
                .frame(width: particle.size, height: particle.size * 0.5)
                .rotationEffect(.degrees(rotation))
                .opacity(opacity)
                .position(x: particle.x * geo.size.width, y: yOffset)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + particle.delay) {
                        withAnimation(.easeIn(duration: 1.2)) {
                            yOffset = geo.size.height * 0.65
                            rotation = particle.rotationSpeed
                        }
                        withAnimation(.easeIn(duration: 0.4).delay(0.9)) {
                            opacity = 0
                        }
                    }
                }
        }
    }
}

struct ResultView: View {
    let item: QuizItem
    let isCorrect: Bool
    let isBonus: Bool
    let isCommitment: Bool
    let onNext: () -> Void
    let onLearned: () -> Void
    let onPractice: (() -> Void)?

    @State private var showPracticeView = false

    private var bannerColor: Color {
        if isCommitment { return .red }
        return isCorrect ? .green : .red
    }

    private var bonusLabel: String? {
        if isCommitment {
            return isCorrect ? "コミット: スコア +5 獲得！！" : "コミット: ×5 ペナルティ！！"
        }
        if isBonus {
            return isCorrect ? "ボーナス: スコア +2 獲得！" : "ボーナス: ミスカウント ×2"
        }
        return nil
    }

    private var scoreLabel: String? {
        if isCommitment && isCorrect { return "+5" }
        if isBonus && isCorrect { return "+2" }
        return nil
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // バナー（ボーナス / コミット）
                if isCommitment {
                    CommitmentBanner()
                } else if isBonus {
                    BonusBanner()
                }

                // 正誤バナー
                HStack(spacing: 12) {
                    Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.system(size: 24))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(isCorrect ? "正解！" : "不正解")
                            .font(.system(size: 20, weight: .bold))
                        if let label = bonusLabel {
                            Text(label)
                                .font(.system(size: 13, weight: .medium))
                                .opacity(0.88)
                        }
                    }
                    Spacer()
                    if let score = scoreLabel {
                        Text(score)
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
                .padding(.vertical, (isBonus || isCommitment) ? 14 : 20)
                .background(isCorrect ? Color.green : Color.red)

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("正解")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .textCase(.uppercase)
                            Text(item.meaning)
                                .font(.system(size: 24, weight: .bold))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                        if let explanation = item.explanation, !explanation.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("解説")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .textCase(.uppercase)
                                Text(explanation)
                                    .font(.system(size: 15))
                                    .lineSpacing(5)
                            }
                        }
                    }
                    .padding(20)
                }

                Spacer()

                VStack(spacing: 12) {
                    Button(action: onNext) {
                        Text("次の問題へ")
                            .font(.system(size: 18, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.blue)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    // 不正解 & 英単語 → 練習ボタン
                    if !isCorrect && item.quizCategory == .english && !isBonus && !isCommitment {
                        Button {
                            showPracticeView = true
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "dumbbell.fill")
                                Text("練習する")
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color.orange.opacity(0.15))
                            .foregroundStyle(.orange)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }

                    if !isBonus && !isCommitment {
                        Button(action: onLearned) {
                            Text("覚えた・今後出題しない")
                                .font(.system(size: 16))
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(Color(.systemGray5))
                                .foregroundStyle(.primary)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
                .background(.background)
            }

            // 正解時ファンファーレ
            if isCorrect {
                FanfareOverlay(isBonus: isBonus, isCommitment: isCommitment)
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .fullScreenCover(isPresented: $showPracticeView) {
            PracticeView(
                item: item,
                onCommit: { onPractice?() },
                onDismiss: { showPracticeView = false }
            )
        }
    }
}
