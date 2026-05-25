import SwiftUI

private enum PracticePhase: Equatable {
    case slot
    case practicing(target: Int, current: Int)
    case complete(target: Int)
}

struct PracticeView: View {
    let item: QuizItem
    let onCommit: () -> Void
    let onDismiss: () -> Void

    @State private var phase: PracticePhase = .slot
    @State private var slotNumber: Int = 5
    @State private var isSlotRunning = true
    @State private var input: String = ""
    @State private var showWrongFeedback = false
    @State private var showCommitDialog = false
    @FocusState private var focused: Bool

    private let slotRange = [3, 4, 5, 6, 7, 8]
    private let slotTimer = Timer.publish(every: 0.07, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            ZStack {
                Group {
                    switch phase {
                    case .slot:
                        slotView
                    case .practicing(let target, let current):
                        practiceView(target: target, current: current)
                    case .complete(let target):
                        completeView(target: target)
                    }
                }
                .animation(.easeInOut(duration: 0.3), value: phase)

                if showCommitDialog {
                    commitDialog
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle("練習モード")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { onDismiss() } label: {
                        Image(systemName: "xmark").foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    // MARK: - スロット画面
    private var slotView: some View {
        VStack(spacing: 40) {
            VStack(spacing: 8) {
                Text("何回正解できる？")
                    .font(.title2.bold())
                Text(item.word)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.secondary)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .padding(.horizontal, 24)
            }

            // スロット本体
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(.systemGray6))
                    .frame(width: 160, height: 160)
                    .shadow(color: .black.opacity(0.06), radius: 10)

                VStack(spacing: 4) {
                    Text("\(slotNumber)")
                        .font(.system(size: 80, weight: .black, design: .rounded))
                        .foregroundStyle(.orange)
                        .contentTransition(.numericText())
                        .animation(.default, value: slotNumber)
                    Text("回")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.secondary)
                }
            }
            .onReceive(slotTimer) { _ in
                guard isSlotRunning else { return }
                slotNumber = slotRange.randomElement() ?? 5
            }

            VStack(spacing: 12) {
                Button {
                    isSlotRunning = false
                    phase = .practicing(target: slotNumber, current: 0)
                } label: {
                    Text("STOP！")
                        .font(.system(size: 22, weight: .black))
                        .frame(width: 200, height: 60)
                        .background(Color.orange)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .disabled(!isSlotRunning)

                Text("タップしてストップ")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(32)
    }

    // MARK: - 練習画面
    private func practiceView(target: Int, current: Int) -> some View {
        VStack(spacing: 0) {
            // プログレスバー
            VStack(spacing: 8) {
                HStack {
                    Label("練習モード", systemImage: "dumbbell.fill")
                        .font(.caption.bold())
                        .foregroundStyle(.orange)
                    Spacer()
                    Text("\(current) / \(target)")
                        .font(.headline.bold())
                }
                .padding(.horizontal, 20)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color(.systemGray5)).frame(height: 6)
                        Capsule()
                            .fill(Color.orange.gradient)
                            .frame(
                                width: target > 0 ? geo.size.width * CGFloat(current) / CGFloat(target) : 0,
                                height: 6
                            )
                            .animation(.easeInOut, value: current)
                    }
                }
                .frame(height: 6)
                .padding(.horizontal, 20)
            }
            .padding(.top, 16)
            .padding(.bottom, 12)

            Spacer()

            // 単語
            Text(item.word)
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.2)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.horizontal, 24)

            if showWrongFeedback {
                HStack(spacing: 6) {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.red)
                    Text("不正解　もう一度！")
                        .font(.callout.bold())
                        .foregroundStyle(.red)
                }
                .padding(.top, 10)
                .transition(.scale.combined(with: .opacity))
            }

            Spacer()

            // 入力エリア
            VStack(spacing: 16) {
                TextField("日本語で入力", text: $input)
                    .font(.system(size: 22))
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 16)
                    .padding(.horizontal, 20)
                    .background(showWrongFeedback ? Color.red.opacity(0.08) : Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .focused($focused)
                    .submitLabel(.done)
                    .onSubmit { submitPractice(target: target, current: current) }

                Button {
                    submitPractice(target: target, current: current)
                } label: {
                    Text("答える")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            input.trimmingCharacters(in: .whitespaces).isEmpty
                                ? Color.gray.opacity(0.3) : Color.orange
                        )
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

    private func submitPractice(target: Int, current: Int) {
        let trimmed = input.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        input = ""

        if trimmed == item.meaning {
            let next = current + 1
            withAnimation {
                showWrongFeedback = false
                if next >= target {
                    phase = .complete(target: target)
                } else {
                    phase = .practicing(target: target, current: next)
                }
            }
        } else {
            withAnimation { showWrongFeedback = true }
        }
    }

    // MARK: - 完了画面
    private func completeView(target: Int) -> some View {
        VStack(spacing: 36) {
            VStack(spacing: 16) {
                Text("🎉")
                    .font(.system(size: 72))
                Text("練習完了！")
                    .font(.system(size: 28, weight: .black))
                VStack(spacing: 4) {
                    Text(item.word)
                        .font(.title2.bold())
                    Text("\(target)回 連続正解！")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            VStack(spacing: 12) {
                Button {
                    showCommitDialog = true
                } label: {
                    HStack(spacing: 8) {
                        Text("🔥")
                        Text("コミットする！")
                    }
                    .font(.system(size: 18, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.orange)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                Button {
                    onDismiss()
                } label: {
                    Text("コミットしない")
                        .font(.system(size: 16))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color(.systemGray5))
                        .foregroundStyle(.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
            .padding(.horizontal, 24)
        }
        .padding(32)
    }

    // MARK: - コミット確認ダイアログ
    private var commitDialog: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()

            VStack(spacing: 24) {
                VStack(spacing: 10) {
                    Text("🔥")
                        .font(.system(size: 52))
                    Text("コミットしますか？")
                        .font(.system(size: 22, weight: .bold))
                    Text("次回から「コミット問題」として\n特別に出題されます")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                VStack(spacing: 12) {
                    Button {
                        onCommit()
                        onDismiss()
                    } label: {
                        Text("YES！コミット！")
                            .font(.system(size: 18, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.orange)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    Button {
                        showCommitDialog = false
                        onDismiss()
                    } label: {
                        Text("やめておく")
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
            .shadow(color: .black.opacity(0.3), radius: 20, y: 8)
        }
        .transition(.opacity)
    }
}
