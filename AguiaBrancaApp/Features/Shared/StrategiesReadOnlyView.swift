import SwiftUI
import FirebaseFirestore
import Combine

// MARK: - ViewModel

@MainActor
final class StrategiesReadOnlyViewModel: ObservableObject {

    @Published private(set) var strategies: [Strategy] = []
    @Published private(set) var isLoading:  Bool       = true

    /// Filtra apenas estratégias ativas por padrão
    var activeStrategies: [Strategy] {
        strategies.filter { $0.status == .ativa }
    }

    var archivedStrategies: [Strategy] {
        strategies.filter { $0.status == .arquivada }
    }

    private let strategyService: StrategyServiceProtocol
    private var listener: ListenerRegistration?

    init(strategyService: StrategyServiceProtocol? = nil) {
        self.strategyService = strategyService ?? StrategyService.shared
    }

    func startListening() {
        isLoading = true
        listener = strategyService.listenToStrategies { [weak self] strategies in
            guard let self else { return }
            Task { @MainActor in
                self.strategies = strategies
                self.isLoading  = false
            }
        }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
    }

    deinit { listener?.remove() }
}

// MARK: - View

struct StrategiesReadOnlyView: View {

    @StateObject private var viewModel = StrategiesReadOnlyViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Carregando estratégias...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.strategies.isEmpty {
                    emptyState
                } else {
                    strategyList
                }
            }
            .navigationTitle("Estratégias")
        }
        .onAppear   { viewModel.startListening() }
        .onDisappear { viewModel.stopListening() }
    }

    // MARK: - Subviews

    private var strategyList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // Estratégias Ativas
                if !viewModel.activeStrategies.isEmpty {
                    sectionHeader("Ativas", count: viewModel.activeStrategies.count)
                    ForEach(viewModel.activeStrategies) { strategy in
                        StrategyReadOnlyRowView(strategy: strategy)
                    }
                }

                // Estratégias Arquivadas
                if !viewModel.archivedStrategies.isEmpty {
                    sectionHeader("Arquivadas", count: viewModel.archivedStrategies.count)
                    ForEach(viewModel.archivedStrategies) { strategy in
                        StrategyReadOnlyRowView(strategy: strategy)
                    }
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }

    private func sectionHeader(_ title: String, count: Int) -> some View {
        HStack {
            Text(title)
                .font(.headline)
            Spacer()
            Text("\(count)")
                .font(.caption.bold())
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Color.secondary.opacity(0.15))
                .clipShape(Capsule())
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "target")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            Text("Nenhuma estratégia disponível")
                .font(.headline)
                .foregroundStyle(.secondary)
            Text("A liderança ainda não cadastrou estratégias.")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - StrategyReadOnlyRowView

struct StrategyReadOnlyRowView: View {

    let strategy: Strategy
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header — sempre visível
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(strategy.title)
                        .font(.system(size: 15, weight: .semibold))
                        .lineLimit(isExpanded ? nil : 2)

                    Text(
                        "\(strategy.startDate.formatted(.dateTime.year().month())) → " +
                        "\(strategy.endDate.formatted(.dateTime.year().month()))"
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                Spacer()

                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .contentShape(Rectangle())
            .onTapGesture { withAnimation(.easeInOut(duration: 0.2)) { isExpanded.toggle() } }

            // Conteúdo expandido
            if isExpanded {
                Text(strategy.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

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
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
