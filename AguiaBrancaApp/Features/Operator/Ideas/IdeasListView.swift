import SwiftUI

struct IdeasListView: View {

    @StateObject private var viewModel: IdeasListViewModel
    @State private var showingNewIdea = false
    @State private var newBadge: Badge? = nil
    
    let currentUser: AppUser

    init(currentUser: AppUser) {
        self.currentUser = currentUser
        _viewModel = StateObject(
            wrappedValue: IdeasListViewModel(currentUser: currentUser)
        )
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Carregando ideias...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.filteredIdeas.isEmpty {
                    emptyStateView
                } else {
                    ideasList
                }
            }
            .navigationTitle("Minhas Ideias")
            .toolbar {
                // Filtro
                ToolbarItem(placement: .topBarLeading) {
                    filterMenu
                }
                // Nova Ideia
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNewIdea = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showingNewIdea) {
                NewIdeaView(currentUser: currentUser) {
                    showingNewIdea = false
                }
            }
            .overlay {
                if let badge = newBadge {
                    BadgeShowcaseView(badge: badge) {
                        newBadge = nil
                    }
                    .transition(.opacity)
                    .zIndex(999)
                }
            }
            .animation(.easeInOut, value: newBadge != nil)
        }
        .onAppear  { viewModel.startListening() }
        .onDisappear { viewModel.stopListening() }
    }

    // MARK: - Subviews

    private var ideasList: some View {
        List {
            ForEach(viewModel.filteredIdeas) { idea in
                IdeaRowView(idea: idea)
                    .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                    .listRowBackground(Color.clear)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            viewModel.deleteIdea(idea)
                        } label: {
                            Label("Excluir", systemImage: "trash")
                        }
                    }
            }
        }
        .listStyle(.plain)
        .background(Color(.systemGroupedBackground))
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "lightbulb.slash")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)

            Text(viewModel.selectedFilter == nil
                 ? "Nenhuma ideia cadastrada"
                 : "Nenhuma ideia com este status")
                .font(.headline)
                .foregroundStyle(.secondary)

            Button {
                showingNewIdea = true
            } label: {
                Label("Cadastrar Ideia", systemImage: "plus")
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var filterMenu: some View {
        Menu {
            Button("Todas") { viewModel.selectedFilter = nil }
            Divider()
            ForEach(IdeaStatus.allCases, id: \.self) { status in
                Button(status.displayName) {
                    viewModel.selectedFilter = status
                }
            }
        } label: {
            Label(
                viewModel.selectedFilter?.displayName ?? "Filtrar",
                systemImage: "line.3.horizontal.decrease.circle"
            )
        }
    }
}
