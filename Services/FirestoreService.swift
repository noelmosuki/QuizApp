import Foundation
import FirebaseFirestore

class FirestoreService: ObservableObject {
    private let db = Firestore.firestore()
    private let collection = "words"  // ← コレクション名を確認して変更

    func fetchItems(category: QuizCategory) async throws -> [QuizItem] {
        let snapshot = try await db.collection(collection)
            .whereField("category", isEqualTo: category.rawValue)
            .whereField("learned", isEqualTo: false)
            .getDocuments()

        return snapshot.documents.compactMap { try? $0.data(as: QuizItem.self) }
    }

    func fetchStats(category: QuizCategory) async throws -> (remaining: Int, learned: Int) {
        async let allSnap = db.collection(collection)
            .whereField("category", isEqualTo: category.rawValue)
            .count.getAggregation(source: .server)

        async let learnedSnap = db.collection(collection)
            .whereField("category", isEqualTo: category.rawValue)
            .whereField("learned", isEqualTo: true)
            .count.getAggregation(source: .server)

        let (all, learned) = try await (allSnap, learnedSnap)
        let total = Int(truncating: all.count)
        let learnedCount = Int(truncating: learned.count)
        return (remaining: total - learnedCount, learned: learnedCount)
    }

    func recordCorrect(item: QuizItem) async throws {
        guard let id = item.id else { return }
        var data: [String: Any] = [
            "correct": FieldValue.increment(Int64(1)),
            "asked": true
        ]
        if item.correct + 1 >= 3 {
            data["learned"] = true
        }
        try await db.collection(collection).document(id).updateData(data)
    }

    func recordWrong(item: QuizItem, count: Int = 1) async throws {
        guard let id = item.id else { return }
        try await db.collection(collection).document(id).updateData([
            "wrongCount": FieldValue.increment(Int64(count)),
            "asked": true
        ])
    }

    func markCommitment(item: QuizItem) async throws {
        guard let id = item.id else { return }
        try await db.collection(collection).document(id).updateData(["category": "commitment"])
    }

    func fetchCommitmentItems() async throws -> [QuizItem] {
        let snapshot = try await db.collection(collection)
            .whereField("category", isEqualTo: "commitment")
            .whereField("learned", isEqualTo: false)
            .getDocuments()
        return snapshot.documents.compactMap { try? $0.data(as: QuizItem.self) }
    }

    func markLearned(item: QuizItem) async throws {
        guard let id = item.id else { return }
        try await db.collection(collection).document(id).updateData(["learned": true])
    }
}
