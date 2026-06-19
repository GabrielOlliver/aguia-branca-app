import Foundation
import SwiftUI

// MARK: - Badge

/// Conquistas visuais no perfil do usuário.
/// Novos badges podem ser adicionados sem breaking changes
/// pois o rawValue é persistido como string no Firestore.
enum Badge: String, Codable, CaseIterable {

    // Ideias
    case centelha         = "centelha"          // 1ª ideia enviada
    case pensadorSerial   = "pensador_serial"   // 5 ideias enviadas
    case visionario       = "visionario"        // 1 ideia implementada
    case transformador    = "transformador"     // 3 ideias implementadas

    // Colaboração
    case colaborador      = "colaborador"       // comentou na ideia de outro setor
    case mentor           = "mentor"            // ideia de outro melhorou após seu feedback

    // ROI
    case geradoDeValor    = "gerador_de_valor"  // ideia gerou ROI confirmado
    case milionario       = "milionario"        // ideia gerou > R$ 1M de economia

    // Especiais
    case inovadorDoMes    = "inovador_do_mes"   // ranking mensal
    case pitchDay         = "pitch_day"         // apresentou para diretoria

    var displayName: String {
        switch self {
        case .centelha:       return "Centelha"
        case .pensadorSerial: return "Pensador Serial"
        case .visionario:     return "Visionário"
        case .transformador:  return "Transformador"
        case .colaborador:    return "Colaborador"
        case .mentor:         return "Mentor"
        case .geradoDeValor:  return "Gerador de Valor"
        case .milionario:     return "Milionário da Inovação"
        case .inovadorDoMes:  return "Inovador do Mês"
        case .pitchDay:       return "Pitch Day"
        }
    }

    var icon: String {
        switch self {
        case .centelha:       return "bolt.fill"
        case .pensadorSerial: return "brain.head.profile"
        case .visionario:     return "eye.fill"
        case .transformador:  return "arrow.triangle.2.circlepath"
        case .colaborador:    return "person.2.fill"
        case .mentor:         return "star.bubble.fill"
        case .geradoDeValor:  return "dollarsign.circle.fill"
        case .milionario:     return "trophy.fill"
        case .inovadorDoMes:  return "medal.fill"
        case .pitchDay:       return "mic.fill"
        }
    }

    var description: String {
        switch self {
        case .centelha:       return "Enviou sua primeira ideia"
        case .pensadorSerial: return "Enviou 5 ou mais ideias"
        case .visionario:     return "Teve uma ideia implementada"
        case .transformador:  return "Teve 3 ideias implementadas"
        case .colaborador:    return "Colaborou com ideia de outro setor"
        case .mentor:         return "Seu feedback melhorou uma ideia"
        case .geradoDeValor:  return "Ideia gerou ROI confirmado"
        case .milionario:     return "Ideia gerou mais de R$ 1 milhão"
        case .inovadorDoMes:  return "Top inovador do mês"
        case .pitchDay:       return "Apresentou no Pitch Day"
        }
    }

    /// Pontos concedidos ao ganhar o badge.
    var bonusPoints: Int {
        switch self {
        case .centelha:       return 50
        case .pensadorSerial: return 100
        case .visionario:     return 500
        case .transformador:  return 1500
        case .colaborador:    return 30
        case .mentor:         return 80
        case .geradoDeValor:  return 300
        case .milionario:     return 2000
        case .inovadorDoMes:  return 1000
        case .pitchDay:       return 800
        }
    }
}

// MARK: - PointTransaction

/// Registro imutável de cada movimentação de pontos.
/// Armazenado em subcoleção users/{uid}/transactions.
/// Imutável por design — nunca deletamos histórico financeiro.
struct PointTransaction: Identifiable, Codable {
    let id:          String
    let points:      Int           // positivo = ganho, negativo = gasto
    let reason:      String        // descrição legível
    let referenceId: String?       // id da ideia/projeto relacionado
    let createdAt:   Date

    enum CodingKeys: String, CodingKey {
        case id
        case points
        case reason
        case referenceId = "reference_id"
        case createdAt   = "created_at"
    }
}

// MARK: - RewardItem (Lojinha)

/// Item disponível para troca na loja de recompensas.
struct RewardItem: Identifiable, Codable {
    let id:          String
    let title:       String
    let description: String
    let pointsCost:  Int
    let category:    RewardCategory
    let isAvailable: Bool
    let stock:       Int?          // nil = ilimitado

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case description
        case pointsCost  = "points_cost"
        case category
        case isAvailable = "is_available"
        case stock
    }
}

// MARK: - RewardCategory

enum RewardCategory: String, Codable, CaseIterable {
    case qualidadeDeVida = "qualidade_de_vida"
    case vouchers        = "vouchers"
    case brindes         = "brindes"
    case reconhecimento  = "reconhecimento"

    var displayName: String {
        switch self {
        case .qualidadeDeVida: return "Qualidade de Vida"
        case .vouchers:        return "Vouchers"
        case .brindes:         return "Brindes"
        case .reconhecimento:  return "Reconhecimento"
        }
    }

    var icon: String {
        switch self {
        case .qualidadeDeVida: return "heart.fill"
        case .vouchers:        return "creditcard.fill"
        case .brindes:         return "gift.fill"
        case .reconhecimento:  return "star.fill"
        }
    }
}

// MARK: - Redemption

/// Registro de um resgate realizado pelo usuário.
/// Armazenado em redemptions/{redemptionId} no Firestore.
struct Redemption: Identifiable, Codable {
    let id:           String
    let userId:       String
    let userName:     String
    let rewardId:     String
    let rewardTitle:  String
    let pointsSpent:  Int
    let status:       RedemptionStatus
    let createdAt:    Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId       = "user_id"
        case userName     = "user_name"
        case rewardId     = "reward_id"
        case rewardTitle  = "reward_title"
        case pointsSpent  = "points_spent"
        case status
        case createdAt    = "created_at"
    }
}

// MARK: - RedemptionStatus

enum RedemptionStatus: String, Codable {
    case pendente   = "pendente"
    case aprovado   = "aprovado"
    case entregue   = "entregue"
    case cancelado  = "cancelado"

    var displayName: String {
        switch self {
        case .pendente:  return "Pendente"
        case .aprovado:  return "Aprovado"
        case .entregue:  return "Entregue"
        case .cancelado: return "Cancelado"
        }
    }

    var color: Color {
        switch self {
        case .pendente:  return .orange
        case .aprovado:  return .blue
        case .entregue:  return .green
        case .cancelado: return .red
        }
    }
}
