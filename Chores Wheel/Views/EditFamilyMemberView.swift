import SwiftUI
import FirebaseFirestore

struct EditFamilyMemberView: View {
    @ObservedObject var viewModel: ChoreViewModel
    @Binding var isPresented: Bool
    let familyMember: FamilyMember
    
    @State private var name: String
    @State private var email: String
    @State private var isAdult: Bool
    @State private var isActive: Bool
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showError = false
    
    init(viewModel: ChoreViewModel, isPresented: Binding<Bool>, familyMember: FamilyMember) {
        self.viewModel = viewModel
        self._isPresented = isPresented
        self.familyMember = familyMember
        
        // Initialize state variables with existing values
        _name = State(initialValue: familyMember.name)
        _email = State(initialValue: familyMember.email ?? "")
        _isAdult = State(initialValue: familyMember.isAdult)
        _isActive = State(initialValue: familyMember.isActive)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Member Information")) {
                    TextField("Name", text: $name)
                        .autocapitalization(.words)
                    
                    TextField("Email (Optional)", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    
                    Toggle("Is Adult", isOn: $isAdult)
                    Toggle("Is Active", isOn: $isActive)
                }
                
                Section(header: Text("Member Type")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Select the member type:")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        HStack(spacing: 20) {
                            memberTypeButton(
                                title: "Adult",
                                icon: "person.fill",
                                color: Color.secondaryApp,
                                isSelected: isAdult
                            ) {
                                isAdult = true
                            }
                            
                            memberTypeButton(
                                title: "Child",
                                icon: "person.fill.questionmark",
                                color: Color.accentApp,
                                isSelected: !isAdult
                            ) {
                                isAdult = false
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    .listRowInsets(EdgeInsets())
                    .padding()
                }
                
                if let id = familyMember.id {
                    Section {
                        Button(action: {
                            FirebaseService.shared.deleteFamilyMember(id: id) { error in
                                if let error = error {
                                    errorMessage = "Failed to delete: \(error.localizedDescription)"
                                    showError = true
                                } else {
                                    isPresented = false
                                }
                            }
                        }) {
                            HStack {
                                Spacer()
                                Text("Delete Family Member")
                                    .foregroundColor(.red)
                                Spacer()
                            }
                        }
                    }
                }
            }
            .navigationTitle("Edit Family Member")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        updateMember()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isLoading)
                }
            }
            .overlay(
                Group {
                    if isLoading {
                        Color.black.opacity(0.2)
                            .ignoresSafeArea()
                            .overlay(
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(1.5)
                            )
                    }
                }
            )
            .alert(isPresented: $showError) {
                Alert(
                    title: Text("Error"),
                    message: Text(errorMessage ?? "An unknown error occurred"),
                    dismissButton: .default(Text("OK"))
                )
            }
        }
    }
    
    // MARK: - Helper Views
    
    private func memberTypeButton(title: String, icon: String, color: Color, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(isSelected ? color : Color.gray.opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundColor(isSelected ? .white : .gray)
                }
                
                Text(title)
                    .font(.headline)
                    .foregroundColor(isSelected ? color : .gray)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? color : Color.clear, lineWidth: 2)
            )
        }
    }
    
    // MARK: - Actions
    
    private func updateMember() {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Please enter a name"
            showError = true
            return
        }
        
        guard let id = familyMember.id else {
            errorMessage = "Cannot update member: missing ID"
            showError = true
            return
        }
        
        isLoading = true
        
        let updatedMember = FamilyMember(
            id: id,
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            email: email.isEmpty ? nil : email.trimmingCharacters(in: .whitespacesAndNewlines),
            avatarUrl: familyMember.avatarUrl,
            isAdult: isAdult,
            isActive: isActive
        )
        
        // Update the family member in Firestore
        FirebaseService.shared.updateFamilyMember(updatedMember) { error in
            isLoading = false
            
            if let error = error {
                errorMessage = "Failed to update family member: \(error.localizedDescription)"
                showError = true
            } else {
                // Close the sheet on success
                isPresented = false
            }
        }
    }
}

// MARK: - Preview
struct EditFamilyMemberView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleMember = FamilyMember(
            id: "sample-id",
            name: "John Doe",
            email: "john@example.com",
            avatarUrl: nil,
            isAdult: true,
            isActive: true
        )
        
        EditFamilyMemberView(
            viewModel: ChoreViewModel(),
            isPresented: .constant(true),
            familyMember: sampleMember
        )
    }
}
