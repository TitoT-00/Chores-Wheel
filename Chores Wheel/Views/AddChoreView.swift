//  AddChoreView.swift

import SwiftUI

struct AddChoreView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: ChoreViewModel
    
    @State private var title = ""
    @State private var description = ""
    @State private var frequency = ChoreFrequency.daily
    @State private var selectedFamilyMemberIndex = 0
    @State private var isLoading = false
    @State private var errorMessage: String? = nil
    @State private var animateContent = false
    @State private var showSuccessCheck = false
    
    var body: some View {
            ZStack {
                // Background
                Color.backgroundApp.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        headerView
                        
                        // Form fields
                        formFields
                        
                        // Error message
                        if let errorMessage = errorMessage {
                            errorView(message: errorMessage)
                        }
                        
                        // Save button
                        saveButton
                    }
                    .padding()
                    .offset(y: animateContent ? 0 : 50)
                    .opacity(animateContent ? 1 : 0)
                }
                
                // Loading overlay
                if isLoading {
                    loadingOverlay
                }
                
                // Success check animation
                if showSuccessCheck {
                    successCheckView
                }
            }
            .navigationTitle("Add Chore")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button(action: { dismiss() }) {
                    Text("Cancel")
                        .foregroundColor(Color.primaryApp)
                }
            )
            .onAppear {
                withAnimation(.easeOut(duration: 0.4)) {
                    animateContent = true
                }
            }
    }
    
    // MARK: - Component Views
    
    private var headerView: some View {
        VStack(spacing: 12) {
            Image(systemName: "plus.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(Color.blue)
                .padding(.bottom, 8)
            
            Text("Create New Chore")
                .font(.system(size: 24, weight: .bold))
            
            Text("Add details about the chore and assign it to a family member")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding(.vertical)
    }
    
    private var formFields: some View {
        VStack(spacing: 20) {
            // Chore details card
            formCard(
                title: "Chore Details",
                icon: "clipboard.fill"
            ) {
                VStack(spacing: 16) {
                    formField(title: "Title", icon: "character.cursor.ibeam") {
                        TextField("Enter chore title", text: $title)
                            .font(.body)
                    }
                    
                    formField(title: "Description", icon: "text.alignleft") {
                        ZStack(alignment: .topLeading) {
                            if description.isEmpty {
                                Text("Enter chore description")
                                    .foregroundColor(.secondary.opacity(0.8))
                                    .padding(.top, 8)
                                    .padding(.leading, 4)
                            }
                            
                            TextEditor(text: $description)
                                .frame(minHeight: 80)
                                .padding(-5)
                        }
                    }
                    
                    formField(title: "Frequency", icon: "calendar") {
                        Picker("Frequency", selection: $frequency) {
                            ForEach(ChoreFrequency.allCases, id: \.self) { frequency in
                                HStack {
                                    Image(systemName: frequencyIcon(for: frequency))
                                    Text(frequency.description)
                                }
                                .tag(frequency)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                        .tint(Color.blue)
                    }
                }
            }
            
            // Assignment card
            formCard(
                title: "Assignment",
                icon: "person.fill"
            ) {
                if viewModel.familyMembers.isEmpty {
                    emptyFamilyMembersView
                } else {
                    familyMemberPicker
                }
            }
        }
    }
    
    private func formCard<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // Card header
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(Color.blue)
                
                Text(title)
                    .font(.headline)
                
                Spacer()
            }
            
            // Card content
            content()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }
    
    private func formField<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            // Field label
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(Color.blue)
                
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            // Field content
            content()
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(.secondarySystemBackground))
                )
        }
    }
    
    private var emptyFamilyMembersView: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.fill.questionmark")
                .font(.system(size: 30))
                .foregroundColor(.secondary)
            
            Text("No family members available")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button(action: {}) {
                Text("Add Family Member")
                    .font(.subheadline.bold())
                    .foregroundColor(Color.blue)
            }
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }
    
    private var familyMemberPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Assign to")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(0..<viewModel.familyMembers.count, id: \.self) { index in
                        familyMemberButton(for: index)
                    }
                }
                .padding(.horizontal, 4)
                .padding(.vertical, 8)
            }
        }
    }
    
    private func familyMemberButton(for index: Int) -> some View {
        let isSelected = selectedFamilyMemberIndex == index
        let member = viewModel.familyMembers[index]
        
        return Button(action: { selectedFamilyMemberIndex = index }) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isSelected ? Color.blue : Color(.systemGray5))
                        .frame(width: 60, height: 60)
                    
                    Text(member.name.prefix(1).uppercased())
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(isSelected ? .white : .primary)
                }
                
                Text(member.name)
                    .font(.caption)
                    .foregroundColor(isSelected ? Color.blue : .primary)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func errorView(message: String) -> some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.red)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.red)
            
            Spacer()
            
            Button(action: { errorMessage = nil }) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.red.opacity(0.7))
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.red.opacity(0.1))
        )
    }
    
    private var saveButton: some View {
        Button(action: saveChore) {
            HStack {
                Text("Save Chore")
                    .font(.headline)
                
                Image(systemName: "checkmark")
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(title.isEmpty || viewModel.familyMembers.isEmpty ? 
                          Color.blue.opacity(0.3) : Color.blue)
            )
            .foregroundColor(.white)
            .shadow(color: Color.blue.opacity(0.3), radius: 5, x: 0, y: 3)
        }
        .disabled(title.isEmpty || viewModel.familyMembers.isEmpty || isLoading)
        .padding(.vertical, 10)
    }
    
    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .frame(width: 120, height: 120)
                .overlay(
                    VStack(spacing: 12) {
                        ProgressView()
                            .scaleEffect(1.5)
                        
                        Text("Saving...")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                )
        }
        .transition(.opacity)
    }
    
    private var successCheckView: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            Circle()
                .fill(Color.green)
                .frame(width: 100, height: 100)
                .overlay(
                    Image(systemName: "checkmark")
                        .font(.system(size: 50, weight: .bold))
                        .foregroundColor(.white)
                )
                .transition(.scale.combined(with: .opacity))
        }
    }
    
    // MARK: - Helper Methods
    
    private func frequencyIcon(for frequency: ChoreFrequency) -> String {
        switch frequency {
        case .daily:
            return "calendar.day.timeline.left"
        case .weekly:
            return "calendar.badge.clock"
        case .biweekly:
            return "calendar.circle"
        case .monthly:
            return "calendar"
        }
    }
    
    private func saveChore() {
        guard !viewModel.familyMembers.isEmpty else {
            errorMessage = "No family members available"
            return
        }
        
        guard !title.isEmpty else {
            errorMessage = "Please enter a title for the chore"
            return
        }
        
        withAnimation {
            isLoading = true
            errorMessage = nil
        }
        
        let assignee = viewModel.familyMembers[selectedFamilyMemberIndex]
        
        // Create a new chore with proper assignment details
        // Ensure ID is a non-optional string
        let choreId = UUID().uuidString
        
        let newChore = ChoreAssignment(
            id: choreId,
            title: title,
            description: description,
            currentIndex: selectedFamilyMemberIndex,
            assignedTo: assignee.id,
            assignedName: assignee.name,
            lastUpdated: Date(),
            frequency: frequency
        )
        
        // Print debug info
        print("Saving chore with ID: \(choreId)")
        print("Chore details: \(newChore)")
        
        // Add the chore using the view model
        viewModel.addChore(newChore) { error in
            if let error = error {
                print("Error saving chore: \(error.localizedDescription)")
                withAnimation {
                    self.isLoading = false
                    self.errorMessage = "Failed to save: \(error.localizedDescription)"
                }
            } else {
                print("Chore saved successfully")
                // Also log the initial assignment in history
                if let assigneeId = assignee.id {
                    print("Creating assignment history for new chore with ID: \(choreId) and assignee: \(assigneeId)")
                    
                    // Create a history entry for the initial assignment using markChoreComplete
                    // We need to make sure the chore has the ID set
                    var choreWithId = newChore
                    if choreWithId.id == nil {
                        choreWithId.id = choreId
                        print("Setting ID on chore for markChoreComplete: \(choreId)")
                    }
                    
                    self.viewModel.markChoreComplete(choreWithId) { error in
                        if let error = error {
                            print("Error creating assignment history: \(error.localizedDescription)")
                        } else {
                            print("Assignment history created successfully")
                        }
                    }
                }
                
                withAnimation {
                    self.isLoading = false
                    self.showSuccessCheck = true
                }
                
                // Refresh data to ensure the new chore appears in lists
                self.viewModel.loadData()
                
                // Dismiss after showing success check
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.dismiss()
                }
            }
        }
    }
}

struct AddChoreView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            AddChoreView(viewModel: ChoreViewModel())
        }
    }
}
