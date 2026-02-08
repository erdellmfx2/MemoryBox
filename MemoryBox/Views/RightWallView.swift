import SwiftUI

struct RightWallView: View {
    var body: some View {
        VStack(spacing: 40) {
            Text("Make an Entry")
                .font(.title)
            
            HStack(spacing: 40) {
                Button(action: {
                    // Action to open text entry
                    print("Text Entry")
                }) {
                    Label("Text", systemImage: "pencil.and.scribble")
                        .font(.largeTitle)
                        .padding()
                }
                
                Button(action: {
                    // Action to start recording
                    print("Voice Entry")
                }) {
                    Label("Voice", systemImage: "mic.fill")
                        .font(.largeTitle)
                        .padding()
                }
            }
        }
        .padding()
        .glassBackgroundEffect()
    }
}

#Preview {
    RightWallView()
}
