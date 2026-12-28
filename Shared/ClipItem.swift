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

    /// Tint used for the "Smart Folder" tiles and card badges.
    var tint: Color {
        switch self {
        case .text: return Color(red: 0.29, green: 0.48, blue: 1.0)
        case .link: return Color(red: 0.58, green: 0.36, blue: 0.95)
        case .image: return Color(red: 0.98, green: 0.62, blue: 0.20)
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
        case .white: return Color(white: 0.96)
        case .red: return Color(red: 0.96, green: 0.26, blue: 0.26)
        case .green: return Color(red: 0.20, green: 0.78, blue: 0.35)
        case .yellow: return Color(red: 0.98, green: 0.80, blue: 0.16)
        case .purple: return Color(red: 0.64, green: 0.36, blue: 0.96)
        case .blue: return Color(red: 0.20, green: 0.52, blue: 1.0)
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

    /// One-line summary used on cards.
    var preview: String {
        switch kind {
        case .image: return text.isEmpty ? "Image" : text
        case .link: return text
        case .text: return text
        }
    }
}
