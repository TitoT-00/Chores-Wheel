import Foundation
import Firebase
import FirebaseAuth

class AuthService {
    static let shared = AuthService()
    
    private init() {}
    
    // Sign in anonymously to allow Firestore write operations
    func signInAnonymously(completion: @escaping (Bool, Error?) -> Void) {
        Auth.auth().signInAnonymously { authResult, error in
            if let error = error {
                print("Error signing in anonymously: \(error.localizedDescription)")
                completion(false, error)
                return
            }
            
            guard let user = authResult?.user else {
                completion(false, NSError(domain: "AuthService", code: 1001, userInfo: [NSLocalizedDescriptionKey: "No user returned"]))
                return
            }
            
            print("Signed in anonymously with user ID: \(user.uid)")
            completion(true, nil)
        }
    }
    
    // Check if a user is signed in
    var isSignedIn: Bool {
        return Auth.auth().currentUser != nil
    }
    
    // Get current user ID
    var currentUserId: String? {
        return Auth.auth().currentUser?.uid
    }
    
    // Sign out
    func signOut() -> Bool {
        do {
            try Auth.auth().signOut()
            return true
        } catch {
            print("Error signing out: \(error.localizedDescription)")
            return false
        }
    }
}
