import Foundation

struct AssignmentHistory: Identifiable, Codable {
    var id: String? // Will be set in initializer if nil
    var choreId: String
    var familyMemberId: String
    var title: String
    var date: Date
    
    init(id: String? = nil, choreId: String, familyMemberId: String, title: String, date: Date) {
        self.id = id ?? UUID().uuidString
        self.choreId = choreId
        self.familyMemberId = familyMemberId
        self.title = title
        self.date = date
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case choreId
        case familyMemberId
        case title
        case date
    }
}
