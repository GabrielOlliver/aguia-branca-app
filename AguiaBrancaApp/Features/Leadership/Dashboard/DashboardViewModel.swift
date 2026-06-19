import Foundation
import Combine
import FirebaseFirestore

// MARK: - KPICard

struct KPICard: Identifiable {
    let id    = UUID()
    let title: String
    let value: String
    let icon:  String
    let color: String
}

// MARK: - DashboardViewModel

@MainActor
final class DashboardViewModel: ObservableObject {

    // MARK: - Output State
    @Published private(set) var kpis:         [KPICard]          = []
    @Published private(set) var isLoading:    Bool               = true
    @Published private(set) var topInnovator: LeaderboardEntry?  = nil

    // Dados brutos
    private var ideas:    [Idea]    = [] { didSet { recomputeKPIs() } }
    private var projects: [Project] = [] { didSet { recomputeKPIs() } }

    // MARK: - Dependencies
    private let ideaService:    IdeaService
    private let projectService: ProjectServiceProtocol
    private let db:             Firestore

    private var ideasListener:       ListenerRegistration?
    private var projectsListener:    ListenerRegistration?
    private var topInnovatorListener: ListenerRegistration?

    // MARK: - Init
    init(
        ideaService: IdeaService? = nil,
        projectService: ProjectServiceProtocol? = nil
    ) {
        self.ideaService    = ideaService    ?? .shared
        self.projectService = projectService ?? ProjectService.shared
        self.db             = Firestore.firestore()
    }

    // MARK: - Lifecycle

    func startListening() {
        isLoading = true

        // Listener 1 — Ideias
        ideasListener = ideaService.listenToAllIdeas { [weak self] ideas in
            guard let self else { return }
            Task { @MainActor in
                self.ideas     = ideas
                self.isLoading = false
            }
        }

        // Listener 2 — Projetos
        projectsListener = projectService.listenToAllProjects { [weak self] projects in
            guard let self else { return }
            Task { @MainActor in self.projects = projects }
        }

        // Listener 3 — Top Inovador
        topInnovatorListener = db.collection("users")
            .order(by: "points", descending: true)
            .limit(to: 1)
            .addSnapshotListener { [weak self] snapshot, _ in
                guard let self,
                      let doc = snapshot?.documents.first else { return }
                let decoder = Firestore.Decoder()
                decoder.dateDecodingStrategy = .timestamp
                guard let user = try? doc.data(
                    as: AppUser.self,
                    decoder: decoder
                ) else { return }
                Task { @MainActor in
                    self.topInnovator = LeaderboardEntry(
                        id:         user.id,
                        name:       user.name,
                        department: user.department,
                        points:     user.points,
                        badges:     user.badges,
                        level:      user.innovationLevel,
                        position:   1
                    )
                }
            }
    }

    func stopListening() {
        ideasListener?.remove()
        projectsListener?.remove()
        topInnovatorListener?.remove()   
    }

    // MARK: - Private

    private func recomputeKPIs() {
        let totalIdeas   = ideas.count
        let aprovadas    = ideas.filter { $0.status == .aprovada }.count
        let emAnalise    = ideas.filter { $0.status == .emAnalise }.count
        let emExecucao   = projects.filter { $0.status == .emExecucao }.count
        let concluidos   = projects.filter { $0.status == .concluido }.count
        let roiTotal     = projects.compactMap { $0.estimatedROI }.reduce(0, +)
        let roiFormatted = roiTotal > 0 ? "R$ \(Int(roiTotal / 1000))k" : "R$ 0"

        kpis = [
            KPICard(title: "Total de Ideias",  value: "\(totalIdeas)", icon: "lightbulb.fill",        color: "blue"),
            KPICard(title: "Aprovadas",        value: "\(aprovadas)",  icon: "checkmark.seal.fill",   color: "green"),
            KPICard(title: "Em Análise",       value: "\(emAnalise)",  icon: "magnifyingglass",        color: "orange"),
            KPICard(title: "Em Execução",      value: "\(emExecucao)", icon: "play.circle.fill",      color: "purple"),
            KPICard(title: "Concluídos",       value: "\(concluidos)", icon: "trophy.fill",           color: "yellow"),
            KPICard(title: "ROI Estimado",     value: roiFormatted,    icon: "dollarsign.circle.fill", color: "green")
        ]
    }

    deinit {
        ideasListener?.remove()
        projectsListener?.remove()
        topInnovatorListener?.remove()
    }
}
