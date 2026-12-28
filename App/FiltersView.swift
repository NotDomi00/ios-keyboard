import SwiftUI

struct FiltersView: View {
    @EnvironmentObject var model: LibraryModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Type") {
                    row("Any type", "square.grid.2x2", model.filterKind == nil) {
                        model.selectKind(nil); dismiss()
                    }
                    ForEach(ClipKind.allCases) { kind in
                        row(kind.title, kind.symbolName, model.filterKind == kind) {
                            model.selectKind(kind); dismiss()
                        }
                    }
                }

                Section("Colour tag") {
                    row("Any colour", "circle.dashed", model.filterTag == nil) {
                        model.filterTag = nil; dismiss()
                    }
                    ForEach(TagColor.allCases) { tag in
                        HStack(spacing: 12) {
                            Circle().fill(tag.swatch).frame(width: 14, height: 14)
                            Text(tag.title)
                            Spacer()
                            if model.filterTag == tag {
                                Image(systemName: "checkmark").foregroundStyle(Color.accentColor)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            model.filterTag = tag; dismiss()
                        }
                    }
                }

                Section("Date") {
                    ForEach(LibraryModel.DateFilter.allCases) { filter in
                        row(filter.title, filter.symbolName, model.filterDate == filter) {
                            model.filterDate = filter
                            model.filterKind = nil
                            dismiss()
                        }
                    }
                }

                Section("Folder") {
                    row("All folders", "folder", model.filterFolder == nil) {
                        model.filterFolder = nil; dismiss()
                    }
                    ForEach(model.folders, id: \.self) { folder in
                        row(folder, "folder.fill", model.filterFolder == folder) {
                            model.filterFolder = folder; dismiss()
                        }
                    }
                }

                Section {
                    Toggle("Favourites only", isOn: Binding(
                        get: { model.favoritesOnly },
                        set: { model.favoritesOnly = $0; dismiss() }
                    ))
                }
            }
            .scrollContentBackground(.hidden)
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .destructiveAction) {
                    Button("Clear") { model.clearFilters(); dismiss() }
                }
            }
        }
        .presentationDetents([.large])
        .presentationBackground(.ultraThinMaterial)
    }

    private func row(_ title: String, _ symbol: String, _ selected: Bool,
                     action: @escaping () -> Void) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol).foregroundStyle(.secondary).frame(width: 20)
            Text(title)
            Spacer()
            if selected {
                Image(systemName: "checkmark").foregroundStyle(Color.accentColor)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: action)
    }
}
