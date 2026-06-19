import SwiftUI

struct ProjectsListView: View {

    @StateObject private var viewModel = ProjectsListViewModel()
    @State private var showingNewProject = false
    let currentUser: AppUser
    let approvedIdeas: [Idea]

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Carregando projetos...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.projects.isEmpty {
                    emptyState
                } else {
                    projectList
                }
            }
            .navigationTitle("Projetos")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNewProject = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showingNewProject) {
                NewProjectView(
                    currentUser: currentUser,
                    approvedIdeas: approvedIdeas
                ) {
                    showingNewProject = false
                }
            }
        }
        .onAppear   { viewModel.startListening() }
        .onDisappear { viewModel.stopListening() }
    }

    private var projectList: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                ForEach(viewModel.projects) { project in
                    ProjectRowView(project: project)
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "folder.badge.plus")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            Text("Nenhum projeto cadastrado")
                .font(.headline)
                .foregroundStyle(.secondary)
            Button {
                showingNewProject = true
            } label: {
                Label("Novo Projeto", systemImage: "plus")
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
