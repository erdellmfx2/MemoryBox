import CoreTransferable
import Foundation
import UniformTypeIdentifiers

/// A deliberately small, read-only representation of one day. It never includes
/// private app file paths, the full journal, or unapproved media.
struct MemoryCard: Codable, Transferable {
    var title: String?
    var approvedExcerpt: String?
    var weatherSummary: String?
    var audioAvailable: Bool
    var createdAt: Date = .now

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .memoryBoxCard)
    }
}

extension UTType {
    static let memoryBoxCard = UTType(exportedAs: "com.learningalways.memorybox-card")
}
