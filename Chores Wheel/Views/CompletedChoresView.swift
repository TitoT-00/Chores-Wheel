//  CompletedChoresView.swift

import SwiftUI

struct CompletedChoresView: View {
    @ObservedObject var viewModel: ChoreViewModel
    @State private var animateList = false
    @State private var searchText = ""
    
    var body: some View {
        ZStack {
            // Background
            Color.backgroundApp.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Search bar
                searchBar
                
                if filteredCompletedChores.isEmpty {
                    emptyStateView
                } else {
                    completedChoresList
                }
            }
        }
        .navigationTitle("Completed Chores")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { viewModel.refreshData() }) {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(Color.primaryApp)
                }
            }
        }
        .onAppear {
            // Load data and animate list items when view appears
            viewModel.loadData()
            viewModel.loadAssignmentHistory()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    animateList = true
                }
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var filteredCompletedChores: [ChoreAssignment] {
        if searchText.isEmpty {
            return viewModel.completed
        } else {
            return viewModel.completed.filter { 
                $0.title.localizedCaseInsensitiveContains(searchText) || 
                $0.description.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    // MARK: - Component Views
    
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search completed chores...", text: $searchText)
                .autocapitalization(.none)
                .disableAutocorrection(true)
            
            if !searchText.isEmpty {
                Button(action: { searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(10)
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .padding()
    }
    
    private var completedChoresList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(Array(filteredCompletedChores.enumerated()), id: \.element.id) { index, chore in
                    CompletedChoreRowView(chore: chore, viewModel: viewModel)
                        .padding(.horizontal)
                        .offset(y: animateList ? 0 : 50)
                        .opacity(animateList ? 1.0 : 0.0)
                        .animation(
                            .spring(response: 0.6, dampingFraction: 0.8)
                            .delay(Double(index) * 0.05),
                            value: animateList
                        )
                }
            }
            .padding(.vertical)
        }
        .refreshable {
            withAnimation {
                viewModel.refreshData()
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(Color.secondaryApp.opacity(0.5))
            
            Text("No Completed Chores")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Completed chores will appear here")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: {
                withAnimation {
                    viewModel.refreshData()
                }
            }) {
                Text("Refresh")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.secondaryApp)
                    .cornerRadius(10)
            }
            .padding(.top, 10)
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct CompletedChoreRowView: View {
    let chore: ChoreAssignment
    @ObservedObject var viewModel: ChoreViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 16) {
                // Completed icon
                ZStack {
                    Circle()
                        .fill(Color.green.opacity(0.15))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Color.green)
                }
                
                // Chore details
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(chore.title)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.secondary)
                            .strikethrough()
                        
                        Spacer()
                        
                        Text(chore.frequency.description)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(Color(.systemGray6))
                            )
                    }
                    
                    Text(chore.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary.opacity(0.8))
                        .lineLimit(2)
                        .padding(.bottom, 8)
                    
                    // Completion info
                    if let lastAssignment = viewModel.assignmentHistory.first(where: { $0.choreId == chore.id }),
                       let familyMember = viewModel.familyMembers.first(where: { $0.id == lastAssignment.familyMemberId }) {
                        HStack(spacing: 6) {
                            Image(systemName: "person.fill")
                                .font(.caption)
                                .foregroundColor(Color.secondaryApp)
                            
                            Text("Completed by \(familyMember.name)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Spacer()
                            
                            Text(timeAgo(from: lastAssignment.date))
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        )
    }
    
    // MARK: - Helper Methods
    
    private func timeAgo(from date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}
