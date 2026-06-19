import Foundation
import Combine
import FirebaseFirestore

@MainActor
final class IdeasListViewModel: ObservableObject {

    // MARK: - Output State
    @Published private(set) var ideas:     [Idea] = []
    @Published private(set) var isLoading: Bool   = true
    @Published var selectedFilter: IdeaStatus?    = nil

    /// Ideias filtradas por status (nil = todas).
    var filteredIdeas: [Idea] {
        guard let filter = selectedFilter else { return ideas }
        return ideas.filter { $0.status == filter }
    }

    // MARK: - Dependencies
    private let ideaService: IdeaServiceProtocol
    private let currentUser: AppUser
    private var listener:    ListenerRegistration?

    // MARK: - Init
    init(
        currentUser: AppUser,
        ideaService: IdeaServiceProtocol? = nil
    ) {
        self.currentUser = currentUser
        self.ideaService = ideaService ?? IdeaService.shared
    }

    // MARK: - Lifecycle

    /// Inicia o listener. Chamado no .onAppear da View.
    func startListening() {
        isLoading = true
        listener = ideaService.listenToUserIdeas(
            authorId: currentUser.id
        ) { [weak self] ideas in
            guard let self else { return }
            Task { @MainActor in
                self.ideas     = ideas
                self.isLoading = false
            }
        }
    }

    /// Cancela o listener. Chamado no .onDisappear.
    func stopListening() {
        listener?.remove()
        listener = nil
    }
    
    // MARK: - Actions

    func deleteIdea(_ idea: Idea) {
        Task {
            do {
                try await ideaService.deleteIdea(id: idea.id)
            } catch {
                print("Erro ao excluir ideia: \(error.localizedDescription)")
            }
        }
    }

    deinit {
        listener?.remove()
    }
}
