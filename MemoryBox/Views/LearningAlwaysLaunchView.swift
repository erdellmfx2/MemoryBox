import SwiftUI

/// A branded launch moment that hands smoothly into the Memory Box workspace.
struct LearningAlwaysLaunchView: View {
    @State private var showingLaunch = true

    var body: some View {
        Group {
            if showingLaunch {
                ZStack {
                    LinearGradient(
                        colors: [
                            Color(red: 0.18, green: 0.08, blue: 0.04),
                            Color(red: 0.43, green: 0.20, blue: 0.10),
                            Color(red: 0.11, green: 0.30, blue: 0.29)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()

                    VStack(spacing: 18) {
                        Image("LearningAlwaysMark")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 220, height: 220)
                            .clipShape(RoundedRectangle(cornerRadius: 54, style: .continuous))
                            .shadow(color: .black.opacity(0.30), radius: 30, y: 18)

                        VStack(spacing: 6) {
                            Text("Learning Always")
                                .font(.title2.weight(.semibold))
                                .tracking(0.5)
                            Text("Memory Box")
                                .font(.headline)
                                .foregroundStyle(.white.opacity(0.78))
                        }
                        .foregroundStyle(.white)

                        ProgressView()
                            .tint(.white)
                            .padding(.top, 8)
                    }
                }
                .transition(.opacity)
            } else {
                ContentView()
                    .transition(.opacity)
            }
        }
        .task {
            try? await Task.sleep(nanoseconds: 1_400_000_000)
            withAnimation(.easeOut(duration: 0.35)) {
                showingLaunch = false
            }
        }
    }
}

#Preview {
    LearningAlwaysLaunchView()
        .environment(JournalViewModel())
}
