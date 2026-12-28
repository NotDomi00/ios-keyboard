import SwiftUI

struct FiltersView: View {
    @EnvironmentObject var model: LibraryModel
    @Environment(\.dismiss) private var dismiss

    private let grid = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    section("Color Tag") {
                        HStack(spacing: 10) {
                            ForEach(TagColor.allCases) { tag in
                                Button {
                                    model.filterTag = (model.filterTag == tag) ? nil : tag
                                } label: {
                                    Circle()
                                        .fill(tag.swatch)
                                        .frame(width: 32, height: 32)
                                        .overlay(
                                            Circle().stroke(Color.accentColor,
                                                           lineWidth: model.filterTag == tag ? 3 : 0)
                                        )
                                        .frame(width: 44, height: 44)
                                }
                                .buttonStyle(.plain)
                                .glassPanel(cornerRadius: 22)
                            }
                        }
                    }

                    section("Data Type") {
                        HStack(spacing: 10) {
                            ForEach(ClipKind.allCases) { kind in
                                chip(kind.title, systemName: kind.symbolName,
                                     isOn: model.filterKind == kind) {
                                    model.filterKind = (model.filterKind == kind) ? nil : kind
                                }
                            }
                        }
                    }

                    section("Date") {
                        LazyVGrid(columns: grid, spacing: 10) {
                            ForEach(LibraryModel.DateFilter.allCases) { filter in
                                chip(filter.title, systemName: "calendar",
                                     isOn: model.filterDate == filter) {
                                    model.filterDate = (model.filterDate == filter) ? .any : filter
                                }
                            }
                        }
                    }

                    section("Folders") {
                        LazyVGrid(columns: grid, spacing: 10) {
                            ForEach(model.folders, id: \.self) { folder in
                                chip(folder, systemName: "folder",
                                     isOn: model.filterFolder == folder) {
                                    model.filterFolder = (model.filterFolder == folder) ? nil : folder
                                }
                            }
                        }
                    }

                    Toggle("Favourite notes only", isOn: $model.favoritesOnly)
                        .font(.subheadline.weight(.semibold))
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 40)
            }
        }
        .background(Color(white: 0.07).ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        VStack(spacing: 10) {
            Capsule()
                .fill(Color.white.opacity(0.3))
                .frame(width: 40, height: 5)
                .padding(.top, 8)
            ZStack {
                Text("Filters").font(.headline)
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .frame(width: 36, height: 36)
                    }
                    .buttonStyle(.plain)
                    .glassPanel(cornerRadius: 18, interactive: true)
                    Spacer()
                    Button("Clear all") { model.clearFilters() }
                        .font(.subheadline.weight(.semibold))
                        .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
    }

    private func section<Content: View>(_ title: String,
                                       @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
            content()
        }
    }

    private func chip(_ title: String, systemName: String, isOn: Bool,
                      action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: systemName).font(.caption.weight(.semibold))
                Text(title).font(.footnote.weight(.semibold)).lineLimit(1)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 46)
        }
        .buttonStyle(.plain)
        .glassPanel(cornerRadius: 23,
                    tint: isOn ? Color.accentColor.opacity(0.9) : nil,
                    interactive: true)
    }
}
