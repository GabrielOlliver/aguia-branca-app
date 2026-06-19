import Foundation
import Combine

@MainActor
final class NewIdeaViewModel: ObservableObject {

    // MARK: - Input State
    @Published var title:       String        = ""
    @Published var description: String        = ""
    @Published var category:    IdeaCategory  = .processo

    // MARK: - Output State
    @Published private(set) var isLoading:    Bool    = false
    @Published private(set) var errorMessage: String? = nil

    // MARK: - Dependencies
    private let ideaService:  IdeaServiceProtocol
    private let currentUser:  AppUser
    let onSuccess: () -> Void

    // MARK: - Init
    init(
        currentUser: AppUser,
        ideaService: IdeaServiceProtocol? = nil,
        onSuccess: @escaping () -> Void
    ) {
        self.currentUser = currentUser
        self.ideaService = ideaService ?? IdeaService.shared
        self.onSuccess   = onSuccess
    }

    // MARK: - Actions
    func submit() async {
        guard validate() else { return }

        isLoading    = true
        errorMessage = nil
        defer { isLoading = false }

        let now  = Date()
        let idea = Idea(
            id:          UUID().uuidString,
            title:       title.trimmingCharacters(in: .whitespacesAndNewlines),
            description: description.trimmingCharacters(in: .whitespacesAndNewlines),
            category:    category,
            status:      .rascunho,
            authorId:    currentUser.id,
            authorName:  currentUser.name,
            department:  currentUser.department,
            createdAt:   now,
            updatedAt:   now
        )

        // 1. Salva a ideia — erro aqui bloqueia tudo
        do {
            try await ideaService.addIdea(idea)
        } catch {
            print("❌ addIdea falhou: \(error)") // ← adicione esta linha
            errorMessage = "Erro ao salvar ideia. Tente novamente."
            return
        }

        // 2. Recompensas — erros aqui são silenciosos, não bloqueiam o fluxo
        do {
            try await RewardService.shared.awardPoints(
                to: currentUser.id,
                reason: .ideiaEnviada,
                referenceId: idea.id
            )
        } catch {
            print("⚠️ awardPoints falhou: \(error.localizedDescription)")
        }

        Task {
            await BadgeEvaluationService.shared.evaluateAndAward(for: currentUser)
        }

        onSuccess()
    }

    func clearError() { errorMessage = nil }

    // MARK: - Validation
    @discardableResult
    private func validate() -> Bool {
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Informe o título da ideia."
            return false
        }
        guard title.count >= 5 else {
            errorMessage = "O título deve ter no mínimo 5 caracteres."
            return false
        }
        guard !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Descreva a ideia ou problema."
            return false
        }
        guard description.count >= 20 else {
            errorMessage = "A descrição deve ter no mínimo 20 caracteres."
            return false
        }
        return true
    }
}
