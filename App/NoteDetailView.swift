import SwiftUI
import UIKit

struct NoteDetailView: View {
    @EnvironmentObject var model: LibraryModel
    @Environment(\.dismiss) private var dismiss

    @State var item: ClipItem
    @State private var text: String
    @State private var showFolderPicker = false

    init(item: ClipItem) {
        _item = State(initialValue: item)
        _text = State(initialValue: item.text)
    }

    private var dateText: String {
        let f = DateFormatter()
        f.dateFormat = "d MMM"
        return f.string(from: item.createdAt)
    }

    var body: some View {
        VStack(spacing: 0) {
            // header
            HStack {
                Text(dateText)
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Label(item.folder, systemImage: "folder.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 12)

            if item.kind == .image, let img = model.image(for: item) {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 260)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding(.horizontal, 16)
            }

            // editor
            TextEditor(text: $text)
                .font(.system(size: 19, weight: .regular))
                .scrollContentBackground(.hidden)
                .padding(.horizontal, 16)
                .padding(.top, 10)

            // bottom toolbar
            HStack(spacing: 10) {
                toolButton("doc.on.doc") {
                    UIPasteboard.general.string = text
                }
                toolButton("folder") { showFolderPicker = true }
                toolButton(item.isFavorite ? "star.fill" : "pin") {
                    model.toggleFavorite(item)
                    item.isFavorite.toggle()
                }
                toolButton("square.and.arrow.up") {
                    presentShare()
                }
                Spacer()
                Button {
                    model.setText(text, item)
                    dismiss()
                } label: {
                    Text("Save")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 22)
                        .frame(height: 40)
                }
                .buttonStyle(.plain)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.white.opacity(0.14))
                )
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial)
        }
        .background(Color(white: 0.08).ignoresSafeArea())
        .sheet(isPresented: $showFolderPicker) {
            FolderPickerSheet(item: item) { folder in
                model.move(item, to: folder)
                item.folder = folder
            }
            .environmentObject(model)
        }
    }

    private func toolButton(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
                .frame(width: 40, height: 40)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.white.opacity(0.10))
                )
        }
        .buttonStyle(.plain)
    }

    private func presentShare() {
        let controller = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let root = scene.windows.first?.rootViewController {
            root.present(controller, animated: true)
        }
    }
}

struct FolderPickerSheet: View {
    @EnvironmentObject var model: LibraryModel
    @Environment(\.dismiss) private var dismiss
    let item: ClipItem
    var onPick: (String) -> Void

    var body: some View {
        NavigationStack {
            List(model.folders, id: \.self) { folder in
                Button {
                    onPick(folder)
                    dismiss()
                } label: {
                    HStack {
                        Label(folder, systemImage: "folder.fill")
                        Spacer()
                        if item.folder == folder {
                            Image(systemName: "checkmark").foregroundStyle(Color.accentColor)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
            .scrollContentBackground(.hidden)
            .navigationTitle("Move to folder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
        .presentationBackground(.ultraThinMaterial)
    }
}
