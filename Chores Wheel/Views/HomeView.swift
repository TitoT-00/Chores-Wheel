//  HomeView.swift

import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: ChoreViewModel
    @State private var selectedTab = 0
    @State private var showingQuickAddChore = false
    
    var body: some View {
            ZStack {
                // Background gradient
                LinearGradient.primaryGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    headerView
                    
                    // Main content
                    ScrollView {
                        VStack(spacing: 24) {
                            // Stats summary
                            statsView
                            
                            // Navigation cards
                            navigationCardsView
                            
                            // Recent activity
                            if !viewModel.assignmentHistory.isEmpty {
                                recentActivityView
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 30)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 30)
                            .fill(Color.backgroundApp)
                            .ignoresSafeArea(edges: .bottom)
                    )
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingQuickAddChore) {
                QuickAddChoreView(viewModel: viewModel, isPresented: $showingQuickAddChore)
            }
            .onAppear {
                viewModel.refreshData()
            }
    }
    
    // MARK: - Component Views
    
    private var headerView: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Chores Wheel")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.9))
                    
                    Text("Family Dashboard")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                }
                
                Spacer()
            }
            
            // Date display
            HStack {
                Text(formattedDate)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
                
                Spacer()
            }
        }
        .padding(.horizontal)
        .padding(.top, 20)
        .padding(.bottom, 30)
    }
    
    private var statsView: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Today's Overview")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button(action: { viewModel.refreshData() }) {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(Color.primaryApp)
                }
            }
            
            HStack(spacing: 16) {
                statCard(
                    title: "Total",
                    value: "\(viewModel.chores.count)",
                    icon: "list.bullet",
                    color: Color.primaryApp
                )
                
                statCard(
                    title: "Completed",
                    value: "\(viewModel.completed.count)",
                    icon: "checkmark.circle",
                    color: Color.secondaryApp
                )
                
                statCard(
                    title: "Family",
                    value: "\(viewModel.familyMembers.count)",
                    icon: "person.2",
                    color: Color.accentApp
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
        .padding(.top, 16)
    }
    
    private func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemBackground))
        )
    }
    
    private var navigationCardsView: some View {
        VStack(spacing: 16) {
            Text("Quick Actions")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                NavigationLink(destination: ChoreListView(viewModel: viewModel)) {
                    quickActionCard(
                        title: "All Chores",
                        icon: "list.bullet",
                        color: Color.primaryApp
                    )
                }
                .buttonStyle(PlainButtonStyle())
                
                NavigationLink(destination: CompletedChoresView(viewModel: viewModel)) {
                    quickActionCard(
                        title: "Completed",
                        icon: "checkmark.circle",
                        color: Color.secondaryApp
                    )
                }
                .buttonStyle(PlainButtonStyle())
                
                Button(action: {
                    showingQuickAddChore = true
                }) {
                    quickActionCard(
                        title: "Add Chore",
                        icon: "plus.circle",
                        color: Color.accentApp
                    )
                }
                .buttonStyle(PlainButtonStyle())
                
                NavigationLink(destination: FamilyMembersView(viewModel: viewModel)) {
                    quickActionCard(
                        title: "Family",
                        icon: "person.2",
                        color: Color(hex: "9B59B6")
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }
    
    private func quickActionCard(title: String, icon: String, color: Color) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(color)
            
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
        )
    }
    
    private var recentActivityView: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Recent Activity")
                    .font(.headline)
                
                Spacer()
                
                NavigationLink {                    
                    AllActivityView(viewModel: viewModel)
                } label: {
                    Text("See all")
                        .font(.subheadline)
                        .foregroundColor(Color.primaryApp)
                }
            }
            
            ForEach(Array(viewModel.assignmentHistory.prefix(3))) { activity in
                HStack(spacing: 16) {
                    Circle()
                        .fill(Color.primaryApp.opacity(0.2))
                        .frame(width: 40, height: 40)
                        .overlay(
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .foregroundColor(Color.primaryApp)
                        )
                    
                    VStack(alignment: .leading, spacing: 4) {
                        if let chore = viewModel.chores.first(where: { $0.id == activity.choreId }) {
                            Text(chore.title)
                                .font(.system(size: 16, weight: .medium))
                        } else {
                            Text("Unknown Chore")
                                .font(.system(size: 16, weight: .medium))
                        }
                        
                        if let familyMember = viewModel.familyMembers.first(where: { $0.id == activity.familyMemberId }) {
                            Text("Completed by \(familyMember.name)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        } else {
                            Text("Completed by Unknown")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    Text(timeAgo(from: activity.date))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 8)
                
                if activity.id != viewModel.assignmentHistory.prefix(3).last?.id {
                    Divider()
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
    
    // MARK: - Helper Properties and Methods
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d, yyyy"
        return formatter.string(from: Date())
    }
    
    private func timeAgo(from date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - Preview
struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            HomeView(viewModel: ChoreViewModel())
        }
    }
}
