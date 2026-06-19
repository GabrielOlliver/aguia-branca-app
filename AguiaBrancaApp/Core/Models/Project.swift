import Foundation

// MARK: - ProjectStatus

enum ProjectStatus: String, Codable, CaseIterable {
    case planejamento  = "planejamento"
    case emExecucao    = "em_execucao"
    case concluido     = "concluido"
    case cancelado     = "cancelado"

    var displayName: String {
        switch self {
        case .planejamento: return "Planejamento"
        case .emExecucao:   return "Em Execução"
        case .concluido:    return "Concluído"
        case .cancelado:    return "Cancelado"
        }
    }

    var icon: String {
        switch self {
        case .planejamento: return "clock"
        case .emExecucao:   return "play.circle.fill"
        case .concluido:    return "checkmark.circle.fill"
        case .cancelado:    return "xmark.circle.fill"
        }
    }

    var color: String {
        switch self {
        case .planejamento: return "blue"
        case .emExecucao:   return "orange"
        case .concluido:    return "green"
        case .cancelado:    return "red"
        }
    }
}

// MARK: - Project

/// Representa um projeto criado a partir de uma ideia aprovada.
struct Project: Identifiable, Codable, Equatable {
    let id:              String
    let title:           String
    let description:     String
    let ideaId:          String       // referência à Idea de origem
    let ideaTitle:       String       // desnormalizado para exibição
    let managerId:       String
    let managerName:     String
    let department:      String
    var status:          ProjectStatus
    var progressPercent: Int          // 0 a 100
    var estimatedROI:    Double?      // valor monetário estimado
    var actualResult:    String?      // descrição do resultado alcançado
    let createdAt:       Date
    var updatedAt:       Date

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case description
        case ideaId          = "idea_id"
        case ideaTitle       = "idea_title"
        case managerId       = "manager_id"
        case managerName     = "manager_name"
        case department
        case status
        case progressPercent = "progress_percent"
        case estimatedROI    = "estimated_roi"
        case actualResult    = "actual_result"
        case createdAt       = "created_at"
        case updatedAt       = "updated_at"
    }
}
