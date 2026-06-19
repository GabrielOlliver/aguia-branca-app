import Foundation
import Combine

// MARK: - Form Mode

enum StrategyFormMode {
    case create
    case edit(Strategy)
}

// MARK: - StrategyFormViewModel

@MainActor
final class StrategyFormViewModel: ObservableObject {

    // MARK: - Input State
    @Published var title:       String         = ""
    @Published var description: String         = ""
    @Published var pillars:     [String]       = [""]
    @Published var status:      StrategyStatus = .rascunho
    @Published var startDate:   Date           = Date()
    @Published var endDate:     Date           = Calendar.current.date(
        byAdding: .year, value: 1, to: Date()
    ) ?? Date()

    // MARK: - Output State
    @Published private(set) var isLoading:    Bool    = false
    @Published private(set) var errorMessage: String? = nil

    // MARK: - Dependencies
    private let strategyService: StrategyServiceProtocol
    private let currentUser:     AppUser
    private let mode:            StrategyFormMode
    let onSuccess: () -> Void

    // MARK: - Init
    init(
        currentUser: AppUser,
        mode: StrategyFormMode = .create,
        strategyService: StrategyServiceProtocol? = nil,
        onSuccess: @escaping () -> Void
    ) {
        self.currentUser     = currentUser
        self.mode            = mode
        self.strategyService = strategyService ?? StrategyService.shared
        self.onSuccess       = onSuccess

        // Pré-popula campos no modo edição
        if case .edit(let strategy) = mode {
            title       = strategy.title
            description = strategy.description
            pillars     = strategy.pillars.isEmpty ? [""] : strategy.pillars
            status      = strategy.status
            startDate   = strategy.startDate
            endDate     = strategy.endDate
        }
    }

    // MARK: - Pillar Management

    func addPillar()              { pillars.append("") }
    func removePillar(at index: Int) {
        guard pillars.count > 1 else { return }
        pillars.remove(at: index)
    }

    // MARK: - Actions

    func submit() async {
        guard validate() else { return }

        isLoading    = true
        errorMessage = nil
        defer { isLoading = false }

        let cleanPillars = pillars
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        do {
            switch mode {
            case .create:
                let now = Date()
                let strategy = Strategy(
                    id:          UUID().uuidString,
                    title:       title.trimmingCharacters(in: .whitespacesAndNewlines),
                    description: description.trimmingCharacters(in: .whitespacesAndNewlines),
                    pillars:     cleanPillars,
                    status:      status,
                    startDate:   startDate,
                    endDate:     endDate,
                    authorId:    currentUser.id,
                    authorName:  currentUser.name,
                    createdAt:   now,
                    updatedAt:   now
                )
                try await strategyService.addStrategy(strategy)

            case .edit(var strategy):
                strategy.title       = title.trimmingCharacters(in: .whitespacesAndNewlines)
                strategy.description = description.trimmingCharacters(in: .whitespacesAndNewlines)
                strategy.pillars     = cleanPillars
                strategy.status      = status
                strategy.startDate   = startDate
                strategy.endDate     = endDate
                strategy.updatedAt   = Date()
                try await strategyService.updateStrategy(strategy)
            }
            onSuccess()
        } catch {
            errorMessage = "Erro ao salvar estratégia. Tente novamente."
        }
    }

    func clearError() { errorMessage = nil }

    // MARK: - Validation
    @discardableResult
    private func validate() -> Bool {
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Informe o título da estratégia."
            return false
        }
        guard !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Descreva a estratégia."
            return false
        }
        guard endDate > startDate else {
            errorMessage = "A data de término deve ser após a data de início."
            return false
        }
        return true
    }
}
