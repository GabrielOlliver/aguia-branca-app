/// AppRouter.swift
// AguiaBrancaApp

import SwiftUI
import Combine         
import FirebaseAuth

// MARK: - AppDestination

enum AppDestination {
    case login
    case operatorHome
    case managerHome
    case leadershipHome
}

// MARK: - AppRouter

final class AppRouter: ObservableObject {

    @Published private(set) var destination: AppDestination = .login
    @Published private(set) var isLoading: Bool = true
    @Published private(set) var currentUser: AppUser? = nil

    private let authService: AuthServiceProtocol

    init(authService: AuthServiceProtocol = AuthService.shared) {
        self.authService = authService
    }

    // MARK: - Session Check

    func resolveInitialDestination() async {
        defer {
            DispatchQueue.main.async {
                self.isLoading = false
            }
        }

        guard let uid = authService.currentFirebaseUserID else {
            await MainActor.run { destination = .login }
            return
        }

        do {
            let user = try await authService.fetchUserProfile(uid: uid)
            await MainActor.run {
                self.currentUser = user
                self.route(for: user.role) }
        } catch {
            await MainActor.run { destination = .login }
        }
    }

    // MARK: - Post-Login Routing

    func didLogin(user: AppUser) {
        currentUser = user
        route(for: user.role)
    }

    // MARK: - Logout

    func signOut() {
        currentUser = nil
        try? authService.signOut()
        destination = .login
    }

    // MARK: - Private

    private func route(for role: Role) {
        switch role {
        case .operador:  destination = .operatorHome
        case .gestor:    destination = .managerHome
        case .lideranca: destination = .leadershipHome
        }
    }
}
