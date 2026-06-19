import SwiftUI

struct StoreItemRowView: View {

    let item:          RewardItem
    let userPoints:    Int
    let onRedeem:      () -> Void

    @State private var showingConfirm = false

    private var canAfford: Bool { userPoints >= item.pointsCost }
    private var isOutOfStock: Bool {
        if let stock = item.stock { return stock <= 0 }
        return false
    }
    private var isDisabled: Bool { !canAfford || isOutOfStock }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                // Ícone categoria
                Image(systemName: item.category.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(categoryColor)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 3) {
                    Text(item.title)
                        .font(.system(size: 15, weight: .semibold))
                        .lineLimit(2)
                    Text(item.category.displayName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                // Estoque
                if let stock = item.stock {
                    Text(stock <= 0 ? "Esgotado" : "\(stock) disponíveis")
                        .font(.caption2.bold())
                        .foregroundStyle(stock <= 0 ? .red : .secondary)
                }
            }

            Text(item.description)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)

            HStack {
                // Custo em coins
                HStack(spacing: 4) {
                    Image(systemName: "bitcoinsign.circle.fill")
                        .foregroundStyle(.yellow)
                    Text("\(item.pointsCost) coins")
                        .font(.subheadline.bold())
                }

                Spacer()

                // Botão resgatar
                Button("Resgatar") {
                    showingConfirm = true
                }
                .font(.subheadline.bold())
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isDisabled ? Color.secondary.opacity(0.2) : Color.accentColor)
                .foregroundStyle(isDisabled ? Color.secondary : Color.white)
                .clipShape(Capsule())
                .disabled(isDisabled)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .opacity(isOutOfStock ? 0.6 : 1.0)
        .confirmationDialog(
            "Resgatar \(item.title)?",
            isPresented: $showingConfirm,
            titleVisibility: .visible
        ) {
            Button("Confirmar — \(item.pointsCost) coins") { onRedeem() }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Você tem \(userPoints) coins. Após o resgate terá \(userPoints - item.pointsCost) coins.")
        }
    }

    private var categoryColor: Color {
        switch item.category {
        case .qualidadeDeVida: return .green
        case .vouchers:        return .blue
        case .brindes:         return .purple
        case .reconhecimento:  return .orange
        }
    }
}
