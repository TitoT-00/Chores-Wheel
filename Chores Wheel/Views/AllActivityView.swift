import SwiftUI

struct AllActivityView: View {
    @ObservedObject var viewModel: ChoreViewModel
    @State private var selectedFilter: ActivityFilter = .all
    @State private var searchText = ""
    
    enum ActivityFilter {
        case all, today, thisWeek, thisMonth
        
        var title: String {
            switch self {
            case .all: return "All"
            case .today: return "Today"
            case .thisWeek: return "This Week"
            case .thisMonth: return "This Month"
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Filter selector
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach([ActivityFilter.all, .today, .thisWeek, .thisMonth], id: \.title) { filter in
                        filterButton(filter)
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
            }
            .background(Color(.secondarySystemBackground))
            
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                
                TextField("Search activities", text: $searchText)
                    .autocapitalization(.none)
                
                if !searchText.isEmpty {
                    Button(action: {
                        searchText = ""
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding(8)
            .background(Color(.systemBackground))
            .cornerRadius(10)
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(.secondarySystemBackground))
            
            // Activity list
            if filteredActivities.isEmpty {
                emptyStateView
            } else {
                List {
                    ForEach(filteredActivities) { activity in
                        activityRow(activity)
                    }
                }
                .listStyle(PlainListStyle())
            }
        }
        .navigationTitle("Activity History")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var filteredActivities: [AssignmentHistory] {
        var activities = viewModel.assignmentHistory
        
        // Apply date filter
        switch selectedFilter {
        case .today:
            let calendar = Calendar.current
            activities = activities.filter { calendar.isDateInToday($0.date) }
        case .thisWeek:
            let calendar = Calendar.current
            activities = activities.filter {
                calendar.isDate($0.date, equalTo: Date(), toGranularity: .weekOfYear) &&
                calendar.isDate($0.date, equalTo: Date(), toGranularity: .year)
            }
        case .thisMonth:
            let calendar = Calendar.current
            activities = activities.filter {
                calendar.isDate($0.date, equalTo: Date(), toGranularity: .month) &&
                calendar.isDate($0.date, equalTo: Date(), toGranularity: .year)
            }
        case .all:
            break
        }
        
        // Apply search filter if needed
        if !searchText.isEmpty {
            activities = activities.filter { activity in
                if let chore = viewModel.chores.first(where: { $0.id == activity.choreId }),
                   chore.title.localizedCaseInsensitiveContains(searchText) {
                    return true
                }
                
                if let familyMember = viewModel.familyMembers.first(where: { $0.id == activity.familyMemberId }),
                   familyMember.name.localizedCaseInsensitiveContains(searchText) {
                    return true
                }
                
                return false
            }
        }
        
        // Sort by date (newest first)
        return activities.sorted { $0.date > $1.date }
    }
    
    private func filterButton(_ filter: ActivityFilter) -> some View {
        Button(action: {
            selectedFilter = filter
        }) {
            Text(filter.title)
                .font(.subheadline)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(selectedFilter == filter ? Color.primaryApp : Color.clear)
                )
                .foregroundColor(selectedFilter == filter ? .white : .primary)
        }
    }
    
    private func activityRow(_ activity: AssignmentHistory) -> some View {
        HStack(spacing: 16) {
            Circle()
                .fill(Color.primaryApp.opacity(0.2))
                .frame(width: 40, height: 40)
                .overlay(
                    Image(systemName: "checkmark.circle")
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
                
                HStack {
                    if let familyMember = viewModel.familyMembers.first(where: { $0.id == activity.familyMemberId }) {
                        Text("Completed by \(familyMember.name)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    } else {
                        Text("Completed by Unknown")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Text(formatDate(activity.date))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 8)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Activities Found")
                .font(.headline)
            
            Text("Try changing your filters or check back later after completing some chores.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Spacer()
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

struct AllActivityView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            AllActivityView(viewModel: ChoreViewModel())
        }
    }
}
