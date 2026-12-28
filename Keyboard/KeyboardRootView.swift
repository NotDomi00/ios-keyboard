import SwiftUI

struct KeyboardRootView: View {
    @ObservedObject var model: ClipboardModel

    var body: some View {
        VStack(spacing: 8) {
            topBar
            cards
            bottomBar
        }
        .padding(.horizontal, 10)
        .padding(.top, 6)
        .padding(.bottom, 8)
        .background(Color(white: 0.10))
    }

    // MARK: - Top bar

    private var topBar: some View {
        HStack(spacing: 10) {
            Button {
                withAnimation(.snappy) { model.cycleFolder() }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "folder.fill")
                    Text(model.folderFilter ?? "Show All")
                    Image(systemName: "chevron.down").font(.system(size: 10, weight: .bold))
                }
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 12)
                .frame(height: 32)
            }
            .buttonStyle(.plain)
            .glassPanel(cornerRadius: 16, interactive: true)

            Spacer()

            Button {
                withAnimation(.snappy) { model.favouritesOnly.toggle() }
            } label: {
                Image(systemName: model.favouritesOnly ? "heart.fill" : "heart")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
            .glassCircle()
        }
    }

    // MARK: - Cards

    private var cards: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            if model.visible.isEmpty {
                Text(model.favouritesOnly ? "No favourite notes pasted." : "No notes pasted.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(width: 300, height: 150)
            } else {
                HStack(spacing: 10) {
                    ForEach(model.visible) { item in
                        card(item)
                    }
                }
            }
        }
    }

    private func card(_ item: ClipItem) -> some View {
        Button {
            model.insert(item)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 5) {
                    Image(systemName: item.kind.symbolName).font(.system(size: 9, weight: .semibold))
                    Text(dateText(item.createdAt)).font(.caption2.weight(.semibold))
                    Spacer(minLength: 0)
                    if item.isFavorite {
                        Image(systemName: "heart.fill").font(.system(size: 9))
                    }
                }
                .foregroundStyle(.white.opacity(0.55))

                Spacer(minLength: 0)

                Text(item.preview)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.92))
                    .lineLimit(5)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 0)
            }
            .padding(10)
            .frame(width: 124, height: 118, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(item.tagColor?.swatch.opacity(0.7) ?? Color.white.opacity(0.10),
                                    lineWidth: item.tagColor == nil ? 0.7 : 1.4)
                    )
            )
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                model.toggleFavorite(item)
            } label: {
                Label(item.isFavorite ? "Unfavourite" : "Add to favourites", systemImage: "heart")
            }
            Button(role: .destructive) {
                model.delete(item)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    private func dateText(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "d MMM"
        return f.string(from: date)
    }

    // MARK: - Bottom bar

    private var bottomBar: some View {
        HStack(spacing: 8) {
            // globe
            Button {
                model.advanceKeyboard()
            } label: {
                Image(systemName: "globe").font(.system(size: 17, weight: .semibold))
            }
            .buttonStyle(KeyCapStyle(minWidth: 52, height: 46))

            // clipboard — insert newest
            Button {
                model.insertNewest()
            } label: {
                Image(systemName: "doc.on.clipboard").font(.system(size: 17, weight: .semibold))
            }
            .buttonStyle(KeyCapStyle(minWidth: 52, height: 46))

            // space
            Button {
                ClipboardBridge.shared.controller?.textDocumentProxy.insertText(" ")
            } label: {
                Text("space")
            }
            .buttonStyle(KeyCapStyle(height: 46))

            // backspace
            Button {
                ClipboardBridge.shared.controller?.textDocumentProxy.deleteBackward()
            } label: {
                Image(systemName: "delete.left").font(.system(size: 17, weight: .semibold))
            }
            .buttonStyle(KeyCapStyle(minWidth: 52, height: 46))

            // return
            Button {
                ClipboardBridge.shared.controller?.textDocumentProxy.insertText("\n")
            } label: {
                Image(systemName: "return").font(.system(size: 17, weight: .semibold))
            }
            .buttonStyle(KeyCapStyle(minWidth: 52, height: 46))
        }
    }
}
