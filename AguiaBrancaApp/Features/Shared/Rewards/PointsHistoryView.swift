import SwiftUI

struct PointsHistoryView: View {

    @StateObject private var viewModel: PointsHistoryViewModel
    let currentUser: AppUser

    init(currentUser: AppUser) {
        self.currentUser = currentUser
        _viewModel = StateObject(
            wrappedValue: PointsHistoryViewModel(userId: currentUser.id)
        )
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Carregando histórico...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.transactions.isEmpty {
                    emptyState
                } else {
                    transactionList
                }
            }
            .navigationTitle("Innovation Coins")
            .navigationBarTitleDisplayMode(.large)
        }
        .task { await viewModel.load() }
    }

    // MARK: - Subviews

    private var transactionList: some View {
        List {
            // Header com saldo
            Section {
                balanceCard
            }
            // Histórico
            Section("Histórico de Transações") {
                ForEach(viewModel.transactions) { tx in
                    TransactionRowView(transaction: tx)
                }
            }
        }
    }

    private var balanceCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("Seu saldo atual")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Image(systemName: "bitcoinsign.circle.fill")
                        .foregroundStyle(.yellow)
                        .font(.title2)
                    Text("\(currentUser.points)")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                    Text("coins")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                // Nível de inovação
                Label(
                    currentUser.innovationLevel.displayName,
                    systemImage: currentUser.innovationLevel.icon
                )
                .font(.caption.bold())
                .tint(.accentColor)
            }

            Spacer()

            // Progresso para próximo nível
            if let nextLevel = currentUser.innovationLevel.next {
                VStack(spacing: 6) {
                    CircularProgressView(
                        progress: currentUser.progressToNextLevel
                    )
                    .frame(width: 56, height: 56)
                    Text("→ \(nextLevel.displayName)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 8)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "bitcoinsign.circle")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            Text("Nenhuma transação ainda")
                .font(.headline)
                .foregroundStyle(.secondary)
            Text("Envie sua primeira ideia para ganhar coins!")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - TransactionRowView

struct TransactionRowView: View {

    let transaction: PointTransaction

    var body: some View {
        HStack {
            // Ícone
            Image(systemName: transaction.points > 0 ? "plus.circle.fill" : "minus.circle.fill")
                .foregroundStyle(transaction.points > 0 ? .green : .red)
                .font(.title3)

            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.reason)
                    .font(.subheadline)
                    .lineLimit(2)
                Text(transaction.createdAt.formatted(
                    date: .abbreviated, time: .shortened
                ))
                .font(.caption2)
                .foregroundStyle(.tertiary)
            }

            Spacer()

            // Valor
            Text(transaction.points > 0 ? "+\(transaction.points)" : "\(transaction.points)")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(transaction.points > 0 ? .green : .red)
        }
        .padding(.vertical, 2)
    }
}

// MARK: - CircularProgressView

struct CircularProgressView: View {

    let progress: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.secondary.opacity(0.2), lineWidth: 5)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.accentColor, style: StrokeStyle(
                    lineWidth: 5,
                    lineCap: .round
                ))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut, value: progress)
            Text("\(Int(progress * 100))%")
                .font(.system(size: 11, weight: .bold))
        }
    }
}
