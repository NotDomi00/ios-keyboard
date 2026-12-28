import SwiftUI
import UIKit

final class LibraryModel: ObservableObject {
    @Published var items: [ClipItem] = []
    @Published var folders: [String] = ["Default"]
    @Published var searchText = ""
    @Published var filterKind: ClipKind?
    @Published var filterTag: TagColor?
    @Published var filterFolder: String?
    @Published var filterDate: DateFilter = .any
    @Published var favoritesOnly = false

    /// Set once the first-run tutorial has been dismissed.
    @AppStorage("glasskeys.hasSeenOnboarding") var hasSeenOnboarding = false

    private let store = ClipStore.shared

    init() {
        refresh()
        NotificationCenter.default.addObserver(
            forName: ClipStore.didChangeNote, object: nil, queue: .main
        ) { [weak self] _ in
            self?.refresh()
        }
    }

    func refresh() {
        store.reload()
        items = store.items
        folders = store.folders
    }

    var isSharedWithKeyboard: Bool { store.isShared }

    var visible: [ClipItem] {
        items
            .filter { item in
                (filterFolder == nil || item.folder == filterFolder)
                && (filterKind == nil || item.kind == filterKind)
                && (filterTag == nil || item.tagColor == filterTag)
                && (!favoritesOnly || item.isFavorite)
                && filterDate.matches(item.createdAt)
                && (searchText.isEmpty || item.text.localizedCaseInsensitiveContains(searchText))
            }
            .sorted { $0.createdAt > $1.createdAt }
    }

    /// True when any filter is narrowing the list (drives the "clear" chip).
    var hasActiveFilter: Bool {
        filterKind != nil || filterTag != nil || filterFolder != nil
            || filterDate != .any || favoritesOnly || !searchText.isEmpty
    }

    func count(in folder: String) -> Int { items.filter { $0.folder == folder }.count }
    func count(of kind: ClipKind) -> Int { items.filter { $0.kind == kind }.count }

    func delete(_ item: ClipItem) { store.delete(item); refresh() }
    func toggleFavorite(_ item: ClipItem) { store.toggleFavorite(item); refresh() }
    func setTag(_ tag: TagColor?, _ item: ClipItem) { store.setTag(tag, for: item); refresh() }
    func move(_ item: ClipItem, to folder: String) { store.move(item, toFolder: folder); refresh() }
    func setText(_ text: String, _ item: ClipItem) { store.setText(text, for: item); refresh() }

    func addFolder(_ name: String) { store.ensureFolder(name); refresh() }
    func renameFolder(_ old: String, to newName: String) { store.renameFolder(old, to: newName); refresh() }
    func deleteFolder(_ name: String) { store.deleteFolder(name); refresh() }

    func addText(_ text: String, folder: String? = nil) { store.addText(text, folder: folder ?? filterFolder); refresh() }
    func addImage(_ image: UIImage, caption: String = "") {
        store.addImage(image, folder: filterFolder, caption: caption); refresh()
    }

    /// Tapping a Smart Folder tile: filter the grid by that type.
    func selectKind(_ kind: ClipKind?) {
        filterKind = kind
        filterDate = .any
        favoritesOnly = false
    }

    func clearFilters() {
        filterKind = nil
        filterTag = nil
        filterFolder = nil
        filterDate = .any
        favoritesOnly = false
        searchText = ""
    }

    func image(for item: ClipItem) -> UIImage? { store.image(for: item) }

    enum DateFilter: String, CaseIterable, Identifiable {
        case any, today, yesterday, thisWeek, lastWeek, last30, last90

        var id: String { rawValue }

        var title: String {
            switch self {
            case .any: return "Any time"
            case .today: return "Today"
            case .yesterday: return "Yesterday"
            case .thisWeek: return "This week"
            case .lastWeek: return "Last week"
            case .last30: return "Last 30 days"
            case .last90: return "Last 90 days"
            }
        }

        var symbolName: String {
            switch self {
            case .any: return "infinity"
            case .today: return "sun.max"
            case .yesterday: return "moon"
            case .thisWeek: return "calendar"
            case .lastWeek: return "calendar.badge.clock"
            case .last30: return "calendar.badge.plus"
            case .last90: return "calendar.circle"
            }
        }

        func matches(_ date: Date, now: Date = Date()) -> Bool {
            let cal = Calendar.current
            switch self {
            case .any:
                return true
            case .today:
                return cal.isDateInToday(date)
            case .yesterday:
                return cal.isDateInYesterday(date)
            case .thisWeek:
                return cal.isDate(date, equalTo: now, toGranularity: .weekOfYear)
            case .lastWeek:
                guard let week = cal.date(byAdding: .weekOfYear, value: -1, to: now) else { return false }
                return cal.isDate(date, equalTo: week, toGranularity: .weekOfYear)
            case .last30:
                return date >= (cal.date(byAdding: .day, value: -30, to: now) ?? now)
            case .last90:
                return date >= (cal.date(byAdding: .day, value: -90, to: now) ?? now)
            }
        }
    }
}
