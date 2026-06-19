import Foundation
import FirebaseFirestore

// MARK: - PointReason

/// Motivos predefinidos para concessão de pontos.
/// Usar enum evita magic strings espalhados pelo código.
enum PointReason {
    case ideiaEnviada
    case ideiaEmAnalise
    case ideiaAprovada
    case ideiaImplementada
    case badgeConquistado(Badge)
    case resgateNaLoja(String)
    case bonusManual(String)

    var description: String {
        switch self {
        case .ideiaEnviada:
            return "Ideia enviada"
        case .ideiaEmAnalise:
            return "Ideia colocada em análise"
        case .ideiaAprovada:
            return "Ideia aprovada pelo Gestor"
        case .ideiaImplementada:
            return "Ideia implementada"
        case .badgeConquistado(let badge):
            return "Badge conquistado: \(badge.displayName)"
        case .resgateNaLoja(let item):
            return "Resgate na loja: \(item)"
        case .bonusManual(let descricao):
            return descricao
        }
    }

    var points: Int {
        switch self {
        case .ideiaEnviada:          return 10
        case .ideiaEmAnalise:        return 50
        case .ideiaAprovada:         return 200
        case .ideiaImplementada:     return 500
        case .badgeConquistado(let badge): return badge.bonusPoints
        case .resgateNaLoja:         return 0  // negativo tratado separadamente
        case .bonusManual:           return 0  // definido pelo caller
        }
    }
}

// MARK: - RewardServiceProtocol

protocol RewardServiceProtocol {
    func awardPoints(
        to userId: String,
        reason: PointReason,
        referenceId: String?
    ) async throws

    func spendPoints(
        from userId: String,
        amount: Int,
        reason: PointReason,
        referenceId: String?
    ) async throws

    func awardBadge(
        to userId: String,
        badge: Badge
    ) async throws

    func fetchTransactions(
        for userId: String
    ) async throws -> [PointTransaction]

    func fetchUserPoints(userId: String) async throws -> Int
}

// MARK: - RewardService

final class RewardService: RewardServiceProtocol {

    static let shared = RewardService()

    private let db = Firestore.firestore()

    private init() {}

    // MARK: - Award Points

    /// Concede pontos ao usuário de forma atômica.
    /// Usa Firestore Transaction para garantir consistência:
    /// saldo e histórico são atualizados juntos ou nenhum é.
    func awardPoints(
        to userId: String,
        reason: PointReason,
        referenceId: String? = nil
    ) async throws {
        let userRef = db.collection("users").document(userId)
        let txRef   = userRef.collection("transactions").document()
        let points  = reason.points

        guard points > 0 else { return }

        _ = try await db.runTransaction { transaction, errorPointer in
            // 1. Lê saldo atual
            let userDoc: DocumentSnapshot
            do {
                userDoc = try transaction.getDocument(userRef)
            } catch let error as NSError {
                errorPointer?.pointee = error
                return nil
            }

            let currentPoints = userDoc.data()?["points"] as? Int ?? 0

            // 2. Atualiza saldo
            transaction.updateData(
                ["points": currentPoints + points],
                forDocument: userRef
            )

            // 3. Registra transação
            let now = Timestamp(date: Date())
            var txData: [String: Any] = [
                "id":         txRef.documentID,
                "points":     points,
                "reason":     reason.description,
                "created_at": now
            ]
            if let ref = referenceId {
                txData["reference_id"] = ref
            }
            transaction.setData(txData, forDocument: txRef)

            return nil
        }
    }

    // MARK: - Spend Points

    /// Debita pontos do usuário (resgate na loja).
    /// Verifica saldo suficiente antes de debitar.
    func spendPoints(
        from userId: String,
        amount: Int,
        reason: PointReason,
        referenceId: String? = nil
    ) async throws {
        let userRef = db.collection("users").document(userId)
        let txRef   = userRef.collection("transactions").document()

        _ = try await db.runTransaction { transaction, errorPointer in
            let userDoc: DocumentSnapshot
            do {
                userDoc = try transaction.getDocument(userRef)
            } catch let error as NSError {
                errorPointer?.pointee = error
                return nil
            }

            let currentPoints = userDoc.data()?["points"] as? Int ?? 0

            // Saldo insuficiente — aborta a transação
            guard currentPoints >= amount else {
                errorPointer?.pointee = NSError(
                    domain: "RewardService",
                    code: 400,
                    userInfo: [NSLocalizedDescriptionKey: "Saldo insuficiente."]
                )
                return nil
            }

            // Debita saldo
            transaction.updateData(
                ["points": currentPoints - amount],
                forDocument: userRef
            )

            // Registra transação negativa
            let now = Timestamp(date: Date())
            var txData: [String: Any] = [
                "id":         txRef.documentID,
                "points":     -amount,
                "reason":     reason.description,
                "created_at": now
            ]
            if let ref = referenceId {
                txData["reference_id"] = ref
            }
            transaction.setData(txData, forDocument: txRef)

            return nil
        }
    }

    // MARK: - Award Badge

    /// Concede badge ao usuário e credita pontos bônus.
    /// Usa arrayUnion para não duplicar badges já existentes.
    func awardBadge(to userId: String, badge: Badge) async throws {
        let userRef = db.collection("users").document(userId)

        // Verifica se já tem o badge para não duplicar
        let doc = try await userRef.getDocument()
        let existingBadges = doc.data()?["badges"] as? [String] ?? []

        guard !existingBadges.contains(badge.rawValue) else { return }

        // Adiciona badge e incrementa ideias_count se aplicável
        try await userRef.updateData([
            "badges": FieldValue.arrayUnion([badge.rawValue])
        ])

        // Concede pontos bônus pelo badge
        try await awardPoints(
            to: userId,
            reason: .badgeConquistado(badge),
            referenceId: nil
        )
    }

    // MARK: - Fetch Transactions

    /// Busca histórico de transações ordenado por data.
    func fetchTransactions(for userId: String) async throws -> [PointTransaction] {
        let snapshot = try await db
            .collection("users")
            .document(userId)
            .collection("transactions")
            .order(by: "created_at", descending: true)
            .limit(to: 50)
            .getDocuments()

        let decoder = Firestore.Decoder()
        decoder.dateDecodingStrategy = .timestamp

        return snapshot.documents.compactMap {
            try? $0.data(as: PointTransaction.self, decoder: decoder)
        }
    }

    // MARK: - Fetch Points

    func fetchUserPoints(userId: String) async throws -> Int {
        let doc = try await db.collection("users").document(userId).getDocument()
        return doc.data()?["points"] as? Int ?? 0
    }
}
