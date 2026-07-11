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
                                FigurineArtwork(kind: figurine.kind, size: 62)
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
}
