import SwiftUI

struct BonusMinigameView: View {
    let onCatch: () -> Void
    let onMiss: () -> Void

    @State private var xOffset: CGFloat = 0
    @State private var yOffset: CGFloat = 0
    @State private var rotation: Double = 0
    @State private var mikanScale: CGFloat = 1.0
    @State private var isCaught = false
    @State private var showBonusText = false
    @State private var wallFlash = false
    @State private var started = false

    private let flyDuration: Double = 2.2

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black.opacity(0.6)
                    .ignoresSafeArea()

                // 壁ヒット時のフラッシュ
                if wallFlash {
                    Color.orange.opacity(0.45)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                }

                if showBonusText {
                    // キャッチ成功演出
                    VStack(spacing: 20) {
                        Text("🍊")
                            .font(.system(size: 90))
                            .scaleEffect(showBonusText ? 1.0 : 0.2)
                        Text("BONUS TIME!")
                            .font(.system(size: 38, weight: .black))
                            .foregroundStyle(.orange)
                            .shadow(color: .orange.opacity(0.5), radius: 12)
                    }
                    .transition(.scale(scale: 0.3).combined(with: .opacity))
                } else {
                    // ヒントテキスト
                    VStack(spacing: 6) {
                        Text("みかんをタップ！")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(.white)
                        Text("壁にぶつけてボーナスゲット")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                    .padding(.bottom, geo.size.height * 0.2)
                    .allowsHitTesting(false)

                    // みかん本体
                    Text("🍊")
                        .font(.system(size: 72))
                        .rotationEffect(.degrees(rotation))
                        .scaleEffect(mikanScale)
                        .offset(x: xOffset, y: yOffset)
                        .onTapGesture {
                            guard !isCaught else { return }
                            catchMikan(geo: geo)
                        }
                }
            }
            .onAppear {
                guard !started else { return }
                started = true
                startFlight(geo: geo)
            }
        }
        .ignoresSafeArea()
    }

    private func startFlight(geo: GeometryProxy) {
        let startX = -(geo.size.width / 2 + 80)
        let endX   =  geo.size.width / 2 + 80
        let midY   =  geo.size.height * 0.04   // 少し上から飛んでくる弧

        xOffset = startX
        yOffset = midY

        // 横移動（一定速度）
        withAnimation(.linear(duration: flyDuration)) {
            xOffset = endX
        }
        // 縦に弧を描く（放物線風）
        withAnimation(.easeInOut(duration: flyDuration / 2)) {
            yOffset = -midY
        }
        withAnimation(.easeInOut(duration: flyDuration / 2).delay(flyDuration / 2)) {
            yOffset = midY
        }
        // スピン
        withAnimation(.linear(duration: flyDuration)) {
            rotation = 360 * 3
        }

        // 素通り検知
        Task {
            try? await Task.sleep(nanoseconds: UInt64(flyDuration * 1_000_000_000))
            guard !isCaught else { return }
            onMiss()
        }
    }

    private func catchMikan(geo: GeometryProxy) {
        isCaught = true
        let wallX = geo.size.width / 2 - 44

        // 壁に向かって加速
        withAnimation(.easeIn(duration: 0.12)) {
            xOffset = wallX
        }
        // 壁ヒット：潰れる
        withAnimation(.spring(response: 0.18, dampingFraction: 0.35).delay(0.12)) {
            mikanScale = CGSize(width: 1.5, height: 0.7) as! CGFloat  // 横に潰れる演出（近似）
            mikanScale = 1.6
        }
        withAnimation(.spring(response: 0.25, dampingFraction: 0.4).delay(0.28)) {
            mikanScale = 0.9
        }

        Task {
            // フラッシュ
            try? await Task.sleep(nanoseconds: 120_000_000)
            wallFlash = true
            try? await Task.sleep(nanoseconds: 180_000_000)
            wallFlash = false

            // BONUS TEXT 登場
            try? await Task.sleep(nanoseconds: 150_000_000)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.55)) {
                showBonusText = true
            }

            // 少し見せてから遷移
            try? await Task.sleep(nanoseconds: 900_000_000)
            onCatch()
        }
    }
}

// ボーナス問題バナー（各クイズビューとResultViewで共用）
struct BonusBanner: View {
    var body: some View {
        HStack(spacing: 6) {
            Text("🍊")
                .font(.system(size: 14))
            Text("BONUS QUESTION")
                .font(.system(size: 12, weight: .black))
                .tracking(1)
            Text("🍊")
                .font(.system(size: 14))
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 9)
        .background(
            LinearGradient(
                colors: [Color.orange, Color.yellow],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
    }
}
