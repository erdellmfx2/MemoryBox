import SwiftUI

struct ContentView: View {
    @Environment(\.openWindow) private var openWindow
    @Environment(\.dismissWindow) private var dismissWindow
    @Environment(\.openImmersiveSpace) private var openImmersiveSpace
    @Environment(\.dismissImmersiveSpace) private var dismissImmersiveSpace
    @Environment(JournalViewModel.self) private var viewModel
    @State private var hasOpenedCompanionWindows = false
    @State private var ceilingModeIsOpen = false

    var body: some View {
        MemoryWindowSurface(
            eyebrow: "MEMORY BOX",
            title: "Choose a day",
            subtitle: "Your memories stay arranged around you.",
            treatment: .walnutWithTrees
        ) {
            DatePickerView(viewModel: viewModel)
                .frame(width: 440)
        }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Options", systemImage: "line.3.horizontal") {
                    openWindow(id: MemoryBoxWindow.options)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(
                    ceilingModeIsOpen ? "Exit ceiling mode" : "Enter ceiling mode",
                    systemImage: ceilingModeIsOpen ? "rectangle.portrait.and.arrow.right" : "cloud.sun"
                ) {
                    toggleCeilingMode()
                }
            }
        }
        .onAppear {
            Task {
                // Always return to the system's standard room at launch.
                // Ceiling mode remains an explicit, opt-in experience.
                await dismissImmersiveSpace()
                ceilingModeIsOpen = false
            }
            guard !hasOpenedCompanionWindows else { return }
            hasOpenedCompanionWindows = true
            resetCompanionWindows()
        }
    }

    private func resetCompanionWindows() {
        dismissWindow(id: MemoryBoxWindow.photos)
        dismissWindow(id: MemoryBoxWindow.journal)
        dismissWindow(id: MemoryBoxWindow.weather)
        dismissWindow(id: MemoryBoxWindow.options)

        Task {
            try? await Task.sleep(nanoseconds: 250_000_000)
            openWindow(id: MemoryBoxWindow.photos)
            openWindow(id: MemoryBoxWindow.journal)
            openWindow(id: MemoryBoxWindow.weather)
            // Give the journal scene a moment to exist before positioning its companion above it.
            try? await Task.sleep(nanoseconds: 250_000_000)
            openWindow(id: MemoryBoxWindow.options)
        }
    }

    private func toggleCeilingMode() {
        Task {
            if ceilingModeIsOpen {
                await dismissImmersiveSpace()
                ceilingModeIsOpen = false
            } else if case .opened = await openImmersiveSpace(id: "CeilingAtmosphere") {
                ceilingModeIsOpen = true
            }
        }
    }
}

#Preview(windowStyle: .automatic) {
    ContentView()
        .environment(JournalViewModel())
}
