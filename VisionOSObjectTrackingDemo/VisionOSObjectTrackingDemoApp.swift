import SwiftUI

@main
struct VisionOSObjectTrackingDemoApp: App {
    
    @State private var appState = AppState()
    @State private var showDashboard = false // For full-screen ContentView

    var body: some Scene {
        WindowGroup {
            HomeContentView(immersiveSpaceIdentifier: "ObjectTracking", appState: appState)
                .task {
                    if appState.allRequiredProvidersAreSupported {
                        await appState.referenceObjectLoader.loadBuiltInReferenceObjects()
                    }
                }
                // Full screen ContentView can be opened from a button inside HomeContentView
                .fullScreenCover(isPresented: $showDashboard) {
                    ContentView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity) // Make it fill screen
                        .background(.ultraThinMaterial)
                }
        }
        .defaultSize(CGSize(width: 400, height: 300)) // Make HomeContentView slightly bigger

        ImmersiveSpace(id: "ObjectTracking") {
            ObjectTrackingRealityView(appState: appState)
        }
    }
}
