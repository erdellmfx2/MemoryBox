import SwiftUI

struct MemoryOptionsWindow: View {
    @Environment(\.openWindow) private var openWindow
    @Environment(JournalViewModel.self) private var viewModel
    @State private var jumpDate = Date()
    @State private var showDeleteConfirmation = false
    @AppStorage("memoryBox.optionsPanelExpanded") private var isExpanded = false
    @State private var showShareMemory = false
    @State private var showDeleteMediaConfirmation = false
    @State private var showDeleteJournalConfirmation = false

    var body: some View {
        Group {
            if isExpanded {
                expandedPanel
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            } else {
                compactTab
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        .animation(.spring(duration: 0.32), value: isExpanded)
    }

    private var compactTab: some View {
        VStack(spacing: 10) {
            Image(systemName: "trophy.fill")
                .font(.title2)
                .foregroundStyle(.yellow)
            Text("Memory options")
                .font(.caption.weight(.semibold))
            if viewModel.entryCount > 0 {
                Text("\(viewModel.entryCount) saved days")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Button("Open", systemImage: "chevron.up") { isExpanded = true }
                .buttonStyle(.bordered)
        }
        .padding(16)
        .frame(width: 168)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .accessibilityLabel("Open memory options")
    }

    private var expandedPanel: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 5) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Memory Box options")
                                .font(.title2.weight(.bold))
                            Text("Open your spaces, revisit a day, and manage your memories.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button("Collapse", systemImage: "chevron.down") { isExpanded = false }
                            .buttonStyle(.bordered)
                    }
                }

                section("Open a window") {
                    HStack {
                        Button("Photos", systemImage: "photo.on.rectangle") { openWindow(id: MemoryBoxWindow.photos) }
                        Button("Journal", systemImage: "pencil.and.list.clipboard") { openWindow(id: MemoryBoxWindow.journal) }
                        Button("Weather", systemImage: "cloud.sun") { openWindow(id: MemoryBoxWindow.weather) }
                    }
                    .buttonStyle(.bordered)
                }

                section("Jump to a day") {
                    DatePicker("Date", selection: $jumpDate, in: ...Date(), displayedComponents: .date)
                        .datePickerStyle(.compact)
                    Button("Open this day", systemImage: "calendar") {
                        viewModel.updateSelection(date: jumpDate)
                    }
                    .buttonStyle(.borderedProminent)
                }

                section("Your archive") {
                    HStack(spacing: 12) {
                        summary("Days", value: viewModel.entryCount, symbol: "calendar")
                        summary("Photos", value: viewModel.photoCount, symbol: "photo")
                        summary("Voice", value: viewModel.voiceCount, symbol: "waveform")
                    }
                }

                section("Trophies") {
                    trophy("First memory", earned: viewModel.entryCount >= 1)
                    trophy("Seven days remembered", earned: viewModel.entryCount >= 7)
                    trophy("Thirty-day archive", earned: viewModel.entryCount >= 30)
                    trophy("First voice memory", earned: viewModel.voiceCount >= 1)
                }

                section("Current day") {
                    Button("Create a Memory Card", systemImage: "square.and.arrow.up") {
                        showShareMemory = true
                    }
                    .buttonStyle(.borderedProminent)
                    Button("Delete this entry", systemImage: "trash", role: .destructive) {
                        showDeleteConfirmation = true
                    }
                    .buttonStyle(.bordered)
                }

                section("Privacy & storage") {
                    Text("Memory Box keeps your journal and media on this device unless you intentionally share or export something.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Button("Delete all local media", systemImage: "photo.badge.minus", role: .destructive) {
                        showDeleteMediaConfirmation = true
                    }
                    .buttonStyle(.bordered)
                    Button("Delete this journal", systemImage: "trash.slash", role: .destructive) {
                        showDeleteJournalConfirmation = true
                    }
                    .buttonStyle(.bordered)
                }

                section("Coming later") {
                    placeholder("Appearance & backgrounds", symbol: "paintpalette")
                    placeholder("Export & backup", symbol: "square.and.arrow.up")
                    placeholder("Reminders", symbol: "bell")
                    placeholder("Privacy & permissions", symbol: "hand.raised")
                    placeholder("Accessibility", symbol: "accessibility")
                    placeholder("Storage management", symbol: "externaldrive")
                }
            }
            .padding(24)
        }
        .alert("Delete this memory?", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) { viewModel.deleteCurrentEntry() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This removes the text, photos, figurines, and all voice recordings for the selected day.")
        }
        .sheet(isPresented: $showShareMemory) {
            MemoryShareSheet(entry: viewModel.currentEntry, weather: viewModel.currentWeather)
        }
        .alert("Delete all local media?", isPresented: $showDeleteMediaConfirmation) {
            Button("Delete media", role: .destructive) { viewModel.deleteAllMedia() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This keeps written entries but permanently removes every photo and voice recording saved by Memory Box.")
        }
        .alert("Delete this journal?", isPresented: $showDeleteJournalConfirmation) {
            Button("Delete journal", role: .destructive) { viewModel.deleteJournal() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This permanently removes every entry and app-owned media file on this device.")
        }
    }

    @ViewBuilder
    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.headline)
            content()
        }
        .padding(16)
        .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func summary(_ title: String, value: Int, symbol: String) -> some View {
        VStack(spacing: 5) {
            Image(systemName: symbol).foregroundStyle(Color.accentColor)
            Text("\(value)").font(.title3.weight(.bold))
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func trophy(_ title: String, earned: Bool) -> some View {
        Label(title, systemImage: earned ? "trophy.fill" : "trophy")
            .foregroundStyle(earned ? .yellow : .secondary)
            .font(.subheadline)
    }

    private func placeholder(_ title: String, symbol: String) -> some View {
        Label(title + " · Coming soon", systemImage: symbol)
            .font(.subheadline)
            .foregroundStyle(.secondary)
    }
}
