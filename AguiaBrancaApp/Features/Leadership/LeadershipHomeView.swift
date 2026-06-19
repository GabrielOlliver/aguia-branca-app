import SwiftUI

struct LeadershipHomeView: View {

    let currentUser: AppUser

    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.fill")
                }

            StrategiesListView(currentUser: currentUser)
                .tabItem {
                    Label("Estratégias", systemImage: "target")
                }
            
            LeaderboardView(currentUser: currentUser)
                .tabItem {
                    Label("Ranking", systemImage: "trophy.fill")
                }
            
            // Liderança vê a loja normal + gerenciamento
            StoreView(currentUser: currentUser)
                .tabItem {
                    Label("Loja", systemImage: "cart.fill")
                }

            ManageStoreView()
                .tabItem {
                    Label("Gerenciar", systemImage: "gearshape.fill")
                }

            ProfileView(currentUser: currentUser)
                .tabItem {
                    Label("Perfil", systemImage: "person.circle.fill")
                }
        }
    }
}
