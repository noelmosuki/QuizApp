import Foundation

@MainActor
class HomeViewModel: ObservableObject {
    @Published var remaining: Int = 0
    @Published var learned: Int = 0
    @Published var isLoading: Bool = false

    private let service: FirestoreService

    init(service: FirestoreService) {
        self.service = service
    }

    func loadStats(category: QuizCategory) async {
        isLoading = true
        do {
            let stats = try await service.fetchStats(category: category)
            remaining = stats.remaining
            learned = stats.learned
        } catch {
            print("Stats error: \(error)")
        }
        isLoading = false
    }
}
