import Foundation

// MARK: - StrategyStatus

enum StrategyStatus: String, Codable, CaseIterable {
    case ativa     = "ativa"
    case arquivada = "arquivada"
    case rascunho  = "rascunho"

    var displayName: String {
        switch self {
        case .ativa:     return "Ativa"
        case .arquivada: return "Arquivada"
        case .rascunho:  return "Rascunho"
        }
    }

    var color: String {
        switch self {
        case .ativa:     return "green"
        case .arquivada: return "gray"
        case .rascunho:  return "orange"
        }
    }
}

// MARK: - Strategy

struct Strategy: Identifiable, Codable, Equatable, Hashable {
    let id:          String
    var title:       String
    var description: String
    var pillars:     [String]     // ex: ["Crescimento", "Eficiência", "Pessoas"]
    var status:      StrategyStatus
    var startDate:   Date
    var endDate:     Date
    let authorId:    String
    let authorName:  String
    let createdAt:   Date
    var updatedAt:   Date

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case description
        case pillars
        case status
        case startDate  = "start_date"
        case endDate    = "end_date"
        case authorId   = "author_id"
        case authorName = "author_name"
        case createdAt  = "created_at"
        case updatedAt  = "updated_at"
    }
}
