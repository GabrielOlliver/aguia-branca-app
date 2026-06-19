import SwiftUI

struct NewIdeaView: View {

    @StateObject private var viewModel: NewIdeaViewModel
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focusedField: Field?

    private enum Field { case title, description }

    init(currentUser: AppUser, onSuccess: @escaping () -> Void) {
        _viewModel = StateObject(
            wrappedValue: NewIdeaViewModel(
                currentUser: currentUser,
                onSuccess: onSuccess
            )
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                // Título
                Section {
                    TextField("Ex: Reduzir tempo de carregamento", text: $viewModel.title)
                        .focused($focusedField, equals: .title)
                } header: {
                    Text("Título da Ideia *")
                } footer: {
                    Text("Mínimo 5 caracteres.")
                }

                // Descrição
                Section {
                    TextEditor(text: $viewModel.description)
                        .frame(minHeight: 100)
                        .focused($focusedField, equals: .description)
                } header: {
                    Text("Descrição / Problema *")
                } footer: {
                    Text("Descreva o problema ou a oportunidade de melhoria. Mínimo 20 caracteres.")
                }

                // Categoria
                Section("Categoria") {
                    Picker("Categoria", selection: $viewModel.category) {
                        ForEach(IdeaCategory.allCases, id: \.self) { category in
                            Label(category.displayName, systemImage: category.icon)
                                .tag(category)
                        }
                    }
                    .pickerStyle(.menu)
                }
            }
            .navigationTitle("Nova Ideia")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if viewModel.isLoading {
                        ProgressView()
                    } else {
                        Button("Enviar") {
                            focusedField = nil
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
