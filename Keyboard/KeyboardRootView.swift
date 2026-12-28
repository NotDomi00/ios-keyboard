import SwiftUI
import UIKit

final class KeyboardModel: ObservableObject {
    @Published var items: [ClipItem] = []
    @Published var folders: [String] = [ClipStore.defaultFolder]
    @Published var showFavoritesOnly = false
    @Published var selectedFolder: String?
    @Published var requiresFullAccess = false
    @Published var needsGlobeKey = false

    var onInsert: ((ClipItem) -> Void)?
    var onPasteNewest: (() -> Void)?
    var onSpace: (() -> Void)?
    var onDelete: (() -> Void)?
    var onReturn: (() -> Void)?
    var onNextKeyboard: (() -> Void)?

    private let store = ClipStore.shared

    func refresh() {
        store.reload()
        items = store.items
        folders = store.folders
    }

    var visibleItems: [ClipItem] {
        items
            .filter { selectedFolder == nil || $0.folder == selectedFolder }
            .filter { !showFavoritesOnly || $0.isFavorite }
            .sorted { $0.createdAt > $1.createdAt }
    }

    var isEmpty: Bool { items.isEmpty }

    func capture(text: String) {
        store.addText(text, folder: selectedFolder)
        refresh()
    }

    func capture(image: UIImage) {
        store.addImage(image, folder: selectedFolder)
        refresh()
    }

    func toggleFavorite(_ item: ClipItem) {
        store.toggleFavorite(item)
        refresh()
    }

    func cycleFolder() {
        let options: [String?] = [nil] + folders.map { $0 as String? }
        guard let current = options.firstIndex(of: selectedFolder) else {
            selectedFolder = nil
            return
        }
        selectedFolder = options[(current + 1) % options.count]
    }

    func pasteNewest() {
        if let newest = visibleItems.first { onInsert?(newest) }
    }
}

struct KeyboardRootView: View {
    @ObservedObject var model: KeyboardModel

    var body: some View {
        ZStack {
            background
            VStack(spacing: 8) {
                topBar
                if model.requiresFullAccess {
                    notice("Turn on “Allow Full Access” in Settings › General › Keyboard › Keyboards › GlassKeys to record what you paste.")
                } else if model.visibleItems.isEmpty {
                    emptyState
                } else {
                    carousel
                }
                bottomBar
            }
            .padding(.horizontal, 10)
            .padding(.top, 8)
            .padding(.bottom, 6)
        }
        .preferredColorScheme(.dark)
    }

    private var background: some View {
        Rectangle()
            .fill(.ultraThinMaterial)
            .overlay(
                LinearGradient(colors: [Color.white.opacity(0.14), Color.white.opacity(0.03)],
                               startPoint: .top, endPoint: .bottom)
            )
            .overlay(Color.black.opacity(0.35))
            .ignoresSafeArea()
    }

    private var topBar: some View {
        HStack(spacing: 8) {
            Button { model.cycleFolder() } label: {
                HStack(spacing: 5) {
                    Image(systemName: model.selectedFolder == nil ? "square.stack.3d.up" : "folder.fill")
                    Text(model.selectedFolder ?? "Show All")
                    Image(systemName: "chevron.down").font(.system(size: 9, weight: .bold))
                }
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 12)
                .frame(height: 34)
            }
            .buttonStyle(.plain)
            .glassPanel(cornerRadius: 17, interactive: true)

            Spacer(minLength: 0)

            Button { model.showFavoritesOnly.toggle() } label: {
                Image(systemName: model.showFavoritesOnly ? "heart.fill" : "heart")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(model.showFavoritesOnly ? Color.pink : Color.white)
                    .frame(width: 34, height: 34)
            }
            .buttonStyle(.plain)
            .glassPanel(cornerRadius: 17, interactive: true)
        }
    }

    private var carousel: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(model.visibleItems) { item in
                    ClipCard(item: item) { model.onInsert?(item) } onToggleFavorite: {
                        model.toggleFavorite(item)
                    }
                }
            }
            .padding(.horizontal, 2)
        }
        .frame(height: 172)
        .scrollTargetBehavior(.viewAligned)
    }

    private var emptyState: some View {
        notice(model.showFavoritesOnly ? "No favourite notes pasted." : "No notes pasted.")
    }

    private func notice(_ text: String) -> some View {
        Text(text)
            .font(.footnote.weight(.semibold))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .glassPanel(cornerRadius: 22)
    }

    private var bottomBar: some View {
        HStack(spacing: 8) {
            if model.needsGlobeKey {
                KeyButton(systemName: "globe") { model.onNextKeyboard?() }
            }
            KeyButton(systemName: "doc.on.clipboard") { model.onPasteNewest?() }
            KeyButton(title: "space", wide: true) { model.onSpace?() }
            KeyButton(systemName: "delete.left") { model.onDelete?() }
            KeyButton(title: "return", accent: true) { model.onReturn?() }
        }
    }
}

struct ClipCard: View {
    let item: ClipItem
    let onTap: () -> Void
    let onToggleFavorite: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 4) {
                    Image(systemName: item.kind.symbolName).font(.caption2)
                    Text(item.kind.title).font(.caption2.weight(.semibold))
                    Spacer(minLength: 0)
                    Text(item.createdAt, format: .dateTime.day().month(.abbreviated))
                        .font(.caption2)
                }
                .foregroundStyle(.white.opacity(0.6))

                Group {
                    if item.kind == .image, let img = ClipStore.shared.image(for: item) {
                        Image(uiImage: img)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    } else {
                        Text(item.text)
                            .font(.footnote)
                            .lineLimit(6)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
            .padding(10)
            .frame(width: 150, height: 150)
            .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
        .glassPanel(cornerRadius: 22, tint: item.tagColor?.swatch.opacity(0.4), interactive: true)
        .overlay(alignment: .topTrailing) {
            if item.isFavorite {
                Image(systemName: "heart.fill")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.pink)
                    .padding(6)
            }
        }
        .onLongPressGesture { onToggleFavorite() }
    }
}

struct KeyButton: View {
    let title: String?
    let systemName: String?
    let wide: Bool
    let accent: Bool
    let action: () -> Void

    init(title: String? = nil,
         systemName: String? = nil,
         wide: Bool = false,
         accent: Bool = false,
         action: @escaping () -> Void) {
        self.title = title
        self.systemName = systemName
        self.wide = wide
        self.accent = accent
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                if let systemName {
                    Image(systemName: systemName).font(.system(size: 18, weight: .semibold))
                }
                if let title {
                    Text(title).font(.system(size: 15, weight: .semibold))
                }
            }
            .foregroundStyle(accent ? Color.white : Color.white.opacity(0.9))
            .frame(maxWidth: wide ? .infinity : nil)
            .frame(width: wide ? nil : 54, height: 46)
        }
        .buttonStyle(.plain)
        .glassPanel(cornerRadius: 16,
                    tint: accent ? Color.accentColor.opacity(0.8) : nil,
                    interactive: true)
    }
}
