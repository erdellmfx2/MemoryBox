import Foundation

struct JournalMediaStore {
    private let directory: URL

    init(fileManager: FileManager = .default) {
        let applicationSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        directory = applicationSupport.appendingPathComponent("MemoryBox/Media", isDirectory: true)
    }

    init(directory: URL) {
        self.directory = directory
    }

    func savePhoto(data: Data) throws -> String {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appendingPathComponent("photo-\(UUID().uuidString).jpg")
        try data.write(to: url, options: .atomic)
        return url.absoluteString
    }

    func newAudioURL() throws -> URL {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory.appendingPathComponent("voice-\(UUID().uuidString).m4a")
    }

    /// Stores only the file name in journal data so recordings survive a new
    /// simulator/app container path after a restart or reinstall.
    func persistentAudioPath(from path: String) -> String? {
        let fileName = URL(string: path)?.lastPathComponent ?? URL(fileURLWithPath: path).lastPathComponent
        let url = directory.appendingPathComponent(fileName)
        return FileManager.default.fileExists(atPath: url.path) ? fileName : nil
    }

    func audioURL(for storedPath: String) -> URL? {
        let fileName = URL(string: storedPath)?.lastPathComponent ?? URL(fileURLWithPath: storedPath).lastPathComponent
        let url = directory.appendingPathComponent(fileName)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    func deleteLocalFile(at path: String) {
        guard let url = URL(string: path), url.isFileURL else { return }
        try? FileManager.default.removeItem(at: url)
    }

    func deleteAll() throws {
        guard FileManager.default.fileExists(atPath: directory.path) else { return }
        try FileManager.default.removeItem(at: directory)
    }
}
