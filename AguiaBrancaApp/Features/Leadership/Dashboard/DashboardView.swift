import SwiftUI

struct DashboardView: View {

    @StateObject private var viewModel = DashboardViewModel()

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Carregando dados...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    dashboardContent
                }
            }
            .navigationTitle("Dashboard")
        }
        .onAppear   { viewModel.startListening() }
        .onDisappear { viewModel.stopListening() }
    }

    // MARK: - Dashboard Content

    private var dashboardContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                // Título
                Text("Visão Geral de Inovação")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)

                // Grid de KPIs
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(viewModel.kpis) { kpi in
                        KPICardView(card: kpi)
                    }
                }
                .padding(.horizontal)

                // ← Inovador do Mês (aparece após os KPIs)
                if let top = viewModel.topInnovator {
                    topInnovatorCard(top)
                }

                // Resumo por status
                projectsSection
            }
            .padding(.vertical)
        }
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - Top Innovator Card ← NOVO

    private func topInnovatorCard(_ entry: LeaderboardEntry) -> some View {
        HStack(spacing: 16) {
            Text("🥇")
                .font(.largeTitle)

            VStack(alignment: .leading, spacing: 4) {
                Text("Inovador do Mês")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(entry.name)
                    .font(.headline.bold())
                Text("\(entry.points) coins · \(entry.department)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(16)
        .background(Color.yellow.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.yellow.opacity(0.3), lineWidth: 1)
        }
        .padding(.horizontal)
    }

    // MARK: - Projects Section

    private var projectsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Resumo por Status")
                .font(.headline)
                .foregroundStyle(.secondary)
                .padding(.horizontal)

            IdeaStatusSummaryView(kpis: viewModel.kpis)
                .padding(.horizontal)
        }
    }
}

// MARK: - KPICardView

struct KPICardView: View {

    let card: KPICard

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: card.icon)
                    .font(.system(size: 20))
                    .foregroundStyle(cardColor)
                Spacer()
            }
            Text(card.value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
            Text(card.title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var cardColor: Color {
        switch card.color {
        case "blue":   return .blue
        case "green":  return .green
        case "orange": return .orange
        case "purple": return .purple
        case "yellow": return .yellow
        default:       return .accentColor
        }
    }
}

// MARK: - IdeaStatusSummaryView

struct IdeaStatusSummaryView: View {

    let kpis: [KPICard]

    var body: some View {
        VStack(spacing: 10) {
            ForEach(kpis.prefix(4)) { kpi in
                HStack {
                    Image(systemName: kpi.icon)
                        .frame(width: 24)
                        .foregroundStyle(.secondary)
                    Text(kpi.title)
                        .font(.subheadline)
                    Spacer()
                    Text(kpi.value)
                        .font(.subheadline.bold())
                }
                .padding(12)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }
}
