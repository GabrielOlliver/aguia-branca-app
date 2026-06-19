import Foundation
import Combine
import FirebaseFirestore

@MainActor
final class StoreViewModel: ObservableObject {

    // MARK: - Output State
    @Published private(set) var items:        [RewardItem] = []
    @Published private(set) var isLoading:    Bool         = true
    @Published private(set) var errorMessage: String?      = nil
    @Published private(set) var successMessage: String?    = nil
    @Published var selectedCategory: RewardCategory?       = nil

    var filteredItems: [RewardItem] {
        guard let cat = selectedCategory else { return items }
        return items.filter { $0.category == cat }
    }

    // MARK: - Dependencies
    private let storeService: StoreServiceProtocol
    private let currentUser:  AppUser
    private var listener:     ListenerRegistration?

    init(
        currentUser: AppUser,
        storeService: StoreServiceProtocol? = nil
    ) {
        self.currentUser  = currentUser
        self.storeService = storeService ?? StoreService.shared
    }

    // MARK: - Lifecycle

    func startListening() {
        isLoading = true
        listener = storeService.listenToRewards { [weak self] items in
            guard let self else { return }
            Task { @MainActor in
                self.items     = items
                self.isLoading = false
            }
        }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
    }

    // MARK: - Actions

    func redeem(item: RewardItem) async {
        guard currentUser.points >= item.pointsCost else {
            errorMessage = "Saldo insuficiente. Você tem \(currentUser.points) coins."
            return
        }

        do {
            try await storeService.redeem(item: item, user: currentUser)
            successMessage = "🎉 \(item.title) resgatado com sucesso!"
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func clearMessages() {
        errorMessage   = nil
        successMessage = nil
    }

    deinit { listener?.remove() }
}
