import Foundation
import Combine

@MainActor
final class NewProjectViewModel: ObservableObject {

    // MARK: - Input State
    @Published var title:        String  = ""
    @Published var description:  String  = ""
    @Published var estimatedROI: String  = ""   
    @Published var selectedIdea: Idea?   = nil

    // MARK: - Output State
    @Published private(set) var approvedIdeas:  [Idea]  = []
    @Published private(set) var isLoading:      Bool    = false
    @Published private(set) var errorMessage:   String? = nil

    // MARK: - Dependencies
    private let projectService: ProjectServiceProtocol
    private let ideaService:    IdeaService
    private let currentUser:    AppUser
    let onSuccess: () -> Void

    init(
        currentUser: AppUser,
        approvedIdeas: [Idea],
        projectService: ProjectServiceProtocol? = nil,
        onSuccess: @escaping () -> Void
    ) {
        self.currentUser    = currentUser
        self.approvedIdeas  = approvedIdeas
        self.projectService = projectService ?? ProjectService.shared
        self.ideaService    = .shared
        self.onSuccess      = onSuccess
    }

    // MARK: - Actions
    func submit() async {
        guard validate() else { return }
        guard let idea = selectedIdea else { return }

        isLoading    = true
        errorMessage = nil
        defer { isLoading = false }

        let now     = Date()
        let roi     = Double(estimatedROI.replacingOccurrences(of: ",", with: "."))
        let project = Project(
            id:              UUID().uuidString,
            title:           title.trimmingCharacters(in: .whitespacesAndNewlines),
            description:     description.trimmingCharacters(in: .whitespacesAndNewlines),
            ideaId:          idea.id,
            ideaTitle:       idea.title,
            managerId:       currentUser.id,
            managerName:     currentUser.name,
            department:      currentUser.department,
            status:          .planejamento,
            progressPercent: 0,
            estimatedROI:    roi,
            actualResult:    nil,
            createdAt:       now,
            updatedAt:       now
        )

        do {
            try await projectService.addProject(project)
            onSuccess()
        } catch {
            errorMessage = "Erro ao salvar projeto. Tente novamente."
        }
    }

    func clearError() { errorMessage = nil }

    @discardableResult
    private func validate() -> Bool {
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Informe o título do projeto."
            return false
        }
        guard title.count >= 5 else {
            errorMessage = "O título deve ter no mínimo 5 caracteres."
            return false
        }
        guard !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Descreva o projeto."
            return false
        }
        guard selectedIdea != nil else {
            errorMessage = "Selecione a ideia de origem do projeto."
            return false
        }
        return true
    }
}
