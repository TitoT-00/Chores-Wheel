import SwiftUI

struct SettingsView: View {
    @Environment(\.presentationMode) var presentationMode
    @AppStorage("userName") private var userName: String = ""
    @AppStorage("notificationsEnabled") private var notificationsEnabled: Bool = true
    @AppStorage("darkModeEnabled") private var darkModeEnabled: Bool = false
    @AppStorage("soundsEnabled") private var soundsEnabled: Bool = true
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Profile")) {
                    TextField("Your Name", text: $userName)
                        .autocapitalization(.words)
                }
                
                Section(header: Text("Appearance")) {
                    Toggle("Dark Mode", isOn: $darkModeEnabled)
                        .tint(Color.primaryApp)
                }
                
                Section(header: Text("Notifications")) {
                    Toggle("Enable Notifications", isOn: $notificationsEnabled)
                        .tint(Color.primaryApp)
                    
                    if notificationsEnabled {
                        NavigationLink(destination: NotificationSettingsView()) {
                            Text("Notification Preferences")
                        }
                    }
                }
                
                Section(header: Text("Sounds")) {
                    Toggle("Enable Sounds", isOn: $soundsEnabled)
                        .tint(Color.primaryApp)
                }
                
                Section(header: Text("Data Management")) {
                    Button(action: {
                        // Show backup options
                    }) {
                        HStack {
                            Image(systemName: "arrow.clockwise.icloud")
                            Text("Backup & Restore")
                        }
                    }
                    
                    Button(action: {
                        // Show export options
                    }) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("Export Data")
                        }
                    }
                }
            }
            .navigationTitle("Settings")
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
}

struct NotificationSettingsView: View {
    @AppStorage("reminderTime") private var reminderTime = Date()
    @AppStorage("dailyReminders") private var dailyReminders = true
    @AppStorage("weeklyReminders") private var weeklyReminders = true
    
    var body: some View {
        Form {
            Section(header: Text("Reminder Schedule")) {
                Toggle("Daily Reminders", isOn: $dailyReminders)
                    .tint(Color.primaryApp)
                
                Toggle("Weekly Summary", isOn: $weeklyReminders)
                    .tint(Color.primaryApp)
            }
            
            Section(header: Text("Reminder Time")) {
                DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
            }
        }
        .navigationTitle("Notification Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
