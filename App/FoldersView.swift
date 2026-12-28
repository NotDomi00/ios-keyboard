import SwiftUI
import UIKit

struct FoldersView: View {
    @EnvironmentObject var model: LibraryModel
    @State private var newFolder = ""
    @State private var renameTarget: String?
    @State private var renameText = ""

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                TextField("New folder name", text: $newFolder)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 14)
                    .frame(height: 46)
                    .glassPanel(cornerRadius: 23)
                Button {
                    model.addFolder(newFolder)
                    newFolder = ""
                } label: {
                    Image(systemName: "folder.badge.plus")
                        .font(.system(size: 17, weight: .semibold))
                        .frame(width: 46, height: 46)
                }
                .buttonStyle(.plain)
                .glassPanel(cornerRadius: 23, interactive: true)
            }

            ScrollView {
                VStack(spacing: 10) {
                    ForEach(model.folders, id: \.self) { folder in
                        HStack(spacing: 12) {
                            Image(systemName: folder == ClipStore.defaultFolder ? "folder.fill" : "folder")
                                .foregroundStyle(.blue)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(folder).font(.subheadline.weight(.semibold))
                                Text("\(model.count(in: folder)) notes")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button {
                                model.filterFolder = folder
                            } label: {
                                Image(systemName: "line.3.horizontal.decrease.circle")
                                    .frame(width: 34, height: 34)
                            }
                            .buttonStyle(.plain)
                            .glassPanel(cornerRadius: 17, interactive: true)

                            Menu {
                                Button("Rename") {
                                    renameText = folder
                                    renameTarget = folder
                                }
                                if folder != ClipStore.defaultFolder {
                                    Button("Delete folder", role: .destructive) {
                                        model.deleteFolder(folder)
                                    }
                                }
                            } label: {
                                Image(systemName: "ellipsis").frame(width: 34, height: 34)
                            }
                            .glassPanel(cornerRadius: 17, interactive: true)
                        }
                        .padding(12)
                        .background(Color.white.opacity(0.06),
                                    in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                }
                .padding(.bottom, 90)
            }
            .scrollIndicators(.hidden)
        }
        .alert("Rename folder",
               isPresented: Binding(get: { renameTarget != nil },
                                    set: { if !$0 { renameTarget = nil } })) {
            TextField("Folder name", text: $renameText)
            Button("Save") {
                if let target = renameTarget { model.renameFolder(target, to: renameText) }
                renameTarget = nil
            }
            Button("Cancel", role: .cancel) { renameTarget = nil }
        }
    }
}

struct AddNoteView: View {
    @EnvironmentObject var model: LibraryModel
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                TextEditor(text: $text)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .frame(minHeight: 180)
                    .glassPanel(cornerRadius: 22)

                Button("Paste from clipboard") {
                    if let s = UIPasteboard.general.string { text = s }
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
                .frame(height: 46)
                .glassPanel(cornerRadius: 23, interactive: true)

                Button("Save note") {
                    model.addText(text)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding()
            .navigationTitle("New note")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
