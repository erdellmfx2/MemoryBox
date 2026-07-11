import Foundation

/// A small, local-first archive. Journal content never needs an account or a network connection.
struct JournalStore {
    private let entriesURL: URL

    init(fileManager: FileManager = .default) {
        let applicationSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let directory = applicationSupport.appendingPathComponent("MemoryBox", isDirectory: true)
        entriesURL = directory.appendingPathComponent("journal-entries.json")
    }

    init(entriesURL: URL) {
        self.entriesURL = entriesURL
    }

    func load() -> [JournalEntry] {
        guard let data = try? Data(contentsOf: entriesURL) else { return [] }
        return (try? JSONDecoder().decode([JournalEntry].self, from: data)) ?? []
    }

    func save(_ entries: [JournalEntry]) throws {
        let directory = entriesURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(entries.sorted { $0.date > $1.date })
        try data.write(to: entriesURL, options: .atomic)
    }

    func deleteAll() throws {
        guard FileManager.default.fileExists(atPath: entriesURL.path) else { return }
        try FileManager.default.removeItem(at: entriesURL)
    }
}
