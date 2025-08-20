//
//  ChoreViewModel.swift
//  Chores Wheel
//
//  A view model that manages chores, family members, and assignment history
//  Uses ObservableObject for SwiftUI data binding

import Foundation
import SwiftUI
import Combine

/// Manages the chore assignment and family member data for the Chores Wheel app
/// Conforms to ObservableObject for SwiftUI data binding and UI updates
class ChoreViewModel: ObservableObject {
    // MARK: - Shared Instance
    
    /// Shared instance for use in UIKit components
    static let shared = ChoreViewModel()
    // MARK: - Published Properties
    
    /// List of family members available for chore assignments
    @Published private(set) var familyMembers: [FamilyMember] = []
    
    /// Current chore assignments
    @Published private(set) var chores: [ChoreAssignment] = []
    
    /// History of chore assignments
    @Published private(set) var assignmentHistory: [AssignmentHistory] = []
    
    /// Loading state indicator
    @Published private(set) var isLoading: Bool = false
    
    /// Current error message, if any
    @Published private(set) var errorMessage: String?
    
    // MARK: - Private Properties
    
    /// LocalStorage service for data operations
    let localStorageService = LocalStorageService.shared
    
    /// Timer for periodic data refresh
    private var refreshTimer: Timer?
    
    /// Cancellables for managing Combine subscriptions
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Lifecycle
    
    /// Initializes the view model and loads data from local storage
    init() {
        loadData()
        setupRefreshTimer()
    }
    
    /// Cleans up resources when the view model is deallocated
    deinit {
        refreshTimer?.invalidate()
        cancellables.forEach { $0.cancel() }
    }
    
    // MARK: - Data Loading
    
    /// Sets up a timer to periodically refresh data
    private func setupRefreshTimer() {
        // Refresh data every 5 seconds to simulate real-time updates
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            self?.loadData()
        }
    }
    
    /// Loads all data from local storage
    func loadData() {
        setLoading(true)
        
        // Load family members
        self.familyMembers = localStorageService.loadFamilyMembers()
        
        // Load chores
        self.chores = localStorageService.loadChores()
        
        // Load assignment history
        loadAssignmentHistory()
        
        setLoading(false)
    }
    
    // MARK: - Chore Assignment Actions
    
    /// Assigns the next family member in rotation to a chore
    /// - Parameter choreIndex: The index of the chore in the chores array
    func assignNextPerson(for choreIndex: Int) {
        guard choreIndex < chores.count, !familyMembers.isEmpty else {
            handleError("Invalid chore index or no family members available")
            return
        }
        
        let chore = chores[choreIndex]
        guard let choreId = chore.id else {
            handleError("Chore has no ID")
            return
        }
        
        // Using choreId for logging
        print("Assigning next person for chore with ID: \(choreId)")
        
        setLoading(true)
        
        // Calculate next index
        let currentIndex = chore.currentIndex
        let nextIndex = (currentIndex + 1) % familyMembers.count
        let nextAssignee = familyMembers[nextIndex]
        
        // Update local storage
        var updatedChore = chore
        updatedChore.currentIndex = nextIndex
        updatedChore.assignedTo = nextAssignee.id
        updatedChore.assignedName = nextAssignee.name
        
        let success = localStorageService.updateChore(updatedChore)
        if success {
            // Log the assignment
            logAssignment(chore: updatedChore, familyMember: nextAssignee)
            
            // Refresh data
            loadData()
            setLoading(false)
        } else {
            handleError("Failed to update chore assignment")
        }
    }
    
    /// Logs a chore assignment to the history
    /// - Parameters:
    ///   - chore: The chore being assigned
    ///   - familyMember: The family member the chore is assigned to
    private func logAssignment(chore: ChoreAssignment, familyMember: FamilyMember) {
        guard let choreId = chore.id, let familyMemberId = familyMember.id else {
            handleError("Missing IDs for assignment logging")
            return
        }
        
        let history = AssignmentHistory(
            id: UUID().uuidString,
            choreId: choreId,
            familyMemberId: familyMemberId,
            title: chore.title,
            date: Date()
        )
        
        let success = localStorageService.addAssignmentHistory(history)
        if success {
            // Refresh assignment history
            loadAssignmentHistory()
        } else {
            handleError("Failed to log assignment")
        }
    }
    
    /// Loads all assignment history from local storage
    func loadAssignmentHistory() {
        setLoading(true)
        self.assignmentHistory = localStorageService.loadAssignmentHistory()
        setLoading(false)
    }
    
    /// Loads assignment history for a specific chore
    /// - Parameter choreId: The ID of the chore to load history for
    func loadAssignmentHistoryForChore(choreId: String) {
        setLoading(true)
        // Filter assignment history for the specific chore
        self.assignmentHistory = localStorageService.loadAssignmentHistory().filter { $0.choreId == choreId }
        setLoading(false)
    }
    
    // MARK: - Computed Properties
    
    /// Returns a list of completed chores based on assignment history
    var completed: [ChoreAssignment] {
        // Filter chores that have been completed based on assignment history
        // This implementation assumes a chore is completed if it appears in recent history
        let recentCompletions = Set(assignmentHistory
            .filter { Calendar.current.isDateInToday($0.date) }
            .compactMap { $0.choreId })
        
        return chores.filter { chore in
            guard let id = chore.id else { return false }
            return recentCompletions.contains(id)
        }
    }
    
    /// Refreshes all data from local storage
    func refreshData() {
        loadData()
    }
    
    /// Adds a new chore to local storage
    /// - Parameters:
    ///   - chore: The chore to add
    ///   - completion: Callback with optional error if operation fails
    func addChore(_ chore: ChoreAssignment, completion: @escaping (Error?) -> Void = { _ in }) {
        setLoading(true)
        
        var updatedChore = chore
        if updatedChore.id == nil {
            updatedChore.id = UUID().uuidString
            print("Generated new ID for chore: \(updatedChore.id ?? "nil")")
        }
        
        // Debug logging
        print("Adding chore with ID: \(updatedChore.id ?? "nil")")
        print("Chore details: title=\(updatedChore.title), assignedTo=\(updatedChore.assignedTo ?? "nil")")
        
        let success = localStorageService.addChore(updatedChore)
        if success {
            print("Successfully added chore to local storage")
            loadData() // Refresh data
            setLoading(false)
            completion(nil)
        } else {
            let error = NSError(domain: "ChoreViewModel", code: 1001, userInfo: [NSLocalizedDescriptionKey: "Failed to add chore"])
            handleError("Failed to add chore")
            completion(error)
        }
    }
    
    /// Adds a new chore to Firestore using Combine
    /// - Parameter chore: The chore to add
    /// - Returns: A publisher that emits when the operation completes
    func addChorePublisher(_ chore: ChoreAssignment) -> AnyPublisher<Void, Error> {
        Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(NSError(domain: "ChoreViewModel", code: -1, userInfo: [NSLocalizedDescriptionKey: "Self is nil"])))
                return
            }
            
            self.addChore(chore) { error in
                if let error = error {
                    promise(.failure(error))
                } else {
                    promise(.success(()))
                }
            }
        }
        .receive(on: RunLoop.main)
        .eraseToAnyPublisher()
    }
    
    /// Gets the family member assigned to a chore
    /// - Parameter index: The index of the chore in the chores array
    /// - Returns: The assigned family member or nil if not found
    func getAssigneeForChore(at index: Int) -> FamilyMember? {
        guard index < chores.count else { return nil }
        
        let chore = chores[index]
        guard let assigneeId = chore.assignedTo else { return nil }
        
        return familyMembers.first { $0.id == assigneeId }
    }
    
    // MARK: - Helper Methods
    
    /// Updates the loading state
    /// - Parameter loading: The new loading state
    private func setLoading(_ loading: Bool) {
        DispatchQueue.main.async {
            self.isLoading = loading
        }
    }
    
    /// Handles an error by updating the error message and loading state
    /// - Parameter message: The error message to display
    private func handleError(_ message: String) {
        DispatchQueue.main.async {
            self.errorMessage = message
            self.setLoading(false)
            
            // Log error for debugging
            print("[ChoreViewModel] Error: \(message)")
        }
    }
    
    /// Clears the current error message
    func clearError() {
        DispatchQueue.main.async {
            self.errorMessage = nil
        }
    }
    
    // MARK: - SwiftUI Convenience Methods
    
    /// Returns a binding to a specific chore
    /// - Parameter index: The index of the chore in the chores array
    /// - Returns: A binding to the chore or nil if index is out of bounds
    func choreBinding(at index: Int) -> Binding<ChoreAssignment>? {
        guard index < chores.count else { return nil }
        
        return Binding<ChoreAssignment>(
            get: { self.chores[index] },
            set: { _ in } // Read-only binding as we update via Firebase
        )
    }
    
    // MARK: - Family Member Management
    
    /// Adds a new family member to local storage
    /// - Parameters:
    ///   - member: The family member to add
    ///   - completion: Callback with optional error if operation fails
    func addFamilyMember(_ member: FamilyMember, completion: @escaping (Error?) -> Void) {
        setLoading(true)
        
        var updatedMember = member
        if updatedMember.id == nil {
            updatedMember.id = UUID().uuidString
        }
        
        let success = localStorageService.addFamilyMember(updatedMember)
        if success {
            loadData() // Refresh data
            setLoading(false)
            completion(nil)
        } else {
            let error = NSError(domain: "ChoreViewModel", code: 1002, userInfo: [NSLocalizedDescriptionKey: "Failed to add family member"])
            handleError("Failed to add family member")
            completion(error)
        }
    }
    
    /// Deletes a family member from local storage
    /// - Parameters:
    ///   - id: The ID of the family member to delete
    ///   - completion: Callback with optional error if operation fails
    func deleteFamilyMember(id: String, completion: @escaping (Error?) -> Void = { _ in }) {
        setLoading(true)
        
        let success = localStorageService.deleteFamilyMember(withId: id)
        if success {
            loadData() // Refresh data
            setLoading(false)
            completion(nil)
        } else {
            let error = NSError(domain: "ChoreViewModel", code: 1003, userInfo: [NSLocalizedDescriptionKey: "Failed to delete family member"])
            handleError("Failed to delete family member")
            completion(error)
        }
    }
    
    /// Updates an existing family member in local storage
    /// - Parameters:
    ///   - member: The updated family member
    ///   - completion: Callback with optional error if operation fails
    func updateFamilyMember(_ member: FamilyMember, completion: @escaping (Error?) -> Void = { _ in }) {
        setLoading(true)
        
        let success = localStorageService.updateFamilyMember(member)
        if success {
            loadData() // Refresh data
            setLoading(false)
            completion(nil)
        } else {
            let error = NSError(domain: "ChoreViewModel", code: 1004, userInfo: [NSLocalizedDescriptionKey: "Failed to update family member"])
            handleError("Failed to update family member")
            completion(error)
        }
    }
    
    /// Updates an existing chore in local storage
    /// - Parameters:
    ///   - chore: The updated chore
    ///   - completion: Callback with optional error if operation fails
    func updateChore(_ chore: ChoreAssignment, completion: @escaping (Error?) -> Void = { _ in }) {
        setLoading(true)
        
        let success = localStorageService.updateChore(chore)
        if success {
            loadData() // Refresh data
            setLoading(false)
            completion(nil)
        } else {
            let error = NSError(domain: "ChoreViewModel", code: 1005, userInfo: [NSLocalizedDescriptionKey: "Failed to update chore"])
            handleError("Failed to update chore")
            completion(error)
        }
    }
    
    /// Marks a chore as complete by creating an assignment history entry
    /// - Parameters:
    ///   - chore: The chore to mark as complete
    ///   - completion: Callback with optional error if operation fails
    func markChoreComplete(_ chore: ChoreAssignment, completion: @escaping (Error?) -> Void = { _ in }) {
        // Ensure we have a valid ID for the chore
        var updatedChore = chore
        if updatedChore.id == nil {
            updatedChore.id = UUID().uuidString
            print("Generated new ID for chore in markChoreComplete: \(updatedChore.id ?? "nil")")
        }
        
        guard let choreId = updatedChore.id else {
            let error = NSError(domain: "ChoreViewModel", code: 1006, userInfo: [NSLocalizedDescriptionKey: "Chore has no ID"])
            handleError("Chore has no ID")
            completion(error)
            return
        }
        
        guard let assigneeId = updatedChore.assignedTo else {
            let error = NSError(domain: "ChoreViewModel", code: 1007, userInfo: [NSLocalizedDescriptionKey: "Chore has no assigned family member"])
            handleError("Chore has no assigned family member")
            completion(error)
            return
        }
        
        setLoading(true)
        
        print("Marking chore complete - ID: \(choreId), Assignee: \(assigneeId)")
        
        // Create assignment history entry
        let history = AssignmentHistory(
            id: UUID().uuidString,
            choreId: choreId,
            familyMemberId: assigneeId,
            title: updatedChore.title,
            date: Date()
        )
        
        let success = localStorageService.addAssignmentHistory(history)
        if success {
            print("Successfully added assignment history entry")
            // Refresh data
            loadData()
            setLoading(false)
            completion(nil)
        } else {
            let error = NSError(domain: "ChoreViewModel", code: 1008, userInfo: [NSLocalizedDescriptionKey: "Failed to mark chore as complete"])
            handleError("Failed to mark chore as complete")
            completion(error)
        }
    }
    
    // MARK: - UIKit Callback Properties
    
    /// Callback for when data is updated
    var onDataUpdated: (() -> Void)?
    
    /// Callback for when an error occurs
    var onError: ((String) -> Void)?
    
    /// Callback for when loading state changes
    var onLoadingStateChanged: ((Bool) -> Void)?
}

