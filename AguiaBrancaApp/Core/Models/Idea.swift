import Foundation

// MARK: - IdeaStatus

/// Ciclo de vida de uma ideia no sistema.
enum IdeaStatus: String, Codable, CaseIterable {
    case rascunho   = "rascunho"
    case emAnalise  = "em_analise"
    case aprovada   = "aprovada"
    case rejeitada  = "rejeitada"

    var displayName: String {
        switch self {
        case .rascunho:  return "Rascunho"
        case .emAnalise: return "Em Análise"
        case .aprovada:  return "Aprovada"
        case .rejeitada: return "Rejeitada"
        }
    }

    var color: String {
        switch self {
        case .rascunho:  return "gray"
        case .emAnalise: return "orange"
        case .aprovada:  return "green"
        case .rejeitada: return "red"
        }
    }
}

// MARK: - IdeaCategory

/// Categorias de classificação da ideia.
enum IdeaCategory: String, Codable, CaseIterable {
    case processo    = "processo"
    case tecnologia  = "tecnologia"
    case pessoas     = "pessoas"
    case custos      = "custos"
    case seguranca   = "seguranca"
    case outro       = "outro"

    var displayName: String {
        switch self {
        case .processo:   return "Processo"
        case .tecnologia: return "Tecnologia"
        case .pessoas:    return "Pessoas"
        case .custos:     return "Custos"
        case .seguranca:  return "Segurança"
        case .outro:      return "Outro"
        }
    }

    var icon: String {
        switch self {
        case .processo:   return "arrow.triangle.2.circlepath"
        case .tecnologia: return "cpu"
        case .pessoas:    return "person.2"
        case .custos:     return "dollarsign.circle"
        case .seguranca:  return "shield"
        case .outro:      return "lightbulb"
        }
    }
}

// MARK: - Idea

/// Representa uma ideia ou problema cadastrado por um Operador.
struct Idea: Identifiable, Codable, Equatable, Hashable {
    let id:           String
    let title:        String
    let description:  String
    let category:     IdeaCategory
    var status:       IdeaStatus
    let authorId:     String
    let authorName:   String
    let department:   String
    let createdAt:    Date
    var updatedAt:    Date

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case description
        case category
        case status
        case authorId     = "author_id"
        case authorName   = "author_name"
        case department
        case createdAt    = "created_at"
        case updatedAt    = "updated_at"
    }
}
