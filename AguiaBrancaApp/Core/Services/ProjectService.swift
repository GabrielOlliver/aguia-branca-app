import Foundation
import FirebaseFirestore

// MARK: - Protocol

protocol ProjectServiceProtocol {
    func addProject(_ project: Project) async throws
    func listenToAllProjects(
        onUpdate: @escaping ([Project]) -> Void
    ) -> ListenerRegistration
    func updateProject(
        projectId: String,
        status: ProjectStatus,
        progress: Int,
        actualResult: String?
    ) async throws
}

// MARK: - ProjectService

final class ProjectService: ProjectServiceProtocol {

    static let shared = ProjectService()

    private let db         = Firestore.firestore()
    private let collection = "projects"

    private init() {}

    func addProject(_ project: Project) async throws {
        let encoder = Firestore.Encoder()
        encoder.dateEncodingStrategy = .timestamp
        let data = try encoder.encode(project)
        try await db.collection(collection).document(project.id).setData(data)
    }

    func listenToAllProjects(
        onUpdate: @escaping ([Project]) -> Void
    ) -> ListenerRegistration {
        db.collection(collection)
            .order(by: "created_at", descending: true)
            .addSnapshotListener { snapshot, _ in
                guard let documents = snapshot?.documents else { return }
                let decoder = Firestore.Decoder()
                decoder.dateDecodingStrategy = .timestamp
                let projects = documents.compactMap {
                    try? $0.data(as: Project.self, decoder: decoder)
                }
                onUpdate(projects)
            }
    }

    func updateProject(
        projectId: String,
        status: ProjectStatus,
        progress: Int,
        actualResult: String?
    ) async throws {
        var data: [String: Any] = [
            "status":           status.rawValue,
            "progress_percent": progress,
            "updated_at":       Timestamp(date: Date())
        ]
        if let result = actualResult {
            data["actual_result"] = result
        }
        try await db.collection(collection).document(projectId).updateData(data)
    }
}
