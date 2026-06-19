import Foundation
import Combine

@MainActor
final class PointsHistoryViewModel: ObservableObject {

    @Published private(set) var transactions: [PointTransaction] = []
    @Published private(set) var isLoading: Bool = true
    @Published private(set) var errorMessage: String? = nil

    private let rewardService: RewardServiceProtocol
    private let userId: String

    init(userId: String, rewardService: RewardServiceProtocol? = nil) {
        self.userId        = userId
        self.rewardService = rewardService ?? RewardService.shared
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            transactions = try await rewardService.fetchTransactions(for: userId)
        } catch {
            errorMessage = "Erro ao carregar histórico."
        }
    }

    /// Saldo total calculado localmente para validação.
    var totalPoints: Int {
        transactions.reduce(0) { $0 + $1.points }
    }
}
