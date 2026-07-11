import SwiftUI

enum MemoryBoxWindow {
    static let datePicker = "memory-date"
    static let photos = "memory-photos"
    static let journal = "memory-journal"
    static let weather = "memory-weather"
    static let options = "memory-options"
}

@main
struct MemoryBoxApp: App {
    @State private var viewModel = JournalViewModel()
    
    var body: some Scene {
        WindowGroup(id: MemoryBoxWindow.datePicker) {
            LearningAlwaysLaunchView()
                .environment(viewModel)
        }
        .windowStyle(.plain)
        .defaultSize(width: 760, height: 800)
        
        WindowGroup(id: MemoryBoxWindow.photos) {
            PhotoMemoryWindow(viewModel: viewModel)
        }
        .windowStyle(.plain)
        .defaultSize(width: 480, height: 600)
        .defaultWindowPlacement { _, context in
            guard let dateWindow = context.windows.first(where: { $0.id == MemoryBoxWindow.datePicker }) else {
                return WindowPlacement(.utilityPanel)
            }
            return WindowPlacement(.leading(dateWindow))
        }

        WindowGroup(id: MemoryBoxWindow.journal) {
            JournalWindow(viewModel: viewModel)
        }
        .windowStyle(.plain)
        .defaultSize(width: 620, height: 740)
        .defaultWindowPlacement { _, context in
            guard let dateWindow = context.windows.first(where: { $0.id == MemoryBoxWindow.datePicker }) else {
                return WindowPlacement(.utilityPanel)
            }
            return WindowPlacement(.trailing(dateWindow))
        }

        WindowGroup(id: MemoryBoxWindow.weather) {
            WeatherWindow(viewModel: viewModel)
        }
        .windowStyle(.plain)
        .defaultSize(width: 1_520, height: 340)
        .defaultWindowPlacement { _, context in
            guard let dateWindow = context.windows.first(where: { $0.id == MemoryBoxWindow.datePicker }) else {
                return WindowPlacement(.utilityPanel)
            }
            return WindowPlacement(.above(dateWindow))
        }

        WindowGroup(id: MemoryBoxWindow.options) {
            MemoryOptionsWindow()
                .environment(viewModel)
        }
        .windowStyle(.plain)
        .defaultSize(width: 480, height: 680)
        .defaultWindowPlacement { _, context in
            guard let journalWindow = context.windows.first(where: { $0.id == MemoryBoxWindow.journal }) else {
                return WindowPlacement(.utilityPanel)
            }
            return WindowPlacement(.above(journalWindow))
        }

        ImmersiveSpace(id: "CeilingAtmosphere") {
            CeilingAtmosphereView(viewModel: viewModel)
        }
        .immersionStyle(selection: .constant(.mixed), in: .mixed)
        .immersiveEnvironmentBehavior(.coexist)
    }
}
