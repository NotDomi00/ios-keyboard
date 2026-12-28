import SwiftUI
import UIKit

struct RootView: View {
    @EnvironmentObject var model: LibraryModel
    @State private var tab: Tab = .clips
    @State private var showFilters = false
    @State private var showAdd = false
    @State private var showSearch = false
    @State private var showSettings = false

    enum Tab { case clips, folders }

    private var columns: [GridItem] {
        [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]
    }

    var body: some View {
        Group {
            if model.hasSeenOnboarding {
                main
            } else {
                OnboardingView().environmentObject(model)
            }
        }
        .animation(.snappy, value: model.hasSeenOnboarding)
    }

    private var main: some View {
        ZStack {
            background
            VStack(spacing: 14) {
                header
                if showSearch { searchField }
                infoBanner
                activeFilterChip
                Group {
                    if tab == .clips { clipsGrid } else { FoldersView().environmentObject(model) }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .safeAreaInset(edge: .bottom) { tabBar }
        .sheet(isPresented: $showFilters) { FiltersView().environmentObject(model) }
        .sheet(isPresented: $showAdd) { AddNoteView().environmentObject(model) }
        .sheet(isPresented: $showSettings) { SettingsView().environmentObject(model) }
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

    // MARK: - Top bar

    private var header: some View {
        HStack(spacing: 10) {
            roundButton("slider.horizontal.3") { showFilters = true }
            roundButton("gearshape") { showSettings = true }
            Spacer()
            roundButton("magnifyingglass") { withAnimation(.snappy) { showSearch.toggle() } }
            roundButton("plus") { showAdd = true }
        }
    }

    private func roundButton(_ systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.primary)
                .frame(width: 44, height: 44)
        }
        .buttonStyle(.plain)
        .glassCircle()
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
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .glassPanel(cornerRadius: 22)
    }

    /// The blue "Default ×" pill from the reference keyboard — shown whenever a filter is on.
    @ViewBuilder
    private var activeFilterChip: some View {
        if model.hasActiveFilter {
            HStack(spacing: 8) {
                chip
                Spacer()
            }
        }
    }

    private var chip: some View {
        HStack(spacing: 8) {
            Text(chipTitle)
                .font(.caption.weight(.semibold))
            Button {
                withAnimation(.snappy) { model.clearFilters() }
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .padding(5)
                    .background(Circle().fill(Color.white.opacity(0.22)))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .frame(height: 32)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.accentColor.opacity(0.22))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.accentColor.opacity(0.5), lineWidth: 0.8)
                )
        )
    }

    private var chipTitle: String {
        if let kind = model.filterKind { return kind.title }
        if let folder = model.filterFolder { return folder }
        if let tag = model.filterTag { return tag.title }
        if model.filterDate != .any { return model.filterDate.title }
        if model.favoritesOnly { return "Favourites" }
        return "Filtered"
    }

    // MARK: - Grid

    private var clipsGrid: some View {
        ScrollView {
            if model.visible.isEmpty {
                emptyState
            } else {
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(model.visible) { item in
                        NoteCard(item: item)
                            .environmentObject(model)
                    }
                }
                .padding(.bottom, 90)
            }
        }
        .scrollIndicators(.hidden)
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: model.favoritesOnly ? "heart" : "tray")
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(.secondary)
            Text(model.favoritesOnly ? "No favourite notes pasted." : "No notes pasted.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 90)
    }

    // MARK: - Tab bar

    private var tabBar: some View {
        HStack(spacing: 0) {
            tabButton("square.grid.2x2.fill", "Clipboards", .clips)
            tabButton("folder.fill", "Folders", .folders)
        }
        .padding(6)
        .glassPanel(cornerRadius: 30)
        .padding(.horizontal, 16)
        .padding(.bottom, 6)
    }

    private func tabButton(_ symbol: String, _ title: String, _ value: Tab) -> some View {
        Button {
            withAnimation(.snappy) { tab = value }
        } label: {
            VStack(spacing: 3) {
                Image(systemName: symbol).font(.system(size: 17, weight: .semibold))
                Text(title).font(.caption2.weight(.semibold))
            }
            .foregroundStyle(tab == value ? Color.accentColor : Color.secondary)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(tab == value ? Color.accentColor.opacity(0.16) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }
}
