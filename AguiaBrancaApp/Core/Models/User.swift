// User.swift
// AguiaBrancaApp
//
// Modelo central de usuário. Usa Codable para serialização
// automática com o Firestore. O enum Role garante type-safety
// nos perfis — eliminamos magic strings como "admin", "operator".

import Foundation

// MARK: - Role

/// Define os perfis de acesso do sistema.
/// Cada case mapeia diretamente a um valor string armazenado no Firestore,
/// garantindo consistência entre app e banco sem acoplamento frágil.
enum Role: String, Codable, CaseIterable {
    case operador    = "operador"
    case gestor      = "gestor"
    case lideranca   = "lideranca"

    /// Título legível para exibição na UI.
    var displayName: String {
        switch self {
        case .operador:   return "Operador"
        case .gestor:     return "Gestor"
        case .lideranca:  return "Liderança"
        }
    }
}

// MARK: - AppUser

struct AppUser: Identifiable, Codable, Equatable {

    let id:         String
    let name:       String
    let email:      String
    let role:       Role
    let department: String
    let createdAt:  Date

    // MARK: - Reward Fields (com valores padrão)
    // Default 0/[] para usuários criados antes do sistema de recompensas
    var points:      Int      = 0
    var badges:      [Badge]  = []
    var ideasCount:  Int      = 0

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case email
        case role
        case department
        case createdAt   = "created_at"
        case points
        case badges
        case ideasCount  = "ideas_count"
    }
    
    init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            // Campos obrigatórios — falham se ausentes
            id         = try container.decode(String.self, forKey: .id)
            name       = try container.decode(String.self, forKey: .name)
            email      = try container.decode(String.self, forKey: .email)
            role       = try container.decode(Role.self,   forKey: .role)
            department = try container.decode(String.self, forKey: .department)
            createdAt  = try container.decode(Date.self,   forKey: .createdAt)

            // Campos opcionais — usam fallback se ausentes no Firestore
            points     = (try? container.decode(Int.self,     forKey: .points))     ?? 0
            badges     = (try? container.decode([Badge].self, forKey: .badges))     ?? []
            ideasCount = (try? container.decode(Int.self,     forKey: .ideasCount)) ?? 0
        }
}
