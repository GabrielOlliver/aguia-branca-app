import SwiftUI

struct StrategyFormView: View {

    @StateObject private var viewModel: StrategyFormViewModel
    @Environment(\.dismiss) private var dismiss


    init(
        currentUser: AppUser,
        mode: StrategyFormMode = .create,
        onSuccess: @escaping () -> Void
    ) {
        _viewModel = StateObject(
            wrappedValue: StrategyFormViewModel(
                currentUser: currentUser,
                mode: mode,
                onSuccess: onSuccess
            )
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                // Título
                Section {
                    TextField("Ex: Transformação Digital 2026", text: $viewModel.title)
                } header: { Text("Título *") }

                // Descrição
                Section {
                    TextEditor(text: $viewModel.description)
                        .frame(minHeight: 80)
                } header: { Text("Descrição *") }

                // Pilares
                Section {
                    ForEach(viewModel.pillars.indices, id: \.self) { index in
                        HStack {
                            TextField("Ex: Eficiência Operacional",
                                      text: $viewModel.pillars[index])
                            if viewModel.pillars.count > 1 {
                                Button {
                                    viewModel.removePillar(at: index)
                                } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundStyle(.red)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    Button {
                        viewModel.addPillar()
                    } label: {
                        Label("Adicionar Pilar", systemImage: "plus.circle")
                    }
                } header: { Text("Pilares Estratégicos") }
                  footer: { Text("Defina os eixos principais desta estratégia.") }

                // Status
                Section("Status") {
                    Picker("Status", selection: $viewModel.status) {
                        ForEach(StrategyStatus.allCases, id: \.self) { s in
                            Text(s.displayName).tag(s)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                // Período
                Section("Período") {
                    DatePicker(
                        "Início",
                        selection: $viewModel.startDate,
                        displayedComponents: .date
                    )
                    DatePicker(
                        "Término",
                        selection: $viewModel.endDate,
                        in: viewModel.startDate...,
                        displayedComponents: .date
                    )
                }
            }
            .navigationTitle("Estratégia")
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
