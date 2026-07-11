import PhotosUI
import SwiftUI

struct WeatherMoodPanel: View {
    let weather: WeatherData?
    let isLoading: Bool
    var chooseManualWeather: ((String) -> Void)?

    private var symbol: String {
        switch weather?.condition {
        case "Rainy": "cloud.rain.fill"
        case "Snowy": "cloud.snow.fill"
        case "Cloudy": "cloud.fill"
        default: "sun.max.fill"
        }
    }

    var body: some View {
        HStack(spacing: 20) {
            Image(systemName: symbol)
                .font(.system(size: 48, weight: .medium))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.white)
                .frame(width: 84, height: 84)
                .background(.white.opacity(0.16), in: Circle())

            VStack(alignment: .leading, spacing: 5) {
                Text(weather?.date.formatted(date: .complete, time: .omitted) ?? "Today")
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.82))
                if let weather {
                    Text("\(weather.temperature)° · \(weather.condition)")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(.white)
                    Text("The weather becomes part of the memory.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.78))
                } else if isLoading {
                    Text("Gathering today’s atmosphere…")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white)
                }
            }
            Spacer()

            Menu("Weather", systemImage: "slider.horizontal.3") {
                Text("Choose manually when weather is unavailable")
                Divider()
                ForEach(["Sunny", "Cloudy", "Rainy", "Snowy"], id: \.self) { condition in
                    Button(condition) { chooseManualWeather?(condition) }
                }
            }
            .buttonStyle(.bordered)
            .tint(.white)
        }
        .padding(22)
        .background(
            LinearGradient(colors: [.indigo, .blue.opacity(0.76), .teal.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 28, style: .continuous)
        )
        .shadow(color: .indigo.opacity(0.22), radius: 20, y: 10)
    }
}

struct PhotoMemoryPanel: View {
    @Bindable var viewModel: JournalViewModel
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var isImporting = false
    @State private var importError: String?
    private let sampleTreeImages = ["TreeForest", "TreeCanopy", "TreeGrove"]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Visual memories", systemImage: "photo.on.rectangle.angled")
                    .font(.headline)
                Spacer()
                Text("\(viewModel.currentEntry.imagePaths.count) \(viewModel.currentEntry.imagePaths.count == 1 ? "photo" : "photos")")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.14), in: Capsule())
            }

            if viewModel.currentEntry.imagePaths.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Label("Try the image window", systemImage: "leaf.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.green)
                    Text("Three bundled tree studies are ready while you add your own memories.")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(sampleTreeImages, id: \.self) { imageName in
                                Image(imageName)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 156, height: 176)
                                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                    .overlay(alignment: .bottomLeading) {
                                        Text("Tree study")
                                            .font(.caption2.weight(.semibold))
                                            .foregroundStyle(.white)
                                            .padding(8)
                                            .background(.black.opacity(0.42), in: Capsule())
                                            .padding(8)
                                    }
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 180, alignment: .leading)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(viewModel.currentEntry.imagePaths, id: \.self) { path in
                            ZStack(alignment: .topTrailing) {
                                AsyncImage(url: imageURL(for: path)) { image in
                                    image.resizable().scaledToFill()
                                } placeholder: {
                                    ProgressView()
                                }
                                .frame(width: 196, height: 228)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                                Button {
                                    viewModel.removeImage(path: path)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .symbolRenderingMode(.palette)
                                        .foregroundStyle(.white, .black.opacity(0.55))
                                }
                                .padding(6)
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .frame(minHeight: 180)
            }

            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                Label(isImporting ? "Saving photo…" : "Choose from your photo library", systemImage: "plus")
                    .frame(maxWidth: .infinity)
            }

            Text("Photos are copied into Memory Box. Removing one here never removes it from your Photos library.")
                .font(.caption)
                .foregroundStyle(.secondary)
            .disabled(isImporting)
            .buttonStyle(.bordered)
            .onChange(of: selectedPhoto) { _, item in
                guard let item else { return }
                isImporting = true
                Task {
                    defer {
                        selectedPhoto = nil
                        isImporting = false
                    }
                    do {
                        guard let data = try await item.loadTransferable(type: Data.self) else { return }
                        try viewModel.importPhoto(data: data)
                    } catch {
                        importError = "That photo could not be saved. Please try another one."
                    }
                }
            }

            if let importError {
                Text(importError)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
        .padding(18)
        .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func imageURL(for path: String) -> URL? {
        if let url = URL(string: path), url.scheme != nil { return url }
        return URL(fileURLWithPath: path)
    }
}

struct JournalComposerPanel: View {
    @Bindable var viewModel: JournalViewModel
    var showsBackground = true
    @State private var recorder = VoiceRecorder()
    @State private var recorderError: String?
    @State private var playingClip: String?
    @State private var selectedFigurineID: UUID?

    private var titleBinding: Binding<String> {
        Binding(get: { viewModel.currentEntry.title }, set: viewModel.updateTitle)
    }

    private var textBinding: Binding<String> {
        Binding(get: { viewModel.currentEntry.text }, set: viewModel.updateText)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Write it down", systemImage: "pencil.line")
                .font(.headline)

            TextField("Give this day a title", text: titleBinding)
                .font(.title3.weight(.semibold))
                .textFieldStyle(.plain)

            ZStack(alignment: .topLeading) {
                TextEditor(text: textBinding)
                    .font(.body)
                    .scrollContentBackground(.hidden)
                    .padding(8)

                if viewModel.currentEntry.text.isEmpty {
                    Text("Start writing what you want to remember…")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .padding(.top, 16)
                        .padding(.leading, 14)
                        .allowsHitTesting(false)
                }
            }
            .frame(height: 220)
            .background(.black.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Voice memory")
                        .font(.subheadline.weight(.semibold))
                    Text(recorder.isRecording ? "Recording now…" : viewModel.currentAudioPaths.isEmpty ? "Capture how this day sounded." : "\(viewModel.currentAudioPaths.count) voice \(viewModel.currentAudioPaths.count == 1 ? "memory" : "memories") saved.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if !viewModel.currentAudioPaths.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(viewModel.currentAudioPaths.enumerated()), id: \.element) { index, audioPath in
                                Button {
                                    guard let audioURL = viewModel.audioURL(for: audioPath) else {
                                        recorder.playbackError = "The saved recording is unavailable."
                                        return
                                    }
                                    recorder.togglePlayback(url: audioURL)
                                    playingClip = recorder.isPlaying ? audioPath : nil
                                } label: {
                                    Label(
                                        recorder.isPlaying && playingClip == audioPath ? "Stop clip \(index + 1)" : "Play clip \(index + 1)",
                                        systemImage: recorder.isPlaying && playingClip == audioPath ? "stop.fill" : "play.fill"
                                    )
                                }
                                .buttonStyle(.bordered)
                                .disabled(recorder.isRecording || (recorder.isPlaying && playingClip != audioPath))
                            }
                        }
                    }
                }

                Button {
                    Task {
                        if recorder.isRecording {
                            viewModel.saveAudio(path: recorder.stopRecording())
                        } else {
                            do {
                                try await recorder.startRecording(to: viewModel.makeAudioURL())
                                viewModel.beginVoiceRecording()
                            } catch {
                                recorderError = error.localizedDescription
                            }
                        }
                    }
                } label: {
                    Label(
                        recorder.isRecording ? "Stop recording" : "Record a voice memory",
                        systemImage: recorder.isRecording ? "stop.circle.fill" : "mic.circle.fill"
                    )
                }
                .buttonStyle(.borderedProminent)
                .tint(recorder.isRecording ? .red : .indigo)
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Text("Place a figurine")
                    .font(.subheadline.weight(.semibold))
                Text("Attach a small keepsake that only appears with this day.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack(spacing: 10) {
                    ForEach(FigurineKind.allCases) { kind in
                        Button {
                            viewModel.addFigurine(kind)
                            selectedFigurineID = viewModel.currentFigurines.last?.id
                        } label: {
                            VStack(spacing: 4) {
                                FigurineArtwork(kind: kind, size: 42)
                                Text(kind.title).font(.caption2)
                            }
                        }
                        .buttonStyle(.bordered)
                    }
                }

                if !viewModel.currentFigurines.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(viewModel.currentFigurines) { figurine in
                                Button {
                                    selectedFigurineID = figurine.id
                                } label: {
                                    VStack(spacing: 3) {
                                        FigurineArtwork(kind: figurine.kind, size: 62)
                                        Text(figurine.name)
                                            .font(.caption2)
                                            .lineLimit(1)
                                    }
                                }
                                .buttonStyle(.plain)
                                .overlay {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(selectedFigurineID == figurine.id ? Color.accentColor : .clear, lineWidth: 2)
                                }
                                    .overlay(alignment: .topTrailing) {
                                        Button {
                                            viewModel.removeFigurine(id: figurine.id)
                                        } label: {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundStyle(.white, .black.opacity(0.6))
                                        }
                                        .buttonStyle(.plain)
                                    }
                            }
                        }
                    }
                }

                if let selectedFigurine = selectedFigurine {
                    FigurineInspector(
                        figurine: selectedFigurine,
                        update: viewModel.updateFigurine,
                        resetLayout: { viewModel.resetFigurinePlacement(id: selectedFigurine.id) }
                    )
                }
            }

            if let recorderError {
                Text(recorderError)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            if let playbackError = recorder.playbackError {
                Text(playbackError)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
        .padding(18)
        .background {
            if showsBackground {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(.white.opacity(0.10))
            }
        }
        .onDisappear {
            if recorder.isRecording {
                viewModel.saveAudio(path: recorder.stopRecording())
            }
            if recorder.isPlaying {
                recorder.stopPlayback()
            }
            viewModel.isPlayingVoice = false
        }
        .onChange(of: recorder.isPlaying) { _, isPlaying in
            viewModel.isPlayingVoice = isPlaying
            if !isPlaying { playingClip = nil }
        }
        .onChange(of: recorderError) { _, error in
            guard error != nil else { return }
            Task {
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                recorderError = nil
            }
        }
        .onChange(of: recorder.playbackError) { _, error in
            guard error != nil else { return }
            Task {
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                recorder.playbackError = nil
            }
        }
    }

    private var selectedFigurine: DayFigurine? {
        if let selectedFigurineID,
           let selected = viewModel.currentFigurines.first(where: { $0.id == selectedFigurineID }) {
            return selected
        }
        return viewModel.currentFigurines.last
    }
}

private struct FigurineInspector: View {
    let figurine: DayFigurine
    let update: (DayFigurine) -> Void
    let resetLayout: () -> Void

    private var name: Binding<String> {
        Binding(get: { figurine.name }, set: { newValue in
            var updated = figurine
            updated.name = newValue
            update(updated)
        })
    }

    private var note: Binding<String> {
        Binding(get: { figurine.note }, set: { newValue in
            var updated = figurine
            updated.note = newValue
            update(updated)
        })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Figurine details", systemImage: "cube.transparent")
                .font(.subheadline.weight(.semibold))
            TextField("Name this keepsake", text: name)
                .textFieldStyle(.roundedBorder)
            TextField("Optional note", text: note, axis: .vertical)
                .lineLimit(2...3)
                .textFieldStyle(.roundedBorder)

            VStack(alignment: .leading, spacing: 6) {
                Text("Layout for this day")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                HStack {
                    Text("Move")
                    Slider(value: placementBinding(\.horizontalOffset), in: -1...1)
                    Text("Rotate")
                    Slider(value: placementBinding(\.rotationDegrees), in: -180...180)
                }
                HStack {
                    Text("Scale")
                    Slider(value: placementBinding(\.scale), in: 0.5...1.8)
                    Button("Place in front") {
                        var updated = figurine
                        updated.placement = .inFront
                        update(updated)
                    }
                    Button("Reset", role: .destructive) { resetLayout() }
                }
                .font(.caption)
            }
        }
        .padding(12)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func placementBinding(_ keyPath: WritableKeyPath<FigurinePlacement, Double>) -> Binding<Double> {
        Binding(
            get: { (figurine.placement ?? .inFront)[keyPath: keyPath] },
            set: { newValue in
                var updated = figurine
                var placement = updated.placement ?? .inFront
                placement[keyPath: keyPath] = newValue
                updated.placement = placement
                update(updated)
            }
        )
    }
}
