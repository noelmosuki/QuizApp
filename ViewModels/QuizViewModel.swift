import Foundation
import SwiftUI

enum QuizMode {
    case normal    // 未出題優先
    case review    // wrongCount > 0
    case random
}

@MainActor
class QuizViewModel: ObservableObject {
    @Published var currentItem: QuizItem?
    @Published var currentIndex: Int = 0
    @Published var totalCount: Int = 0
    @Published var correctCount: Int = 0
    @Published var isFinished: Bool = false
    @Published var lastResult: Bool? = nil
    @Published var showResult: Bool = false

    // ボーナス問題
    @Published var showBonusMinigame: Bool = false
    @Published var isBonusQuestion: Bool = false

    // コミット問題
    @Published var showCommitmentChallenge: Bool = false
    @Published var isCommitmentQuestion: Bool = false

    // 練習モード
    @Published var showPractice: Bool = false

    private var items: [QuizItem] = []
    private var bonusPool: [QuizItem] = []
    private var commitmentPool: [QuizItem] = []
    private var correctStreak: Int = 0
    private let service: FirestoreService
    private let sessionSize = 10

    init(service: FirestoreService) {
        self.service = service
    }

    func start(category: QuizCategory, mode: QuizMode) async {
        do {
            var all = try await service.fetchItems(category: category)
            switch mode {
            case .normal:
                let unanswered = all.filter { !$0.asked }
                let answered = all.filter { $0.asked }
                all = unanswered + answered
            case .review:
                all = all.filter { $0.wrongCount > 0 }.sorted { $0.wrongCount > $1.wrongCount }
            case .random:
                all.shuffle()
            }
            items = Array(all.prefix(sessionSize))
            bonusPool = Array(all.dropFirst(sessionSize).prefix(5))
            totalCount = items.count
            currentIndex = 0
            correctCount = 0
            correctStreak = 0
            isFinished = false
            showResult = false
            showBonusMinigame = false
            isBonusQuestion = false
            showCommitmentChallenge = false
            isCommitmentQuestion = false
            showPractice = false
            currentItem = items.first

            // コミット問題プールを取得
            commitmentPool = (try? await service.fetchCommitmentItems()) ?? []
        } catch {
            print("Fetch error: \(error)")
        }
    }

    func submitAnswer(userInput: String) {
        guard let item = currentItem else { return }
        let isCorrect: Bool

        switch item.quizCategory {
        case .toeic:
            isCorrect = userInput.uppercased() == item.meaning.uppercased()
        case .english:
            isCorrect = userInput.trimmingCharacters(in: .whitespaces) == item.meaning
        }

        lastResult = isCorrect
        showResult = true

        if isCorrect {
            if isBonusQuestion {
                correctCount += 2
            } else if isCommitmentQuestion {
                correctCount += 5
            } else {
                correctCount += 1
                correctStreak += 1
            }
        } else {
            if !isBonusQuestion && !isCommitmentQuestion {
                correctStreak = 0
            }
        }

        let isBonus = isBonusQuestion
        let isCommitment = isCommitmentQuestion
        Task {
            if isCorrect {
                try? await service.recordCorrect(item: item)
            } else {
                if isBonus {
                    try? await service.recordWrong(item: item, count: 2)
                } else if isCommitment {
                    try? await service.recordWrong(item: item, count: 5)
                } else {
                    try? await service.recordWrong(item: item)
                }
            }
        }
    }

    func next() {
        showResult = false
        lastResult = nil

        if isBonusQuestion {
            isBonusQuestion = false
            if currentIndex < items.count {
                currentItem = items[currentIndex]
            } else {
                isFinished = true
            }
            return
        }

        if isCommitmentQuestion {
            isCommitmentQuestion = false
            if currentIndex < items.count {
                currentItem = items[currentIndex]
            } else {
                isFinished = true
            }
            return
        }

        currentIndex += 1

        // 10問ごとにコミット問題トリガー
        if !commitmentPool.isEmpty && currentIndex > 0 && currentIndex % 10 == 0 && currentIndex < items.count {
            showCommitmentChallenge = true
            return
        }

        // 3連続正解でボーナス問題トリガー
        if correctStreak >= 3 && !bonusPool.isEmpty && currentIndex < items.count {
            correctStreak = 0
            showBonusMinigame = true
            return
        }

        if currentIndex < items.count {
            currentItem = items[currentIndex]
        } else {
            isFinished = true
        }
    }

    func acceptBonus() {
        showBonusMinigame = false
        isBonusQuestion = true
        totalCount += 1
        currentItem = bonusPool.removeFirst()
    }

    func declineBonus() {
        showBonusMinigame = false
        if currentIndex < items.count {
            currentItem = items[currentIndex]
        } else {
            isFinished = true
        }
    }

    func acceptCommitment() {
        showCommitmentChallenge = false
        isCommitmentQuestion = true
        totalCount += 1
        currentItem = commitmentPool.removeFirst()
    }

    func declineCommitment() {
        showCommitmentChallenge = false
        if currentIndex < items.count {
            currentItem = items[currentIndex]
        } else {
            isFinished = true
        }
    }

    func commitItem(item: QuizItem) {
        Task { try? await service.markCommitment(item: item) }
    }

    func markLearned() {
        guard let item = currentItem else { return }
        Task { try? await service.markLearned(item: item) }
        next()
    }
}
