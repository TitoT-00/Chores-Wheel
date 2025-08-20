//  ChoreListView.swift

import SwiftUI

struct ChoreListView: View {
    @ObservedObject var viewModel: ChoreViewModel
    @State private var showingAddChore = false
    @State private var searchText = ""
    @State private var selectedFilter: ChoreFilter = .all
    @State private var animateList = false
    
    // Filter options
    enum ChoreFilter: String, CaseIterable, Identifiable {
        case all = "All"
        case daily = "Daily"
        case weekly = "Weekly"
        case monthly = "Monthly"
        
        var id: String { self.rawValue }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Search and filter bar
            searchAndFilterBar
            
            // Chores list
            if filteredChores.isEmpty {
                emptyStateView
            } else {
                choresList
            }
        }
        .navigationTitle("Family Chores")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showingAddChore = true
                }) {
                    Image(systemName: "plus")
                        .foregroundColor(Color.primaryApp)
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink(destination: Text("History View").padding()) {
                    Label("History", systemImage: "clock")
                        .foregroundColor(Color.primaryApp)
                }
            }
        }
        .sheet(isPresented: $showingAddChore) {
            AddChoreView(viewModel: viewModel)
        }
        .onAppear {
            // Load data and animate list items when view appears
            viewModel.loadData()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    animateList = true
                }
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var filteredChores: [ChoreAssignment] {
        var chores = viewModel.chores
        
        // Apply search filter
        if !searchText.isEmpty {
            chores = chores.filter { $0.title.localizedCaseInsensitiveContains(searchText) || 
                                   $0.description.localizedCaseInsensitiveContains(searchText) }
        }
        
        // Apply category filter
        if selectedFilter != .all {
            chores = chores.filter { $0.frequency.description == selectedFilter.rawValue }
        }
        
        return chores
    }
    
    // MARK: - Component Views
    
    private var searchAndFilterBar: some View {
        VStack(spacing: 12) {
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                
                TextField("Search chores...", text: $searchText)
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
            
            // Filter tabs
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(ChoreFilter.allCases) { filter in
                        filterButton(filter)
                    }
                }
                .padding(.horizontal, 4)
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .padding(.bottom, 4)
        .background(Color(.systemBackground))
    }
    
    private func filterButton(_ filter: ChoreFilter) -> some View {
        Button(action: { selectedFilter = filter }) {
            Text(filter.rawValue)
                .font(.subheadline)
                .fontWeight(selectedFilter == filter ? .semibold : .regular)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .background(
                    Capsule()
                        .fill(selectedFilter == filter ? 
                              Color.primaryApp : Color(.systemGray6))
                )
                .foregroundColor(selectedFilter == filter ? .white : .primary)
                .animation(.easeInOut(duration: 0.2), value: selectedFilter)
        }
    }
    
    private var choresList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(Array(filteredChores.enumerated()), id: \.element.id) { index, chore in
                    NavigationLink(destination: ChoreDetailView(chore: chore, viewModel: viewModel)) {
                        ChoreRowView(chore: chore, viewModel: viewModel)
                            .padding(.horizontal)
                            .offset(y: animateList ? 0 : 50)
                            .opacity(animateList ? 1.0 : 0.0)
                            .animation(
                                .spring(response: 0.6, dampingFraction: 0.8)
                                .delay(Double(index) * 0.05),
                                value: animateList
                            )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.bottom, 20)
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
            
            Image(systemName: "list.bullet")
                .font(.system(size: 60))
                .foregroundColor(Color.primaryApp.opacity(0.5))
            
            Text("No Chores Found")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(searchText.isEmpty ? 
                 "Add your first chore to get started" : 
                 "No chores match your search criteria")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            if searchText.isEmpty && selectedFilter != .all {
                Button(action: { selectedFilter = .all }) {
                    Text("Clear Filter")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Color.primaryApp)
                        .cornerRadius(10)
                }
                .padding(.top, 10)
            }
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
    
}

struct ChoreRowView: View {
    let chore: ChoreAssignment
    @ObservedObject var viewModel: ChoreViewModel
    @State private var showingOptions = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 16) {
                // Category icon
                ZStack {
                    Circle()
                        .fill(categoryColor.opacity(0.15))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: categoryIcon)
                        .font(.system(size: 20))
                        .foregroundColor(categoryColor)
                }
                
                // Chore details
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(chore.title)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.primary)
                        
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
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                        .padding(.bottom, 8)
                    
                    // Assignment info
                    HStack(spacing: 12) {
                        if let assigneeId = chore.assignedTo,
                           let assignee = viewModel.familyMembers.first(where: { $0.id == assigneeId }) {
                            HStack(spacing: 6) {
                                Image(systemName: "person.fill")
                                    .font(.caption)
                                    .foregroundColor(Color.primaryApp)
                                
                                Text(assignee.name)
                                    .font(.caption)
                                    .foregroundColor(.primary)
                            }
                        } else {
                            HStack(spacing: 6) {
                                Image(systemName: "person.fill")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                Text("Unassigned")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Spacer()
                        
                        // Next button with improved styling
                        Button(action: {
                            if let index = viewModel.chores.firstIndex(where: { $0.id == chore.id }) {
                                withAnimation {
                                    viewModel.assignNextPerson(for: index)
                                }
                            }
                        }) {
                            HStack(spacing: 4) {
                                Text("Next")
                                    .font(.caption.bold())
                                
                                Image(systemName: "arrow.right")
                                    .font(.caption)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(Color.primaryApp)
                            )
                            .foregroundColor(.white)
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
    
    // MARK: - Helper Properties
    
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
            return "clock"
        case .weekly:
            return "calendar"
        case .biweekly:
            return "calendar.circle"
        case .monthly:
            return "calendar.badge.plus"
        }
    }
}

// MARK: - Preview
struct ChoreListView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ChoreListView(viewModel: ChoreViewModel())
        }
    }
}
