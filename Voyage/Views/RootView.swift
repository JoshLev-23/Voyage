import SwiftUI

/// Switches between the one-time signup screen, the first-run walkthrough,
/// and the main app.
struct RootView: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        if !store.hasCompletedOnboarding {
            OnboardingView()
        } else if !store.hasSeenWalkthrough {
            WalkthroughView()
        } else {
            ContentView()
        }
    }
}
