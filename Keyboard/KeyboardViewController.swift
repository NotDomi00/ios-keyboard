import UIKit
import SwiftUI

final class KeyboardViewController: UIInputViewController {

    private let model = KeyboardModel()
    private var timer: Timer?
    private var lastChangeCount = -1

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear

        model.onInsert = { [weak self] item in self?.insert(item) }
        model.onPasteNewest = { [weak self] in self?.model.pasteNewest() }
        model.onSpace = { [weak self] in self?.textDocumentProxy.insertText(" ") }
        model.onDelete = { [weak self] in self?.textDocumentProxy.deleteBackward() }
        model.onReturn = { [weak self] in self?.textDocumentProxy.insertText("\n") }
        model.onNextKeyboard = { [weak self] in self?.advanceToNextInputMode() }

        let host = UIHostingController(rootView: KeyboardRootView(model: model))
        host.view.backgroundColor = .clear
        addChild(host)
        view.addSubview(host.view)
        host.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            host.view.topAnchor.constraint(equalTo: view.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            // Total keyboard height — tweak this one number to taste.
            view.heightAnchor.constraint(equalToConstant: 300)
        ])
        host.didMove(toParent: self)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        model.needsGlobeKey = needsInputModeSwitchKey
        model.requiresFullAccess = !hasFullAccess
        model.refresh()
        if hasFullAccess { startPolling() }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        timer?.invalidate()
        timer = nil
        model.refresh()
    }

    // MARK: - Pasteboard tracking (needs "Allow Full Access")

    private func startPolling() {
        timer?.invalidate()
        pollPasteboard(trackCurrent: true)
        timer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { [weak self] _ in
            self?.pollPasteboard(trackCurrent: false)
        }
    }

    private func pollPasteboard(trackCurrent: Bool) {
        let pb = UIPasteboard.general
        if trackCurrent {
            lastChangeCount = pb.changeCount
            if let text = pb.string, !text.isEmpty {
                model.capture(text: text)
            } else if let image = pb.image {
                model.capture(image: image)
            }
            return
        }
        guard pb.changeCount != lastChangeCount else { return }
        lastChangeCount = pb.changeCount
        if pb.hasImages, let image = pb.image {
            model.capture(image: image)
        } else if let text = pb.string, !text.isEmpty {
            model.capture(text: text)
        }
    }

    // MARK: - Inserting

    private func insert(_ item: ClipItem) {
        if item.kind == .image {
            if let image = ClipStore.shared.image(for: item) {
                UIPasteboard.general.image = image
                lastChangeCount = UIPasteboard.general.changeCount
            }
        } else {
            textDocumentProxy.insertText(item.text)
        }
    }
}
