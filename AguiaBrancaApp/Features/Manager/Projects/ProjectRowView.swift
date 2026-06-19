import SwiftUI

struct ProjectRowView: View {

    let project: Project
    @State private var showingUpdate = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(project.title)
                        .font(.system(size: 15, weight: .semibold))
                        .lineLimit(2)
                    Text("Origem: \(project.ideaTitle)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer()
                statusBadge
            }

            // Barra de progresso
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Progresso")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(project.progressPercent)%")
                        .font(.caption2.bold())
                }
                ProgressView(value: Double(project.progressPercent), total: 100)
                    .tint(project.progressPercent < 50 ? .orange : .green)
            }

            // ROI
            if let roi = project.estimatedROI, roi > 0 {
                HStack {
                    Image(systemName: "dollarsign.circle.fill")
                        .foregroundStyle(.green)
                        .font(.caption)
                    Text("ROI estimado: R$ \(roi, format: .number.precision(.fractionLength(2)))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            // Resultado alcançado
            if let result = project.actualResult, !result.isEmpty {
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "checkmark.bubble.fill")
                        .foregroundStyle(.green)
                        .font(.caption)
                    Text(result)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }

            // Botão atualizar
            HStack {
                Spacer()
                Button("Atualizar Progresso") {
                    showingUpdate = true
                }
                .font(.caption.bold())
                .tint(.accentColor)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .sheet(isPresented: $showingUpdate) {
            UpdateProjectView(project: project) {
                showingUpdate = false
            }
        }
    }

    private var statusBadge: some View {
        Label(project.status.displayName, systemImage: project.status.icon)
            .font(.system(size: 11, weight: .medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(statusColor.opacity(0.15))
            .foregroundStyle(statusColor)
            .clipShape(Capsule())
    }

    private var statusColor: Color {
        switch project.status {
        case .planejamento: return .blue
        case .emExecucao:   return .orange
        case .concluido:    return .green
        case .cancelado:    return .red
        }
    }
}
