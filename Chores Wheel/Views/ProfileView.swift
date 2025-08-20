import SwiftUI
import FirebaseAuth
import Firebase
import UIKit

struct ProfileView: View {
    @ObservedObject var viewModel: ChoreViewModel
    @State private var showingSettings = false
    // Removed showingAppIconDemo state variable
    @State private var userName = UserDefaults.standard.string(forKey: "userName") ?? "Family Member"
    @State private var userAvatar = "person.circle.fill"
    @State private var isEditingName = false
    @State private var tempName = ""
    @State private var isLoadingSampleData = false
    @State private var showingAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    
    // Stats
    private var totalChoresAssigned: Int {
        viewModel.chores.count
    }
    
    private var totalChoresCompleted: Int {
        viewModel.assignmentHistory.count
    }
    
    var body: some View {
        ZStack {
            Color.backgroundApp.ignoresSafeArea()
            
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 24) {
                        // Profile card
                        profileCard
                        
                        // Stats cards
                        statsView
                        
                        // Settings
                        settingsSection
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingSettings) {
            SettingsView()
                .presentationDetents([.medium, .large])
        }
        // Removed AppIconDemoView sheet
        .alert(alertTitle, isPresented: $showingAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
        .alert("Edit Name", isPresented: $isEditingName) {
            TextField("Your Name", text: $tempName)
            Button("Cancel", role: .cancel) {}
            Button("Save") {
                if !tempName.isEmpty {
                    userName = tempName
                    UserDefaults.standard.set(userName, forKey: "userName")
                }
            }
        } message: {
            Text("Enter your name")
        }
    }
    
    
    private var profileCard: some View {
        VStack(spacing: 16) {
            Image(systemName: userAvatar)
                .font(.system(size: 80))
                .foregroundColor(Color.primaryApp)
                .padding()
                .background(
                    Circle()
                        .fill(Color.primaryApp.opacity(0.1))
                        .frame(width: 120, height: 120)
                )
            
            HStack {
                Text(userName)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Button(action: {
                    tempName = userName
                    isEditingName = true
                }) {
                    Image(systemName: "pencil.circle")
                        .font(.title3)
                        .foregroundColor(Color.primaryApp)
                }
            }
            
            Text("Family Manager")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        )
    }
    
    private var statsView: some View {
        HStack(spacing: 16) {
            // Assigned chores stat
            statCard(
                title: "Assigned",
                value: "\(totalChoresAssigned)",
                icon: "list.bullet",
                color: Color.secondaryApp
            )
            
            // Completed chores stat
            statCard(
                title: "Completed",
                value: "\(totalChoresCompleted)",
                icon: "checkmark.circle.fill",
                color: Color.accentApp
            )
        }
    }
    
    private func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        )
    }
    
    private var settingsSection: some View {
        VStack(spacing: 8) {
            settingsRow(title: "App Settings", icon: "gear", action: {
                showingSettings = true
            })
            
            settingsRow(title: "Help & Support", icon: "questionmark.circle", action: {
                // Present Help & Support view
                let helpView = HelpSupportView()
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let rootViewController = windowScene.windows.first?.rootViewController {
                    let hostingController = UIHostingController(rootView: helpView)
                    rootViewController.present(hostingController, animated: true)
                }
            })
            
            settingsRow(title: "About", icon: "info.circle", action: {
                // Present About view
                let aboutView = AboutView()
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let rootViewController = windowScene.windows.first?.rootViewController {
                    let hostingController = UIHostingController(rootView: aboutView)
                    rootViewController.present(hostingController, animated: true)
                }
            })
            
            // Removed App Icon Preview row
            
            settingsRow(title: "Test Authentication", icon: "lock.circle", action: {
                self.testAuth()
            })
            
            settingsRow(title: "Load Sample Data", icon: "square.and.arrow.down", action: {
                self.showSampleDataOptions()
            })
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        )
    }
    
    private func settingsRow(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(Color.primaryApp)
                    .frame(width: 24, height: 24)
                
                Text(title)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 12)
        }
    }
    
    // Authentication test function
    private func testAuth() {
        // Check current auth status
        if let currentUser = AuthService.shared.currentUserId {
            print("Currently authenticated with user ID: \(currentUser)")
            
            // Test adding a family member
            let testMember = FamilyMember(
                id: nil,
                name: "Test Member \(Date())",
                email: "test@example.com",
                avatarUrl: nil,
                isAdult: true,
                isActive: true
            )
            
            viewModel.addFamilyMember(testMember) { error in
                if let error = error {
                    print("Authentication test failed: \(error.localizedDescription)")
                } else {
                    print("Authentication test successful: Added test family member")
                }
            }
        } else {
            print("Not authenticated, attempting to sign in...")
            
            // Try to authenticate
            AuthService.shared.signInAnonymously { success, error in
                if success {
                    print("Successfully authenticated with ID: \(AuthService.shared.currentUserId ?? "unknown")")
                } else if let error = error {
                    print("Authentication failed: \(error.localizedDescription)")
                }
            }
        }
    }
    
    // Show sample data options alert
    private func showSampleDataOptions() {
        let alert = UIAlertController(
            title: "Sample Data",
            message: "Choose an option for sample data",
            preferredStyle: .actionSheet
        )
        
        alert.addAction(UIAlertAction(title: "Load Sample Data", style: .default) { _ in
            self.loadSampleData()
        })
        
        alert.addAction(UIAlertAction(title: "Clear All Data", style: .destructive) { _ in
            self.clearAllData()
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // Present the alert
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootViewController = windowScene.windows.first?.rootViewController {
            var currentController = rootViewController
            while let presentedController = currentController.presentedViewController {
                currentController = presentedController
            }
            currentController.present(alert, animated: true)
        }
    }
    
    // Load sample data
    private func loadSampleData() {
        guard !isLoadingSampleData else { return }
        isLoadingSampleData = true
        
        SampleData.shared.loadAllSampleData { error in
            DispatchQueue.main.async {
                self.isLoadingSampleData = false
                
                if let error = error {
                    self.alertTitle = "Error"
                    self.alertMessage = "Failed to load sample data: \(error.localizedDescription)"
                } else {
                    self.alertTitle = "Success"
                    self.alertMessage = "Sample data loaded successfully!"
                }
                
                self.showingAlert = true
                
                // Refresh view model data
                self.viewModel.refreshData()
            }
        }
    }
    
    // Clear all data
    private func clearAllData() {
        guard !isLoadingSampleData else { return }
        isLoadingSampleData = true
        
        SampleData.shared.clearAllData { error in
            DispatchQueue.main.async {
                self.isLoadingSampleData = false
                
                if let error = error {
                    self.alertTitle = "Error"
                    self.alertMessage = "Failed to clear data: \(error.localizedDescription)"
                } else {
                    self.alertTitle = "Success"
                    self.alertMessage = "All data cleared successfully!"
                }
                
                self.showingAlert = true
                
                // Refresh view model data
                self.viewModel.refreshData()
            }
        }
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ProfileView(viewModel: ChoreViewModel())
        }
    }
}

