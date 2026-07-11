import RealityKit
import SwiftUI

/// An optional mixed-immersion treatment that turns the weather display into a horizontal ceiling panel.
struct CeilingAtmosphereView: View {
    @Bindable var viewModel: JournalViewModel

    var body: some View {
        RealityView { content, attachments in
            let root = Entity()

            if let weatherPanel = attachments.entity(for: "CeilingWeather") {
                // Attachments are measured in points, so this scale maps the 1,520-point panel to roughly 1.52 meters.
                weatherPanel.scale = [0.001, 0.001, 0.001]
                weatherPanel.position = [0, 1.2, -0.9]
                weatherPanel.orientation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0])
                root.addChild(weatherPanel)
            }

            content.add(root)
        } attachments: {
            Attachment(id: "CeilingWeather") {
                WeatherWindow(viewModel: viewModel)
                    .frame(width: 1_520, height: 340)
            }
        }
        // In mixed immersion, this tints passthrough and the system environment while the ceiling panel is active.
        .preferredSurroundingsEffect(.colorMultiply(.indigo.opacity(0.38)))
    }
}
