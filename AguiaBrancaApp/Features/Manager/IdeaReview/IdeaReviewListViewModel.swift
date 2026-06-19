import Foundation
import Combine
import FirebaseFirestore

@MainActor
final class IdeaReviewListViewModel: ObservableObject {

    // MARK: - Output State
    @Published private(set) var ideas:     [Idea] = []
    @Published private(set) var isLoading: Bool   = true
    @Published var selectedFilter: IdeaStatus?    = nil
    @Published private(set) var actionError: String? = nil

    var filteredIdeas: [Idea] {
        guard let filter = selectedFilter else { return ideas }
        return ideas.filter { $0.status == filter }
    }

    // MARK: - Dependencies
    private let ideaService: IdeaService
    private var listener:    ListenerRegistration?

    // MARK: - Init
    init(ideaService: IdeaService? = nil) {
        self.ideaService = ideaService ?? .shared
    }

    // MARK: - Lifecycle
    func startListening() {
        isLoading = true
        listener = ideaService.listenToAllIdeas { [weak self] ideas in
            guard let self else { return }
            Task { @MainActor in
                self.ideas     = ideas
                self.isLoading = false
            }
        }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
    }

    // MARK: - Actions

    /// Atualiza o status com optimistic update:
    /// altera localmente antes de confirmar no Firestore.
    func updateStatus(idea: Idea, newStatus: IdeaStatus) async {
        // 1. Optimistic update — UI reage imediatamente
        if let index = ideas.firstIndex(where: { $0.id == idea.id }) {
            ideas[index].status = newStatus
        }
        // 2. Persiste no Firestore
        do {
            try await ideaService.updateIdeaStatus(
                ideaId: idea.id,
                newStatus: newStatus
            )

            // pontos baseados no novo status
            let reason: PointReason? = switch newStatus {
                case .emAnalise:  .ideiaEmAnalise
                case .aprovada:   .ideiaAprovada
                default:          nil
            }

            if let reason {
                Task {
                    // Pontos para o autor
                    try? await RewardService.shared.awardPoints(
                        to: idea.authorId,
                        reason: reason,
                        referenceId: idea.id
                    )

                    // ← ADICIONE: reavalia badges do autor
                    // Precisamos buscar o AppUser do autor para o contexto
                    if let authorDoc = try? await Firestore.firestore()
                        .collection("users")
                        .document(idea.authorId)
                        .getDocument(),
                       let author = try? authorDoc.data(
                           as: AppUser.self,
                           decoder: {
                               let d = Firestore.Decoder()
                               d.dateDecodingStrategy = .timestamp
                               return d
                           }()
                       ) {
                        await BadgeEvaluationService.shared.evaluateAndAward(
                            for: author
                        )
                    }
                }
            }
        } catch {
            // Rollback em caso de erro
            if let index = ideas.firstIndex(where: { $0.id == idea.id }) {
                ideas[index].status = idea.status
            }
            actionError = "Erro ao atualizar status. Tente novamente."
        }
    }

    func clearError() { actionError = nil }

    deinit { listener?.remove() }
}
