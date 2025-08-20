import Foundation

struct ChoreAssignment: Identifiable, Codable {
    // Storage for the ID - this is required by Identifiable
    // We make it non-optional in the initializer
    var id: String?
    var title: String
    var description: String
    var currentIndex: Int
    var assignedTo: String?
    var assignedName: String?
    var lastUpdated: Date
    var frequency: ChoreFrequency
    
    // Computed property to satisfy Identifiable protocol
    public var _id: String {
        return id ?? UUID().uuidString
    }
    
    // Initialize with explicit ID
    init(id: String? = nil, title: String, description: String, currentIndex: Int, assignedTo: String?, assignedName: String?, lastUpdated: Date, frequency: ChoreFrequency) {
        self.id = id ?? UUID().uuidString // Ensure ID is always set
        self.title = title
        self.description = description
        self.currentIndex = currentIndex
        self.assignedTo = assignedTo
        self.assignedName = assignedName
        self.lastUpdated = lastUpdated
        self.frequency = frequency
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case description
        case currentIndex
        case assignedTo
        case assignedName
        case lastUpdated
        case frequency
    }
}

enum ChoreFrequency: String, Codable, CaseIterable {
    case daily
    case weekly
    case biweekly
    case monthly
    
    var description: String {
        switch self {
        case .daily:
            return "Daily"
        case .weekly:
            return "Weekly"
        case .biweekly:
            return "Bi-weekly"
        case .monthly:
            return "Monthly"
        }
    }
}
