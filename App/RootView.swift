import SwiftUI
import UIKit

struct RootView: View {
    @EnvironmentObject var model: LibraryModel
    @State private var tab: Tab = .clips
    @State private var showFilters = false
    @State private var showAdd = false
    @State private var showSearch = false

    enum Tab { case clips, folders }

    private var columns: [GridItem] {
        [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]
    }

    var body: some View {
        ZStack {
            background
            VStack(spacing: 14) {
                header
                if showSearch { searchField }
                infoBanner
                Group {
                    if tab == .clips { clipsGrid } else { FoldersView() }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .safeAreaInset(edge: .bottom) { tabBar }
        .sheet(isPresented: $showFilters) { FiltersView().environmentObject(model) }
        .sheet(isPresented: $showAdd) { AddNoteView().environmentObject(model) }
        .preferredColorScheme(.dark)
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
            model.refresh()
        }
    }

    private var background: some View {
        LinearGradient(colors: [Color(white: 0.09), Color.black],
                       startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }

    private var header: some View {
        HStack(spacing: 10) {
            roundButton("slider.horizontal.3") { showFilters = true }
            Spacer()
            roundButton("magnifyingglass") { withAnimation(.snappy) { showSearch.toggle() } }
            roundButton("plus") { showAdd = true }
        }
    }

    private func roundButton(_ systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .semibold))
                .frame(width: 44, height: 44)
        }
        .buttonStyle(.plain)
        .glassPanel(cornerRadius: 22, interactive: true)
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            TextField("Search notes", text: $model.searchText)
                .textFieldStyle(.plain)
            if !model.searchText.isEmpty {
                Button { model.searchText = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 44)
        .glassPanel(cornerRadius: 22)
    }

    private var infoBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "infinity")
                .font(.title3.weight(.bold))
                .foregroundStyle(.blue)
            VStack(alignment: .leading, spacing: 2) {
                Text("Unlimited clipboard history").font(.subheadline.weight(.semibold))
                Text("\(model.items.count) notes · \(model.folders.count) folders · no item limit")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(14)
        .glassPanel(cornerRadius: 22)
    }

    private var clipsGrid: some View {
        ScrollView {
            if model.visible.isEmpty {
                Text(model.items.isEmpty ? "No notes pasted." : "No notes match these filters.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 60)
            } else {
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(model.visible) { item in
                        AppClipCard(item: item)
                    }
                }
                .padding(.bottom, 90)
            }
        }
        .scrollIndicators(.hidden)
    }

    private var tabBar: some View {
        HStack(spacing: 6) {
            tabButton(.clips, title: "Clipboards", systemName: "square.grid.2x2.fill")
            tabButton(.folders, title: "Folders", systemName: "folder.fill.badge.plus")
        }
        .padding(6)
        .glassPanel(cornerRadius: 30, interactive: true)
        .padding(.bottom, 4)
    }

    private func tabButton(_ value: Tab, title: String, systemName: String) -> some View {
        Button { tab = value } label: {
            VStack(spacing: 3) {
                Image(systemName: systemName).font(.system(size: 17, weight: .semibold))
                Text(title).font(.caption2.weight(.semibold))
            }
            .foregroundStyle(tab == value ? Color.blue : Color.white.opacity(0.6))
            .frame(maxWidth: .infinity)
            .frame(height: 52)
        }
        .buttonStyle(.plain)
    }
}

struct AppClipCard: View {
    @EnvironmentObject var model: LibraryModel
    let item: ClipItem

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: item.kind.symbolName).font(.caption2)
                Text(item.createdAt, format: .dateTime.day().month(.abbreviated))
                    .font(.footnote.weight(.semibold))
                Spacer(minLength: 0)
                if item.isFavorite {
                    Image(systemName: "heart.fill").font(.caption2).foregroundStyle(.pink)
                }
                Circle()
                    .fill(item.tagColor?.swatch ?? Color.white)
                    .frame(width: 16, height: 16)
            }
            .foregroundStyle(.secondary)

            Group {
                if item.kind == .image, let img = ClipStore.shared.image(for: item) {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 110)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                } else {
                    Text(item.text)
                        .font(.subheadline)
                        .lineLimit(6)
                        .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
                }
            }

            HStack {
                Menu {
                    Button(item.isFavorite ? "Remove favourite" : "Add to favourites") {
                        model.toggleFavorite(item)
                    }
                    Divider()
                    Button("Clear colour tag") { model.setTag(nil, item) }
                    ForEach(TagColor.allCases) { tag in
                        Button(tag.title) { model.setTag(tag, item) }
                    }
                    Divider()
                    ForEach(model.folders, id: \.self) { folder in
                        Button("Move to \(folder)") { model.move(item, to: folder) }
                    }
                } label: {
                    Image(systemName: "ellipsis").frame(width: 34, height: 34)
                }
                .glassPanel(cornerRadius: 17, interactive: true)
                Spacer()
                Button { model.delete(item) } label: {
                    Image(systemName: "trash")
                        .foregroundStyle(.red)
                        .frame(width: 34, height: 34)
                }
                .buttonStyle(.plain)
                .glassPanel(cornerRadius: 17, interactive: true)
            }
        }
        .padding(12)
        .background(Color.white.opacity(0.06),
                    in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.08))
        )
    }
}
