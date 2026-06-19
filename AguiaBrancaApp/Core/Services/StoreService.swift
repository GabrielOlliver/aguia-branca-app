import Foundation
import FirebaseFirestore

// MARK: - Protocol

protocol StoreServiceProtocol {
    func listenToRewards(
        onUpdate: @escaping ([RewardItem]) -> Void
    ) -> ListenerRegistration
    func redeem(
        item: RewardItem,
        user: AppUser
    ) async throws
    func fetchRedemptions(
        for userId: String
    ) async throws -> [Redemption]
    func addRewardItem(_ item: RewardItem) async throws
    func updateRewardItem(_ item: RewardItem) async throws
    func deleteRewardItem(itemId: String) async throws
    func listenToAllRedemptions(
        onUpdate: @escaping ([Redemption]) -> Void
    ) -> ListenerRegistration
}

// MARK: - StoreService

final class StoreService: StoreServiceProtocol {

    static let shared = StoreService()

    private let db             = Firestore.firestore()
    private let rewardsCol     = "rewards"
    private let redemptionsCol = "redemptions"

    private init() {}

    // MARK: - Listen to Rewards ← SUBSTITUÍDO

    func listenToRewards(
        onUpdate: @escaping ([RewardItem]) -> Void
    ) -> ListenerRegistration {
        db.collection(rewardsCol)
            .whereField("is_available", isEqualTo: true)
            .addSnapshotListener { snapshot, _ in
                guard let docs = snapshot?.documents else { return }
                let items: [RewardItem] = docs.compactMap { doc in
                    let data = doc.data()
                    guard
                        let id          = data["id"]          as? String,
                        let title       = data["title"]       as? String,
                        let description = data["description"] as? String,
                        let pointsCost  = data["points_cost"] as? Int,
                        let categoryRaw = data["category"]    as? String,
                        let category    = RewardCategory(rawValue: categoryRaw),
                        let isAvailable = data["is_available"] as? Bool
                    else { return nil }

                    let stock = data["stock"] as? Int

                    return RewardItem(
                        id:          id,
                        title:       title,
                        description: description,
                        pointsCost:  pointsCost,
                        category:    category,
                        isAvailable: isAvailable,
                        stock:       stock
                    )
                }
                onUpdate(items)
            }
    }

    // MARK: - Redeem

    func redeem(item: RewardItem, user: AppUser) async throws {
        let userRef       = db.collection("users").document(user.id)
        let itemRef       = db.collection(rewardsCol).document(item.id)
        let redemptionRef = db.collection(redemptionsCol).document()
        let txRef         = userRef.collection("transactions").document()

        _ = try await db.runTransaction { transaction, errorPointer in
            let userDoc: DocumentSnapshot
            let itemDoc: DocumentSnapshot
            do {
                userDoc = try transaction.getDocument(userRef)
                itemDoc = try transaction.getDocument(itemRef)
            } catch let error as NSError {
                errorPointer?.pointee = error
                return nil
            }

            let currentPoints = userDoc.data()?["points"] as? Int ?? 0
            let currentStock  = itemDoc.data()?["stock"]  as? Int

            guard currentPoints >= item.pointsCost else {
                errorPointer?.pointee = NSError(
                    domain: "StoreService",
                    code: 400,
                    userInfo: [NSLocalizedDescriptionKey: "Saldo insuficiente."]
                )
                return nil
            }

            if let stock = currentStock, stock <= 0 {
                errorPointer?.pointee = NSError(
                    domain: "StoreService",
                    code: 409,
                    userInfo: [NSLocalizedDescriptionKey: "Item esgotado."]
                )
                return nil
            }

            let now = Timestamp(date: Date())

            transaction.updateData(
                ["points": currentPoints - item.pointsCost],
                forDocument: userRef
            )

            if currentStock != nil {
                transaction.updateData(
                    ["stock": FieldValue.increment(Int64(-1))],
                    forDocument: itemRef
                )
            }

            transaction.setData([
                "id":           redemptionRef.documentID,
                "user_id":      user.id,
                "user_name":    user.name,
                "reward_id":    item.id,
                "reward_title": item.title,
                "points_spent": item.pointsCost,
                "status":       RedemptionStatus.pendente.rawValue,
                "created_at":   now
            ], forDocument: redemptionRef)

            transaction.setData([
                "id":         txRef.documentID,
                "points":     -item.pointsCost,
                "reason":     "Resgate na loja: \(item.title)",
                "created_at": now
            ], forDocument: txRef)

            return nil
        }
    }

    // MARK: - Fetch Redemptions

    func fetchRedemptions(for userId: String) async throws -> [Redemption] {
        let snapshot = try await db.collection(redemptionsCol)
            .whereField("user_id", isEqualTo: userId)
            .order(by: "created_at", descending: true)
            .getDocuments()

        let decoder = Firestore.Decoder()
        decoder.dateDecodingStrategy = .timestamp
        return snapshot.documents.compactMap {
            try? $0.data(as: Redemption.self, decoder: decoder)
        }
    }

    // MARK: - Listen to All Redemptions

    func listenToAllRedemptions(
        onUpdate: @escaping ([Redemption]) -> Void
    ) -> ListenerRegistration {
        db.collection(redemptionsCol)
            .order(by: "created_at", descending: true)
            .addSnapshotListener { snapshot, _ in
                guard let docs = snapshot?.documents else { return }
                let decoder = Firestore.Decoder()
                decoder.dateDecodingStrategy = .timestamp
                let redemptions = docs.compactMap {
                    try? $0.data(as: Redemption.self, decoder: decoder)
                }
                onUpdate(redemptions)
            }
    }

    // MARK: - Manage Items ← SUBSTITUÍDO

    func addRewardItem(_ item: RewardItem) async throws {
        var data: [String: Any] = [
            "id":           item.id,
            "title":        item.title,
            "description":  item.description,
            "points_cost":  item.pointsCost,
            "category":     item.category.rawValue,
            "is_available": item.isAvailable
        ]
        if let stock = item.stock {
            data["stock"] = stock
        }
        try await db.collection(rewardsCol).document(item.id).setData(data)
    }

    func updateRewardItem(_ item: RewardItem) async throws {
        var data: [String: Any] = [
            "id":           item.id,
            "title":        item.title,
            "description":  item.description,
            "points_cost":  item.pointsCost,
            "category":     item.category.rawValue,
            "is_available": item.isAvailable
        ]
        if let stock = item.stock {
            data["stock"] = stock
        }
        try await db.collection(rewardsCol).document(item.id).setData(data)
    }

    func deleteRewardItem(itemId: String) async throws {
        try await db.collection(rewardsCol).document(itemId).delete()
    }
}
