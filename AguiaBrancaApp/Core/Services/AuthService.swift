import Foundation
import FirebaseAuth
import FirebaseFirestore

// MARK: - Protocol (contrato)

/// Contrato que o AuthService deve cumprir.
/// Permite substituição por MockAuthService em testes unitários.
protocol AuthServiceProtocol {
    var currentFirebaseUserID: String? { get }
    func fetchUserProfile(uid: String) async throws -> AppUser
    func signIn(email: String, password: String) async throws -> AppUser
    func signOut() throws
}

// MARK: - AuthService

final class AuthService: AuthServiceProtocol {

    // Singleton: há apenas uma sessão de Auth por app.
    static let shared = AuthService()

    private let auth = Auth.auth()
    private let db   = Firestore.firestore()

    /// Nome da coleção no Firestore que armazena os perfis.
    private let usersCollection = "users"

    private init() {}

    // MARK: - AuthServiceProtocol

    var currentFirebaseUserID: String? {
        auth.currentUser?.uid
    }

    /// Busca o documento do usuário no Firestore pelo UID.
    /// Lança erro se o documento não existir (usuário sem perfil cadastrado).
    func fetchUserProfile(uid: String) async throws -> AppUser {
        let document = try await db
            .collection(usersCollection)
            .document(uid)
            .getDocument()

        // Usa Firestore's built-in Codable decoding.
        // `serverTimestampBehavior: .estimate` converte Timestamps em Date.
        guard let user = try? document.data(
            as: AppUser.self,
            decoder: {
                let d = Firestore.Decoder()
                d.dateDecodingStrategy = .timestamp
                return d
            }()
        ) else {
            throw AuthError.profileNotFound
        }
        return user
    }

    /// Autentica com email/senha e retorna o perfil completo do Firestore.
    func signIn(email: String, password: String) async throws -> AppUser {
        let result = try await auth.signIn(withEmail: email, password: password)
        return try await fetchUserProfile(uid: result.user.uid)
    }

    /// Encerra a sessão local do Firebase.
    func signOut() throws {
        try auth.signOut()
    }
}

// MARK: - AuthError

/// Erros de domínio da camada de autenticação.
/// Nunca exponha erros brutos do Firebase para a UI —
/// isso mantém a UI desacoplada do SDK.
enum AuthError: LocalizedError {
    case profileNotFound
    case unknownError

    var errorDescription: String? {
        switch self {
        case .profileNotFound:
            return "Perfil de usuário não encontrado. Contate o administrador."
        case .unknownError:
            return "Ocorreu um erro inesperado. Tente novamente."
        }
    }
}
