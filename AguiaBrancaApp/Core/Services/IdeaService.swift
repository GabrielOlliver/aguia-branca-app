// IdeaService.swift
// AguiaBrancaApp

import Foundation
import FirebaseFirestore

// MARK: - Protocol

protocol IdeaServiceProtocol {
    func addIdea(_ idea: Idea) async throws
    func listenToUserIdeas(
        authorId: String,
        onUpdate: @escaping ([Idea]) -> Void
    ) -> ListenerRegistration
    func deleteIdea(id: String) async throws
    func updateIdeaStatus(ideaId: String, newStatus: IdeaStatus) async throws
    func listenToAllIdeas(onUpdate: @escaping ([Idea]) -> Void) -> ListenerRegistration
}

// MARK: - IdeaService

final class IdeaService: IdeaServiceProtocol {
    
    static let shared = IdeaService()
    
    private let db = Firestore.firestore()
    private let collection = "ideas"
    
    private init() {}
    
    /// Salva uma nova ideia no Firestore.
    func addIdea(_ idea: Idea) async throws {
        let encoder = Firestore.Encoder()
        encoder.dateEncodingStrategy = .timestamp
        let data = try encoder.encode(idea)
        try await db.collection(collection).document(idea.id).setData(data)
    }
    
    /// Listener em tempo real das ideias do usuário.
    /// Retorna o `ListenerRegistration` para que o ViewModel
    /// possa cancelar o listener ao ser deinitializado.
    func listenToUserIdeas(
        authorId: String,
        onUpdate: @escaping ([Idea]) -> Void
    ) -> ListenerRegistration {
        db.collection(collection)
            .whereField("author_id", isEqualTo: authorId)
            .order(by: "created_at", descending: true)
            .addSnapshotListener { snapshot, error in
                guard let documents = snapshot?.documents else { return }
                let decoder = Firestore.Decoder()
                decoder.dateDecodingStrategy = .timestamp
                let ideas = documents.compactMap {
                    try? $0.data(as: Idea.self, decoder: decoder)
                }
                onUpdate(ideas)
            }
    }
    
    func updateIdeaStatus(ideaId: String, newStatus: IdeaStatus) async throws {
            try await db.collection(collection).document(ideaId).updateData([
                "status":     newStatus.rawValue,
                "updated_at": Timestamp(date: Date())
            ])
        }
    
    func deleteIdea(id: String) async throws {
        try await db.collection("ideas").document(id).delete()
    }
    
    func listenToAllIdeas(
            onUpdate: @escaping ([Idea]) -> Void
        ) -> ListenerRegistration {
            db.collection(collection)
                .order(by: "created_at", descending: true)
                .addSnapshotListener { snapshot, _ in
                    guard let documents = snapshot?.documents else { return }
                    let decoder = Firestore.Decoder()
                    decoder.dateDecodingStrategy = .timestamp
                    let ideas = documents.compactMap {
                        try? $0.data(as: Idea.self, decoder: decoder)
                    }
                    onUpdate(ideas)
                }
        }
}
