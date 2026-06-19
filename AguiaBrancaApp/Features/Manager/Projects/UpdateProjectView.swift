import SwiftUI
import Combine

// MARK: - ViewModel

@MainActor
final class UpdateProjectViewModel: ObservableObject {

    @Published var progressPercent: Double
    @Published var status:          ProjectStatus
    @Published var actualResult:    String

    @Published private(set) var isLoading:    Bool    = false
    @Published private(set) var errorMessage: String? = nil

    private let project:        Project
    private let projectService: ProjectServiceProtocol
    let onSuccess: () -> Void

    init(
        project: Project,
        projectService: ProjectServiceProtocol? = nil,
        onSuccess: @escaping () -> Void
    ) {
        self.project        = project
        self.projectService = projectService ?? ProjectService.shared
        self.onSuccess      = onSuccess
        // Pré-popula com valores atuais
        self.progressPercent = Double(project.progressPercent)
        self.status          = project.status
        self.actualResult    = project.actualResult ?? ""
    }

    func save() async {
        isLoading    = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try await projectService.updateProject(
                projectId:    project.id,
                status:       status,
                progress:     Int(progressPercent),
                actualResult: actualResult.isEmpty ? nil : actualResult
            )
            onSuccess()
        } catch {
            errorMessage = "Erro ao atualizar projeto. Tente novamente."
        }
    }

    func clearError() { errorMessage = nil }
}

// MARK: - View

struct UpdateProjectView: View {

    @StateObject private var viewModel: UpdateProjectViewModel
    @Environment(\.dismiss) private var dismiss

    init(project: Project, onSuccess: @escaping () -> Void) {
        _viewModel = StateObject(
            wrappedValue: UpdateProjectViewModel(
                project: project,
                onSuccess: onSuccess
            )
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                // Progresso
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Progresso atual")
                                .font(.subheadline)
                            Spacer()
                            Text("\(Int(viewModel.progressPercent))%")
                                .font(.subheadline.bold())
                                .tint(.accentColor)
                        }
                        Slider(
                            value: $viewModel.progressPercent,
                            in: 0...100,
                            step: 5
                        )
                        .tint(.accentColor)
                    }
                    .padding(.vertical, 4)
                } header: { Text("Progresso") }

                // Status
                Section("Status") {
                    Picker("Status", selection: $viewModel.status) {
                        ForEach(ProjectStatus.allCases, id: \.self) { s in
                            Label(s.displayName, systemImage: s.icon)
                                .tag(s)
                        }
                    }
                    .pickerStyle(.menu)
                }

                // Resultado
                Section {
                    TextEditor(text: $viewModel.actualResult)
                        .frame(minHeight: 80)
                } header: { Text("Resultado Alcançado") }
                  footer: { Text("Descreva os resultados obtidos até o momento.") }
            }
            .navigationTitle("Atualizar Projeto")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if viewModel.isLoading {
                        ProgressView()
                    } else {
                        Button("Salvar") {
                            Task { await viewModel.save() }
                        }
                        .fontWeight(.semibold)
                    }
                }
            }
            .alert(
                "Erro",
                isPresented: .constant(viewModel.errorMessage != nil),
                actions: { Button("OK") { viewModel.clearError() } },
                message: { Text(viewModel.errorMessage ?? "") }
            )
        }
    }
}
