
import SwiftUI
import RealityKit

struct HomeContentView: View {
    let immersiveSpaceIdentifier: String
    @Bindable var appState: AppState
   
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openImmersiveSpace) private var openImmersiveSpace
    @Environment(\.dismissImmersiveSpace) private var dismissImmersiveSpace
      
    // NEW: navigation trigger
    @State private var showDashboard = false
    
    var body: some View {
        NavigationStack {      // <<< NEW
        
            VStack {
                Group {
                    Text("visionOS Object Tracking Demo...")
                        .font(.system(size: 15, weight:. bold))
                        .padding(.horizontal, 30)
                }

                VStack {
                    if appState.canEnterImmersiveSpace {
                        VStack {
                            if !appState.isImmersiveSpaceOpened {
                                Button("Start Tracking \(appState.referenceObjectLoader.enabledReferenceObjectsCount) Object(s)") {
                                    Task {
                                        switch await openImmersiveSpace(id: immersiveSpaceIdentifier) {
                                        case .opened: break
                                        case .error:
                                            print("Error opening immersive space")
                                        case .userCancelled:
                                            print("User cancelled immersive space")
                                        @unknown default: break
                                        }
                                    }
                                }
                                .disabled(!appState.canEnterImmersiveSpace ||
                                          appState.referenceObjectLoader.enabledReferenceObjectsCount == 0)
                                
                            } else {
                                Button("Stop Tracking") {
                                    Task {
                                        await dismissImmersiveSpace()
                                        appState.didLeaveImmersiveSpace()
                                    }
                                }
                                
                                if !appState.objectTrackingStartedRunning {
                                    HStack {
                                        ProgressView()
                                        Text("Please wait until all reference objects have been loaded")
                                    }
                                }
                            }
                            
                            Text(appState.isImmersiveSpaceOpened ?
                                 "This leaves the immersive space." :
                                 "This enters an immersive space, hiding all other apps."
                            )
                            .foregroundStyle(.secondary)
                            .font(.footnote)
                            .padding(.horizontal)
                        }
                    }
                }
                .padding()
                
                
                // --------------------------------------------------
                // NEW BUTTON — Go to Sustainability Dashboard
                // --------------------------------------------------
                Button("Go to Sustainability Dashboard") {
                    showDashboard = true
                }
                .font(.headline)
                .padding()
                .background(.blue.opacity(0.2))
                .cornerRadius(12)
                .padding(.top, 20)
                
                
            }
            .navigationDestination(isPresented: $showDashboard) {
                ContentView()    // <<< your sustainability dashboard Swift file
            }
            // --------------------------------------------------
            // The rest of your original lifecycle handlers
            // --------------------------------------------------
            .onChange(of: scenePhase, initial: true) {
                if scenePhase == .active {
                    Task { await appState.queryWorldSensingAuthorization() }
                } else {
                    if appState.isImmersiveSpaceOpened {
                        Task {
                            await dismissImmersiveSpace()
                            appState.didLeaveImmersiveSpace()
                        }
                    }
                }
            }
            .onChange(of: appState.providersStoppedWithError) { _, providersStoppedWithError in
                if providersStoppedWithError {
                    if appState.isImmersiveSpaceOpened {
                        Task {
                            await dismissImmersiveSpace()
                            appState.didLeaveImmersiveSpace()
                        }
                    }
                    appState.providersStoppedWithError = false
                }
            }
            .task {
                if appState.allRequiredProvidersAreSupported {
                    await appState.requestWorldSensingAuthorization()
                }
            }
            .task {
                await appState.monitorSessionEvents()
            }
        }
    }
}

#Preview(windowStyle: .automatic) {
    HomeContentView(immersiveSpaceIdentifier: "ObjectTracking", appState: AppState())
}
