import SwiftUI

struct StrategyRowView: View {

    let strategy: Strategy
    let onEdit:   () -> Void
    let onDelete: () -> Void

    @State private var showingDeleteAlert = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(strategy.title)
                        .font(.system(size: 15, weight: .semibold))
                        .lineLimit(2)
                    Text("\(strategy.startDate.formatted(.dateTime.year().month())) → \(strategy.endDate.formatted(.dateTime.year().month()))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                statusBadge
            }

            // Descrição
            Text(strategy.description)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)

            // Pilares
            if !strategy.pillars.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(strategy.pillars, id: \.self) { pillar in
                            Text(pillar)
                                .font(.caption2)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.accentColor.opacity(0.12))
                                .foregroundStyle(Color.accentColor)
                                .clipShape(Capsule())
                        }
                    }
                }
            }

            // Ações
            HStack {
                Spacer()
                Button("Editar") { onEdit() }
                    .font(.caption.bold())
                    .tint(.accentColor)

                Button("Excluir") { showingDeleteAlert = true }
                    .font(.caption.bold())
                    .tint(.red)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .alert("Excluir estratégia?", isPresented: $showingDeleteAlert) {
            Button("Cancelar", role: .cancel) {}
            Button("Excluir", role: .destructive) { onDelete() }
        } message: {
            Text("Esta ação não pode ser desfeita.")
        }
    }

    private var statusBadge: some View {
        Text(strategy.status.displayName)
            .font(.system(size: 11, weight: .medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(statusColor.opacity(0.15))
            .foregroundStyle(statusColor)
            .clipShape(Capsule())
    }

    private var statusColor: Color {
        switch strategy.status {
        case .ativa:     return .green
        case .arquivada: return .gray
        case .rascunho:  return .orange
        }
    }
}
