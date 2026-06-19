import SwiftUI

struct IdeaReviewRowView: View {

    let idea: Idea
    let onUpdateStatus: (IdeaStatus) -> Void

    @State private var showingActionSheet = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack(alignment: .top) {
                Image(systemName: idea.category.icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 30, height: 30)
                    .background(Color.accentColor)
                    .clipShape(RoundedRectangle(cornerRadius: 7))

                VStack(alignment: .leading, spacing: 2) {
                    Text(idea.title)
                        .font(.system(size: 15, weight: .semibold))
                        .lineLimit(2)
                    Text("\(idea.authorName) · \(idea.department)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                statusBadge
            }

            // Descrição
            Text(idea.description)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(3)

            // Footer
            HStack {
                Text(idea.createdAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)

                Spacer()

                // Botão de ação (só para ideias não finalizadas)
                if idea.status != .aprovada && idea.status != .rejeitada {
                    Button("Avaliar") {
                        showingActionSheet = true
                    }
                    .font(.caption)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
                }
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .confirmationDialog(
            "Atualizar status da ideia",
            isPresented: $showingActionSheet,
            titleVisibility: .visible
        ) {
            Button("✅ Aprovar")         { onUpdateStatus(.aprovada) }
            Button("🔍 Colocar em Análise") { onUpdateStatus(.emAnalise) }
            Button("❌ Rejeitar", role: .destructive) { onUpdateStatus(.rejeitada) }
            Button("Cancelar", role: .cancel) {}
        }
    }

    private var statusBadge: some View {
        Text(idea.status.displayName)
            .font(.system(size: 11, weight: .medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(statusColor.opacity(0.15))
            .foregroundStyle(statusColor)
            .clipShape(Capsule())
    }

    private var statusColor: Color {
        switch idea.status {
        case .rascunho:  return .gray
        case .emAnalise: return .orange
        case .aprovada:  return .green
        case .rejeitada: return .red
        }
    }
}
