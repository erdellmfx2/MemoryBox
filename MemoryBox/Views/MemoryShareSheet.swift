import SwiftUI

/// A consent-first editor for the small card sent through the system share sheet.
struct MemoryShareSheet: View {
    let entry: JournalEntry
    let weather: WeatherData?
    @Environment(\.dismiss) private var dismiss
    @State private var includeTitle = true
    @State private var includeWeather = true
    @State private var includeAudioAvailability = false
    @State private var approvedExcerpt: String

    init(entry: JournalEntry, weather: WeatherData?) {
        self.entry = entry
        self.weather = weather
        _approvedExcerpt = State(initialValue: String(entry.text.prefix(280)))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Memory Card") {
                    Text("Choose exactly what this read-only card includes. Your full journal is never shared.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Toggle("Include title", isOn: $includeTitle)
                    Toggle("Include weather", isOn: $includeWeather)
                    Toggle("Mention that audio is available", isOn: $includeAudioAvailability)
                        .disabled(entry.savedAudioPaths.isEmpty)
                }

                Section("Approved note excerpt") {
                    TextEditor(text: $approvedExcerpt)
                        .frame(minHeight: 120)
                    Text("Edit this text before sharing. Photos and audio files remain private until their dedicated sharing controls are added.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Preview") {
                    VStack(alignment: .leading, spacing: 8) {
                        if let title = card.title { Text(title).font(.headline) }
                        if let excerpt = card.approvedExcerpt { Text(excerpt).font(.subheadline) }
                        if let weather = card.weatherSummary { Label(weather, systemImage: "cloud.sun") }
                        if card.audioAvailable { Label("Voice memory available", systemImage: "waveform") }
                    }
                }
            }
            .navigationTitle("Share a memory")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    ShareLink(item: card, preview: SharePreview(card.title ?? "Memory Box card")) {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
    }

    private var card: MemoryCard {
        MemoryCard(
            title: includeTitle ? (entry.title.isEmpty ? "A Memory Box day" : entry.title) : nil,
            approvedExcerpt: approvedExcerpt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : approvedExcerpt,
            weatherSummary: includeWeather ? weather.map { "\($0.temperature)° · \($0.condition)" } : nil,
            audioAvailable: includeAudioAvailability && !entry.savedAudioPaths.isEmpty
        )
    }
}
