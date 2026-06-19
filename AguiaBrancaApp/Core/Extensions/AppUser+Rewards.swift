import Foundation

extension AppUser {

    /// Nível do usuário baseado em pontos acumulados.
    var innovationLevel: InnovationLevel {
        InnovationLevel.level(for: points)
    }

    /// Próximo nível e progresso percentual até ele.
    var progressToNextLevel: Double {
        let current = innovationLevel
        guard let next = current.next else { return 1.0 }
        let range = Double(next.minPoints - current.minPoints)
        let progress = Double(points - current.minPoints)
        return min(progress / range, 1.0)
    }
}

// MARK: - InnovationLevel

/// Níveis de inovação baseados em pontos acumulados.
/// Gamificação de progressão — mantém o usuário engajado
/// mesmo sem badges específicos.
enum InnovationLevel: Int, CaseIterable {
    case aprendiz    = 0   // 0–99
    case explorador  = 1   // 100–499
    case inovador    = 2   // 500–1499
    case visionario  = 3   // 1500–3999
    case pioneiro    = 4   // 4000+

    var displayName: String {
        switch self {
        case .aprendiz:   return "Aprendiz"
        case .explorador: return "Explorador"
        case .inovador:   return "Inovador"
        case .visionario: return "Visionário"
        case .pioneiro:   return "Pioneiro"
        }
    }

    var icon: String {
        switch self {
        case .aprendiz:   return "leaf.fill"
        case .explorador: return "safari.fill"
        case .inovador:   return "lightbulb.fill"
        case .visionario: return "eye.fill"
        case .pioneiro:   return "crown.fill"
        }
    }

    var minPoints: Int {
        switch self {
        case .aprendiz:   return 0
        case .explorador: return 100
        case .inovador:   return 500
        case .visionario: return 1500
        case .pioneiro:   return 4000
        }
    }

    var next: InnovationLevel? {
        let all = InnovationLevel.allCases
        guard let idx = all.firstIndex(of: self),
              idx + 1 < all.count else { return nil }
        return all[idx + 1]
    }

    static func level(for points: Int) -> InnovationLevel {
        InnovationLevel.allCases
            .reversed()
            .first { points >= $0.minPoints } ?? .aprendiz
    }
}
