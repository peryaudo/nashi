// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

private final class InputView: UIView, UIKeyInput {
    var eligible = true
    var willing = true
    var acquisitionQueries = 0
    var resignationQueries = 0
    var resignationCalls = 0
    override var canBecomeFirstResponder: Bool {
        acquisitionQueries += 1
        return eligible
    }
    override var canResignFirstResponder: Bool {
        resignationQueries += 1
        return willing
    }
    override func resignFirstResponder() -> Bool {
        resignationCalls += 1
        return super.resignFirstResponder()
    }
    var hasText: Bool { false }
    func insertText(_ text: String) {}
    func deleteBackward() {}
}

@MainActor
func probe_UIKit_TextInput_orchard_gatekeeper_trial(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    let first = InputView(frame: CGRect(x: 10, y: 30, width: 100, height: 40))
    let second = InputView(frame: CGRect(x: 10, y: 90, width: 100, height: 40))
    controller.view.addSubview(first)
    controller.view.addSubview(second)
    window.rootViewController = controller
    window.makeKeyAndVisible()
    defer {
        first.willing = true
        second.willing = true
        if first.isFirstResponder { _ = first.resignFirstResponder() }
        if second.isFirstResponder { _ = second.resignFirstResponder() }
        window.isHidden = true
        original?.makeKey()
    }
    r.record("initial", second.becomeFirstResponder())
    first.eligible = false
    second.resignationQueries = 0
    second.resignationCalls = 0
    r.record("result", first.becomeFirstResponder())
    r.record("queries", [first.acquisitionQueries, second.resignationQueries, second.resignationCalls])
    r.record("focused", [first.isFirstResponder, second.isFirstResponder])
}
