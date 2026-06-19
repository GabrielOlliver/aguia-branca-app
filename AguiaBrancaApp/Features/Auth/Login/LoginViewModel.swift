import Foundation
import Combine

// MARK: - LoginViewModel

@MainActor
final class LoginViewModel: ObservableObject {

    // MARK: - Input State
    @Published var email:    String = ""
    @Published var password: String = ""

    // MARK: - Output State
    @Published private(set) var isLoading:    Bool    = false
    @Published private(set) var errorMessage: String? = nil

    // MARK: - Dependencies
    private let authService:    AuthServiceProtocol
    private let onLoginSuccess: (AppUser) -> Void

    // MARK: - Init
    init(
        authService: AuthServiceProtocol? = nil,
        onLoginSuccess: @escaping (AppUser) -> Void
    ) {
        self.authService    = authService ?? AuthService.shared
        self.onLoginSuccess = onLoginSuccess
    }

    // MARK: - Actions
    func signIn() async {
        guard validate() else { return }

        isLoading    = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let user = try await authService.signIn(
                email:    email.trimmingCharacters(in: .whitespacesAndNewlines),
                password: password
            )
            onLoginSuccess(user)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func clearError() {
        errorMessage = nil
    }

    // MARK: - Private Validation
    @discardableResult
    private func validate() -> Bool {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedEmail.isEmpty else {
            errorMessage = "Informe seu e-mail corporativo."
            return false
        }
        guard trimmedEmail.contains("@") else {
            errorMessage = "E-mail inválido."
            return false
        }
        guard !password.isEmpty else {
            errorMessage = "Informe sua senha."
            return false
        }
        guard password.count >= 6 else {
            errorMessage = "A senha deve ter no mínimo 6 caracteres."
            return false
        }
        return true
    }
}
