import SwiftUI

struct HelpSupportView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var selectedFAQ: FAQ? = nil
    @State private var showingContactForm = false
    
    let faqs = [
        FAQ(question: "How do I add a new chore?", 
            answer: "To add a new chore, go to the Chores tab and tap the '+' button in the top right corner. Fill in the chore details including title, description, frequency, and assign it to a family member."),
        FAQ(question: "How do I add family members?", 
            answer: "Navigate to the Family tab and tap the '+' button. Enter the family member's name and optionally upload a photo."),
        FAQ(question: "How do chore assignments work?", 
            answer: "Chores can be assigned to specific family members when creating or editing a chore. The app will track who completes which chores and maintain assignment history."),
        FAQ(question: "Can I see statistics of completed chores?", 
            answer: "Yes! The Dashboard tab shows an overview of total chores, completed chores, and family members. You can also see recent activity and access more detailed statistics."),
        FAQ(question: "How do I mark a chore as completed?", 
            answer: "Open the chore from the Chores list and tap the 'Mark Complete' button. This will record the completion and update the chore's next due date based on its frequency."),
        FAQ(question: "How do I reset my data?", 
            answer: "Go to the Profile tab, scroll down to 'Data Management' and tap 'Clear All Data'. This will remove all chores, family members, and history.")
    ]
    
    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("Frequently Asked Questions")) {
                    ForEach(faqs) { faq in
                        Button(action: {
                            selectedFAQ = faq
                        }) {
                            HStack {
                                Text(faq.question)
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                                    .font(.caption)
                            }
                        }
                    }
                }
                
                Section(header: Text("Contact Support")) {
                    Button(action: {
                        showingContactForm = true
                    }) {
                        HStack {
                            Image(systemName: "envelope")
                                .foregroundColor(Color.primaryApp)
                            Text("Email Support")
                                .foregroundColor(.primary)
                        }
                    }
                    
                    Link(destination: URL(string: "https://choreswheel.app/support")!) {
                        HStack {
                            Image(systemName: "globe")
                                .foregroundColor(Color.primaryApp)
                            Text("Visit Support Website")
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                }
                
                Section(header: Text("Tutorials")) {
                    NavigationLink(destination: TutorialView(title: "Getting Started", videoID: "getting-started")) {
                        HStack {
                            Image(systemName: "play.circle")
                                .foregroundColor(Color.primaryApp)
                            Text("Getting Started")
                        }
                    }
                    
                    NavigationLink(destination: TutorialView(title: "Managing Chores", videoID: "managing-chores")) {
                        HStack {
                            Image(systemName: "play.circle")
                                .foregroundColor(Color.primaryApp)
                            Text("Managing Chores")
                        }
                    }
                    
                    NavigationLink(destination: TutorialView(title: "Family Management", videoID: "family-management")) {
                        HStack {
                            Image(systemName: "play.circle")
                                .foregroundColor(Color.primaryApp)
                            Text("Family Management")
                        }
                    }
                }
                
                Section(header: Text("App Information")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.gray)
                    }
                }
            }
            .navigationTitle("Help & Support")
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
            .sheet(item: $selectedFAQ) { faq in
                FAQDetailView(faq: faq)
            }
            .sheet(isPresented: $showingContactForm) {
                ContactSupportView()
            }
        }
    }
}

struct FAQ: Identifiable {
    let id = UUID()
    let question: String
    let answer: String
}

struct FAQDetailView: View {
    @Environment(\.presentationMode) var presentationMode
    let faq: FAQ
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(faq.question)
                        .font(.headline)
                        .padding(.bottom, 8)
                    
                    Text(faq.answer)
                        .font(.body)
                }
                .padding()
            }
            .navigationTitle("FAQ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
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

struct ContactSupportView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var name = ""
    @State private var email = ""
    @State private var subject = ""
    @State private var message = ""
    @State private var showingAlert = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Contact Information")) {
                    TextField("Name", text: $name)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                }
                
                Section(header: Text("Message")) {
                    TextField("Subject", text: $subject)
                    
                    ZStack(alignment: .topLeading) {
                        if message.isEmpty {
                            Text("How can we help you?")
                                .foregroundColor(.gray)
                                .padding(.top, 8)
                                .padding(.leading, 5)
                        }
                        
                        TextEditor(text: $message)
                            .frame(minHeight: 150)
                    }
                }
                
                Section {
                    Button(action: {
                        // Send support request
                        showingAlert = true
                    }) {
                        Text("Submit")
                            .frame(maxWidth: .infinity)
                            .foregroundColor(.white)
                    }
                    .listRowBackground(Color.primaryApp)
                }
            }
            .navigationTitle("Contact Support")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Text("Cancel")
                    }
                }
            }
            .alert(isPresented: $showingAlert) {
                Alert(
                    title: Text("Thank You"),
                    message: Text("Your support request has been submitted. We'll get back to you as soon as possible."),
                    dismissButton: .default(Text("OK")) {
                        presentationMode.wrappedValue.dismiss()
                    }
                )
            }
        }
    }
}

struct TutorialView: View {
    let title: String
    let videoID: String
    
    var body: some View {
        VStack(spacing: 20) {
            // Video player placeholder
            ZStack {
                Rectangle()
                    .fill(Color.black.opacity(0.8))
                    .aspectRatio(16/9, contentMode: .fit)
                
                Image(systemName: "play.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 50)
                    .foregroundColor(.white)
            }
            .cornerRadius(12)
            
            // Tutorial content
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("How to use this feature")
                        .font(.headline)
                    
                    Text("This tutorial will guide you through the process of using the \(title) feature in the Chores Wheel app. Follow along with the video above for a visual demonstration.")
                    
                    Text("Key Steps:")
                        .font(.headline)
                        .padding(.top, 8)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        stepView(number: 1, text: "Navigate to the appropriate section")
                        stepView(number: 2, text: "Follow the on-screen instructions")
                        stepView(number: 3, text: "Complete the process")
                        stepView(number: 4, text: "Verify your changes")
                    }
                    
                    Text("For more detailed instructions, please refer to our online documentation or contact support.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.top, 16)
                }
                .padding()
            }
        }
        .padding()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func stepView(number: Int, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.primaryApp)
                    .frame(width: 24, height: 24)
                
                Text("\(number)")
                    .font(.caption)
                    .bold()
                    .foregroundColor(.white)
            }
            
            Text(text)
                .font(.body)
            
            Spacer()
        }
    }
}

struct HelpSupportView_Previews: PreviewProvider {
    static var previews: some View {
        HelpSupportView()
    }
}
