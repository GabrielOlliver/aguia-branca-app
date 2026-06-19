import Foundation
import Combine
import FirebaseFirestore

@MainActor
final class ManageStoreViewModel: ObservableObject {

    // MARK: - State
    @Published private(set) var items:        [RewardItem] = []
    @Published private(set) var redemptions:  [Redemption] = []
    @Published private(set) var isLoading:    Bool         = true
    @Published private(set) var errorMessage: String?      = nil

    // Form state
    @Published var formTitle:       String          = ""
    @Published var formDescription: String          = ""
    @Published var formCost:        String          = ""
    @Published var formCategory:    RewardCategory  = .vouchers
    @Published var formStock:       String          = ""
    @Published var formHasStock:    Bool            = false
    @Published var showingForm:     Bool            = false

    // MARK: - Dependencies
    private let storeService: StoreServiceProtocol
    private var itemsListener:       ListenerRegistration?
    private var redemptionsListener: ListenerRegistration?

    init(storeService: StoreServiceProtocol? = nil) {
        self.storeService = storeService ?? StoreService.shared
    }

    // MARK: - Lifecycle

    func startListening() {
        isLoading = true

        itemsListener = storeService.listenToRewards { [weak self] items in
            guard let self else { return }
            Task { @MainActor in
                self.items     = items
                self.isLoading = false
            }
        }

        redemptionsListener = storeService.listenToAllRedemptions { [weak self] redemptions in
            guard let self else { return }
            Task { @MainActor in self.redemptions = redemptions }
        }
    }

    func stopListening() {
        itemsListener?.remove()
        redemptionsListener?.remove()
    }

    // MARK: - Actions

    func saveItem() async {
        guard !formTitle.isEmpty,
              let cost = Int(formCost), cost > 0 else {
            errorMessage = "Preencha título e custo válido."
            return
        }

        let stock = formHasStock ? Int(formStock) : nil
        let item  = RewardItem(
            id:          UUID().uuidString,
            title:       formTitle.trimmingCharacters(in: .whitespacesAndNewlines),
            description: formDescription.trimmingCharacters(in: .whitespacesAndNewlines),
            pointsCost:  cost,
            category:    formCategory,
            isAvailable: true,
            stock:       stock
        )

        do {
            try await storeService.addRewardItem(item)
            clearForm()
            showingForm = false
        } catch {
            errorMessage = "Erro ao salvar item."
        }
    }

    func deleteItem(_ item: RewardItem) async {
        do {
            try await storeService.deleteRewardItem(itemId: item.id)
        } catch {
            errorMessage = "Erro ao excluir item."
        }
    }

    func clearForm() {
        formTitle       = ""
        formDescription = ""
        formCost        = ""
        formCategory    = .vouchers
        formStock       = ""
        formHasStock    = false
    }

    func clearError() { errorMessage = nil }

    deinit {
        itemsListener?.remove()
        redemptionsListener?.remove()
    }
}
