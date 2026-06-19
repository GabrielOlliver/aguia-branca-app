import SwiftUI

struct StoreView: View {

    @StateObject private var viewModel: StoreViewModel
    let currentUser: AppUser

    init(currentUser: AppUser) {
        self.currentUser = currentUser
        _viewModel = StateObject(
            wrappedValue: StoreViewModel(currentUser: currentUser)
        )
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Carregando loja...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.filteredItems.isEmpty {
                    emptyState
                } else {
                    storeContent
                }
            }
            .navigationTitle("Loja de Inovação")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    categoryFilter
                }
                ToolbarItem(placement: .topBarTrailing) {
                    // Saldo do usuário
                    HStack(spacing: 4) {
                        Image(systemName: "bitcoinsign.circle.fill")
                            .foregroundStyle(.yellow)
                        Text("\(currentUser.points)")
                            .font(.subheadline.bold())
                    }
                }
            }
            .alert(
                "Erro",
                isPresented: .constant(viewModel.errorMessage != nil),
                actions: { Button("OK") { viewModel.clearMessages() } },
                message: { Text(viewModel.errorMessage ?? "") }
            )
            .alert(
                "Sucesso!",
                isPresented: .constant(viewModel.successMessage != nil),
                actions: { Button("OK") { viewModel.clearMessages() } },
                message: { Text(viewModel.successMessage ?? "") }
            )
        }
        .onAppear   { viewModel.startListening() }
        .onDisappear { viewModel.stopListening() }
    }

    // MARK: - Subviews

    private var storeContent: some View {
        ScrollView {
            VStack(spacing: 10) {
                ForEach(viewModel.filteredItems) { item in
                    StoreItemRowView(
                        item: item,
                        userPoints: currentUser.points
                    ) {
                        Task { await viewModel.redeem(item: item) }
                    }
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "cart.badge.questionmark")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            Text("Nenhum item disponível")
                .font(.headline)
                .foregroundStyle(.secondary)
            Text("A liderança ainda não cadastrou itens na loja.")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var categoryFilter: some View {
        Menu {
            Button("Todas as categorias") {
                viewModel.selectedCategory = nil
            }
            Divider()
            ForEach(RewardCategory.allCases, id: \.self) { cat in
                Button {
                    viewModel.selectedCategory = cat
                } label: {
                    Label(cat.displayName, systemImage: cat.icon)
                }
            }
        } label: {
            Label(
                viewModel.selectedCategory?.displayName ?? "Filtrar",
                systemImage: "line.3.horizontal.decrease.circle"
            )
        }
    }
}
