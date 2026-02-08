import SwiftUI
import RealityKit
import RealityKitContent

struct ContentView: View {
    @Environment(\.openImmersiveSpace) var openImmersiveSpace
    @Environment(\.dismissImmersiveSpace) var dismissImmersiveSpace
    
    @State private var immersiveSpaceIsShown = false
    
    var body: some View {
        VStack {
            Text("Welcome to Memory Box")
                .font(.extraLargeTitle)
            
            Button(immersiveSpaceIsShown ? "Leave Memory Box" : "Enter Memory Box") {
                Task {
                    if immersiveSpaceIsShown {
                        await dismissImmersiveSpace()
                        immersiveSpaceIsShown = false
                    } else {
                        await openImmersiveSpace(id: "ImmersiveSpace")
                        immersiveSpaceIsShown = true
                    }
                }
            }
            .font(.title)
            .padding()
        }
        .padding()
    }
}

#Preview(windowStyle: .automatic) {
    ContentView()
}
