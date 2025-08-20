import Foundation

/// Provides sample data for the app
class SampleData {
    /// Shared instance for easy access
    static let shared = SampleData()
    
    private let localStorageService = LocalStorageService.shared
    
    /// Sample family members
    let familyMembers: [FamilyMember] = [
        FamilyMember(
            id: nil,
            name: "John Smith",
            email: "john@example.com",
            avatarUrl: nil,
            isAdult: true,
            isActive: true
        ),
        FamilyMember(
            id: nil,
            name: "Emma Smith",
            email: "emma@example.com",
            avatarUrl: nil,
            isAdult: true,
            isActive: true
        ),
        FamilyMember(
            id: nil,
            name: "Michael Smith",
            email: "michael@example.com",
            avatarUrl: nil,
            isAdult: false,
            isActive: true
        ),
        FamilyMember(
            id: nil,
            name: "Sophia Smith",
            email: "sophia@example.com",
            avatarUrl: nil,
            isAdult: false,
            isActive: true
        )
    ]
    
    /// Sample chores
    let chores: [ChoreAssignment] = [
        ChoreAssignment(
            id: nil,
            title: "Take out trash",
            description: "Empty all trash bins and take to the curb on pickup day",
            currentIndex: 0,
            assignedTo: nil,  // Will be updated after family members are created
            assignedName: "John Smith",
            lastUpdated: Date(),
            frequency: .weekly
        ),
        ChoreAssignment(
            id: nil,
            title: "Do dishes",
            description: "Wash dishes after dinner and put them away",
            currentIndex: 1,
            assignedTo: nil,
            assignedName: "Emma Smith",
            lastUpdated: Date(),
            frequency: .daily
        ),
        ChoreAssignment(
            id: nil,
            title: "Vacuum living room",
            description: "Vacuum the carpet and clean under furniture",
            currentIndex: 2,
            assignedTo: nil,
            assignedName: "Michael Smith",
            lastUpdated: Date(),
            frequency: .weekly
        ),
        ChoreAssignment(
            id: nil,
            title: "Clean bathroom",
            description: "Clean toilet, sink, shower, and floor",
            currentIndex: 3,
            assignedTo: nil,
            assignedName: "Sophia Smith",
            lastUpdated: Date(),
            frequency: .biweekly
        ),
        ChoreAssignment(
            id: nil,
            title: "Mow lawn",
            description: "Mow the front and back yard",
            currentIndex: 0,
            assignedTo: nil,
            assignedName: "John Smith",
            lastUpdated: Date(),
            frequency: .biweekly
        )
    ]
    
    /// Sample assignment history templates (not actual instances)
    /// These will be used to create proper AssignmentHistory objects when loading sample data
    private struct HistoryTemplate {
        let choreName: String
        let assigneeName: String
        let timestamp: Date
    }
    
    private let historyTemplates: [HistoryTemplate] = [
        HistoryTemplate(
            choreName: "Take out trash",
            assigneeName: "John Smith",
            timestamp: Date().addingTimeInterval(-86400) // Yesterday
        ),
        HistoryTemplate(
            choreName: "Do dishes",
            assigneeName: "Emma Smith",
            timestamp: Date().addingTimeInterval(-43200) // 12 hours ago
        ),
        HistoryTemplate(
            choreName: "Vacuum living room",
            assigneeName: "Michael Smith",
            timestamp: Date().addingTimeInterval(-604800) // 1 week ago
        )
    ]
    
    /// Loads all sample data into local storage
    /// - Parameter completion: Callback when all data is loaded
    func loadAllSampleData(completion: @escaping (Error?) -> Void) {
        // Check if sample data already exists
        if localStorageService.hasSampleData() {
            completion(nil)
            return
        }
        
        // Create family members with IDs
        let createdFamilyMembers = familyMembers.map { member in
            var updatedMember = member
            updatedMember.id = UUID().uuidString
            return updatedMember
        }
        
        // Save family members to local storage
        localStorageService.saveFamilyMembers(createdFamilyMembers)
        
        // Create chores with IDs and assign to family members
        var createdChores = [ChoreAssignment]()
        
        for (index, chore) in chores.enumerated() {
            var updatedChore = chore
            updatedChore.id = UUID().uuidString
            
            // Assign to family member by name or index
            if let assignedName = chore.assignedName,
               let member = createdFamilyMembers.first(where: { $0.name == assignedName }) {
                updatedChore.assignedTo = member.id
            } else if index < createdFamilyMembers.count {
                // Fallback: assign by index
                updatedChore.assignedTo = createdFamilyMembers[index].id
                updatedChore.assignedName = createdFamilyMembers[index].name
            }
            
            createdChores.append(updatedChore)
        }
        
        // Save chores to local storage
        localStorageService.saveChores(createdChores)
        
        // Create and save assignment history
        createAssignmentHistory(withChores: createdChores, familyMembers: createdFamilyMembers)
        
        completion(nil)
    }
    
    /// Helper method to create assignment history entries
    private func createAssignmentHistory(withChores chores: [ChoreAssignment], familyMembers: [FamilyMember]) {
        // Map names to IDs
        var choreNameToId = [String: String]()
        for chore in chores {
            if let id = chore.id {
                choreNameToId[chore.title] = id
            }
        }
        
        var memberNameToId = [String: String]()
        for member in familyMembers {
            if let id = member.id {
                memberNameToId[member.name] = id
            }
        }
        
        var historyEntries = [AssignmentHistory]()
        
        for template in historyTemplates {
            // Only create history entries if we have valid IDs
            if let choreId = choreNameToId[template.choreName],
               let assigneeId = memberNameToId[template.assigneeName] {
                
                let history = AssignmentHistory(
                    id: UUID().uuidString,
                    choreId: choreId,
                    familyMemberId: assigneeId,
                    title: template.choreName,
                    date: template.timestamp
                )
                
                historyEntries.append(history)
            }
        }
        
        // Save all history entries to local storage
        localStorageService.saveAssignmentHistory(historyEntries)
    }
    
    /// Clears all data from local storage
    /// - Parameter completion: Callback when all data is cleared
    func clearAllData(completion: @escaping (Error?) -> Void) {
        localStorageService.clearAllData()
        completion(nil)
    }
}
