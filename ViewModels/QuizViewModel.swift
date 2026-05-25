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

    private var items: [QuizItem] = []
    private var bonusPool: [QuizItem] = []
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
            currentItem = items.first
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
            correctCount += isBonusQuestion ? 2 : 1
            if !isBonusQuestion { correctStreak += 1 }
        } else {
            if !isBonusQuestion { correctStreak = 0 }
        }

        let isBonus = isBonusQuestion
        Task {
            if isCorrect {
                try? await service.recordCorrect(item: item)
            } else {
                try? await service.recordWrong(item: item)
                if isBonus {
                    try? await service.recordWrong(item: item)  // ×2ペナルティ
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

        currentIndex += 1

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

    func markLearned() {
        guard let item = currentItem else { return }
        Task { try? await service.markLearned(item: item) }
        next()
    }

}
