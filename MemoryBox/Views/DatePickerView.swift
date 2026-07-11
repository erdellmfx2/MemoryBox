import SwiftUI

struct DatePickerView: View {
    @Bindable var viewModel: JournalViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            EntryCalendarPicker(viewModel: viewModel)

            if viewModel.isRecordingVoice || viewModel.isPlayingVoice {
                Label(
                    viewModel.isRecordingVoice
                        ? "Recording in progress — date selection is locked"
                        : "Playback in progress — date selection is locked",
                    systemImage: "lock.fill"
                )
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.orange)
            }
            
            VStack(spacing: 8) {
                HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.accentColor)
                Text("Selected: \(viewModel.selectedDate.formatted(date: .long, time: .omitted))")
                    .font(.callout)
                    .fontWeight(.medium)
                }

                if !viewModel.currentEntry.title.isEmpty || !viewModel.currentEntry.text.isEmpty || !viewModel.currentEntry.imagePaths.isEmpty || !viewModel.currentAudioPaths.isEmpty || !viewModel.currentFigurines.isEmpty {
                    Label("Memory saved for this day", systemImage: "checkmark.circle.fill")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.green)
                } else {
                    Text("Start a new memory on this day.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if !viewModel.currentFigurines.isEmpty {
                    HStack(spacing: 6) {
                        Text("Keepsakes")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        ForEach(viewModel.currentFigurines) { figurine in
                            FigurineArtwork(kind: figurine.kind, size: 26)
                        }
                    }
                }

                HStack(spacing: 12) {
                    Button("Previous memory", systemImage: "chevron.left") {
                        viewModel.openPreviousMemory()
                    }
                    .disabled(viewModel.previousMemoryDate == nil || viewModel.isRecordingVoice || viewModel.isPlayingVoice)

                    Button("Next memory", systemImage: "chevron.right") {
                        viewModel.openNextMemory()
                    }
                    .disabled(viewModel.nextMemoryDate == nil || viewModel.isRecordingVoice || viewModel.isPlayingVoice)
                }
                .font(.caption.weight(.medium))
                .buttonStyle(.bordered)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 18, style: .continuous))

            if let saveError = viewModel.lastSaveError {
                Label(saveError, systemImage: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(.orange)
            }
        }
    }
}

#Preview(windowStyle: .automatic) {
    DatePickerView(viewModel: JournalViewModel())
}
