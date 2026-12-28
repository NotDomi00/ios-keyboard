import SwiftUI

struct FoldersView: View {
    @EnvironmentObject var model: LibraryModel
    @State private var newFolder = ""
    @State private var renaming: String?
    @State private var renameText = ""
    @State private var showRename = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                smartFolders
                myFolders
            }
            .padding(.bottom, 90)
        }
        .scrollIndicators(.hidden)
        .alert("Rename folder", isPresented: $showRename) {
            TextField("Folder name", text: $renameText)
            Button("Rename") {
                if let old = renaming {
                    model.renameFolder(old, to: renameText)
                }
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var smartFolders: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Smart Folders")
                .font(.headline)
                .padding(.horizontal, 4)

            HStack(spacing: 12) {
                ForEach(ClipKind.allCases) { kind in
                    Button {
                        withAnimation(.snappy) { model.selectKind(kind) }
                    } label: {
                        VStack(alignment: .leading, spacing: 10) {
                            Image(systemName: kind.symbolName)
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(kind.tint)
                                .frame(width: 38, height: 38)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(kind.tint.opacity(0.18))
                                )
                            Spacer(minLength: 0)
                            Text(kind.title)
                                .font(.subheadline.weight(.semibold))
                            Text("\(model.count(of: kind)) items")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .frame(height: 132)
                        .background(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(Color.white.opacity(0.07))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .stroke(model.filterKind == kind ? kind.tint : Color.white.opacity(0.10),
                                                lineWidth: model.filterKind == kind ? 1.6 : 0.8)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var myFolders: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("My Folders")
                .font(.headline)
                .padding(.horizontal, 4)

            // new folder
            HStack(spacing: 10) {
                TextField("New folder name", text: $newFolder)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 14)
                    .frame(height: 44)
                    .glassPanel(cornerRadius: 22)
                Button {
                    model.addFolder(newFolder)
                    newFolder = ""
                } label: {
                    Image(systemName: "folder.badge.plus")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .glassCircle()
                .disabled(newFolder.trimmingCharacters(in: .whitespaces).isEmpty)
            }

            ForEach(model.folders, id: \.self) { folder in
                HStack(spacing: 12) {
                    Image(systemName: "folder.fill")
                        .foregroundStyle(Color.accentColor)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(folder).font(.subheadline.weight(.semibold))
                        Text("\(model.count(in: folder)) items")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button {
                        renaming = folder
                        renameText = folder
                        showRename = true
                    } label: {
                        Image(systemName: "pencil.circle")
                            .font(.system(size: 20))
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)

                    if folder != ClipStore.defaultFolder {
                        Button {
                            withAnimation(.snappy) { model.deleteFolder(folder) }
                        } label: {
                            Image(systemName: "trash.circle")
                                .font(.system(size: 20))
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.red.opacity(0.8))
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.white.opacity(0.07))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(Color.white.opacity(0.10), lineWidth: 0.8)
                        )
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    withAnimation(.snappy) { model.filterFolder = folder }
                }
            }
        }
    }
}
