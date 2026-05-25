import SwiftUI

struct QuizContainerView: View {
    @ObservedObject var vm: QuizViewModel
    let category: QuizCategory
    let mode: QuizMode

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if vm.isFinished {
                SessionResultView(correct: vm.correctCount, total: vm.totalCount) {
                    Task { await vm.start(category: category, mode: mode) }
                } onHome: {
                    dismiss()
                }
            } else if vm.showCommitmentChallenge {
                CommitmentChallengeView(
                    onAccept: { vm.acceptCommitment() },
                    onDecline: { vm.declineCommitment() }
                )
            } else if vm.showBonusMinigame {
                BonusMinigameView(
                    onCatch: { vm.acceptBonus() },
                    onMiss: { vm.declineBonus() }
                )
            } else if let item = vm.currentItem {
                if vm.showResult {
                    ResultView(
                        item: item,
                        isCorrect: vm.lastResult ?? false,
                        isBonus: vm.isBonusQuestion,
                        isCommitment: vm.isCommitmentQuestion,
                        onNext: { vm.next() },
                        onLearned: { vm.markLearned() },
                        onPractice: { vm.commitItem(item: item) }
                    )
                } else {
                    switch item.quizCategory {
                    case .toeic:
                        TOEICQuizView(item: item, index: vm.currentIndex, total: vm.totalCount, isBonus: vm.isBonusQuestion, isCommitment: vm.isCommitmentQuestion) { answer in
                            vm.submitAnswer(userInput: answer)
                        }
                    case .english:
                        EnglishQuizView(item: item, index: vm.currentIndex, total: vm.totalCount, isBonus: vm.isBonusQuestion, isCommitment: vm.isCommitmentQuestion) { answer in
                            vm.submitAnswer(userInput: answer)
                        }
                    }
                }
            } else {
                ProgressView("読み込み中...")
            }
        }
        .task {
            await vm.start(category: category, mode: mode)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
