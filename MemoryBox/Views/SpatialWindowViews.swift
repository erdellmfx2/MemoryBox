import SwiftUI

enum MemorySurfaceTreatment {
    case glass
    case walnutWithTrees
    case walnutWithBeach
}

struct MemoryWindowSurface<Content: View>: View {
    let eyebrow: String
    let title: String
    let subtitle: String
    var treatment: MemorySurfaceTreatment = .glass
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text(eyebrow)
                    .font(.caption.weight(.bold))
                    .tracking(2.2)
                    .foregroundStyle(.secondary)
                Text(title)
                    .font(.largeTitle.weight(.semibold))
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            content
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background { surfaceBackground }
        .glassBackgroundEffect(in: RoundedRectangle(cornerRadius: 32, style: .continuous))
    }

    @ViewBuilder
    private var surfaceBackground: some View {
        switch treatment {
        case .glass:
            LinearGradient(
                colors: [.indigo.opacity(0.18), .cyan.opacity(0.08), .clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .walnutWithTrees:
            ZStack {
                // Matches the warm honey-walnut tone used by the writing frame.
                Color(red: 0.38, green: 0.135, blue: 0.040)
                Image("TreeForest")
                    .resizable()
                    .scaledToFill()
                    .opacity(0.50)
                LinearGradient(
                    colors: [.black.opacity(0.10), .clear, .black.opacity(0.20)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        case .walnutWithBeach:
            ZStack {
                Color(red: 0.38, green: 0.135, blue: 0.040)
                Image("BeachJournal")
                    .resizable()
                    .scaledToFill()
                    .opacity(0.62)
                LinearGradient(
                    colors: [.black.opacity(0.16), .clear, .black.opacity(0.26)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
    }
}

struct PhotoMemoryWindow: View {
    @Bindable var viewModel: JournalViewModel

    var body: some View {
        MemoryWindowSurface(
            eyebrow: "MEMORY BOX",
            title: "Visual memories",
            subtitle: "Look left to revisit the pictures that belong with this day."
        ) {
            PhotoMemoryPanel(viewModel: viewModel)
        }
    }
}

struct JournalWindow: View {
    @Bindable var viewModel: JournalViewModel

    var body: some View {
        MemoryWindowSurface(
            eyebrow: "MEMORY BOX",
            title: "Write it down",
            subtitle: "Capture what made this day matter.",
            treatment: .walnutWithBeach
        ) {
            JournalComposerPanel(viewModel: viewModel)
        }
    }
}

struct WeatherWindow: View {
    @Bindable var viewModel: JournalViewModel

    private var symbol: String {
        switch viewModel.currentWeather?.condition {
        case "Rainy": "cloud.rain.fill"
        case "Snowy": "cloud.snow.fill"
        case "Cloudy": "cloud.fill"
        default: "sun.max.fill"
        }
    }

    var body: some View {
        VStack {
            Spacer(minLength: 0)
            HStack(alignment: .bottom, spacing: 20) {
                Image(systemName: symbol)
                    .font(.system(size: 54, weight: .medium))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(.white)
                    .frame(width: 96, height: 96)
                    .background(.white.opacity(0.18), in: Circle())

                VStack(alignment: .leading, spacing: 5) {
                    Text("THE ATMOSPHERE")
                        .font(.caption.weight(.bold))
                        .tracking(2)
                        .foregroundStyle(.white.opacity(0.78))
                    if let weather = viewModel.currentWeather {
                        Text("\(weather.temperature)° · \(weather.condition)")
                            .font(.largeTitle.weight(.bold))
                        Text(weather.date.formatted(date: .complete, time: .omitted))
                            .font(.headline)
                    } else {
                        Text("Gathering today’s atmosphere…")
                            .font(.title2.weight(.semibold))
                    }
                    Text("Look up to see the day’s backdrop.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.82))
                }
                .foregroundStyle(.white)

                Spacer(minLength: 0)

                Menu("Weather", systemImage: "slider.horizontal.3") {
                    Text("Use a manual choice when location or network is unavailable")
                    Divider()
                    ForEach(["Sunny", "Cloudy", "Rainy", "Snowy"], id: \.self) { condition in
                        Button(condition) { viewModel.chooseManualWeather(condition: condition) }
                    }
                }
                .buttonStyle(.bordered)
                .tint(.white)
            }
            .padding(28)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Group {
                if let weather = viewModel.currentWeather {
                    Image(weather.imageName)
                        .resizable()
                        .scaledToFill()
                } else {
                    LinearGradient(colors: [.indigo, .blue, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing)
                }
            }
            .overlay {
                LinearGradient(
                    colors: [.black.opacity(0.12), .indigo.opacity(0.72)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .glassBackgroundEffect(in: RoundedRectangle(cornerRadius: 32, style: .continuous))
        .shadow(color: .black.opacity(0.30), radius: 54, x: 0, y: 68)
        .shadow(color: .indigo.opacity(0.22), radius: 90, x: 0, y: 100)
    }
}

#Preview("Calendar") {
    ContentView()
        .environment(JournalViewModel())
}

#Preview("Weather") {
    WeatherWindow(viewModel: JournalViewModel())
}
