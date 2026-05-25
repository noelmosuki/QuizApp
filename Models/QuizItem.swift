import Foundation
import FirebaseFirestore

struct QuizItem: Identifiable, Codable {
    @DocumentID var id: String?
    var word: String
    var meaning: String
    var explanation: String?
    var category: String
    var correct: Int
    var wrongCount: Int
    var asked: Bool
    var learned: Bool
    var rowNumber: Int

    var quizCategory: QuizCategory {
        QuizCategory(rawValue: category) ?? .english
    }
}

enum QuizCategory: String, CaseIterable {
    case toeic = "TOEIC"
    case english = "英語"

    var displayName: String {
        switch self {
        case .toeic: return "TOEIC"
        case .english: return "英単語"
        }
    }
}
