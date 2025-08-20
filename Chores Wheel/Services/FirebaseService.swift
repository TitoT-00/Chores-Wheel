import Foundation
import Firebase
import FirebaseFirestore
import FirebaseAuth

class FirebaseService {
    static let shared = FirebaseService()
    private let db = Firestore.firestore()
    
    private init() {}
    
    // MARK: - Family Members
    
    func fetchFamilyMembers(completion: @escaping ([FamilyMember]?, Error?) -> Void) {
        db.collection("familyMembers").getDocuments { (snapshot, error) in
            if let error = error {
                completion(nil, error)
                return
            }
            
            guard let documents = snapshot?.documents else {
                completion([], nil)
                return
            }
            
            let familyMembers = documents.compactMap { document -> FamilyMember? in
                do {
                    return try document.data(as: FamilyMember.self)
                } catch {
                    print("Error decoding family member: \(error)")
                    return nil
                }
            }
            
            completion(familyMembers, nil)
        }
    }
    
    func observeFamilyMembers(completion: @escaping ([FamilyMember]?, Error?) -> Void) -> ListenerRegistration {
        return db.collection("familyMembers").addSnapshotListener { (snapshot, error) in
            if let error = error {
                completion(nil, error)
                return
            }
            
            guard let documents = snapshot?.documents else {
                completion([], nil)
                return
            }
            
            let familyMembers = documents.compactMap { document -> FamilyMember? in
                do {
                    return try document.data(as: FamilyMember.self)
                } catch {
                    print("Error decoding family member: \(error)")
                    return nil
                }
            }
            
            completion(familyMembers, nil)
        }
    }
    
    func addFamilyMember(_ member: FamilyMember, completion: @escaping (Error?) -> Void) {
        // Check if user is authenticated
        guard Auth.auth().currentUser != nil else {
            // If not authenticated, try to authenticate first
            AuthService.shared.signInAnonymously { success, authError in
                if success {
                    // Authentication successful, now try adding the family member
                    self.addFamilyMember(member, completion: completion)
                } else {
                    // Authentication failed
                    let error = authError ?? NSError(
                        domain: "FirebaseService",
                        code: 1003,
                        userInfo: [NSLocalizedDescriptionKey: "Missing or insufficient permissions: Not authenticated"]
                    )
                    completion(error)
                }
            }
            return
        }
        
        do {
            var memberToAdd = member
            // Ensure we don't try to set an ID manually
            memberToAdd.id = nil
            
            // Add the document and let Firestore generate the ID
            try db.collection("familyMembers").addDocument(from: memberToAdd) { error in
                completion(error)
            }
        } catch {
            completion(error)
        }
    }
    
    func deleteFamilyMember(id: String, completion: @escaping (Error?) -> Void) {
        // Check if user is authenticated
        guard Auth.auth().currentUser != nil else {
            // If not authenticated, try to authenticate first
            AuthService.shared.signInAnonymously { success, authError in
                if success {
                    // Authentication successful, now try deleting the family member
                    self.deleteFamilyMember(id: id, completion: completion)
                } else {
                    // Authentication failed
                    let error = authError ?? NSError(
                        domain: "FirebaseService",
                        code: 1003,
                        userInfo: [NSLocalizedDescriptionKey: "Missing or insufficient permissions: Not authenticated"]
                    )
                    completion(error)
                }
            }
            return
        }
        
        db.collection("familyMembers").document(id).delete { error in
            completion(error)
        }
    }
    
    func updateFamilyMember(_ member: FamilyMember, completion: @escaping (Error?) -> Void) {
        guard let id = member.id else {
            completion(NSError(domain: "FirebaseService", code: 1002, userInfo: [NSLocalizedDescriptionKey: "Missing ID for family member"]))
            return
        }
        
        // Check if user is authenticated
        guard Auth.auth().currentUser != nil else {
            // If not authenticated, try to authenticate first
            AuthService.shared.signInAnonymously { success, authError in
                if success {
                    // Authentication successful, now try updating the family member
                    self.updateFamilyMember(member, completion: completion)
                } else {
                    // Authentication failed
                    let error = authError ?? NSError(
                        domain: "FirebaseService",
                        code: 1003,
                        userInfo: [NSLocalizedDescriptionKey: "Missing or insufficient permissions: Not authenticated"]
                    )
                    completion(error)
                }
            }
            return
        }
        
        do {
            // Update the document with the provided data
            try db.collection("familyMembers").document(id).setData(from: member, merge: true) { error in
                completion(error)
            }
        } catch {
            completion(error)
        }
    }
    
    // MARK: - Chore Management
    
    func fetchChores(completion: @escaping ([ChoreAssignment]?, Error?) -> Void) {
        db.collection("chores").getDocuments { (snapshot, error) in
            if let error = error {
                completion(nil, error)
                return
            }
            
            guard let documents = snapshot?.documents else {
                completion([], nil)
                return
            }
            
            let chores = documents.compactMap { document -> ChoreAssignment? in
                do {
                    return try document.data(as: ChoreAssignment.self)
                } catch {
                    print("Error decoding chore: \(error)")
                    return nil
                }
            }
            
            completion(chores, nil)
        }
    }
    
    func observeChores(completion: @escaping ([ChoreAssignment]?, Error?) -> Void) -> ListenerRegistration {
        return db.collection("chores").addSnapshotListener { (snapshot, error) in
            if let error = error {
                completion(nil, error)
                return
            }
            
            guard let documents = snapshot?.documents else {
                completion([], nil)
                return
            }
            
            let chores = documents.compactMap { document -> ChoreAssignment? in
                do {
                    return try document.data(as: ChoreAssignment.self)
                } catch {
                    print("Error decoding chore: \(error)")
                    return nil
                }
            }
            
            completion(chores, nil)
        }
    }
    
    func updateChoreAssignment(choreId: String, currentIndex: Int, assignee: FamilyMember, completion: @escaping (Error?) -> Void) {
        // Check if user is authenticated
        guard Auth.auth().currentUser != nil else {
            // If not authenticated, try to authenticate first
            AuthService.shared.signInAnonymously { success, authError in
                if success {
                    // Authentication successful, now try updating the chore assignment
                    self.updateChoreAssignment(choreId: choreId, currentIndex: currentIndex, assignee: assignee, completion: completion)
                } else {
                    // Authentication failed
                    let error = authError ?? NSError(
                        domain: "FirebaseService",
                        code: 1003,
                        userInfo: [NSLocalizedDescriptionKey: "Missing or insufficient permissions: Not authenticated"]
                    )
                    completion(error)
                }
            }
            return
        }
        
        let data: [String: Any] = [
            "currentIndex": currentIndex,
            "assignedTo": assignee.id,
            "assignedName": assignee.name,
            "lastUpdated": Timestamp()
        ]
        
        db.collection("chores").document(choreId).setData(data, merge: true) { error in
            completion(error)
        }
    }
    
    func addChore(_ chore: ChoreAssignment, completion: @escaping (Error?) -> Void) {
        // Check if user is authenticated
        guard Auth.auth().currentUser != nil else {
            // If not authenticated, try to authenticate first
            AuthService.shared.signInAnonymously { success, authError in
                if success {
                    // Authentication successful, now try adding the chore
                    self.addChore(chore, completion: completion)
                } else {
                    // Authentication failed
                    let error = authError ?? NSError(
                        domain: "FirebaseService",
                        code: 1003,
                        userInfo: [NSLocalizedDescriptionKey: "Missing or insufficient permissions: Not authenticated"]
                    )
                    completion(error)
                }
            }
            return
        }
        
        do {
            var choreToAdd = chore
            // Ensure we don't try to set an ID manually
            choreToAdd.id = nil
            
            // Add the document and let Firestore generate the ID
            try db.collection("chores").addDocument(from: choreToAdd) { error in
                completion(error)
            }
        } catch {
            completion(error)
        }
    }
    
    // MARK: - Assignment History
    
    func logAssignment(chore: ChoreAssignment, familyMember: FamilyMember, completion: @escaping (Error?) -> Void) {
        guard let choreId = chore.id, let memberId = familyMember.id else {
            completion(NSError(domain: "FirebaseService", code: 1001, userInfo: [NSLocalizedDescriptionKey: "Missing ID for chore or family member"]))
            return
        }
        
        // Check if user is authenticated
        guard Auth.auth().currentUser != nil else {
            // If not authenticated, try to authenticate first
            AuthService.shared.signInAnonymously { success, authError in
                if success {
                    // Authentication successful, now try logging the assignment
                    self.logAssignment(chore: chore, familyMember: familyMember, completion: completion)
                } else {
                    // Authentication failed
                    let error = authError ?? NSError(
                        domain: "FirebaseService",
                        code: 1003,
                        userInfo: [NSLocalizedDescriptionKey: "Missing or insufficient permissions: Not authenticated"]
                    )
                    completion(error)
                }
            }
            return
        }
        
        let assignmentHistory = AssignmentHistory(
            id: UUID().uuidString,
            choreId: choreId,
            familyMemberId: memberId,
            title: chore.title,
            date: Date()
        )
        
        do {
            try db.collection("assignmentHistory").addDocument(from: assignmentHistory) { error in
                completion(error)
            }
        } catch {
            completion(error)
        }
    }
    
    func fetchAssignmentHistory(limit: Int = 10, completion: @escaping ([AssignmentHistory]?, Error?) -> Void) {
        db.collection("assignmentHistory")
            .order(by: "date", descending: true)
            .limit(to: limit)
            .getDocuments { (snapshot, error) in
                if let error = error {
                    completion(nil, error)
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    completion([], nil)
                    return
                }
                
                let history = documents.compactMap { document -> AssignmentHistory? in
                    do {
                        return try document.data(as: AssignmentHistory.self)
                    } catch {
                        print("Error decoding assignment history: \(error)")
                        return nil
                    }
                }
                
                completion(history, nil)
            }
    }
    
    func fetchAssignmentHistoryForChore(choreId: String, limit: Int = 10, completion: @escaping ([AssignmentHistory]?, Error?) -> Void) {
        db.collection("assignmentHistory")
            .whereField("choreId", isEqualTo: choreId)
            .order(by: "date", descending: true)
            .limit(to: limit)
            .getDocuments { (snapshot, error) in
                if let error = error {
                    completion(nil, error)
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    completion([], nil)
                    return
                }
                
                let history = documents.compactMap { document -> AssignmentHistory? in
                    do {
                        return try document.data(as: AssignmentHistory.self)
                    } catch {
                        print("Error decoding assignment history: \(error)")
                        return nil
                    }
                }
                
                completion(history, nil)
            }
    }
    
    // MARK: - Sample Data Support
    
    /// Adds an assignment history entry directly to Firestore
    /// - Parameters:
    ///   - history: The assignment history entry to add
    ///   - completion: Callback with optional error if operation fails
    func addAssignmentHistory(_ history: AssignmentHistory, completion: @escaping (Error?) -> Void) {
        // Check if user is authenticated
        guard Auth.auth().currentUser != nil else {
            // If not authenticated, try to authenticate first
            AuthService.shared.signInAnonymously { success, authError in
                if success {
                    // Authentication successful, now try adding the history
                    self.addAssignmentHistory(history, completion: completion)
                } else {
                    // Authentication failed
                    let error = authError ?? NSError(
                        domain: "FirebaseService",
                        code: 1003,
                        userInfo: [NSLocalizedDescriptionKey: "Missing or insufficient permissions: Not authenticated"]
                    )
                    completion(error)
                }
            }
            return
        }
        
        do {
            var historyToAdd = history
            // Ensure we don't try to set an ID manually
            historyToAdd.id = nil
            
            // Add the document and let Firestore generate the ID
            try db.collection("assignmentHistory").addDocument(from: historyToAdd) { error in
                completion(error)
            }
        } catch {
            completion(error)
        }
    }
    
    /// Clears all data from Firestore collections
    /// - Parameter completion: Callback with optional error if operation fails
    func clearAllData(completion: @escaping (Error?) -> Void) {
        // Check if user is authenticated
        guard Auth.auth().currentUser != nil else {
            // If not authenticated, try to authenticate first
            AuthService.shared.signInAnonymously { success, authError in
                if success {
                    // Authentication successful, now try clearing data
                    self.clearAllData(completion: completion)
                } else {
                    // Authentication failed
                    let error = authError ?? NSError(
                        domain: "FirebaseService",
                        code: 1003,
                        userInfo: [NSLocalizedDescriptionKey: "Missing or insufficient permissions: Not authenticated"]
                    )
                    completion(error)
                }
            }
            return
        }
        
        let group = DispatchGroup()
        var lastError: Error?
        
        // Clear family members
        group.enter()
        clearCollection("familyMembers") { error in
            if let error = error {
                lastError = error
            }
            group.leave()
        }
        
        // Clear chores
        group.enter()
        clearCollection("chores") { error in
            if let error = error {
                lastError = error
            }
            group.leave()
        }
        
        // Clear assignment history
        group.enter()
        clearCollection("assignmentHistory") { error in
            if let error = error {
                lastError = error
            }
            group.leave()
        }
        
        group.notify(queue: .main) {
            completion(lastError)
        }
    }
    
    /// Helper method to clear a Firestore collection
    /// - Parameters:
    ///   - collectionName: The name of the collection to clear
    ///   - completion: Callback with optional error if operation fails
    private func clearCollection(_ collectionName: String, completion: @escaping (Error?) -> Void) {
        let batch = db.batch()
        let collectionRef = db.collection(collectionName)
        
        collectionRef.getDocuments { (snapshot, error) in
            if let error = error {
                completion(error)
                return
            }
            
            guard let documents = snapshot?.documents, !documents.isEmpty else {
                completion(nil)
                return
            }
            
            // Firestore batch has a limit of 500 operations
            // If more than 500 documents, need to handle in chunks
            if documents.count > 500 {
                // Handle first 500
                let firstBatch = self.db.batch()
                for i in 0..<500 {
                    firstBatch.deleteDocument(documents[i].reference)
                }
                
                firstBatch.commit { error in
                    if let error = error {
                        completion(error)
                    } else {
                        // Recursively call to handle remaining documents
                        self.clearCollection(collectionName, completion: completion)
                    }
                }
            } else {
                // Handle all documents in one batch
                for document in documents {
                    batch.deleteDocument(document.reference)
                }
                
                batch.commit(completion: completion)
            }
        }
    }
}
