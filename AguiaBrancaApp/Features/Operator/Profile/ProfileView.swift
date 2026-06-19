import SwiftUI

struct ProfileView: View {

    let currentUser: AppUser
    @EnvironmentObject private var router: AppRouter
    @State private var showingLogoutAlert = false
    @State private var showingPoints      = false   // ← NOVO

    var body: some View {
        NavigationStack {
            List {

                // MARK: Avatar + Nome
                Section {
                    HStack(spacing: 16) {
                        Circle()
                            .fill(Color.accentColor.gradient)
                            .frame(width: 60, height: 60)
                            .overlay {
                                Text(currentUser.name.prefix(1))
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundStyle(.white)
                            }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(currentUser.name)
                                .font(.headline)
                            Text(currentUser.role.displayName)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 6)
                }

                // MARK: Informações
                Section("Informações") {
                    LabeledContent("E-mail",       value: currentUser.email)
                    LabeledContent("Departamento", value: currentUser.department)
                    LabeledContent("Cargo",        value: currentUser.role.displayName)
                }

                // MARK: Inovação ← NOVA SECTION
                Section("Inovação") {

                    // Saldo de coins
                    HStack {
                        Label("Innovation Coins",
                              systemImage: "bitcoinsign.circle.fill")
                            .foregroundStyle(.yellow)
                        Spacer()
                        Text("\(currentUser.points)")
                            .font(.headline.bold())
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { showingPoints = true }

                    // Nível
                    Label(
                        currentUser.innovationLevel.displayName,
                        systemImage: currentUser.innovationLevel.icon
                    )
                    .tint(.accentColor)

                    // Badges
                    if !currentUser.badges.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(currentUser.badges, id: \.self) { badge in
                                    VStack(spacing: 4) {
                                        Image(systemName: badge.icon)
                                            .font(.title3)
                                            .foregroundStyle(.yellow)
                                        Text(badge.displayName)
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(8)
                                    .background(Color.yellow.opacity(0.1))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .sheet(isPresented: $showingPoints) {
                    PointsHistoryView(currentUser: currentUser)
                }

                // MARK: Logout
                Section {
                    Button(role: .destructive) {
                        showingLogoutAlert = true
                    } label: {
                        Label("Sair da conta",
                              systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .navigationTitle("Perfil")
            .alert("Sair da conta?", isPresented: $showingLogoutAlert) {
                Button("Cancelar", role: .cancel) {}
                Button("Sair", role: .destructive) { router.signOut() }
            } message: {
                Text("Você precisará fazer login novamente.")
            }
        }
    }
}
