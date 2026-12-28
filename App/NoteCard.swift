import SwiftUI

struct NoteCard: View {
    @EnvironmentObject var model: LibraryModel
    let item: ClipItem

    @State private var showTagPicker = false
    @State private var showDelete = false

    private var dateText: String {
        let f = DateFormatter()
        f.dateFormat = "d MMM"
        return f.string(from: item.createdAt)
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: item.kind.symbolName)
                        .font(.system(size: 10, weight: .semibold))
                    Text(dateText)
                        .font(.caption2.weight(.semibold))
                    Spacer(minLength: 0)
                }
                .foregroundStyle(.white.opacity(0.55))

                Spacer(minLength: 0)

                if item.kind == .image, let img = model.image(for: item) {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity, maxHeight: 120)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                } else {
                    Text(item.preview)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white.opacity(0.92))
                        .lineLimit(6)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 0)

                HStack(spacing: 8) {
                    // colour dot — tap to pick a tag
                    Button { showTagPicker = true } label: {
                        Circle()
                            .fill(item.tagColor?.swatch ?? Color.white.opacity(0.22))
                            .frame(width: 26, height: 26)
                            .overlay(
                                Circle().stroke(Color.white.opacity(0.25), lineWidth: 0.8)
                            )
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Button { showDelete = true } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.red.opacity(0.9))
                            .frame(width: 34, height: 26)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(12)

            // favourite dot (top-right)
            Button {
                withAnimation(.snappy) { model.toggleFavorite(item) }
            } label: {
                Circle()
                    .fill(item.isFavorite ? Color.white : Color.white.opacity(0.25))
                    .frame(width: 14, height: 14)
            }
            .buttonStyle(.plain)
            .padding(10)
        }
        .frame(height: 170)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(0.07))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(item.tagColor?.swatch.opacity(0.65) ?? Color.white.opacity(0.10),
                                lineWidth: item.tagColor == nil ? 0.8 : 1.6)
                )
        )
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .onTapGesture {
            // the card body opens the editor
            editorItem = item
        }
        .confirmationDialog("Delete this note?", isPresented: $showDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                withAnimation(.snappy) { model.delete(item) }
            }
            Button("Cancel", role: .cancel) {}
        }
        .sheet(isPresented: $showTagPicker) {
            TagPickerSheet(item: item).environmentObject(model)
        }
        .sheet(item: $editorItem) { item in
            NoteDetailView(item: item).environmentObject(model)
        }
    }

    @State private var editorItem: ClipItem?
}

/// The colour-tag menu — same swatches as the reference screenshot, plus "clear".
struct TagPickerSheet: View {
    @EnvironmentObject var model: LibraryModel
    @Environment(\.dismiss) private var dismiss
    let item: ClipItem

    var body: some View {
        VStack(spacing: 0) {
            Text("Colour tag")
                .font(.headline)
                .padding(.top, 22)
                .padding(.bottom, 14)

            ForEach(TagColor.allCases) { tag in
                Button {
                    model.setTag(tag, item)
                    dismiss()
                } label: {
                    HStack(spacing: 14) {
                        Circle()
                            .fill(tag.swatch)
                            .frame(width: 18, height: 18)
                        Text(tag.title)
                            .font(.body)
                            .foregroundStyle(.primary)
                        Spacer()
                        if item.tagColor == tag {
                            Image(systemName: "checkmark")
                                .foregroundStyle(Color.accentColor)
                        }
                    }
                    .padding(.horizontal, 22)
                    .frame(height: 52)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            Divider().padding(.vertical, 6)

            Button {
                model.setTag(nil, item)
                dismiss()
            } label: {
                HStack(spacing: 14) {
                    Image(systemName: "xmark")
                        .frame(width: 18)
                    Text("Clear colour tag")
                    Spacer()
                }
                .padding(.horizontal, 22)
                .frame(height: 52)
                .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)

            Spacer()
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(.ultraThinMaterial)
    }
}
