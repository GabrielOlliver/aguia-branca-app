import SwiftUI

struct ManageStoreView: View {

    @StateObject private var viewModel = ManageStoreViewModel()

    var body: some View {
        NavigationStack {
            List {
                // Itens da loja
                Section("Itens Disponíveis (\(viewModel.items.count))") {
                    if viewModel.items.isEmpty {
                        Text("Nenhum item cadastrado")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.items) { item in
                            ManageStoreRowView(item: item) {
                                Task { await viewModel.deleteItem(item) }
                            }
                        }
                    }
                }

                // Resgates pendentes
                let pending = viewModel.redemptions.filter {
                    $0.status == .pendente
                }
                if !pending.isEmpty {
                    Section("Resgates Pendentes (\(pending.count))") {
                        ForEach(pending) { redemption in
                            RedemptionManageRowView(redemption: redemption)
                        }
                    }
                }
            }
            .navigationTitle("Gerenciar Loja")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.showingForm = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingForm) {
                addItemForm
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

    // MARK: - Add Item Form

    private var addItemForm: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Ex: Day Off", text: $viewModel.formTitle)
                } header: { Text("Título *") }

                Section {
                    TextEditor(text: $viewModel.formDescription)
                        .frame(minHeight: 60)
                } header: { Text("Descrição") }

                Section("Categoria") {
                    Picker("Categoria", selection: $viewModel.formCategory) {
                        ForEach(RewardCategory.allCases, id: \.self) { cat in
                            Label(cat.displayName, systemImage: cat.icon).tag(cat)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section {
                    HStack {
                        Image(systemName: "bitcoinsign.circle.fill")
                            .foregroundStyle(.yellow)
                        TextField("Ex: 2000", text: $viewModel.formCost)
                            .keyboardType(.numberPad)
                    }
                } header: { Text("Custo em Coins *") }

                Section {
                    Toggle("Estoque limitado", isOn: $viewModel.formHasStock)
                    if viewModel.formHasStock {
                        TextField("Quantidade", text: $viewModel.formStock)
                            .keyboardType(.numberPad)
                    }
                } header: { Text("Estoque") }
            }
            .navigationTitle("Novo Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        viewModel.clearForm()
                        viewModel.showingForm = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        Task { await viewModel.saveItem() }
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

// MARK: - ManageStoreRowView

struct ManageStoreRowView: View {
    let item:     RewardItem
    let onDelete: () -> Void

    @State private var showingDelete = false

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(item.title)
                    .font(.subheadline.bold())
                HStack(spacing: 4) {
                    Image(systemName: "bitcoinsign.circle.fill")
                        .foregroundStyle(.yellow)
                        .font(.caption)
                    Text("\(item.pointsCost) coins")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if let stock = item.stock {
                        Text("· \(stock) em estoque")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            Spacer()
            Button {
                showingDelete = true
            } label: {
                Image(systemName: "trash")
                    .foregroundStyle(.red)
            }
            .buttonStyle(.plain)
        }
        .alert("Excluir item?", isPresented: $showingDelete) {
            Button("Cancelar", role: .cancel) {}
            Button("Excluir", role: .destructive) { onDelete() }
        }
    }
}

// MARK: - RedemptionManageRowView

struct RedemptionManageRowView: View {
    let redemption: Redemption

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(redemption.rewardTitle)
                .font(.subheadline.bold())
            Text("\(redemption.userName) · \(redemption.pointsSpent) coins")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(redemption.createdAt.formatted(
                date: .abbreviated, time: .shortened
            ))
            .font(.caption2)
            .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 2)
    }
}
