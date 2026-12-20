// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class FocusView: UIView, UIKeyInput {
    var eligible = true
    var willing = true
    var events: [String] = []
    var onQuery: (() -> Void)?
    var onResign: (() -> Void)?
    override var canBecomeFirstResponder: Bool {
        events.append("eligible")
        onQuery?()
        return eligible
    }
    override var canResignFirstResponder: Bool {
        events.append("willing")
        return willing
    }
    override func resignFirstResponder() -> Bool {
        events.append("resign")
        onResign?()
        return super.resignFirstResponder()
    }
    override func willMove(toWindow newWindow: UIWindow?) {
        events.append(newWindow == nil ? "detach" : "attach")
        super.willMove(toWindow: newWindow)
    }
    var hasText: Bool { false }
    func insertText(_ text: String) {}
    func deleteBackward() {}
}

private final class PlainCandidate: UIView {
    var onQuery: (() -> Void)?
    override var canBecomeFirstResponder: Bool {
        onQuery?()
        return true
    }
}

@MainActor
func probe_UIKit_TextInput_focus_plain_candidate_order(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    window.rootViewController = controller
    window.makeKeyAndVisible()
    defer {
        window.isHidden = true
        original?.makeKey()
    }
    let incumbent = FocusView(frame: .zero)
    let candidate = PlainCandidate(frame: .zero)
    controller.view.addSubview(incumbent)
    controller.view.addSubview(candidate)
    defer {
        if incumbent.isFirstResponder { _ = incumbent.resignFirstResponder() }
        if candidate.isFirstResponder { _ = candidate.resignFirstResponder() }
    }
    var log: [String] = []
    incumbent.onResign = { log.append("resign") }
    candidate.onQuery = { log.append("eligible") }
    r.record("initial", incumbent.becomeFirstResponder())
    r.record("transfer", candidate.becomeFirstResponder())
    r.record("order", log)
    r.record("focused", [incumbent.isFirstResponder, candidate.isFirstResponder])
}
