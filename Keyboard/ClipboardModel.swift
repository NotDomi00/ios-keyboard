import SwiftUI
import UIKit

/// Holds a weak reference to whichever controller is currently on screen, so the
/// SwiftUI views can call `insertText` / `advanceToNextInputMode` without owning it.
final class ClipboardBridge {
    static let shared = ClipboardBridge()
    weak var controller: UIInputViewController?
    private init() {}
}

final class ClipboardModel: ObservableObject {
    @Published var items: [ClipItem] = []
    @Published var folders: [String] = [ClipStore.defaultFolder]
    @Published var folderFilter: String? = nil
    @Published var favouritesOnly = false
    @Published var lastPastedText: String = ""

    private let store = ClipStore.shared
    private var observer: NSObjectProtocol?
    private var lastChangeCount = UIPasteboard.general.changeCount
    private var timer: Timer?

    init(controller: UIInputViewController) {
        ClipboardBridge.shared.controller = controller
        refresh()

        observer = NotificationCenter.default.addObserver(
            forName: ClipStore.didChangeNote, object: nil, queue: .main
        ) { [weak self] _ in
            self?.refresh()
        }

        // Poll the pasteboard while the keyboard is visible.
        timer = Timer.scheduledTimer(withTimeInterval: 0.6, repeats: true) { [weak self] _ in
            self?.captureIfNeeded()
        }
    }

    deinit {
        if let observer { NotificationCenter.default.removeObserver(observer) }
        timer?.invalidate()
    }

    func refresh() {
        store.reload()
        items = store.items
        folders = store.folders
    }

    // MARK: - Filtering

    var visible: [ClipItem] {
        items
            .filter { item in
                (folderFilter == nil || item.folder == folderFilter)
                && (!favouritesOnly || item.isFavorite)
            }
            .sorted { $0.createdAt > $1.createdAt }
    }

    /// Cycles Show All → folder 1 → folder 2 …
    func cycleFolder() {
        guard !folders.isEmpty else { return }
        if let current = folderFilter,
           let idx = folders.firstIndex(of: current) {
            let next = idx + 1
            folderFilter = next < folders.count ? folders[next] : nil
        } else {
            folderFilter = folders.first
        }
    }

    // MARK: - Actions

    func insert(_ item: ClipItem) {
        guard let controller = ClipboardBridge.shared.controller else { return }
        if item.kind == .image {
            // Extensions cannot insert images; put it back on the clipboard instead.
            if let image = store.image(for: item) {
                UIPasteboard.general.image = image
            }
            return
        }
        controller.textDocumentProxy.insertText(item.text)
        lastPastedText = item.text
    }

    func insertNewest() {
        guard let newest = items.sorted(by: { $0.createdAt > $1.createdAt }).first else { return }
        insert(newest)
    }

    func delete(_ item: ClipItem) {
        store.delete(item)
        refresh()
    }

    func toggleFavorite(_ item: ClipItem) {
        store.toggleFavorite(item)
        refresh()
    }

    func advanceKeyboard() {
        ClipboardBridge.shared.controller?.advanceToNextInputMode()
    }

    // MARK: - Paste capture

    private func captureIfNeeded() {
        let pasteboard = UIPasteboard.general
        guard pasteboard.changeCount != lastChangeCount else { return }
        lastChangeCount = pasteboard.changeCount

        if let image = pasteboard.image {
            store.addImage(image)
        } else if let text = pasteboard.string, !text.isEmpty {
            store.addText(text)
        }
        refresh()
    }
}
