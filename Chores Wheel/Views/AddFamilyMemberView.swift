import SwiftUI
import FirebaseFirestore

struct AddFamilyMemberView: View {
    @ObservedObject var viewModel: ChoreViewModel
    @Binding var isPresented: Bool
    
    @State private var name = ""
    @State private var email = ""
    @State private var isAdult = true
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showError = false
    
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
            }
            .navigationTitle("Add Family Member")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveMember()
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
    
    private func saveMember() {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Please enter a name"
            showError = true
            return
        }
        
        isLoading = true
        
        let newMember = FamilyMember(
            id: nil,
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            email: email.isEmpty ? nil : email.trimmingCharacters(in: .whitespacesAndNewlines),
            avatarUrl: nil,
            isAdult: isAdult,
            isActive: true
        )
        
        // Add the family member using the view model
        viewModel.addFamilyMember(newMember) { error in
            isLoading = false
            
            if let error = error {
                errorMessage = "Failed to add family member: \(error.localizedDescription)"
                showError = true
            } else {
                // Close the sheet on success
                isPresented = false
            }
        }
    }
}

// MARK: - Preview
struct AddFamilyMemberView_Previews: PreviewProvider {
    static var previews: some View {
        AddFamilyMemberView(viewModel: ChoreViewModel(), isPresented: .constant(true))
    }
}
