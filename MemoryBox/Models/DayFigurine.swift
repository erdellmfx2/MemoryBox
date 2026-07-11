import Foundation
import SwiftUI

enum FigurineKind: String, CaseIterable, Codable, Identifiable, Hashable {
    case star
    case shell
    case orb

    var id: String { rawValue }
    var title: String { rawValue.capitalized }
    var symbolName: String {
        switch self {
        case .star: "star.fill"
        case .shell: "fossil.shell.fill"
        case .orb: "circle.inset.filled"
        }
    }

    var colors: [Color] {
        switch self {
        case .star: [.yellow, .orange]
        case .shell: [.pink, .purple]
        case .orb: [.cyan, .blue]
        }
    }
}

struct DayFigurine: Identifiable, Codable, Hashable {
    var id = UUID()
    var kind: FigurineKind
    var name: String
    var note: String
    var placement: FigurinePlacement?

    init(
        id: UUID = UUID(),
        kind: FigurineKind,
        name: String? = nil,
        note: String = "",
        placement: FigurinePlacement? = nil
    ) {
        self.id = id
        self.kind = kind
        self.name = name ?? kind.title
        self.note = note
        self.placement = placement
    }

    private enum CodingKeys: String, CodingKey {
        case id, kind, name, note, placement
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try container.decode(FigurineKind.self, forKey: .kind)
        self.id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        self.kind = kind
        self.name = try container.decodeIfPresent(String.self, forKey: .name) ?? kind.title
        self.note = try container.decodeIfPresent(String.self, forKey: .note) ?? ""
        self.placement = try container.decodeIfPresent(FigurinePlacement.self, forKey: .placement)
    }
}

/// Local layout metadata that can later be paired with a visionOS world anchor.
struct FigurinePlacement: Codable, Hashable {
    var horizontalOffset: Double = 0
    var depthOffset: Double = 0
    var verticalOffset: Double = 0
    var rotationDegrees: Double = 0
    var scale: Double = 1
    var worldAnchorID: UUID?

    static let inFront = FigurinePlacement(depthOffset: -0.75)
}

/// A polished in-app preview while the Blender renders are being packaged.
struct FigurineArtwork: View {
    let kind: FigurineKind
    var size: CGFloat = 58

    var body: some View {
        Image(systemName: kind.symbolName)
            .font(.system(size: size * 0.48, weight: .semibold))
            .foregroundStyle(.white, LinearGradient(colors: kind.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(width: size, height: size)
            .background(
                Circle()
                    .fill(LinearGradient(colors: kind.colors.map { $0.opacity(0.88) }, startPoint: .topLeading, endPoint: .bottomTrailing))
                    .overlay(Circle().stroke(.white.opacity(0.55), lineWidth: 1))
            )
            .shadow(color: kind.colors.last?.opacity(0.36) ?? .clear, radius: 8, y: 4)
    }
}
