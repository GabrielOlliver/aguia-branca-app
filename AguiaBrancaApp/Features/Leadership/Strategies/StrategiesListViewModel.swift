import Foundation
import Combine
import FirebaseFirestore

@MainActor
final class StrategiesListViewModel: ObservableObject {

    @Published private(set) var strategies: [Strategy] = []
    @Published private(set) var isLoading:  Bool       = true
    @Published private(set) var errorMessage: String?  = nil

    private let strategyService: StrategyServiceProtocol
    private var listener: ListenerRegistration?

    init(strategyService: StrategyServiceProtocol? = nil) {
        self.strategyService = strategyService ?? StrategyService.shared
    }

    func startListening() {
        isLoading = true
        listener = strategyService.listenToStrategies { [weak self] strategies in
            guard let self else { return }
            Task { @MainActor in
                self.strategies = strategies
                self.isLoading  = false
            }
        }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
    }

    func delete(strategy: Strategy) async {
        // Optimistic update
        strategies.removeAll { $0.id == strategy.id }
        do {
            try await strategyService.deleteStrategy(strategyId: strategy.id)
        } catch {
            errorMessage = "Erro ao excluir. Tente novamente."
        }
    }

    func clearError() { errorMessage = nil }

    deinit { listener?.remove() }
}
