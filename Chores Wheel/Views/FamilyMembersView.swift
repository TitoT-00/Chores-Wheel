import SwiftUI

enum SortOption: String, CaseIterable {
    case nameAsc = "Name (A-Z)"
    case nameDesc = "Name (Z-A)"
    case typeAdult = "Adults First"
    case typeChild = "Children First"
    case mostAssigned = "Most Assigned"
    case mostCompleted = "Most Completed"
}

struct FamilyMembersView: View {
    @ObservedObject var viewModel: ChoreViewModel
    @State private var showingAddMember = false
    @State private var showingEditMember = false
    @State private var showingDeleteConfirmation = false
    @State private var selectedMember: FamilyMember?
    @State private var memberToDelete: FamilyMember?
    @State private var isRefreshing = false
    @State private var sortOption: SortOption = .nameAsc
    @State private var showingSortOptions = false
    
    var body: some View {
        ZStack {
            Color.backgroundApp.ignoresSafeArea()
            
            // Content
            contentView
        }
        .navigationTitle("Family Members")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showingAddMember = true
                }) {
                    Image(systemName: "person.badge.plus")
                        .foregroundColor(Color.primaryApp)
                }
            }
        }
        .sheet(isPresented: $showingAddMember) {
            AddFamilyMemberView(viewModel: viewModel, isPresented: $showingAddMember)
        }
        .sheet(isPresented: $showingEditMember) {
            if let member = selectedMember {
                EditFamilyMemberView(viewModel: viewModel, isPresented: $showingEditMember, familyMember: member)
            }
        }
        .alert(isPresented: $showingDeleteConfirmation) {
            Alert(
                title: Text("Delete Member"),
                message: Text("Are you sure you want to delete \(memberToDelete?.name ?? "this member")? This action cannot be undone."),
                primaryButton: .destructive(Text("Delete")) {
                    if let member = memberToDelete, let id = member.id {
                        deleteFamilyMember(id: id)
                    }
                },
                secondaryButton: .cancel()
            )
        }
        .onAppear {
            viewModel.loadData()
            viewModel.loadAssignmentHistory()
        }
    }
    
    // MARK: - Component Views
    
    
    private var contentView: some View {
        VStack {
            // Sort and Refresh buttons
            HStack {
                Button(action: {
                    showingSortOptions = true
                }) {
                    HStack {
                        Image(systemName: "arrow.up.arrow.down")
                        Text("Sort")
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
                .confirmationDialog("Sort By", isPresented: $showingSortOptions, titleVisibility: .visible) {
                    ForEach(SortOption.allCases, id: \.self) { option in
                        Button(option.rawValue) {
                            sortOption = option
                        }
                    }
                }
                
                Spacer()
                
                Button(action: {
                    isRefreshing = true
                    viewModel.refreshData()
                    // Stop the animation after a short delay
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        isRefreshing = false
                    }
                }) {
                    Image(systemName: "arrow.clockwise")
                        .rotationEffect(Angle(degrees: isRefreshing ? 360 : 0))
                        .animation(isRefreshing ? Animation.linear(duration: 1).repeatForever(autoreverses: false) : .default, value: isRefreshing)
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            
            ScrollView {
                if viewModel.familyMembers.isEmpty {
                    emptyStateView
                } else {
                    VStack(spacing: 8) {
                        // Current sort indicator
                        HStack {
                            Text("Sorted by: \(sortOption.rawValue)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(Color(.systemGray6))
                                )
                            
                            Spacer()
                        }
                        .padding(.horizontal)
                        
                        LazyVStack(spacing: 16) {
                            ForEach(sortedMembers) { member in
                                memberCard(for: member)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
            }
            .padding(.vertical)
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "person.badge.plus")
                .font(.system(size: 24))
                .foregroundColor(Color.accentApp.opacity(0.3))
            
            Text("No Family Members Yet")
                .font(.title2)
                .fontWeight(.medium)
            
            Text("Add family members to assign chores to them")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: {
                showingAddMember = true
            }) {
                HStack {
                    Image(systemName: "plus")
                    Text("Add Family Member")
                }
                .padding()
                .background(Color.primaryApp)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            .padding(.top, 10)
            
            Spacer()
        }
        .padding()
    }
    
    func memberCard(for member: FamilyMember) -> some View {
        HStack(spacing: 16) {
            // Avatar
            ZStack {
                Circle()
                    .fill(member.isAdult ? Color.primaryApp.opacity(0.2) : Color.accentApp.opacity(0.2))
                    .frame(width: 60, height: 60)
                
                Text(member.name.prefix(2).uppercased())
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(member.isAdult ? Color.primaryApp : Color.accentApp)
            }
            
            // Member details
            VStack(alignment: .leading, spacing: 6) {
                Text(member.name)
                    .font(.headline)
                    .foregroundColor(Color(.darkText))
                
                HStack(spacing: 8) {
                    Text(member.isAdult ? "Adult" : "Child")
                        .font(.caption)
                        .fontWeight(.medium)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(member.isAdult ? Color.primaryApp.opacity(0.2) : Color.accentApp.opacity(0.2))
                        )
                        .foregroundColor(member.isAdult ? Color.primaryApp : Color.accentApp)
                    
                    if let email = member.email, !email.isEmpty {
                        Text(email)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }
                
                // Chore statistics
                if let memberId = member.id {
                    let assignedChores = viewModel.chores.filter { $0.assignedTo == memberId }
                    let completedCount = viewModel.assignmentHistory.filter { $0.familyMemberId == memberId }.count
                    
                    HStack(spacing: 12) {
                        statsItem(icon: "list.bullet", value: assignedChores.count, label: "Assigned", color: Color.blue)
                        statsItem(icon: "checkmark.circle", value: completedCount, label: "Completed", color: Color.green)
                    }
                    .padding(.top, 6)
                }
            }
            
            Spacer()
            
            // Actions menu
            Menu {
                Button(action: {
                    selectedMember = member
                    showingEditMember = true
                }) {
                    Label("Edit Member", systemImage: "pencil")
                }
                
                Button(role: .destructive, action: {
                    memberToDelete = member
                    showingDeleteConfirmation = true
                }) {
                    Label("Delete Member", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.system(size: 20))
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        )
    }
    
    // MARK: - Helper Views
    private func statsItem(icon: String, value: Int, label: String, color: Color = .accentApp) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(color)
            
            Text("\(value) \(label)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(Color(.systemGray6))
        )
    }
    
    // MARK: - Computed Properties
    
    var sortedMembers: [FamilyMember] {
        switch sortOption {
        case .nameAsc:
            return viewModel.familyMembers.sorted { $0.name.lowercased() < $1.name.lowercased() }
        case .nameDesc:
            return viewModel.familyMembers.sorted { $0.name.lowercased() > $1.name.lowercased() }
        case .typeAdult:
            return viewModel.familyMembers.sorted { $0.isAdult && !$1.isAdult }
        case .typeChild:
            return viewModel.familyMembers.sorted { !$0.isAdult && $1.isAdult }
        case .mostAssigned:
            return viewModel.familyMembers.sorted { member1, member2 in
                let assignedToFirst = viewModel.chores.filter { $0.assignedTo == member1.id }.count
                let assignedToSecond = viewModel.chores.filter { $0.assignedTo == member2.id }.count
                return assignedToFirst > assignedToSecond
            }
        case .mostCompleted:
            return viewModel.familyMembers.sorted { member1, member2 in
                let completedByFirst = viewModel.assignmentHistory.filter { $0.familyMemberId == member1.id }.count
                let completedBySecond = viewModel.assignmentHistory.filter { $0.familyMemberId == member2.id }.count
                return completedByFirst > completedBySecond
            }
        }
    }
    
    // MARK: - Actions
    
    func deleteFamilyMember(id: String) {
        viewModel.deleteFamilyMember(id: id)
    }
}

// MARK: - Preview
struct FamilyMembersView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            FamilyMembersView(viewModel: ChoreViewModel())
        }
    }
}
