import Foundation
import UIKit
import CryptoKit

struct ClipLibrary: Codable {
    var items: [ClipItem] = []
    var folders: [String] = [ClipStore.defaultFolder]
}

/// On-disk library. No item limit.
final class ClipStore {
    static let shared = ClipStore()
    static let appGroupID = "group.com.domi.glasskeys"
    static let defaultFolder = "Default"

    /// Posted (Darwin notification) whenever anything changes, so the keyboard can refresh
    /// while the companion app edits the same library.
    static let didChangeNote = Notification.Name("com.domi.glasskeys.libraryChanged")
    private static let darwinChangeName = "com.domi.glasskeys.libraryChanged" as CFString

    private let fm = FileManager.default
    private let lock = NSRecursiveLock()

    private let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        e.outputFormatting = [.sortedKeys]
        return e
    }()

    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    let rootURL: URL
    let mediaURL: URL
    private var indexURL: URL { rootURL.appendingPathComponent("clips.json") }

    /// True when both processes can reach the same file (needs a paid-signing App Group).
    let isShared: Bool

    private(set) var items: [ClipItem] = []
    private(set) var folders: [String] = [ClipStore.defaultFolder]

    private init() {
        var base = fm.urls(for: .documentDirectory, in: .userDomainMask)[0]
        if let group = fm.containerURL(forSecurityApplicationGroupIdentifier: ClipStore.appGroupID) {
            base = group
            isShared = true
        } else {
            isShared = false
        }
        rootURL = base.appendingPathComponent("GlassKeys", isDirectory: true)
        mediaURL = rootURL.appendingPathComponent("media", isDirectory: true)
        try? fm.createDirectory(at: mediaURL, withIntermediateDirectories: true)
        reload()

        DistributedNotificationCenter.default().addObserver(
            forName: ClipStore.didChangeNote, object: nil, queue: nil
        ) { [weak self] _ in
            self?.reload()
        }
    }

    // MARK: - Disk

    func reload() {
        lock.lock(); defer { lock.unlock() }
        guard let data = try? Data(contentsOf: indexURL),
              let lib = try? decoder.decode(ClipLibrary.self, from: data) else { return }
        items = lib.items
        folders = lib.folders.isEmpty ? [ClipStore.defaultFolder] : lib.folders
    }

    private func persist() {
        let lib = ClipLibrary(items: items, folders: folders)
        guard let data = try? encoder.encode(lib) else { return }
        try? data.write(to: indexURL, options: .atomic)
        DistributedNotificationCenter.default().postNotificationName(
            ClipStore.didChangeNote, object: nil, userInfo: nil, deliverImmediately: true
        )
    }

    // MARK: - Adding

    /// Returns nil when the text is identical to the last pasted note (no new card is created).
    @discardableResult
    func addText(_ raw: String, folder: String? = nil) -> ClipItem? {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return nil }
        lock.lock(); defer { lock.unlock() }

        if let last = items.last, last.kind != .image, last.text == text {
            return nil
        }
        var item = ClipItem(kind: ClipStore.looksLikeLink(text) ? .link : .text, text: text)
        item.folder = resolvedFolder(folder)
        items.append(item)
        persist()
        return item
    }

    @discardableResult
    func addImage(_ image: UIImage, folder: String? = nil, caption: String = "") -> ClipItem? {
        guard let data = ClipStore.encoded(image: image) else { return nil }
        let hash = ClipStore.hash(data)
        lock.lock(); defer { lock.unlock() }

        if let last = items.last, last.kind == .image, last.contentHash == hash {
            return nil
        }
        let id = UUID()
        let name = "\(id.uuidString).jpg"
        do {
            try data.write(to: mediaURL.appendingPathComponent(name), options: .atomic)
        } catch {
            return nil
        }
        var item = ClipItem(kind: .image, text: caption, imageFileName: name, contentHash: hash)
        item.id = id
        item.folder = resolvedFolder(folder)
        items.append(item)
        persist()
        return item
    }

    private func resolvedFolder(_ folder: String?) -> String {
        guard let folder = folder?.trimmingCharacters(in: .whitespacesAndNewlines), !folder.isEmpty else {
            return ClipStore.defaultFolder
        }
        if !folders.contains(folder) { folders.append(folder) }
        return folder
    }

    // MARK: - Editing

    func delete(_ item: ClipItem) {
        lock.lock(); defer { lock.unlock() }
        items.removeAll { $0.id == item.id }
        if let name = item.imageFileName {
            try? fm.removeItem(at: mediaURL.appendingPathComponent(name))
        }
        persist()
    }

    func update(_ item: ClipItem, _ change: (inout ClipItem) -> Void) {
        lock.lock(); defer { lock.unlock() }
        guard let idx = items.firstIndex(where: { $0.id == item.id }) else { return }
        change(&items[idx])
        persist()
    }

    func toggleFavorite(_ item: ClipItem) { update(item) { $0.isFavorite.toggle() } }
    func setTag(_ tag: TagColor?, for item: ClipItem) { update(item) { $0.tagColor = tag } }
    func move(_ item: ClipItem, toFolder folder: String) { update(item) { $0.folder = folder } }
    func setText(_ text: String, for item: ClipItem) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        update(item) { $0.text = trimmed; $0.kind = ClipStore.kind(for: $0, text: trimmed) }
    }

    // MARK: - Folders

    func ensureFolder(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        lock.lock(); defer { lock.unlock() }
        if !folders.contains(trimmed) { folders.append(trimmed); persist() }
    }

    func renameFolder(_ old: String, to newName: String) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        lock.lock(); defer { lock.unlock() }
        guard !trimmed.isEmpty, old != trimmed, folders.contains(old), !folders.contains(trimmed) else { return }
        if let idx = folders.firstIndex(of: old) { folders[idx] = trimmed }
        for i in items.indices where items[i].folder == old { items[i].folder = trimmed }
        persist()
    }

    func deleteFolder(_ name: String) {
        lock.lock(); defer { lock.unlock() }
        guard name != ClipStore.defaultFolder, folders.contains(name) else { return }
        folders.removeAll { $0 == name }
        for i in items.indices where items[i].folder == name { items[i].folder = ClipStore.defaultFolder }
        persist()
    }

    // MARK: - Media

    func image(for item: ClipItem) -> UIImage? {
        guard let name = item.imageFileName else { return nil }
        return UIImage(contentsOfFile: mediaURL.appendingPathComponent(name).path)
    }

    // MARK: - Helpers

    static func looksLikeLink(_ text: String) -> Bool {
        guard !text.contains(" "), text.count > 6, let url = URL(string: text) else { return false }
        return url.scheme == "http" || url.scheme == "https"
    }

    /// Re-derive the kind after the text changes (image stays image).
    static func kind(for item: ClipItem, text: String) -> ClipKind {
        if item.imageFileName != nil { return .image }
        return looksLikeLink(text) ? .link : .text
    }

    static func hash(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    /// Downscale + JPEG so image clips stay small.
    static func encoded(image: UIImage) -> Data? {
        let maxSide: CGFloat = 1400
        let size = image.size
        guard size.width > 0, size.height > 0 else { return image.jpegData(compressionQuality: 0.85) }
        let scale = min(1, maxSide / max(size.width, size.height))
        if scale >= 1 { return image.jpegData(compressionQuality: 0.85) }
        let newSize = CGSize(width: floor(size.width * scale), height: floor(size.height * scale))
        let renderer = UIGraphicsImageRenderer(size: newSize)
        let small = renderer.image { _ in image.draw(in: CGRect(origin: .zero, size: newSize)) }
        return small.jpegData(compressionQuality: 0.85)
    }
}
