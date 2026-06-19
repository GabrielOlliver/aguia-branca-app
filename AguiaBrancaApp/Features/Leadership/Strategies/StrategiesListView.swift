import SwiftUI

struct StrategiesListView: View {

    @StateObject private var viewModel = StrategiesListViewModel()
    @State private var showingForm     = false
    @State private var strategyToEdit: Strategy? = nil
    let currentUser: AppUser

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Carregando estratégias...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.strategies.isEmpty {
                    emptyState
                } else {
                    strategyList
                }
            }
            .navigationTitle("Estratégias")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        strategyToEdit = nil
                        showingForm    = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showingForm) {
                StrategyFormView(
                    currentUser: currentUser,
                    mode: strategyToEdit.map { .edit($0) } ?? .create
                ) {
                    showingForm = false
                }
            }
            .alert(
                "Erro",
                isPresented: .constant(viewModel.errorMessage != nil),
                actions: { Button("OK") { viewModel.clearError() } },
                message: { Text(viewModel.errorMessage ?? "") }
            )
        }
        .onAppear   { viewModel.startListening() }
        .onDisappear { viewModel.stopListening() }
    }

    private var strategyList: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                ForEach(viewModel.strategies) { strategy in
                    StrategyRowView(
                        strategy: strategy,
                        onEdit: {
                            strategyToEdit = strategy
                            showingForm    = true
                        },
                        onDelete: {
                            Task { await viewModel.delete(strategy: strategy) }
                        }
                    )
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "target")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            Text("Nenhuma estratégia cadastrada")
                .font(.headline)
                .foregroundStyle(.secondary)
            Button {
                showingForm = true
            } label: {
                Label("Nova Estratégia", systemImage: "plus")
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
