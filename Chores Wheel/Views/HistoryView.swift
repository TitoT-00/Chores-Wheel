import SwiftUI

struct HistoryView: View {
    let history: [AssignmentHistory]
    
    var body: some View {
        List {
            ForEach(history.sorted(by: { $0.date > $1.date })) { entry in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(entry.title)
                            .font(.headline)
                        Spacer()
                        Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if let familyMember = ChoreViewModel.shared.familyMembers.first(where: { $0.id == entry.familyMemberId }) {
                        Text("Assigned to: \(familyMember.name)")
                            .font(.subheadline)
                    } else {
                        Text("Assigned to: Unknown")
                            .font(.subheadline)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("Assignment History")
        .listStyle(InsetGroupedListStyle())
    }
}

struct HistoryView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            HistoryView(history: [
                AssignmentHistory(
                    id: "1",
                    choreId: "chore1",
                    familyMemberId: "person1",
                    title: "Take out trash",
                    date: Date()
                ),
                AssignmentHistory(
                    id: "2",
                    choreId: "chore2",
                    familyMemberId: "person2",
                    title: "Wash dishes",
                    date: Date().addingTimeInterval(-86400)
                )
            ])
        }
    }
}
