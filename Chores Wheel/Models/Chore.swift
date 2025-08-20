//  Chore.swift

import Foundation

struct Chore: Identifiable, Equatable, Codable {
    let id: UUID
    var title: String
    var details: String
    var isCompleted: Bool
    var dueDate: Date?
    var assigned: String
    
    init(id: UUID = UUID(), title: String, details: String = "", isCompleted: Bool = false, dueDate: Date? = nil, assigned: String) {
        self.id = id
        self.title = title
        self.details = details
        self.isCompleted = isCompleted
        self.dueDate = dueDate
        self.assigned = assigned
    }
}
