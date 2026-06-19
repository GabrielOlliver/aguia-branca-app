import Foundation
import FirebaseFirestore

// MARK: - BadgeContext

/// Snapshot do estado do usuário no momento da avaliação.
/// Agrega todos os dados necessários para avaliar qualquer badge
/// sem múltiplas chamadas ao Firestore.
struct BadgeContext {
    let user:             AppUser
    let allUserIdeas:     [Idea]
    let implementedIdeas: [Idea]    // status == .aprovada com projeto concluído
    let totalROI:         Double    // soma do ROI confirmado das ideias do usuário
}

// MARK: - BadgeRule

/// Representa uma regra de concessão de badge.
/// `condition` é uma closure pura — sem efeitos colaterais,
/// apenas avalia o contexto e retorna true/false.
struct BadgeRule {
    let badge:     Badge
    let condition: (BadgeContext) -> Bool
}

// MARK: - BadgeEngine

final class BadgeEngine {

    // MARK: - Singleton
    static let shared = BadgeEngine()
    private init() {}

    // MARK: - Rules Registry
    
    private let rules: [BadgeRule] = [

        // MARK: Ideias enviadas
        BadgeRule(badge: .centelha) { context in
            context.allUserIdeas.count >= 1
        },
        BadgeRule(badge: .pensadorSerial) { context in
            context.allUserIdeas.count >= 5
        },

        // MARK: Ideias implementadas
        BadgeRule(badge: .visionario) { context in
            context.implementedIdeas.count >= 1
        },
        BadgeRule(badge: .transformador) { context in
            context.implementedIdeas.count >= 3
        },

        // MARK: ROI
        BadgeRule(badge: .geradoDeValor) { context in
            context.totalROI > 0
        },
        BadgeRule(badge: .milionario) { context in
            context.totalROI >= 1_000_000
        },

        // MARK: Colaboração
        
    ]

    // MARK: - Evaluate

    /// Avalia quais badges o usuário deve receber com base no contexto.
    /// Retorna apenas badges NÃO YET conquistados — sem duplicatas.
    func evaluate(context: BadgeContext) -> [Badge] {
        let alreadyEarned = Set(context.user.badges.map { $0.rawValue })

        return rules
            .filter { rule in
                !alreadyEarned.contains(rule.badge.rawValue) &&
                rule.condition(context)
            }
            .map { $0.badge }
    }
}

// MARK: - BadgeEvaluationService

/// Orquestra a avaliação: busca contexto no Firestore,
/// executa o BadgeEngine e concede os badges merecidos.
/// Separa "buscar dados" de "avaliar regras" — SRP aplicado.
final class BadgeEvaluationService {

    static let shared = BadgeEvaluationService()

    private let db            = Firestore.firestore()
    private let ideaService   = IdeaService.shared
    private let rewardService = RewardService.shared
    private let engine        = BadgeEngine.shared

    private init() {}

    /// Ponto de entrada principal.
    /// Chamado após qualquer ação que possa desbloquear badges.
    func evaluateAndAward(for user: AppUser) async {
        do {
            let context = try await buildContext(for: user)
            let earned  = engine.evaluate(context: context)

            // Concede cada badge merecido em paralelo
            await withTaskGroup(of: Void.self) { group in
                for badge in earned {
                    group.addTask {
                        try? await self.rewardService.awardBadge(
                            to: user.id,
                            badge: badge
                        )
                    }
                }
            }
        } catch {
            // Badge evaluation é não-crítica — falha silenciosa
            // para não interromper o fluxo principal do usuário.
            print("⚠️ BadgeEvaluation falhou: \(error.localizedDescription)")
        }
    }

    // MARK: - Context Builder

    private func buildContext(for user: AppUser) async throws -> BadgeContext {
        // Busca ideias do usuário
        let ideasSnapshot = try await db
            .collection("ideas")
            .whereField("author_id", isEqualTo: user.id)
            .getDocuments()

        let decoder = Firestore.Decoder()
        decoder.dateDecodingStrategy = .timestamp

        let allIdeas = ideasSnapshot.documents.compactMap {
            try? $0.data(as: Idea.self, decoder: decoder)
        }

        // Busca projetos concluídos relacionados às ideias do usuário
        let userIdeaIds = allIdeas.map { $0.id }
        var implementedIdeas: [Idea] = []
        var totalROI: Double = 0

        if !userIdeaIds.isEmpty {
            // Firestore limita whereIn a 30 itens — chunking para segurança
            let chunks = stride(from: 0, to: userIdeaIds.count, by: 30).map {
                Array(userIdeaIds[$0..<min($0 + 30, userIdeaIds.count)])
            }

            for chunk in chunks {
                let projectsSnapshot = try await db
                    .collection("projects")
                    .whereField("idea_id", in: chunk)
                    .whereField("status", isEqualTo: ProjectStatus.concluido.rawValue)
                    .getDocuments()

                let projects = projectsSnapshot.documents.compactMap {
                    try? $0.data(as: Project.self, decoder: decoder)
                }

                // Ideias cujos projetos foram concluídos
                let implementedIdeaIds = Set(projects.map { $0.ideaId })
                implementedIdeas += allIdeas.filter {
                    implementedIdeaIds.contains($0.id)
                }

                // Soma ROI confirmado
                totalROI += projects.compactMap { $0.estimatedROI }.reduce(0, +)
            }
        }

        return BadgeContext(
            user:             user,
            allUserIdeas:     allIdeas,
            implementedIdeas: implementedIdeas,
            totalROI:         totalROI
        )
    }
}
