import SwiftUI

struct MainTabView: View {
    @ObservedObject var viewModel: ChoreViewModel
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Dashboard Tab
            NavigationStack {
                HomeView(viewModel: viewModel)
            }
            .tabItem {
                Label("Dashboard", systemImage: "house.fill")
            }
            .tag(0)
            
            // Chores Tab
            NavigationStack {
                ChoreListView(viewModel: viewModel)
            }
            .tabItem {
                Label("Chores", systemImage: "list.bullet")
            }
            .tag(1)
            
            // Family Tab
            NavigationStack {
                FamilyMembersView(viewModel: viewModel)
            }
            .tabItem {
                Label("Family", systemImage: "person.2")
            }
            .tag(2)
            
            // Profile Tab
            NavigationStack {
                ProfileView(viewModel: viewModel)
            }
            .tabItem {
                Label("Profile", systemImage: "person.circle.fill")
            }
            .tag(3)
        }
        .accentColor(Color.primaryApp)
    }
}

struct MainTabView_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView(viewModel: ChoreViewModel())
    }
}
