// AguiaBrancaApp.swift
import SwiftUI
import FirebaseCore
import Combine

@main
struct AguiaBrancaApp: App {

    @StateObject private var router = AppRouter()

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environmentObject(router)
        }
    }
}

// MARK: - AppRootView

struct AppRootView: View {

    @EnvironmentObject private var router: AppRouter

    var body: some View {
        Group {
            if router.isLoading {
                splashView
            } else {
                destinationView
            }
        }
        .task {
            await router.resolveInitialDestination()
        }
    }

    @ViewBuilder
    private var destinationView: some View {
        switch router.destination {
        case .login:
            LoginView(router: router)
        case .operatorHome:
            if let user = router.currentUser {
                OperatorHomeView(currentUser: user)
            }
        case .managerHome:
            if let user = router.currentUser {
                ManagerHomeView(currentUser: user)
            }
        case .leadershipHome:
            if let user = router.currentUser {
                LeadershipHomeView(currentUser: user)
            }
        }
    }

    private var splashView: some View {
        VStack(spacing: 16) {
            Image(systemName: "bird.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundStyle(.blue)
            Text("Águia Branca")
                .font(.largeTitle.bold())
            ProgressView()
                .padding(.top, 8)
        }
    }
}
