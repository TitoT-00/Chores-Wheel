import SwiftUI

struct QuickAddChoreView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: ChoreViewModel
    @Binding var isPresented: Bool
    
    @State private var title = ""
    @State private var description = ""
    @State private var frequency = ChoreFrequency.daily
    @State private var selectedFamilyMemberIndex = 0
    @State private var isLoading = false
    @State private var errorMessage: String? = nil
    @State private var showSuccessCheck = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color.backgroundApp.ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Form fields
                    VStack(spacing: 16) {
                        // Title field
                        TextField("Chore title", text: $title)
                            .font(.body)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color(.secondarySystemBackground))
                            )
                        
                        // Description field
                        ZStack(alignment: .topLeading) {
                            if description.isEmpty {
                                Text("Description (optional)")
                                    .foregroundColor(.secondary.opacity(0.8))
                                    .padding(.top, 8)
                                    .padding(.leading, 4)
                            }
                            
                            TextEditor(text: $description)
                                .frame(height: 80)
                                .padding(-5)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color(.secondarySystemBackground))
                                )
                        }
                        .padding(.horizontal)
                        
                        // Frequency picker
                        HStack {
                            Text("Frequency:")
                                .foregroundColor(.secondary)
                            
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
                            .tint(Color.primaryApp)
                        }
                        .padding(.horizontal)
                        
                        // Family member picker
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Assign to:")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(0..<viewModel.familyMembers.count, id: \.self) { index in
                                        familyMemberButton(for: index)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        
                        // Error message
                        if let errorMessage = errorMessage {
                            HStack {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.red)
                                
                                Text(errorMessage)
                                    .font(.caption)
                                    .foregroundColor(.red)
                                
                                Spacer()
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding()
                    
                    Spacer()
                }
                
                // Loading overlay
                if isLoading {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                    
                    ProgressView()
                        .scaleEffect(1.5)
                        .tint(.white)
                }
                
                // Success check animation
                if showSuccessCheck {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                    
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.green)
                }
            }
            .navigationTitle("Quick Add Chore")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        saveChore()
                    }
                    .disabled(title.isEmpty || viewModel.familyMembers.isEmpty || isLoading)
                }
            }
            .onAppear {
                viewModel.loadData()
            }
        }
    }
    
    // MARK: - Helper Views
    
    private func familyMemberButton(for index: Int) -> some View {
        let isSelected = selectedFamilyMemberIndex == index
        let member = viewModel.familyMembers[index]
        
        return Button(action: { selectedFamilyMemberIndex = index }) {
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill(isSelected ? Color.primaryApp : Color(.systemGray5))
                        .frame(width: 40, height: 40)
                    
                    Text(member.name.prefix(1).uppercased())
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(isSelected ? .white : .primary)
                }
                
                Text(member.name)
                    .font(.caption2)
                    .foregroundColor(isSelected ? Color.primaryApp : .primary)
                    .lineLimit(1)
            }
            .frame(width: 50)
        }
        .buttonStyle(PlainButtonStyle())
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
        
        let newChore = ChoreAssignment(
            id: nil,
            title: title,
            description: description,
            currentIndex: selectedFamilyMemberIndex,
            assignedTo: assignee.id,
            assignedName: assignee.name,
            lastUpdated: Date(),
            frequency: frequency
        )
        
        viewModel.addChore(newChore) { error in
            if let error = error {
                withAnimation {
                    isLoading = false
                    errorMessage = error.localizedDescription
                }
                return
            }
            
            // Show success animation and dismiss
            withAnimation {
                isLoading = false
                showSuccessCheck = true
            }
            
            // Dismiss after showing success check
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                isPresented = false
            }
        }
    }
}

struct QuickAddChoreView_Previews: PreviewProvider {
    static var previews: some View {
        QuickAddChoreView(viewModel: ChoreViewModel(), isPresented: .constant(true))
    }
}
