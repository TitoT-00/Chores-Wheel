# Chores Wheel

A family chore management iOS app refactored with Swift 5 and SwiftUI using local storage.

## Features

- Tab-based navigation for easy access to all app sections
- Family member management with customizable profiles
- Chore creation, assignment, and tracking
- Automatic chore rotation and assignment
- Local data persistence using UserDefaults
- Assignment history logging and statistics
- Quick add chore dialog for streamlined workflow
- Modern UI with smooth animations and transitions
- MVVM architecture

## Setup Instructions

### Prerequisites

- Xcode 14.0+
- iOS 16.0+

### Installation

1. **Clone the repository**

2. **Open the project**
   ```
   open "Chores Wheel.xcodeproj"
   ```

3. **Build and run the app**


## Navigation

The app uses a tab-based navigation system with four main sections:
- **Dashboard**: Overview of chores and quick actions
- **Chores**: List of all chores with filtering options
- **Family**: Family member management
- **Profile**: User settings and preferences

## Data Persistence

The app uses a local storage approach for data persistence:

- **UserDefaults**: Core storage mechanism for all app data
- **LocalStorageService**: Central service that handles all data operations
  - Saving and loading family members
  - Saving and loading chores and their assignments
  - Tracking assignment history
  - Managing sample data for first-time users
- **Periodic Refresh**: Timer-based mechanism to simulate real-time updates
- **Offline Capability**: All data is stored locally, allowing full functionality without network connectivity
