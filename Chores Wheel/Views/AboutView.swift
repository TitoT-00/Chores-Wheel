import SwiftUI

struct AboutView: View {
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 30) {
                    // App logo
                    ZStack {
                        Circle()
                            .fill(Color.primaryApp.opacity(0.1))
                            .frame(width: 120, height: 120)
                        
                        Image(systemName: "checkmark.circle")
                            .resizable()
                            .scaledToFit()
                            .foregroundColor(Color.primaryApp)
                            .frame(width: 60, height: 60)
                    }
                    .padding(.top, 20)
                    
                    // App info
                    VStack(spacing: 8) {
                        Text("Chores Wheel")
                            .font(.system(size: 28, weight: .bold))
                        
                        Text("Version 1.0.0")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text("© 2025 Chores Wheel Team")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                    }
                    
                    // Description
                    VStack(spacing: 16) {
                        Text("About Chores Wheel")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Text("Chores Wheel is a family-friendly app designed to help households manage and distribute chores fairly among family members. With an intuitive interface and powerful features, it makes chore management simple and fun.")
                            .font(.body)
                            .multilineTextAlignment(.leading)
                        
                        Text("Our mission is to reduce household stress by providing a tool that promotes responsibility, teamwork, and fair distribution of household tasks.")
                            .font(.body)
                            .multilineTextAlignment(.leading)
                            .padding(.top, 8)
                    }
                    .padding(.horizontal)
                    
                    Divider()
                        .padding(.vertical, 10)
                    
                    // Features
                    VStack(spacing: 16) {
                        Text("Key Features")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        featureRow(icon: "list.bullet", title: "Chore Management", description: "Create, assign, and track chores with ease")
                        
                        featureRow(icon: "person.2", title: "Family Profiles", description: "Add family members and track individual contributions")
                        
                        featureRow(icon: "chart.bar", title: "Statistics", description: "View completion rates and distribution of work")
                        
                        featureRow(icon: "bell", title: "Reminders", description: "Get notified when chores are due")
                    }
                    .padding(.horizontal)
                    
                    Divider()
                        .padding(.vertical, 10)
                    
                    // Credits
                    VStack(spacing: 16) {
                        Text("Credits")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Text("Developed by the Chores Wheel Team")
                            .font(.subheadline)
                        
                        Text("Special thanks to all our beta testers and contributors who helped make this app possible.")
                            .font(.caption)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                    }
                    .padding(.horizontal)
                    
                    // Links
                    VStack(spacing: 16) {
                        Link(destination: URL(string: "https://choreswheel.app")!) {
                            HStack {
                                Image(systemName: "globe")
                                Text("Visit Our Website")
                                Spacer()
                                Image(systemName: "arrow.up.right.square")
                                    .font(.caption)
                            }
                            .padding()
                            .background(Color.primaryApp.opacity(0.1))
                            .cornerRadius(10)
                            .foregroundColor(Color.primaryApp)
                        }
                        
                        Link(destination: URL(string: "https://choreswheel.app/privacy")!) {
                            HStack {
                                Image(systemName: "lock.shield")
                                Text("Privacy Policy")
                                Spacer()
                                Image(systemName: "arrow.up.right.square")
                                    .font(.caption)
                            }
                            .padding()
                            .background(Color.primaryApp.opacity(0.1))
                            .cornerRadius(10)
                            .foregroundColor(Color.primaryApp)
                        }
                        
                        Link(destination: URL(string: "https://choreswheel.app/terms")!) {
                            HStack {
                                Image(systemName: "doc.text")
                                Text("Terms of Service")
                                Spacer()
                                Image(systemName: "arrow.up.right.square")
                                    .font(.caption)
                            }
                            .padding()
                            .background(Color.primaryApp.opacity(0.1))
                            .cornerRadius(10)
                            .foregroundColor(Color.primaryApp)
                        }
                    }
                    .padding(.horizontal)
                    
                    Spacer(minLength: 40)
                }
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Text("Done")
                            .foregroundColor(Color.primaryApp)
                    }
                }
            }
        }
    }
    
    private func featureRow(icon: String, title: String, description: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(Color.primaryApp)
                .frame(width: 32, height: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

struct AboutView_Previews: PreviewProvider {
    static var previews: some View {
        AboutView()
    }
}
