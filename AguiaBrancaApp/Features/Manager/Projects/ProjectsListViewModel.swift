import Foundation
import Combine
import FirebaseFirestore

@MainActor
final class ProjectsListViewModel: ObservableObject {

    @Published private(set) var projects:  [Project] = []
    @Published private(set) var isLoading: Bool      = true

    private let projectService: ProjectServiceProtocol
    private var listener: ListenerRegistration?

    init(projectService: ProjectServiceProtocol? = nil) {
        self.projectService = projectService ?? ProjectService.shared
    }

    func startListening() {
        isLoading = true
        listener = projectService.listenToAllProjects { [weak self] projects in
            guard let self else { return }
            Task { @MainActor in
                self.projects  = projects
                self.isLoading = false
            }
        }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
    }

    deinit { listener?.remove() }
}
