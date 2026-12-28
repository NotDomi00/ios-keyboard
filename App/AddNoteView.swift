import SwiftUI
import PhotosUI

struct AddNoteView: View {
    @EnvironmentObject var model: LibraryModel
    @Environment(\.dismiss) private var dismiss

    @State private var text = ""
    @State private var folder = ClipStore.defaultFolder
    @State private var pickerItem: PhotosPickerItem?
    @State private var pickedImage: UIImage?

    var body: some View {
        NavigationStack {
            Form {
                Section("Note") {
                    TextField("Paste a link, or type a note…", text: $text, axis: .vertical)
                        .lineLimit(3...8)
                }

                Section("Image") {
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Label(pickedImage == nil ? "Choose a photo" : "Change photo",
                              systemImage: "photo.on.rectangle")
                    }
                    if let pickedImage {
                        Image(uiImage: pickedImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 180)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }

                Section("Folder") {
                    Picker("Folder", selection: $folder) {
                        ForEach(model.folders, id: \.self) { Text($0).tag($0) }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .navigationTitle("New note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { save() }
                        .disabled(text.trimmingCharacters(in: .whitespaces).isEmpty && pickedImage == nil)
                }
            }
            .task(id: pickerItem) {
                guard let pickerItem else { return }
                if let data = try? await pickerItem.loadTransferable(type: Data.self),
                   let img = UIImage(data: data) {
                    pickedImage = img
                }
            }
        }
        .presentationDetents([.large])
        .presentationBackground(.ultraThinMaterial)
    }

    private func save() {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if let img = pickedImage {
            model.storeAddImage(img, caption: trimmed, folder: folder)
        }
        if !trimmed.isEmpty {
            model.storeAddText(trimmed, folder: folder)
        }
        dismiss()
    }
}
