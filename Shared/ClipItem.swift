import Foundation
import SwiftUI

enum ClipKind: String, Codable, CaseIterable, Identifiable {
    case text, link, image

    var id: String { rawValue }

    var title: String {
        switch self {
        case .text: return "Text"
        case .link: return "Link"
        case .image: return "Image"
        }
    }

    var symbolName: String {
        switch self {
        case .text: return "text.alignleft"
        case .link: return "link"
        case .image: return "photo"
        }
    }
}

enum TagColor: String, Codable, CaseIterable, Identifiable {
    case white, red, green, yellow, purple, blue

    var id: String { rawValue }

    var title: String {
        switch self {
        case .white: return "White"
        case .red: return "Red"
        case .green: return "Green"
        case .yellow: return "Yellow"
        case .purple: return "Purple"
        case .blue: return "Blue"
        }
    }

    var swatch: Color {
        switch self {
        case .white: return Color(white: 0.95)
        case .red: return .red
        case .green: return .green
        case .yellow: return .yellow
        case .purple: return .purple
        case .blue: return .blue
        }
    }
}

struct ClipItem: Codable, Identifiable, Equatable {
    var id = UUID()
    var kind: ClipKind = .text
    var text: String = ""
    var imageFileName: String? = nil
    var contentHash: String? = nil
    var createdAt = Date()
    var folder: String = "Default"
    var isFavorite: Bool = false
    var tagColor: TagColor? = nil
}
