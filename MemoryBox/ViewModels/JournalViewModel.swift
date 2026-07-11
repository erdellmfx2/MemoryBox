import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
final class JournalViewModel {
    var selectedDate: Date
    var currentEntry: JournalEntry
    var currentWeather: WeatherData?
    var isLoadingWeather = false
    var lastSaveError: String?
    var isRecordingVoice = false
    var isPlayingVoice = false

    private let store: JournalStore
    private let mediaStore: JournalMediaStore
    private var entries: [Date: JournalEntry]
    private var weatherTask: Task<Void, Never>?
    private var recordingDate: Date?

    convenience init(initialDate: Date = .now) {
        self.init(
            store: JournalStore(),
            mediaStore: JournalMediaStore(),
            initialDate: initialDate
        )
    }

    init(
        store: JournalStore,
        mediaStore: JournalMediaStore,
        initialDate: Date
    ) {
        self.store = store
        self.mediaStore = mediaStore
        let loadedEntries = store.load()
        var entriesByDay: [Date: JournalEntry] = [:]
        var migratedEntries: [JournalEntry] = []
        for var entry in loadedEntries {
            let legacyPaths = entry.audioPaths ?? (entry.audioPath.map { [$0] } ?? [])
            entry.audioPaths = legacyPaths.compactMap { mediaStore.persistentAudioPath(from: $0) }
            entry.audioPath = nil
            entriesByDay[Calendar.current.startOfDay(for: entry.date)] = entry
            migratedEntries.append(entry)
        }
        self.entries = entriesByDay
        self.selectedDate = initialDate
        self.currentEntry = entriesByDay[Calendar.current.startOfDay(for: initialDate)] ?? JournalEntry(date: initialDate)
        if migratedEntries != loadedEntries {
            try? store.save(migratedEntries)
        }
        refreshWeather(for: initialDate)
    }

    func updateSelection(date: Date) {
        if isRecordingVoice || isPlayingVoice {
            // Guard against programmatic selection changes while a clip is active.
            selectedDate = recordingDate ?? currentEntry.date
            return
        }
        selectedDate = date
        let day = Calendar.current.startOfDay(for: date)
        currentEntry = entries[day] ?? JournalEntry(date: date)
        refreshWeather(for: date)
    }

    func updateTitle(_ title: String) {
        currentEntry.title = title
        saveCurrentEntry()
    }

    func updateText(_ text: String) {
        currentEntry.text = text
        saveCurrentEntry()
    }

    func updateMood(_ mood: String) {
        currentEntry.mood = mood
        saveCurrentEntry()
    }

    func chooseManualWeather(condition: String) {
        let imageName: String
        switch condition {
        case "Rainy", "Snowy": imageName = "WeatherImage2"
        default: imageName = "SkyCeiling"
        }
        currentWeather = WeatherData(
            date: selectedDate,
            condition: condition,
            temperature: currentWeather?.temperature ?? 72,
            imageName: imageName
        )
        if hasContent(currentEntry) {
            currentEntry.weatherSnapshot = currentWeather
            saveCurrentEntry()
        }
    }

    func addImage(path: String) {
        guard !currentEntry.imagePaths.contains(path) else { return }
        currentEntry.imagePaths.append(path)
        saveCurrentEntry()
    }

    func importPhoto(data: Data) throws {
        let path = try mediaStore.savePhoto(data: data)
        addImage(path: path)
    }

    func removeImage(path: String) {
        currentEntry.imagePaths.removeAll { $0 == path }
        mediaStore.deleteLocalFile(at: path)
        saveCurrentEntry()
    }

    func saveAudio(path: String?) {
        defer {
            isRecordingVoice = false
            recordingDate = nil
        }
        guard let path, let persistentPath = mediaStore.persistentAudioPath(from: path) else {
            lastSaveError = "The voice recording could not be saved locally."
            return
        }
        let destinationDate = recordingDate ?? currentEntry.date
        let day = Calendar.current.startOfDay(for: destinationDate)
        var entry = entries[day] ?? JournalEntry(date: destinationDate)
        var paths = entry.savedAudioPaths
        if !paths.contains(persistentPath) {
            paths.append(persistentPath)
        }
        entry.audioPaths = paths
        entry.audioPath = nil
        entries[day] = entry

        if Calendar.current.isDate(currentEntry.date, inSameDayAs: destinationDate) {
            currentEntry = entry
        }
        persistEntries()
    }

    func beginVoiceRecording() {
        recordingDate = currentEntry.date
        isRecordingVoice = true
    }

    func makeAudioURL() throws -> URL {
        try mediaStore.newAudioURL()
    }

    func audioURL(for storedPath: String) -> URL? {
        mediaStore.audioURL(for: storedPath)
    }

    func saveEntry(_ entry: JournalEntry) {
        currentEntry = entry
        saveCurrentEntry()
    }

    func hasMeaningfulEntry(on date: Date) -> Bool {
        guard let entry = entries[Calendar.current.startOfDay(for: date)] else { return false }
        return !entry.title.isEmpty || !entry.text.isEmpty || !entry.imagePaths.isEmpty || !entry.savedAudioPaths.isEmpty || !entry.attachedFigurines.isEmpty
    }

    var entryCount: Int { entries.count }
    var photoCount: Int { entries.values.reduce(0) { $0 + $1.imagePaths.count } }
    var voiceCount: Int { entries.values.reduce(0) { $0 + $1.savedAudioPaths.count } }
    var currentAudioPaths: [String] { currentEntry.savedAudioPaths }
    var currentFigurines: [DayFigurine] { currentEntry.attachedFigurines }

    var previousMemoryDate: Date? {
        entries.values
            .filter { $0.date < selectedDate && hasMeaningfulEntry(on: $0.date) }
            .map(\.date)
            .max()
    }

    var nextMemoryDate: Date? {
        entries.values
            .filter { $0.date > selectedDate && hasMeaningfulEntry(on: $0.date) }
            .map(\.date)
            .min()
    }

    func openPreviousMemory() {
        guard let previousMemoryDate else { return }
        updateSelection(date: previousMemoryDate)
    }

    func openNextMemory() {
        guard let nextMemoryDate else { return }
        updateSelection(date: nextMemoryDate)
    }

    func addFigurine(_ kind: FigurineKind) {
        var figurines = currentEntry.attachedFigurines
        figurines.append(DayFigurine(kind: kind))
        currentEntry.figurines = figurines
        saveCurrentEntry()
    }

    func removeFigurine(id: UUID) {
        currentEntry.figurines = currentEntry.attachedFigurines.filter { $0.id != id }
        saveCurrentEntry()
    }

    func updateFigurine(_ figurine: DayFigurine) {
        var figurines = currentEntry.attachedFigurines
        guard let index = figurines.firstIndex(where: { $0.id == figurine.id }) else { return }
        figurines[index] = figurine
        currentEntry.figurines = figurines
        saveCurrentEntry()
    }

    func resetFigurinePlacement(id: UUID) {
        guard var figurine = currentEntry.attachedFigurines.first(where: { $0.id == id }) else { return }
        figurine.placement = nil
        updateFigurine(figurine)
    }

    func deleteCurrentEntry() {
        let day = Calendar.current.startOfDay(for: currentEntry.date)
        for path in currentEntry.imagePaths {
            mediaStore.deleteLocalFile(at: path)
        }
        for audioPath in currentEntry.savedAudioPaths {
            if let audioURL = mediaStore.audioURL(for: audioPath) {
                try? FileManager.default.removeItem(at: audioURL)
            }
        }
        entries.removeValue(forKey: day)
        currentEntry = JournalEntry(date: selectedDate)
        persistEntries()
    }

    /// Removes local photos and recordings, while retaining the written journal.
    func deleteAllMedia() {
        do {
            try mediaStore.deleteAll()
            for day in Array(entries.keys) {
                entries[day]?.imagePaths = []
                entries[day]?.audioPath = nil
                entries[day]?.audioPaths = []
            }
            currentEntry.imagePaths = []
            currentEntry.audioPath = nil
            currentEntry.audioPaths = []
            persistEntries()
        } catch {
            lastSaveError = "Memory Box could not remove all local media."
        }
    }

    /// Removes the journal and every app-owned media file from this device.
    func deleteJournal() {
        do {
            try mediaStore.deleteAll()
            try store.deleteAll()
            entries = [:]
            currentEntry = JournalEntry(date: selectedDate)
            lastSaveError = nil
        } catch {
            lastSaveError = "Memory Box could not delete this journal."
        }
    }

    private func saveCurrentEntry() {
        let day = Calendar.current.startOfDay(for: currentEntry.date)
        let hasContent = hasContent(currentEntry)

        if hasContent {
            currentEntry.weatherSnapshot = currentWeather
            entries[day] = currentEntry
        } else {
            entries.removeValue(forKey: day)
        }

        persistEntries()
    }

    private func hasContent(_ entry: JournalEntry) -> Bool {
        !entry.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || !entry.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || !entry.imagePaths.isEmpty
            || !entry.savedAudioPaths.isEmpty
            || !entry.attachedFigurines.isEmpty
    }

    private func persistEntries() {
        do {
            try store.save(Array(entries.values))
            lastSaveError = nil
        } catch {
            lastSaveError = "Your changes could not be saved locally."
        }
    }

    private func refreshWeather(for date: Date) {
        weatherTask?.cancel()
        isLoadingWeather = true
        let requestedDay = Calendar.current.startOfDay(for: date)

        weatherTask = Task { [weak self] in
            let weather = await WeatherService.shared.getWeather(for: date)
            guard !Task.isCancelled, let self else { return }
            guard Calendar.current.isDate(self.selectedDate, inSameDayAs: requestedDay) else { return }
            self.currentWeather = self.currentEntry.weatherSnapshot ?? weather
            self.isLoadingWeather = false
        }
    }
}
