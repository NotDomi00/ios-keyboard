import SwiftUI
import UIKit

struct SettingsView: View {
    @EnvironmentObject var model: LibraryModel
    @Environment(\.dismiss) private var dismiss
    @AppStorage("glasskeys.hasSeenOnboarding") private var hasSeenOnboarding = true

    var body: some View {
        NavigationStack {
            List {
                Section("Keyboard") {
                    LabeledContent("Status") {
                        Text(model.isSharedWithKeyboard ? "Shared with app" : "Separate library")
                            .foregroundStyle(model.isSharedWithKeyboard ? .green : .orange)
                    }
                    Button {
                        openSettings()
                    } label: {
                        Label("Open iOS keyboard settings", systemImage: "keyboard")
                    }
                }

                Section("Library") {
                    LabeledContent("Notes", value: "\(model.items.count)")
                    LabeledContent("Folders", value: "\(model.folders.count)")
                    LabeledContent("Item limit", value: "None")
                }

                Section("Storage") {
                    Button {
                        model.refresh()
                    } label: {
                        Label("Reload from disk", systemImage: "arrow.clockwise")
                    }
                    Button(role: .destructive) {
                        model.clearFilters()
                    } label: {
                        Label("Clear active filters", systemImage: "line.3.horizontal.decrease.circle")
                    }
                }

                Section("About") {
                    LabeledContent("Version", value: "1.0")
                    Button {
                        hasSeenOnboarding = false
                        dismiss()
                    } label: {
                        Label("Show tutorial again", systemImage: "questionmark.circle")
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
        .presentationBackground(.ultraThinMaterial)
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}
