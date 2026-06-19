import SwiftUI

struct LeaderboardView: View {

    @StateObject private var viewModel: LeaderboardViewModel
    let currentUser: AppUser

    init(currentUser: AppUser) {
        self.currentUser = currentUser
        _viewModel = StateObject(
            wrappedValue: LeaderboardViewModel(currentUser: currentUser)
        )
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Carregando ranking...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    leaderboardContent
                }
            }
            .navigationTitle("Ranking de Inovação")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    filterMenu
                }
            }
        }
        .onAppear   { viewModel.startListening() }
        .onDisappear { viewModel.stopListening() }
    }

    // MARK: - Subviews

    private var leaderboardContent: some View {
        ScrollView {
            VStack(spacing: 16) {

                // Card de posição do usuário
                userPositionCard

                // Top 3 em destaque
                if viewModel.filteredEntries.count >= 3 {
                    top3PodiumView
                }

                // Lista completa
                VStack(spacing: 8) {
                    ForEach(viewModel.filteredEntries) { entry in
                        LeaderboardRowView(
                            entry: entry,
                            isCurrentUser: entry.id == currentUser.id
                        )
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - User Position Card

    private var userPositionCard: some View {
        HStack(spacing: 16) {
            // Avatar
            Circle()
                .fill(Color.accentColor.gradient)
                .frame(width: 48, height: 48)
                .overlay {
                    Text(currentUser.name.prefix(1))
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                }

            VStack(alignment: .leading, spacing: 3) {
                Text("Sua posição")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                if let position = viewModel.userPosition {
                    Text("#\(position) no ranking geral")
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                } else {
                    Text("Calculando...")
                        .font(.headline)
                        .foregroundStyle(.white.opacity(0.7))
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                Text("\(currentUser.points)")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.yellow)
                Text("coins")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [Color.accentColor, Color.accentColor.opacity(0.7)],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    // MARK: - Top 3 Podium

    private var top3PodiumView: some View {
        let top3 = Array(viewModel.filteredEntries.prefix(3))

        return HStack(alignment: .bottom, spacing: 8) {
            // 2º lugar
            if top3.count > 1 {
                PodiumItemView(entry: top3[1], height: 80)
            }
            // 1º lugar (mais alto)
            PodiumItemView(entry: top3[0], height: 110)
            // 3º lugar
            if top3.count > 2 {
                PodiumItemView(entry: top3[2], height: 60)
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Filter Menu

    private var filterMenu: some View {
        Menu {
            Button("Todos os departamentos") {
                viewModel.selectedDepartment = nil
            }
            Divider()
            ForEach(viewModel.departments, id: \.self) { dept in
                Button(dept) {
                    viewModel.selectedDepartment = dept
                }
            }
        } label: {
            Label(
                viewModel.selectedDepartment ?? "Filtrar",
                systemImage: "building.2"
            )
        }
    }
}

// MARK: - PodiumItemView

struct PodiumItemView: View {

    let entry:  LeaderboardEntry
    let height: CGFloat

    var body: some View {
        VStack(spacing: 6) {
            // Medalha
            Text(medalEmoji)
                .font(.title2)

            // Avatar
            Circle()
                .fill(podiumColor.opacity(0.2))
                .frame(width: 44, height: 44)
                .overlay {
                    Text(entry.name.prefix(1))
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(podiumColor)
                }

            Text(entry.name.components(separatedBy: " ").first ?? entry.name)
                .font(.caption.bold())
                .lineLimit(1)

            Text("\(entry.points)")
                .font(.caption2)
                .foregroundStyle(.secondary)

            // Base do pódio
            RoundedRectangle(cornerRadius: 8)
                .fill(podiumColor.opacity(0.15))
                .frame(height: height)
                .overlay(alignment: .center) {
                    Text("#\(entry.position)")
                        .font(.headline.bold())
                        .foregroundStyle(podiumColor)
                }
        }
        .frame(maxWidth: .infinity)
    }

    private var medalEmoji: String {
        switch entry.position {
        case 1: return "🥇"
        case 2: return "🥈"
        case 3: return "🥉"
        default: return ""
        }
    }

    private var podiumColor: Color {
        switch entry.position {
        case 1: return .yellow
        case 2: return Color(red: 0.75, green: 0.75, blue: 0.75)
        case 3: return Color(red: 0.8,  green: 0.5,  blue: 0.2)
        default: return .accentColor
        }
    }
}

// MARK: - LeaderboardRowView

struct LeaderboardRowView: View {

    let entry:         LeaderboardEntry
    let isCurrentUser: Bool

    var body: some View {
        HStack(spacing: 12) {
            // Posição
            Text("#\(entry.position)")
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(positionColor)
                .frame(width: 36)

            // Avatar
            Circle()
                .fill(isCurrentUser ? Color.accentColor : Color.secondary.opacity(0.2))
                .frame(width: 40, height: 40)
                .overlay {
                    Text(entry.name.prefix(1))
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(isCurrentUser ? .white : .primary)
                }

            // Info
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(entry.name)
                        .font(.subheadline.bold())
                        .lineLimit(1)
                    if isCurrentUser {
                        Text("(você)")
                            .font(.caption)
                            .tint(.accentColor)
                    }
                }
                Text(entry.department)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            // Nível + Pontos
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(entry.points)")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)

                Label(entry.level.displayName, systemImage: entry.level.icon)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .background(
            isCurrentUser
                ? Color.accentColor.opacity(0.08)
                : Color(.secondarySystemGroupedBackground)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay {
            if isCurrentUser {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.accentColor.opacity(0.4), lineWidth: 1.5)
            }
        }
    }

    private var positionColor: Color {
        switch entry.position {
        case 1: return .yellow
        case 2: return Color(red: 0.75, green: 0.75, blue: 0.75)
        case 3: return Color(red: 0.8,  green: 0.5,  blue: 0.2)
        default: return .secondary
        }
    }
}
