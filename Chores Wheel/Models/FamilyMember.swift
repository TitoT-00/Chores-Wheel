import Foundation
import FirebaseFirestore

struct FamilyMember: Identifiable, Codable, Equatable {
    @DocumentID var id: String?
    var name: String
    var email: String?
    var avatarUrl: String?
    var isAdult: Bool
    var isActive: Bool = true
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case email
        case avatarUrl
        case isAdult
        case isActive
    }
    
    static func == (lhs: FamilyMember, rhs: FamilyMember) -> Bool {
        return lhs.id == rhs.id
    }
}
