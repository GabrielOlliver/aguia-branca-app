import SwiftUI

struct NewProjectView: View {

    @StateObject private var viewModel: NewProjectViewModel
    @Environment(\.dismiss) private var dismiss

    init(currentUser: AppUser, approvedIdeas: [Idea], onSuccess: @escaping () -> Void) {
        _viewModel = StateObject(
            wrappedValue: NewProjectViewModel(
                currentUser: currentUser,
                approvedIdeas: approvedIdeas,
                onSuccess: onSuccess
            )
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Ex: Automação de check-in", text: $viewModel.title)
                } header: { Text("Título do Projeto *") }

                Section {
                    TextEditor(text: $viewModel.description)
                        .frame(minHeight: 80)
                } header: { Text("Descrição *") }

                Section {
                    if viewModel.approvedIdeas.isEmpty {
                        Text("Nenhuma ideia aprovada disponível.")
                            .foregroundStyle(.secondary)
                    } else {
                        Picker("Ideia de origem", selection: $viewModel.selectedIdea) {
                            Text("Selecione...").tag(Optional<Idea>.none)
                            ForEach(viewModel.approvedIdeas) { idea in
                                Text(idea.title).tag(Optional(idea))
                            }
                        }
                        .pickerStyle(.menu)
                    }
                } header: { Text("Ideia de Origem *") }

                Section {
                    HStack {
                        Text("R$")
                            .foregroundStyle(.secondary)
                        TextField("0,00", text: $viewModel.estimatedROI)
                            .keyboardType(.decimalPad)
                    }
                } header: { Text("ROI Estimado (opcional)") }
                  footer: { Text("Valor monetário esperado de retorno ou economia.") }
            }
            .navigationTitle("Novo Projeto")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if viewModel.isLoading {
                        ProgressView()
                    } else {
                        Button("Criar") {
                            Task { await viewModel.submit() }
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
