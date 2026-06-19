import Foundation
import FirebaseFirestore

// MARK: - Protocol

protocol StrategyServiceProtocol {
    func addStrategy(_ strategy: Strategy) async throws
    func updateStrategy(_ strategy: Strategy) async throws
    func deleteStrategy(strategyId: String) async throws
    func listenToStrategies(
        onUpdate: @escaping ([Strategy]) -> Void
    ) -> ListenerRegistration
}

// MARK: - StrategyService

final class StrategyService: StrategyServiceProtocol {

    static let shared = StrategyService()

    private let db         = Firestore.firestore()
    private let collection = "strategies"

    private init() {}

    func addStrategy(_ strategy: Strategy) async throws {
        let encoder = Firestore.Encoder()
        encoder.dateEncodingStrategy = .timestamp
        let data = try encoder.encode(strategy)
        try await db.collection(collection).document(strategy.id).setData(data)
    }

    /// Sobrescreve o documento inteiro com os novos dados.
    /// Seguro pois `Strategy` é um struct imutável versionado.
    func updateStrategy(_ strategy: Strategy) async throws {
        let encoder = Firestore.Encoder()
        encoder.dateEncodingStrategy = .timestamp
        var data = try encoder.encode(strategy)
        data["updated_at"] = Timestamp(date: Date())
        try await db.collection(collection).document(strategy.id).setData(data)
    }

    func deleteStrategy(strategyId: String) async throws {
        try await db.collection(collection).document(strategyId).delete()
    }

    func listenToStrategies(
        onUpdate: @escaping ([Strategy]) -> Void
    ) -> ListenerRegistration {
        db.collection(collection)
            .order(by: "created_at", descending: true)
            .addSnapshotListener { snapshot, _ in
                guard let documents = snapshot?.documents else { return }
                let decoder = Firestore.Decoder()
                decoder.dateDecodingStrategy = .timestamp
                let strategies = documents.compactMap {
                    try? $0.data(as: Strategy.self, decoder: decoder)
                }
                onUpdate(strategies)
            }
    }
}
