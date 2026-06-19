import SwiftUI

struct ManagerHomeView: View {

    let currentUser: AppUser
    @StateObject private var ideasVM = IdeaReviewListViewModel()

    private var approvedIdeas: [Idea] {
        ideasVM.ideas.filter { $0.status == .aprovada }
    }

    // ← SUBSTITUA o body inteiro por este:
    var body: some View {
        TabView {
            IdeaReviewListView()
                .tabItem {
                    Label("Ideias", systemImage: "lightbulb.fill")
                }

            StrategiesReadOnlyView()
                .tabItem {
                    Label("Estratégias", systemImage: "target")
                }

            ProjectsListView(
                currentUser: currentUser,
                approvedIdeas: approvedIdeas
            )
            .tabItem {
                Label("Projetos", systemImage: "folder.fill")
            }
            
            LeaderboardView(currentUser: currentUser)
                .tabItem {
                    Label("Ranking", systemImage: "trophy.fill")
                }
            
            StoreView(currentUser: currentUser)
                .tabItem {
                    Label("Loja", systemImage: "cart.fill")
                }

            ProfileView(currentUser: currentUser)
                .tabItem {
                    Label("Perfil", systemImage: "person.circle.fill")
                }
        }
        .onAppear { ideasVM.startListening() }
    }
}
