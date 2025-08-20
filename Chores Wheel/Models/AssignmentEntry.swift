import Foundation
import FirebaseFirestore

struct AssignmentEntry: Identifiable, Codable {
    @DocumentID var id: String?
    var choreId: String?
    var familyMemberId: String?
    var title: String
    var date: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case choreId
        case familyMemberId
        case title
        case date
    }
}
