import SwiftUI

struct IdeaReviewListView: View {

    @StateObject private var viewModel = IdeaReviewListViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Carregando ideias...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.filteredIdeas.isEmpty {
                    emptyState
                } else {
                    ideaList
                }
            }
            .navigationTitle("Ideias para Revisar")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    filterMenu
                }
            }
            .alert(
                "Erro",
                isPresented: .constant(viewModel.actionError != nil),
                actions: { Button("OK") { viewModel.clearError() } },
                message: { Text(viewModel.actionError ?? "") }
            )
        }
        .onAppear   { viewModel.startListening() }
        .onDisappear { viewModel.stopListening() }
    }

    // MARK: - Subviews

    private var ideaList: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                ForEach(viewModel.filteredIdeas) { idea in
                    IdeaReviewRowView(idea: idea) { newStatus in
                        Task { await viewModel.updateStatus(idea: idea, newStatus: newStatus) }
                    }
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            Text("Nenhuma ideia encontrada")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var filterMenu: some View {
        Menu {
            Button("Todas") { viewModel.selectedFilter = nil }
            Divider()
            ForEach(IdeaStatus.allCases, id: \.self) { status in
                Button(status.displayName) { viewModel.selectedFilter = status }
            }
        } label: {
            Label(
                viewModel.selectedFilter?.displayName ?? "Filtrar",
                systemImage: "line.3.horizontal.decrease.circle"
            )
        }
    }
}
