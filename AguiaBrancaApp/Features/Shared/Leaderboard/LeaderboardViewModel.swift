import Foundation
import Combine
import FirebaseFirestore

// MARK: - LeaderboardEntry


struct LeaderboardEntry: Identifiable, Equatable {
    let id:         String
    let name:       String
    let department: String
    let points:     Int
    let badges:     [Badge]
    let level:      InnovationLevel

    /// Posição no ranking (1-based).
    var position: Int = 0
}

// MARK: - LeaderboardViewModel

@MainActor
final class LeaderboardViewModel: ObservableObject {

    // MARK: - Output State
    @Published private(set) var entries:       [LeaderboardEntry] = []
    @Published private(set) var userPosition:  Int?               = nil
    @Published private(set) var isLoading:     Bool               = true
    @Published private(set) var errorMessage:  String?            = nil
    @Published var selectedDepartment:         String?            = nil

    /// Lista de departamentos únicos para o filtro.
    var departments: [String] {
        let all = entries.map { $0.department }
        return Array(Set(all)).sorted()
    }

    /// Entradas filtradas por departamento.
    var filteredEntries: [LeaderboardEntry] {
        guard let dept = selectedDepartment else { return entries }
        return entries
            .filter { $0.department == dept }
            .enumerated()
            .map { index, entry in
                var e = entry
                e.position = index + 1
                return e
            }
    }

    // MARK: - Dependencies
    private let db:          Firestore
    private let currentUser: AppUser
    private var listener:    ListenerRegistration?

    // MARK: - Init
    init(currentUser: AppUser, db: Firestore = .firestore()) {
        self.currentUser = currentUser
        self.db          = db
    }

    // MARK: - Lifecycle

    func startListening() {
        isLoading = true

        listener = db.collection("users")
            .order(by: "points", descending: true)
            .limit(to: 50)        // top 50 para suportar filtro por departamento
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self else { return }
                Task { @MainActor in
                    if let error {
                        self.errorMessage = error.localizedDescription
                        self.isLoading    = false
                        return
                    }
                    guard let documents = snapshot?.documents else { return }
                    self.entries   = self.parseEntries(from: documents)
                    self.isLoading = false
                    await self.fetchUserPosition()
                }
            }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
    }

    // MARK: - Private

    private func parseEntries(from documents: [QueryDocumentSnapshot]) -> [LeaderboardEntry] {
        let decoder = Firestore.Decoder()
        decoder.dateDecodingStrategy = .timestamp

        return documents.enumerated().compactMap { index, doc in
            guard
                let data      = try? doc.data(as: AppUser.self, decoder: decoder)
            else { return nil }

            return LeaderboardEntry(
                id:         data.id,
                name:       data.name,
                department: data.department,
                points:     data.points,
                badges:     data.badges,
                level:      data.innovationLevel,
                position:   index + 1
            )
        }
    }

    /// Conta quantos usuários têm mais pontos que o usuário atual.
    /// Posição = count + 1.
    private func fetchUserPosition() async {
        do {
            let snapshot = try await db.collection("users")
                .whereField("points", isGreaterThan: currentUser.points)
                .count
                .getAggregation(source: .server)

            userPosition = Int(truncating: snapshot.count) + 1
        } catch {
            userPosition = nil
        }
    }

    deinit { listener?.remove() }
}
