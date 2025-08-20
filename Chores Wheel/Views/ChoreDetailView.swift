//  ChoreDetailView.swift
import SwiftUI

struct ChoreDetailView: View {
    let chore: ChoreAssignment
    @ObservedObject var viewModel: ChoreViewModel
    @State private var isAssigning = false
    @State private var showConfetti = false
    @State private var animateHistory = false
    @State private var isEditing = false
    @State private var editedTitle = ""
    @State private var editedDescription = ""
    @State private var editedFrequency = ChoreFrequency.daily
    @State private var showEditSuccess = false
    @State private var showCompleteSuccess = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header card with chore details
                choreHeaderCard
                
                // Assignment card
                assignmentCard
                
                // History card
                historyCard
            }
            .padding()
        }
        .background(Color.backgroundApp.ignoresSafeArea())
        .navigationTitle("Chore Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: {
                        // Set up edit mode with current values
                        editedTitle = chore.title
                        editedDescription = chore.description
                        editedFrequency = chore.frequency
                        isEditing = true
                    }) {
                        Label("Edit Chore", systemImage: "pencil")
                    }
                    
                    Button(action: {
                        // Mark complete action
                        markChoreComplete()
                    }) {
                        Label("Mark Complete", systemImage: "checkmark.circle")
                    }
                    
                    Button(role: .destructive, action: {
                        // Delete action would go here
                    }) {
                        Label("Delete Chore", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundColor(Color.primaryApp)
                }
            }
        }
        .onAppear {
            if let choreId = chore.id {
                viewModel.loadAssignmentHistoryForChore(choreId: choreId)
                
                // Animate history items when view appears
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                        animateHistory = true
                    }
                }
            }
        }
        .sheet(isPresented: $isEditing) {
            editChoreView
        }
        .overlay {
            if showEditSuccess {
                successOverlay(message: "Chore Updated")
            }
            if showCompleteSuccess {
                successOverlay(message: "Chore Completed")
            }
        }
    }
    
    // MARK: - Component Views
    
    private var choreHeaderCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Category badge and title
            HStack(alignment: .top) {
                // Category icon
                ZStack {
                    Circle()
                        .fill(categoryColor.opacity(0.15))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: categoryIcon)
                        .font(.system(size: 24))
                        .foregroundColor(categoryColor)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(chore.title)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.primary)
                    
                    HStack {
                        Text(chore.frequency.description)
                            .font(.subheadline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(categoryColor.opacity(0.1))
                            )
                            .foregroundColor(categoryColor)
                    }
                }
                
                Spacer()
            }
            
            // Description
            Text(chore.description)
                .font(.body)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 8)
            
            // Details grid
            VStack(spacing: 12) {
                detailRow(title: "Created", value: "August 15, 2025", icon: "calendar")
                detailRow(title: "Last Completed", value: lastCompletionDate, icon: "clock")
                detailRow(title: "Completion Count", value: "\(completionCount)", icon: "checkmark.circle")
            }
            .padding(.vertical, 8)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }
    
    private func detailRow(title: String, value: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(categoryColor)
                .frame(width: 24, height: 24)
            
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline.weight(.medium))
                .foregroundColor(.primary)
        }
    }
    
    private var assignmentCard: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                Text("Current Assignment")
                    .font(.headline)
                
                Spacer()
            }
            
            // Current assignee
            HStack(spacing: 16) {
                if let assigneeId = chore.assignedTo,
                   let assignee = viewModel.familyMembers.first(where: { $0.id == assigneeId }) {
                    
                    Circle()
                        .fill(Color.primaryApp.opacity(0.2))
                        .frame(width: 50, height: 50)
                        .overlay(
                            Text(assignee.name.prefix(1).uppercased())
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(Color.primaryApp)
                        )
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(assignee.name)
                            .font(.system(size: 18, weight: .semibold))
                        
                        Text("Currently responsible")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                } else {
                    Circle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 50, height: 50)
                        .overlay(
                            Image(systemName: "person.fill.questionmark")
                                .font(.system(size: 20))
                                .foregroundColor(.gray)
                        )
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Unassigned")
                            .font(.system(size: 18, weight: .semibold))
                        
                        Text("No one is responsible yet")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.secondarySystemBackground))
            )
            
            // Assign button
            Button(action: {
                withAnimation {
                    isAssigning = true
                    if let index = viewModel.chores.firstIndex(where: { $0.id == chore.id }) {
                        viewModel.assignNextPerson(for: index)
                        
                        // Show confetti after assignment
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            withAnimation {
                                showConfetti = true
                            }
                            
                            // Hide confetti after delay
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                withAnimation {
                                    showConfetti = false
                                    isAssigning = false
                                }
                            }
                        }
                    }
                }
            }) {
                HStack {
                    Text("Assign to Next Person")
                        .font(.headline)
                    
                    if isAssigning {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "arrow.right")
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.primaryApp, Color.accentApp]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .foregroundColor(.white)
                .cornerRadius(12)
                .shadow(color: Color.primaryApp.opacity(0.3), radius: 5, x: 0, y: 3)
            }
            .disabled(isAssigning)
            .overlay(
                Group {
                    if showConfetti {
                        // Simple confetti effect
                        ZStack {
                            ForEach(0..<20) { i in
                                Circle()
                                    .fill(i % 3 == 0 ? Color.primaryApp : 
                                          i % 3 == 1 ? Color.secondaryApp : Color.accentApp)
                                    .frame(width: CGFloat.random(in: 5...10))
                                    .position(
                                        x: CGFloat.random(in: 0...300),
                                        y: CGFloat.random(in: 0...100)
                                    )
                                    .offset(y: showConfetti ? 200 : -50)
                                    .opacity(showConfetti ? 0 : 1)
                                    .animation(
                                        .easeOut(duration: 1)
                                        .delay(Double.random(in: 0...0.5)),
                                        value: showConfetti
                                    )
                            }
                        }
                    }
                }
            )
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }
    
    private var historyCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Text("Assignment History")
                    .font(.headline)
                
                Spacer()
                
                Button(action: {
                    if let choreId = chore.id {
                        viewModel.loadAssignmentHistoryForChore(choreId: choreId)
                    }
                }) {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(Color.primaryApp)
                }
            }
            
            if let choreId = chore.id {
                // Extract filtered history to a separate property
                let filteredHistory = viewModel.assignmentHistory.filter { $0.choreId == choreId }
                
                if filteredHistory.isEmpty {
                    emptyHistoryView
                } else {
                    historyListView(filteredHistory: filteredHistory)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Helper Views
    
    private var emptyHistoryView: some View {
        VStack(spacing: 20) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 40))
                .foregroundColor(Color.secondaryApp.opacity(0.5))
            
            Text("No assignment history available")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }
    
    private func historyListView(filteredHistory: [AssignmentHistory]) -> some View {
        ForEach(Array(zip(0..<filteredHistory.count, filteredHistory)), id: \.1.id) { index, entry in
            HStack(spacing: 16) {
                // Timeline dot and line
                ZStack(alignment: .center) {
                    Rectangle()
                        .fill(Color.secondaryApp.opacity(0.2))
                        .frame(width: 2)
                        .offset(x: 0, y: index == 0 ? 10 : 0)
                        .frame(height: index == filteredHistory.count - 1 ? 24 : 50)
                    
                    Circle()
                        .fill(Color.secondaryApp)
                        .frame(width: 10, height: 10)
                }
                .frame(width: 20)
                
                // Entry details
                VStack(alignment: .leading, spacing: 6) {
                    let familyMemberId = entry.familyMemberId
                    if let familyMember = viewModel.familyMembers.first(where: { $0.id == familyMemberId }) {
                        Text(familyMember.name)
                            .font(.system(size: 16, weight: .medium))
                    } else {
                        Text("Unknown")
                            .font(.system(size: 16, weight: .medium))
                    }
                    
                    Text(formatDate(entry.date))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Time ago
                Text(timeAgo(from: entry.date))
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color(.systemGray6))
                    )
            }
            .padding(.vertical, 4)
            .offset(x: animateHistory ? 0 : -50)
            .opacity(animateHistory ? 1 : 0)
            .animation(
                .spring(response: 0.6, dampingFraction: 0.8)
                .delay(Double(index) * 0.1),
                value: animateHistory
            )
        }
    }
    
    // MARK: - Helper Properties and Methods
    
    private var categoryColor: Color {
        switch chore.frequency {
        case .daily:
            return Color.primaryApp
        case .weekly:
            return Color.secondaryApp
        case .biweekly:
            return Color(hex: "9B59B6")
        case .monthly:
            return Color.accentApp
        }
    }
    
    private var categoryIcon: String {
        switch chore.frequency {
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
    
    private var lastCompletionDate: String {
        if let choreId = chore.id,
           let lastEntry = viewModel.assignmentHistory.first(where: { $0.choreId == choreId }) {
            return formatDate(lastEntry.date)
        }
        return "Never"
    }
    
    private var completionCount: Int {
        if let choreId = chore.id {
            return viewModel.assignmentHistory.filter { $0.choreId == choreId }.count
        }
        return 0
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func timeAgo(from date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
    
    // MARK: - Edit Chore
    
    private var editChoreView: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Title field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Title")
                            .font(.headline)
                        
                        TextField("Chore title", text: $editedTitle)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                    }
                    
                    // Description field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description")
                            .font(.headline)
                        
                        TextEditor(text: $editedDescription)
                            .padding()
                            .frame(minHeight: 100)
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                    }
                    
                    // Frequency picker
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Frequency")
                            .font(.headline)
                        
                        Picker("Frequency", selection: $editedFrequency) {
                            ForEach(ChoreFrequency.allCases, id: \.self) { frequency in
                                Text(frequency.description).tag(frequency)
                            }
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }
                    
                    // Save button
                    Button(action: saveEditedChore) {
                        Text("Save Changes")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.primaryApp)
                            .cornerRadius(10)
                    }
                    .padding(.top, 20)
                }
                .padding()
            }
            .navigationTitle("Edit Chore")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isEditing = false
                    }
                }
            }
        }
    }
    
    private func saveEditedChore() {
        guard chore.id != nil else { return }
        
        // Create updated chore with edited values but keep other properties the same
        var updatedChore = chore
        updatedChore.title = editedTitle
        updatedChore.description = editedDescription
        updatedChore.frequency = editedFrequency
        updatedChore.lastUpdated = Date()
        
        // Update the chore in the view model
        viewModel.updateChore(updatedChore) { error in
            if error == nil {
                // Dismiss edit sheet
                isEditing = false
                
                // Show success message
                withAnimation {
                    showEditSuccess = true
                }
                
                // Hide success message after delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    withAnimation {
                        showEditSuccess = false
                    }
                }
            }
        }
    }
    
    // MARK: - Mark Complete
    
    private func markChoreComplete() {
        guard let choreId = chore.id else { return }
        
        viewModel.markChoreComplete(chore) { error in
            if error == nil {
                // Show success message
                withAnimation {
                    showCompleteSuccess = true
                }
                
                // Hide success message after delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    withAnimation {
                        showCompleteSuccess = false
                    }
                }
                
                // Reload assignment history
                viewModel.loadAssignmentHistoryForChore(choreId: choreId)
            }
        }
    }
    
    private func successOverlay(message: String) -> some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.green)
                
                Text(message)
                    .font(.headline)
                    .foregroundColor(.white)
            }
            .padding(30)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemBackground).opacity(0.9))
            )
            .transition(.scale.combined(with: .opacity))
        }
        .transition(.opacity)
    }
}

// MARK: - Preview
struct ChoreDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ChoreDetailView(
                chore: ChoreAssignment(
                    id: "1",
                    title: "Sample Chore",
                    description: "This is a sample chore for preview",
                    currentIndex: 0,
                    assignedTo: nil,
                    assignedName: nil,
                    lastUpdated: Date(),
                    frequency: .weekly
                ),
                viewModel: ChoreViewModel()
            )
        }
    }
}
