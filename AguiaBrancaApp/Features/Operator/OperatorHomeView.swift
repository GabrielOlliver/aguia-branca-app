import SwiftUI

struct OperatorHomeView: View {

    let currentUser: AppUser

    var body: some View {
        TabView {
            IdeasListView(currentUser: currentUser)
                .tabItem {
                    Label("Ideias", systemImage: "lightbulb.fill")
                }

            StrategiesReadOnlyView()
                .tabItem {
                    Label("Estratégias", systemImage: "target")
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
    }
}
