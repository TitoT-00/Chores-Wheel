import Foundation
import SwiftUI

class LocalStorageService {
    static let shared = LocalStorageService()
    
    private let familyMembersKey = "familyMembers"
    private let choresKey = "chores"
    private let assignmentHistoryKey = "assignmentHistory"
    
    // MARK: - Family Members
    
    func saveFamilyMembers(_ members: [FamilyMember]) {
        if let encoded = try? JSONEncoder().encode(members) {
            UserDefaults.standard.set(encoded, forKey: familyMembersKey)
        }
    }
    
    func loadFamilyMembers() -> [FamilyMember] {
        if let data = UserDefaults.standard.data(forKey: familyMembersKey),
           let members = try? JSONDecoder().decode([FamilyMember].self, from: data) {
            return members
        }
        return []
    }
    
    func addFamilyMember(_ member: FamilyMember) -> Bool {
        var members = loadFamilyMembers()
        members.append(member)
        saveFamilyMembers(members)
        return true
    }
    
    func updateFamilyMember(_ member: FamilyMember) -> Bool {
        var members = loadFamilyMembers()
        if let index = members.firstIndex(where: { $0.id == member.id }) {
            members[index] = member
            saveFamilyMembers(members)
            return true
        }
        return false
    }
    
    func deleteFamilyMember(withId id: String) -> Bool {
        var members = loadFamilyMembers()
        members.removeAll { $0.id == id }
        saveFamilyMembers(members)
        
        // Also remove chores assigned to this family member
        var chores = loadChores()
        chores.removeAll { $0.assignedTo == id }
        saveChores(chores)
        
        return true
    }
    
    // MARK: - Chores
    
    func saveChores(_ chores: [ChoreAssignment]) {
        if let encoded = try? JSONEncoder().encode(chores) {
            UserDefaults.standard.set(encoded, forKey: choresKey)
        }
    }
    
    func loadChores() -> [ChoreAssignment] {
        if let data = UserDefaults.standard.data(forKey: choresKey),
           let chores = try? JSONDecoder().decode([ChoreAssignment].self, from: data) {
            return chores
        }
        return []
    }
    
    func addChore(_ chore: ChoreAssignment) -> Bool {
        var chores = loadChores()
        chores.append(chore)
        saveChores(chores)
        return true
    }
    
    func updateChore(_ chore: ChoreAssignment) -> Bool {
        var chores = loadChores()
        if let index = chores.firstIndex(where: { $0.id == chore.id }) {
            chores[index] = chore
            saveChores(chores)
            return true
        }
        return false
    }
    
    func deleteChore(withId id: String) -> Bool {
        var chores = loadChores()
        chores.removeAll { $0.id == id }
        saveChores(chores)
        return true
    }
    
    func completeChore(withId id: String) -> Bool {
        let chores = loadChores()
        if let index = chores.firstIndex(where: { $0.id == id }) {
            // We don't have isCompleted in ChoreAssignment, so we'll just log it to history
            saveChores(chores)
            
            // Add to assignment history
            if let choreId = chores[index].id, let assignedTo = chores[index].assignedTo {
                let history = AssignmentHistory(
                    id: UUID().uuidString,
                    choreId: choreId,
                    familyMemberId: assignedTo,
                    title: chores[index].title,
                    date: Date()
                )
                let success = addAssignmentHistory(history)
                return success
            }
        }
        return false
    }
    
    // MARK: - Assignment History
    
    func saveAssignmentHistory(_ history: [AssignmentHistory]) {
        if let encoded = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(encoded, forKey: assignmentHistoryKey)
        }
    }
    
    func loadAssignmentHistory() -> [AssignmentHistory] {
        if let data = UserDefaults.standard.data(forKey: assignmentHistoryKey),
           let history = try? JSONDecoder().decode([AssignmentHistory].self, from: data) {
            return history
        }
        return []
    }
    
    func addAssignmentHistory(_ entry: AssignmentHistory) -> Bool {
        var history = loadAssignmentHistory()
        history.append(entry)
        saveAssignmentHistory(history)
        return true
    }
    
    // MARK: - Utilities
    
    func clearAllData() {
        UserDefaults.standard.removeObject(forKey: familyMembersKey)
        UserDefaults.standard.removeObject(forKey: choresKey)
        UserDefaults.standard.removeObject(forKey: assignmentHistoryKey)
    }
    
    func hasSampleData() -> Bool {
        return !loadFamilyMembers().isEmpty || !loadChores().isEmpty
    }
}
