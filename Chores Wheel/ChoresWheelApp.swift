import SwiftUI
import Firebase

@main
struct ChoresWheelApp: App {
    // Register app delegate for Firebase setup
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    // Shared view model
    @StateObject private var viewModel = ChoreViewModel()
    
    var body: some Scene {
        WindowGroup {
            SplashScreenView(viewModel: viewModel)
        }
    }
}
